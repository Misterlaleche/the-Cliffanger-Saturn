#!/usr/bin/env python3
"""Run isolated modules and explicit actor/page/literal execution oracles.

All test_*.py modules below --root are discovered recursively, except archived
evidence, VCS/interpreter caches and virtual environments. Fixed-address mmap
fixtures are never combined into one interpreter. Counts come from the actual
unittest summaries, not an assumed historical baseline. The geometry module
already runs its real C differential; actor and page runners are added explicitly.
When the literal sidecar is present, both full literal actor and geometry
matrices run explicitly with that sidecar and the current root's native bodies.
"""
import argparse
import json
import os
from pathlib import Path
import re
import sys
import tempfile
import time
import traceback

from validation_common import (
    CACHE_DIRECTORIES, driver_binding, object_sha256, prepare_paths, regular_files,
    run_logged, save_json, sha256, snapshot_tree, temporary_environment,
    toolchain_binding, tree_changes, utc_now,
)


DISCOVERY_EXCLUDES = CACHE_DIRECTORIES | {"evidence", ".venv", "venv", "node_modules"}
REQUIRED_NATIVE_MODULES = {
    "tests/native_cpu/test_aot_semantics.py",
    "tests/native_cpu/test_actor_generator.py",
    "tests/native_cpu/test_geometry_generator.py",
    "tests/native_cpu/test_native_chunks.py",
    "tests/native_cpu/test_unify_pages.py",
}
LITERAL_INCLUDE = "phase567/cpu/er_native_literal_semantics.inc"
LITERAL_MANIFEST = "phase567/cpu/er_native_literal_manifest.json"


def discover(root):
    return sorted(path for path in regular_files(root, DISCOVERY_EXCLUDES)
                  if path.name.startswith("test_") and path.suffix == ".py")


def unittest_counts(log):
    text = Path(log).read_text(errors="replace")
    matches = list(re.finditer(r"(?m)^Ran (\d+) tests? in ([0-9.]+)s\s*$", text))
    if not matches:
        return {"reported": False, "tests": 0, "skipped": 0,
                "failures": 0, "errors": 0, "expected_failures": 0,
                "unexpected_successes": 0, "unittest_ok": False}
    final = matches[-1]
    tail = text[final.end():]
    status = re.search(r"(?m)^(OK|FAILED)(?:\s*\(([^\n]*)\))?\s*$", tail)
    counters = dict(re.findall(r"([a-z ]+)=(\d+)", status.group(2) or "")) if status else {}
    counters = {name.strip().replace(" ", "_"): int(value) for name, value in counters.items()}
    return {"reported": True, "tests": int(final.group(1)),
            "unittest_seconds": float(final.group(2)),
            "skipped": counters.get("skipped", 0), "failures": counters.get("failures", 0),
            "errors": counters.get("errors", 0), "expected_failures": counters.get("expected_failures", 0),
            "unexpected_successes": counters.get("unexpected_successes", 0),
            "unittest_ok": status is not None and status.group(1) == "OK"}


def literal_cases(root, source, inventory):
    """A present sidecar requires both real-family matrices and all its inputs."""
    files = source["files_sha256"]
    present = [name in files for name in (LITERAL_INCLUDE, LITERAL_MANIFEST)]
    if not any(present):
        return []
    if not all(present):
        raise ValueError("Literal sidecar and its manifest must both be installed")
    if "tests/native_cpu/test_literal_semantics.py" not in inventory:
        raise ValueError("Present literal semantics require their structural test module")
    manifest = json.loads((root / LITERAL_MANIFEST).read_text())
    if manifest["generated_files_sha256"].get(LITERAL_INCLUDE) != files[LITERAL_INCLUDE]:
        raise ValueError("Literal sidecar differs from its installed manifest")
    result = []
    for family in ("actor", "geometry"):
        runner = f"tests/native_cpu/run_{family}_differential.py"
        fixture = f"tests/native_cpu/{family}_differential.c"
        body = f"phase567/cpu/er_native_{family}_aot.inc"
        declarations = f"phase567/cpu/er_native_{family}_decl.inc"
        for name in (runner, fixture, body, declarations):
            if name not in files:
                raise ValueError("Missing current-root literal test input: " + name)
        words = [word for word in manifest["extension_words"] if word["family"] == family]
        heads = [entry for entry in manifest["instructions"] if entry["family"] == family]
        if not words or not heads:
            raise ValueError("Missing literal inventory for " + family)
        result.append({"family": family, "runner": runner, "fixture": fixture,
                       "body": body, "declarations": declarations,
                       "expected_extension_words": len(words), "expected_heads": len(heads),
                       "literal_manifest_sha256": files[LITERAL_MANIFEST],
                       "literal_include_sha256": files[LITERAL_INCLUDE]})
    return result


