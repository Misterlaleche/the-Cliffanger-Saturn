#!/usr/bin/env python3
"""Compare the candidate with the recovered R06 replay over seven exact windows.

The original host_build.compile_probe and compare_routes.compare are imported
unchanged from --root. The BOOT window resets a tick-85 capture to host tick 0;
it is a synthetic common-input host replay, not a continuous native boot.
"""
import argparse
import importlib
import json
from pathlib import Path
import sys
import tempfile
import time
import traceback

from validation_common import (
    driver_binding, object_sha256, prepare_paths, redirected_build_output,
    save_json, sha256, snapshot_tree, subprocess_commands,
    temporary_environment, toolchain_binding, tree_changes, utc_now,
)


REFERENCE_BINARY_SHA256 = "d08191cad04f1f5183fa4b4c0650be1b2f32b901410fe74693f2b09e5012300b"
PROGRAM_SHA256 = "899cda0a02f78a2adca384162d868a86c0523e904f99f68b64bcdab308538ffe"
BOOT_SHA256 = "b967533d0c521f20997d6b9fd1c220b0650d5b3e25811aa3bcd713e2ce889da3"
INDEX_SHA256 = "fd694ed23a42085327e3a076b62fecb989213ce47de2857cfb50b251bf7f1762"
EXTRA_FLAGS = ("-UER567_TEST_TRACE", "-DER_EXPORT", "-DGUEST_PROFILE")
UNCHANGED_TOOLS = {
    "tools/phase567_perf/host_build.py": "8a82a42f698b618c914f48c1c87e03dfd36dbb2c4434beb6e0c0f8e098a3e894",
    "tools/phase567_perf/compare_routes.py": "9a152a4f6bc9d1c3627df9d7aa4eb2e22725e76ac1c2328413314f9cb0f8906c",
    "tools/phase567_perf/replay.c": "343cc4636c9f807dbff2eab837d3fdae2d9d8c94483cf3b02635fb3c8f7f1c37",
}
CASES = (
    ("54382_active", 54382, 93776, "0fc280d24e35de47e7a5c59203ff6a54c771269e8cd194a413c8c8ce4d8d3bec"),
    ("68400_sample", 68400, 69300, "23fc0ff35469ad005a8f1ef577049928b3aa3774a834fec8a7d3deef1f60e09b"),
    ("76201_active", 76201, 77101, "431000eafe0cbf683c3d12e61394f65b2d01c4ec0ee0d4200cc506667f59bdd6"),
    ("79200_sample", 79200, 80100, "69476dd0da87c3172b12602f04722e1a8c4092711a62435b7b7b0dd0ff17ee1b"),
    ("cold_70500_sample", 70500, 71400, "f0fcc579792d8202c4fd144e253eed27e4c983597f38a40c0cf4eec2cabdd8a3"),
    ("90000_sample", 90000, 93776, "6fddaefa77229e8674340fe54d455f10b0ba8c3b188b5857ae8ca67d4c778c0c"),
)
EXPECTED_FRAMES = 101152
BOOT_QUALIFICATION = (
    "BOOT.BIN is the original tick-85 capture. replay.c restores that state, "
    "sets board.ticks to host tick 0, and applies the same synthetic input "
    "schedule to both binaries through host tick 54382. This window is not "
    "a continuous native boot or a native Saturn timing measurement."
)


def require(condition, message):
    if not condition:
        raise ValueError(message)


def reference_binding(binary, receipt_path):
    receipt = json.loads(receipt_path.read_text())
    actual = sha256(binary)
    require(actual == REFERENCE_BINARY_SHA256, "The reference is not the pinned original R06 replay binary")
    require(receipt.get("candidate_binary_sha256") == actual,
            "Reference source receipt must bind its candidate_binary_sha256 to the original R06 replay")
    require(isinstance(receipt.get("candidate_source_sha256"), dict),
            "Missing recovered original source identity map")
    return {"binary": str(binary), "binary_sha256": actual,
            "receipt": str(receipt_path), "receipt_sha256": sha256(receipt_path),
            "source_sha256": receipt["candidate_source_sha256"],
            "association": "Pinned recovered reference binary and its historical source receipt; no reference rebuild in this driver"}


