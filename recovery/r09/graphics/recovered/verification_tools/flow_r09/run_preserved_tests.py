#!/usr/bin/env python3
"""Run the unchanged 42-module/193-case inventory with one explicit C shim update.

The viewport harness needs declarations for the renderer's two new menu-tag
globals. Reverse only those declarations when checking its original hash;
record the executed file's real hash separately. No test expectation, count,
inventory entry or source hash is rewritten. R09 tests run separately.
"""
import argparse
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import time

HERE = Path(__file__).resolve().parent
INVENTORY_SHA256 = "727c9dbac4d15d3a925771cf967a3f73bba96c15fabb0c287b46f6a15b868788"
VIEWPORT = "tests/test_viewport.py"
ORIGINAL_DECLARATIONS = b"static unsigned game_phase;\nstatic bool menu,train,bank_hidden;"
ADAPTED_DECLARATIONS = (
    b"static unsigned game_phase,menu_frame_tag;\n"
    b"static bool menu,train,bank_hidden,menu_frame_ready;"
)


def digest(data):
    return hashlib.sha256(data).hexdigest()


def check_modules(root, inventory_path):
    raw_inventory = inventory_path.read_bytes()
    if digest(raw_inventory) != INVENTORY_SHA256:
        raise ValueError("The preserved original inventory changed")
    modules = json.loads(raw_inventory)["modules"]
    if len(modules) != 42 or sum(m["expected_tests"] for m in modules) != 193:
        raise ValueError("Expected 42 original modules containing 193 cases")
    identities = []
    for module in modules:
        raw = (root / module["path"]).read_bytes()
        actual = digest(raw)
        normalized = raw
        adapted = False
        if actual != module["sha256"] and module["path"] == VIEWPORT:
            if raw.count(ADAPTED_DECLARATIONS) == 1:
                normalized = raw.replace(ADAPTED_DECLARATIONS, ORIGINAL_DECLARATIONS, 1)
                adapted = True
        if digest(normalized) != module["sha256"]:
            raise ValueError("Preserved test changed beyond the allowed declarations: " + module["path"])
        identities.append(dict(path=module["path"], actual_sha256=actual,
                               original_sha256=module["sha256"],
                               normalized_sha256=digest(normalized),
                               viewport_declarations_adapted=adapted))
    return modules, identities


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path, required=True)
    parser.add_argument("--output", type=Path)
    parser.add_argument("--inventory", type=Path,
                        default=HERE.parent / "engine_scale_test_inventory.json")
    parser.add_argument("--check-only", action="store_true", help="Check frozen hashes and the exact adapter exception without running tests.")
    args = parser.parse_args()
    root = args.source.resolve()
    modules, identities = check_modules(root, args.inventory)
    if args.check_only:
        print(json.dumps(dict(verified_modules=42, expected_cases=193,
                              inventory_sha256=INVENTORY_SHA256,
                              adaptations=[row for row in identities if row["viewport_declarations_adapted"]]), indent=2))
        return
    if args.output is None:
        parser.error("--output is required unless --check-only is selected")
    # Use the original runner's source-snapshot policy without replacing its
    # sha helper or pretending the executed viewport file has the old bytes.
    spec = importlib.util.spec_from_file_location("preserved_r06_runner", HERE.parent / "run_engine_scale_tests.py")
    original = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(original)
    output = args.output.resolve()
    output.mkdir(parents=True, exist_ok=False)
    before = original.source_identity(root)
    (output / "source_before.json").write_text(json.dumps(before, indent=2) + "\n")
    (output / "test_identities.json").write_text(json.dumps(identities, indent=2) + "\n")
    environment = dict(os.environ, PYTHONDONTWRITEBYTECODE="1")
    results = []
    for module in modules:
        path = Path(module["path"])
        command = [sys.executable, "-B", "-m", "unittest", "discover",
                   "-s", str(path.parent), "-p", path.name, "-v"]
        logfile = output / (module["path"].replace("/", "_") + ".log")
        started = time.monotonic()
        with logfile.open("wb") as log:
            result = subprocess.run(command, cwd=root, env=environment,
                                    stdout=log, stderr=subprocess.STDOUT)
        text = logfile.read_text(errors="replace")
        counts = re.findall(r"^Ran (\d+) tests? in ", text, re.M)
        count = int(counts[-1]) if len(counts) == 1 else None
        passed = result.returncode == 0 and count == module["expected_tests"]
        record = dict(module=module["path"], command=command,
                      exit_code=result.returncode, tests=count,
                      expected_tests=module["expected_tests"], passed=passed,
                      elapsed_host_seconds=time.monotonic() - started,
                      log=logfile.name, log_sha256=original.sha(logfile))
        results.append(record)
        print(json.dumps({key: record[key] for key in ("module", "tests", "passed")}), flush=True)
    after = original.source_identity(root)
    changed = sorted(path for path in before.keys() | after.keys()
                     if before.get(path) != after.get(path))
    summary = dict(passed=all(row["passed"] for row in results) and not changed,
                   inventory_sha256=INVENTORY_SHA256, original_test_count=193,
                   executed_test_count=sum(row["tests"] or 0 for row in results),
                   source_root=str(root), source_unchanged=not changed,
                   changed_sources=changed, test_identities=identities, modules=results,
                   scope="Original 42 modules and 193 expectations; two viewport harness declarations adapted; R09 tests separate; no native timing claim.")
    (output / "summary.json").write_text(json.dumps(summary, indent=2) + "\n")
    print(json.dumps({key: summary[key] for key in ("passed", "executed_test_count", "source_unchanged")}), flush=True)
    raise SystemExit(0 if summary["passed"] else 1)


if __name__ == "__main__":
    main()
