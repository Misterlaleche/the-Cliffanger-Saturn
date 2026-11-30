#!/usr/bin/env python3
"""Run independent object-kernel trust/revocation probes on an isolated snapshot.

Only --output is written. No product source, emulator, SDK or network is used.
The old installed-executor assertions are included unchanged in each binary.
"""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import subprocess

ORIGINAL_PROBE_SHA256 = "c26b9f6c55ca591a6a9027c5cc456cc2bc0be48db76d376bb8fe70293774050f"
ROM_SHA256 = "899cda0a02f78a2adca384162d868a86c0523e904f99f68b64bcdab308538ffe"
GROUP_SHA256 = "db652127d91e74e93ecaee407c8e29f657d832b5e689647799889365d96ec820"
HERE = Path(__file__).resolve().parent


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def inventory(source):
    paths = [source / "project/cd/PROGRAM.BIN"]
    for relative in ("phase567/cpu", "project/logic"):
        paths.extend(p for p in (source / relative).rglob("*")
                     if p.is_file() and p.suffix in (".c", ".h", ".inc"))
    return {str(p.relative_to(source)): sha(p) for p in sorted(set(paths))}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--expect-red", action="store_true",
                        help="Verify a non-admitting stub fails only trusted activation; never treat it as product PASS")
    parser.add_argument("--original-probe", type=Path,
                        default=HERE.parents[1] / "repository/verification_tools/engine_scale/kernel_contract/contract_probe.c")
    args = parser.parse_args()
    source, output, original = (getattr(args, name).resolve()
                                for name in ("source", "output", "original_probe"))
    header = source / "phase567/cpu/er_native_objects.inc"
    if not header.is_file():
        raise SystemExit("Object header is not integrated; no compilation started: " + str(header))
    if "ER_NATIVE_OBJECT_GROUP" not in header.read_text() and not args.expect_red:
        raise SystemExit("Object admission observation hook is missing")
    if sha(original) != ORIGINAL_PROBE_SHA256:
        raise SystemExit("Original contract expectations differ from their preserved hash")
    rom = source / "project/cd/PROGRAM.BIN"
    data = rom.read_bytes()
    if sha(rom) != ROM_SHA256 or hashlib.sha256(data[0x6090a:0x6092c]).hexdigest() != GROUP_SHA256:
        raise SystemExit("Original object instruction fixture differs")
    before = inventory(source)
    output.mkdir(parents=True, exist_ok=False)
    snapshot = output / "source"
    (snapshot / "phase567").mkdir(parents=True)
    shutil.copytree(source / "phase567/cpu", snapshot / "phase567/cpu",
                    ignore=shutil.ignore_patterns("__pycache__"))
    (snapshot / "project").symlink_to(source / "project", target_is_directory=True)
    probe = output / "object_contract_probe.c"
    original_copy = output / "original_contract_probe.c"
    shutil.copy2(HERE / "object_contract_probe.c", probe)
    shutil.copy2(original, original_copy)
    cpu = snapshot / "phase567/cpu"
    for path in cpu.rglob("*"):
        if path.is_file() and path.suffix in (".c", ".h", ".inc"):
            name = str(path.relative_to(snapshot))
            if sha(path) != before[name]:
                raise SystemExit("Source changed while snapshotting: " + name)
    logic = source / "project/logic"
    core = sorted((logic / "core/src/m68k").glob("*.c"))
    common = ["cc", "-O1", "-DER_TRANSLATE", "-DER13_OVERLAY_HOST_TEST",
              "-I" + str(logic), "-I" + str(logic / "core/include"),
              "-I" + str(cpu), '-DER_OBJECT_ORIGINAL_PROBE="' + str(original_copy) + '"']
    configurations = [
        ("default", []),
        ("trusted", ["-DER_SCALE_RESIDENT_KERNELS", "-DER_TEST_TRUSTED_API"]),
        ("disabled", ["-DER_SCALE_RESIDENT_KERNELS", "-DER_TEST_TRUSTED_API", "-DER567_DISABLE_CPU"]),
    ]
    records = []
    for name, flags in configurations:
        binary = output / name
        command = [*common, *flags, str(probe), *map(str, core), "-o", str(binary)]
        compiled = subprocess.run(command, text=True, capture_output=True)
        (output / (name + ".compile.log")).write_text(compiled.stdout + compiled.stderr)
        record = {"name": name, "compile_command": command, "compile_exit": compiled.returncode}
        if compiled.returncode == 0:
            run = subprocess.run([str(binary)], text=True, capture_output=True)
            (output / (name + ".run.log")).write_text(run.stdout + run.stderr)
            record.update(run_command=[str(binary)], run_exit=run.returncode,
                          stdout=run.stdout, stderr=run.stderr, binary_sha256=sha(binary))
        records.append(record)
        print(json.dumps({k: record[k] for k in record if k != "compile_command"}), flush=True)
    unchanged = before == inventory(source)
    passed = unchanged and all(r.get("run_exit") == 0 for r in records)
    by_name = {r["name"]: r for r in records}
    expected_red = (unchanged and args.expect_red
                    and by_name["default"].get("run_exit") == 0
                    and by_name["disabled"].get("run_exit") == 0
                    and by_name["trusted"].get("compile_exit") == 0
                    and by_name["trusted"].get("run_exit", 0) != 0
                    and "object admission contract: publication=1 groups=0 expected=1"
                    in by_name["trusted"].get("stderr", ""))
    receipt = {
        "passed": passed, "source": str(source), "snapshot": str(snapshot),
        "expected_red_requested": args.expect_red,
        "expected_red_only_trusted_activation_verified": bool(expected_red),
        "source_inputs_sha256": before, "source_inputs_unchanged": unchanged,
        "original_probe_sha256": sha(original_copy),
        "original_expectations_unchanged": sha(original_copy) == ORIGINAL_PROBE_SHA256,
        "new_probe_sha256": sha(probe), "instruction_fixture_sha256": GROUP_SHA256,
        "records": records,
        "scope": "Actual object admission through er_fast/er09_run, private trust, public revocation, original callback priority and pending routes. Host contract proof, no Saturn timing claim.",
    }
    (output / "receipt.json").write_text(json.dumps(receipt, indent=2) + "\n")
    print(json.dumps({"passed": passed, "expected_red_verified": bool(expected_red)}), flush=True)
    raise SystemExit(0 if (expected_red if args.expect_red else passed) else 1)


if __name__ == "__main__":
    main()