def select_cases(root, source, reference):
    files = source["files_sha256"]
    required = {**UNCHANGED_TOOLS,
                "project/cd/PROGRAM.BIN": PROGRAM_SHA256,
                "project/cd/BOOT.BIN": BOOT_SHA256,
                "evidence/r03/route/checkpoint_index.json": INDEX_SHA256}
    # All resident originals and the independent m68k core remain immutable.
    required.update({name: value for name, value in reference["source_sha256"].items()
                     if name.startswith("project/logic/")})
    for name, expected in required.items():
        require(files.get(name) == expected, "Original source/input pin mismatch: " + name)
    for name, expected in UNCHANGED_TOOLS.items():
        require(reference["source_sha256"].get(name) == expected,
                "Original reference receipt tool identity mismatch: " + name)
    index = json.loads((root / "evidence/r03/route/checkpoint_index.json").read_text())
    selected = []
    for name, tick, end, expected in CASES:
        matching = [row for row in index["checkpoints"] if row["name"] == name]
        require(len(matching) == 1, "Missing or duplicate checkpoint: " + name)
        checkpoint = matching[0]
        require(checkpoint["tick"] == tick, "Checkpoint tick mismatch: " + name)
        require(checkpoint["erb_sha256"] == expected and files.get(checkpoint["erb"]) == expected,
                "Original checkpoint identity mismatch: " + name)
        selected.append((checkpoint, end))
    require(index["cold_source"]["initial_tick"] == 85,
            "Original BOOT capture tick changed")
    selected.append(({"name": "boot_host_tick0_to_54382", "erb": "project/cd/BOOT.BIN",
                      "tick": 0, "erb_sha256": BOOT_SHA256,
                      "capture_tick": 85, "qualification": BOOT_QUALIFICATION}, 54382))
    require(sum(end - checkpoint["tick"] for checkpoint, end in selected) == EXPECTED_FRAMES,
            "The requested route windows no longer total 101152 states")
    return selected, required