def run_literal_case(case, root, output, source, environment, timeout):
    family = case["family"]
    receipt_path = output / ("literal_" + family + "_differential.json")
    runner = root / case["runner"]
    command = [sys.executable, "-B", str(runner), "--baseline", str(root),
               "--candidate", str(root / "phase567/cpu"),
               "--literal-extension-words", "--semantics-path", str(root / LITERAL_INCLUDE),
               "--receipt", str(receipt_path)]
    row = run_logged(command, cwd=root, environment=environment,
                     log=output / ("literal_" + family + "_differential.log"), timeout=timeout)
    row.update(case)
    row["passed"] = False
    if receipt_path.is_file():
        receipt = json.loads(receipt_path.read_text())
        result = receipt.get("result") or {}
        files = source["files_sha256"]
        row["receipt_sha256"] = sha256(receipt_path)
        row["result"] = result
        bound = {
            "runner": receipt.get("runner_sha256") == files[case["runner"]],
            "fixture": receipt.get("native_fixture_sha256") == files[case["fixture"]],
            "semantics": receipt.get("semantics_sha256") == files[LITERAL_INCLUDE],
            "declarations": receipt.get("candidate_sources_sha256", {}).get(Path(case["declarations"]).name)
                            == files[case["declarations"]],
            "body": receipt.get("candidate_sources_sha256", {}).get(Path(case["body"]).name)
                    == files[case["body"]],
        }
        row["current_root_inputs_compiled"] = bound
        row["passed"] = (
            row["returncode"] == 0 and not row["timed_out"]
            and receipt.get("compile_exit") == 0 and receipt.get("run_exit") == 0
            and receipt.get("literal_extension_words") is True and receipt.get("literal_mutation") is None
            and result.get("failures") == 0 and result.get("cases", 0) > 0
            and result.get("primitive_exact_matches") == result.get("cases")
            and result.get("heads") == case["expected_heads"]
            and result.get("original_extension_words_seen") == case["expected_extension_words"]
            and result.get("literal_extension_events", 0) > 0 and all(bound.values())
        )
    return row


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, required=True, help="Integrated candidate source root; read only")
    parser.add_argument("--output", type=Path, required=True, help="New nonexistent receipt/log directory")
    parser.add_argument("--tmp-dir", type=Path, required=True, help="Parent of private per-run temporary builds, outside --root")
    parser.add_argument("--module-timeout", type=float, default=1800,
                        help="Seconds per isolated module (default: 1800)")
    parser.add_argument("--actor-timeout", type=float, default=600,
                        help="Seconds for the explicit full actor C differential (default: 600)")
    parser.add_argument("--page-timeout", type=float, default=600,
                        help="Seconds for the explicit full page C differential (default: 600)")
    parser.add_argument("--literal-timeout", type=float, default=600,
                        help="Seconds per full literal actor/geometry differential when present (default: 600)")
    args = parser.parse_args()
    if min(args.module_timeout, args.actor_timeout, args.page_timeout, args.literal_timeout) <= 0:
        parser.error("Timeouts must be positive")
    root, output, tmp_dir = prepare_paths(args.root, args.output, args.tmp_dir)
    logs = output / "modules"
    logs.mkdir()
    started = time.monotonic()
    summary = {"format": "edrandy-native-isolated-suite-1", "started_utc": utc_now(),
               "root": str(root), "output": str(output), "argv": sys.argv,
               "passed": False, "modules": [], "actor_differential": None, "page_differential": None,
               "literal_differentials": [],
               "discovery_excluded_directory_names": sorted(DISCOVERY_EXCLUDES),
               "historical_counts_used_as_expectations": False,
               "scope": (
                   "Each module runs in a new Python process. Geometry C differential is included "
                   "by test_geometry_generator; actor and page C differentials are invoked explicitly. "
                   "If literal semantics are present, both literal actor and geometry matrices also run explicitly. "
                   "Unittest skips and expected failures are reported separately. This suite is "
                   "host/structural verification, not native Saturn performance acceptance."
               )}
    source_before = tools_before = drivers_before = None
    with tempfile.TemporaryDirectory(prefix="er-native-suite-", dir=tmp_dir) as temporary:
        environment_overrides = {"TMPDIR": temporary, "PYTHONDONTWRITEBYTECODE": "1",
                                 "ER_NATIVE_SOURCE_ROOT": str(root),
                                 "PYTHONPATH": str(root) + (os.pathsep + os.environ["PYTHONPATH"]
                                                           if os.environ.get("PYTHONPATH") else "")}
        with temporary_environment(environment_overrides):
            try:
                drivers_before = driver_binding(Path(__file__).parent)
                save_json(output / "drivers_before.json", drivers_before)
                print("Binding the complete candidate source, SDK and input data", flush=True)
                source_before = snapshot_tree(root)
                save_json(output / "source_before.json", source_before)
                tools_before = toolchain_binding(root, cxx=True)
                save_json(output / "toolchain_before.json", tools_before)
                modules = discover(root)
                inventory = [path.relative_to(root).as_posix() for path in modules]
                missing = sorted(REQUIRED_NATIVE_MODULES - set(inventory))
                if missing:
                    raise ValueError("Missing required native test modules: " + ", ".join(missing))
                actor_runner = root / "tests/native_cpu/run_actor_differential.py"
                if not actor_runner.is_file():
                    raise ValueError("The explicit actor differential runner is missing")
                page_runner = root / "tests/native_cpu/run_page_differential.py"
                if not page_runner.is_file():
                    raise ValueError("The explicit page differential runner is missing")
                literal_plan = literal_cases(root, source_before, inventory)
                summary["expected_literal_differentials"] = len(literal_plan)
                save_json(output / "discovery.json", {"modules": inventory, "count": len(inventory),
                          "module_sources_sha256": {name: source_before["files_sha256"][name] for name in inventory},
                          "explicit_actor_runner_sha256": source_before["files_sha256"][actor_runner.relative_to(root).as_posix()],
                          "explicit_page_runner_sha256": source_before["files_sha256"][page_runner.relative_to(root).as_posix()],
                          "explicit_literal_cases": literal_plan})
                summary["discovered_modules"] = len(modules)
                environment = os.environ.copy()
                for number, module in enumerate(modules, 1):
                    relative = module.relative_to(root).as_posix()
                    print(json.dumps({"module": relative, "index": number, "total": len(modules)}), flush=True)
                    label = f"{number:03d}_" + relative.replace("/", "__")
                    log = logs / (label + ".log")
                    command = [sys.executable, "-B", "-m", "unittest", "discover",
                               "-s", str(module.parent), "-p", module.name, "-v"]
                    row = run_logged(command, cwd=root, environment=environment, log=log,
                                     timeout=args.module_timeout)
                    row.update(unittest_counts(log))
                    row["module"] = relative
                    row["source_sha256"] = source_before["files_sha256"][relative]
                    row["passed"] = (row["returncode"] == 0 and not row["timed_out"]
                                     and row["reported"] and row["tests"] > 0 and row["unittest_ok"])
                    save_json(logs / (label + ".json"), row)
                    summary["modules"].append(row)
                    save_json(output / "summary.json", summary)
                    print(json.dumps({key: row[key] for key in
                                      ("module", "tests", "skipped", "passed", "seconds")}), flush=True)
                print("Running the explicit full actor C differential", flush=True)
                actor_receipt = output / "actor_differential.json"
                actor = run_logged([sys.executable, "-B", str(actor_runner), "--baseline", str(root),
                                    "--receipt", str(actor_receipt)], cwd=root, environment=environment,
                                   log=output / "actor_differential.log", timeout=args.actor_timeout)
                actor["runner_sha256"] = sha256(actor_runner)
                actor["passed"] = False
                if actor_receipt.is_file():
                    receipt = json.loads(actor_receipt.read_text())
                    result = receipt.get("result") or {}
                    actor["receipt_sha256"] = sha256(actor_receipt)
                    actor["result"] = result
                    actor["passed"] = (actor["returncode"] == 0 and not actor["timed_out"]
                                       and result.get("failures") == 0 and result.get("cases", 0) > 0
                                       and result.get("primitive_exact_matches") == result.get("cases"))
                summary["actor_differential"] = actor
                print("Running the explicit full page C differential on the current root include", flush=True)
                page_receipt = output / "page_differential.json"
                page = run_logged([sys.executable, "-B", str(page_runner), "--baseline", str(root),
                                   "--candidate-file", str(root / "phase567/cpu/er_native_translated.inc"),
                                   "--receipt", str(page_receipt)], cwd=root, environment=environment,
                                  log=output / "page_differential.log", timeout=args.page_timeout)
                page["runner_sha256"] = sha256(page_runner)
                page["passed"] = False
                if page_receipt.is_file():
                    receipt = json.loads(page_receipt.read_text())
                    result = receipt.get("result") or {}
                    page["receipt_sha256"] = sha256(page_receipt)
                    page["result"] = result
                    page["current_root_candidate_compiled"] = (
                        receipt.get("effective_candidate_sha256") ==
                        source_before["files_sha256"]["phase567/cpu/er_native_translated.inc"])
                    page["passed"] = (page["returncode"] == 0 and not page["timed_out"]
                                      and result.get("failures") == 0 and result.get("page_cases", 0) > 0
                                      and result.get("helper_cases", 0) > 0 and page["current_root_candidate_compiled"])
                summary["page_differential"] = page
                for case in literal_plan:
                    print("Running the explicit full literal " + case["family"] + " C differential", flush=True)
                    row = run_literal_case(case, root, output, source_before, environment, args.literal_timeout)
                    summary["literal_differentials"].append(row)
                    save_json(output / "summary.json", summary)
                    print(json.dumps({"literal_family": case["family"], "passed": row["passed"],
                                      "cases": row.get("result", {}).get("cases"),
                                      "original_extension_words_seen": row.get("result", {}).get("original_extension_words_seen")}),
                          flush=True)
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
                        after = toolchain_binding(root, cxx=True)
                        save_json(output / "toolchain_after.json", after)
                        summary["toolchain_unchanged"] = after == tools_before
                    if drivers_before is not None:
                        after = driver_binding(Path(__file__).parent)
                        save_json(output / "drivers_after.json", after)
                        summary["drivers_unchanged"] = after == drivers_before
                except BaseException as error:
                    summary["integrity_error"] = {"type": type(error).__name__, "message": str(error),
                                                  "traceback": traceback.format_exc()}
    summary["actual_counts"] = {
        "modules_run": len(summary["modules"]),
        "modules_passed": sum(row["passed"] for row in summary["modules"]),
        **{name: sum(row[name] for row in summary["modules"])
           for name in ("tests", "skipped", "failures", "errors", "expected_failures", "unexpected_successes")},
    }
    summary["passed"] = (
        not summary.get("error") and not summary.get("integrity_error")
        and len(summary["modules"]) == summary.get("discovered_modules", -1)
        and all(row["passed"] for row in summary["modules"])
        and bool(summary["actor_differential"] and summary["actor_differential"]["passed"])
        and bool(summary["page_differential"] and summary["page_differential"]["passed"])
        and len(summary["literal_differentials"]) == summary.get("expected_literal_differentials", -1)
        and all(row["passed"] for row in summary["literal_differentials"])
        and summary.get("source_integrity", {}).get("unchanged", False)
        and summary.get("toolchain_unchanged", False) and summary.get("drivers_unchanged", False)
    )
    summary["finished_utc"] = utc_now()
    summary["seconds"] = round(time.monotonic() - started, 3)
    summary["receipt_files_sha256"] = {
        p.relative_to(output).as_posix(): sha256(p) for p in sorted(output.rglob("*.json"))
        if p != output / "summary.json"
    }
    summary["receipt_identity_sha256"] = object_sha256(summary["receipt_files_sha256"])
    save_json(output / "summary.json", summary)
    print(json.dumps({"passed": summary["passed"], **summary["actual_counts"],
                      "actor_passed": bool(summary["actor_differential"] and summary["actor_differential"]["passed"]),
                      "page_passed": bool(summary["page_differential"] and summary["page_differential"]["passed"]),
                      "literal_differentials_passed": sum(row["passed"] for row in summary["literal_differentials"]),
                      "summary": str(output / "summary.json")}), flush=True)
    return 0 if summary["passed"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