def expected_build_commands(root, destination):
    logic = root / "project/logic"
    common = ["cc", "-O2", "-std=gnu99", "-DER_TRANSLATE", "-DER13_OVERLAY_HOST_TEST",
              "-DER567_TEST_TRACE", "-I" + str(logic), "-I" + str(logic / "core/include"), *EXTRA_FLAGS]
    frozen = destination.with_suffix(".frozen.o")
    return [
        [*common, "-c", str(logic / "phase34_overlay.c"), "-o", str(frozen)],
        ["objcopy", "--redefine-sym", "erov_entry=er567_frozen_overlay", str(frozen)],
        [*common, str(root / "tools/phase567_perf/replay.c"),
         str(root / "phase567/cpu/er567_overlay.c"), str(frozen),
         *[str(p) for p in sorted((logic / "core/src/m68k").glob("*.c"))],
         "-o", str(destination)],
    ]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, required=True, help="Recovered/integrated source root; read only")
    parser.add_argument("--output", type=Path, required=True, help="New nonexistent receipt and candidate-binary directory")
    parser.add_argument("--reference-binary", type=Path, required=True, help="Pinned recovered original R06 candidate replay")
    parser.add_argument("--reference-receipt", type=Path, required=True, help="Its source_receipt.json with candidate_binary_sha256")
    parser.add_argument("--tmp-dir", type=Path, required=True, help="Parent for a private compiler scratch directory, outside --root")
    args = parser.parse_args()
    root, output, tmp_dir = prepare_paths(args.root, args.output, args.tmp_dir)
    binary, receipt_path = args.reference_binary.resolve(), args.reference_receipt.resolve()
    summary = {"format": "edrandy-native-r06-routes-1", "started_utc": utc_now(),
               "root": str(root), "output": str(output), "argv": sys.argv,
               "passed": False, "extra_flags": list(EXTRA_FLAGS),
               "expected_frames": EXPECTED_FRAMES, "cases": [],
               "boot_qualification": BOOT_QUALIFICATION,
               "comparator_scope_qualification": (
                   "The unchanged comparator retains an older generic scope string. "
                   "Here its control key is the exact recovered R06 candidate binary, "
                   "not a build with late kernels disabled. The byte comparator and "
                   "joined-state schema are unchanged; this host proof does not establish Saturn speed."
               )}
    started = time.monotonic()
    source_before = tools_before = reference_before = drivers_before = None
    candidate_before = None
    with tempfile.TemporaryDirectory(prefix="er-native-routes-", dir=tmp_dir) as temporary:
        with temporary_environment({"TMPDIR": temporary, "PYTHONDONTWRITEBYTECODE": "1"}):
            try:
                reference_before = reference_binding(binary, receipt_path)
                save_json(output / "reference_before.json", reference_before)
                (output / "reference_source_receipt.json").write_bytes(receipt_path.read_bytes())
                drivers_before = driver_binding(Path(__file__).parent)
                save_json(output / "drivers_before.json", drivers_before)
                print("Binding the complete candidate source and inputs", flush=True)
                source_before = snapshot_tree(root)
                save_json(output / "source_before.json", source_before)
                cases, immutable = select_cases(root, source_before, reference_before)
                save_json(output / "immutable_originals.json", immutable)
                original_differences = {
                    name: {"original": value, "candidate": source_before["files_sha256"].get(name)}
                    for name, value in reference_before["source_sha256"].items()
                    if source_before["files_sha256"].get(name) != value
                }
                save_json(output / "candidate_vs_reference_sources.json", original_differences)
                tools_before = toolchain_binding(root)
                save_json(output / "toolchain_before.json", tools_before)
                sys.path.insert(0, str(root))
                host = importlib.import_module("tools.phase567_perf.host_build")
                comparator = importlib.import_module("tools.phase567_perf.compare_routes")
                require(Path(host.__file__).resolve() == root / "tools/phase567_perf/host_build.py",
                        "Imported build helper came from a different source root")
                require(Path(comparator.__file__).resolve() == root / "tools/phase567_perf/compare_routes.py",
                        "Imported comparator came from a different source root")
                destination = output / "candidate"
                print("Compiling the candidate with the unchanged host build helper", flush=True)
                with subprocess_commands() as commands:
                    try:
                        with redirected_build_output(output / "candidate_compile.log"):
                            candidate = Path(host.compile_probe(root / "tools/phase567_perf/replay.c",
                                                                destination, EXTRA_FLAGS)).resolve()
                    finally:
                        save_json(output / "compile_commands.json", commands)
                require([entry["argv"] for entry in commands] == expected_build_commands(root, destination),
                        "Actual compile commands differ from the pinned build-helper recipe")
                candidate_before = sha256(candidate)
                summary["candidate_binary"] = str(candidate)
                summary["candidate_binary_sha256"] = candidate_before
                summary["compile_commands_sha256"] = sha256(output / "compile_commands.json")
                save_json(output / "summary.json", summary)
                for checkpoint, end in cases:
                    require(sha256(binary) == REFERENCE_BINARY_SHA256,
                            "Original reference binary changed before a route")
                    require(sha256(candidate) == candidate_before,
                            "Candidate binary changed before a route")
                    name = checkpoint["name"]
                    print(json.dumps({"starting": name, "start": checkpoint["tick"], "end": end,
                                      "frames": end - checkpoint["tick"]}), flush=True)
                    report = comparator.compare({"control": binary, "candidate": candidate},
                                                checkpoint, end, output / name)
                    compact = {key: report[key] for key in
                               ("checkpoint", "start", "end", "frames", "different_frames", "passed", "sha256", "exit_codes")}
                    compact["comparison_sha256"] = sha256(output / name / "comparison.json")
                    compact["exact_frame_count"] = report["frames"] == end - checkpoint["tick"]
                    compact["initial_erb_pin_matches"] = report["initial_erb_sha256"] == checkpoint["erb_sha256"]
                    summary["cases"].append(compact)
                    save_json(output / "summary.json", summary)
                    print(json.dumps(compact), flush=True)
            except BaseException as error:
                summary["error"] = {"type": type(error).__name__, "message": str(error),
                                    "traceback": traceback.format_exc()}
            finally:
                try:
                    if source_before is not None:
                        after = snapshot_tree(root)
                        save_json(output / "source_after.json", after)
                        summary["source_integrity"] = tree_changes(source_before, after)
                    if tools_before is not None:
                        after = toolchain_binding(root)
                        save_json(output / "toolchain_after.json", after)
                        summary["toolchain_unchanged"] = after == tools_before
                    if reference_before is not None:
                        after = reference_binding(binary, receipt_path)
                        save_json(output / "reference_after.json", after)
                        summary["reference_unchanged"] = after == reference_before
                    if drivers_before is not None:
                        after = driver_binding(Path(__file__).parent)
                        save_json(output / "drivers_after.json", after)
                        summary["drivers_unchanged"] = after == drivers_before
                    if candidate_before is not None:
                        summary["candidate_binary_unchanged"] = sha256(output / "candidate") == candidate_before
                except BaseException as error:
                    summary["integrity_error"] = {"type": type(error).__name__, "message": str(error),
                                                  "traceback": traceback.format_exc()}
    summary["frames"] = sum(row["frames"] for row in summary["cases"])
    summary["passed"] = (
        not summary.get("error") and not summary.get("integrity_error")
        and len(summary["cases"]) == 7 and summary["frames"] == EXPECTED_FRAMES
        and all(row["passed"] and row["exact_frame_count"] and row["initial_erb_pin_matches"]
                for row in summary["cases"])
        and summary.get("source_integrity", {}).get("unchanged", False)
        and all(summary.get(name, False) for name in
                ("toolchain_unchanged", "reference_unchanged", "drivers_unchanged", "candidate_binary_unchanged"))
    )
    summary["finished_utc"] = utc_now()
    summary["seconds"] = round(time.monotonic() - started, 3)
    summary["receipt_files_sha256"] = {
        p.name: sha256(p) for p in sorted(output.glob("*.json")) if p.name != "summary.json"
    }
    summary["receipt_identity_sha256"] = object_sha256(summary["receipt_files_sha256"])
    save_json(output / "summary.json", summary)
    print(json.dumps({"passed": summary["passed"], "frames": summary["frames"],
                      "cases": len(summary["cases"]), "summary": str(output / "summary.json")}), flush=True)
    return 0 if summary["passed"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
