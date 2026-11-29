#!/usr/bin/env python3
"""Use the reversible inline semantics in every original generic batch step.

The original instruction primitive, single-step entry, batch loop, compiler
policy, translator priority and fault lifetime remain byte-identical after
inverting one call binding and two include edits. No original file is edited.
"""
from pathlib import Path
import argparse
import hashlib
import importlib.util
import json
import re
import tempfile


PINS = {
    "project/logic/fast_cpu.inc": "ab418ab892402c73ddccc90231efb0981e5da1e5bd8634c3340a0fd43e82ef1c",
    "project/logic/fast_fault.inc": "ddb3f41d5f4ef3b04858b18d6501f8509ff736e5644e9d4ea12549d59f640cd8",
    "project/logic/board.c": "f86468822b7035cb5c4dc1475b0819a7f745b49332f3b536ea78e770183ff466",
    "project/logic/legacy_membership.inc": "8916733fd547c46e2dbca99905eea122598568de62f90a68acf8c3c024902a03",
    "project/logic/translated.inc": "4d3e95cb1a1c4e35a66b8f76f9a677a7942d2609d3f3c342cca3382329527f4c",
}
WRAPPER_SHA256 = "712728fd82f29de2f8ea1abdbd2f9347b787ee13f4dbcbb28b649a3048bca753"
SEMANTICS_SHA256 = "979c744fa54ad3b1915dcc80ad6b32284afb4895ae4ee55da0bc2e330295a94f"
FAST_OUTPUT = "phase567/cpu/er_wide_fast.inc"
BOARD_OUTPUT = "phase567/cpu/er_wide_board.inc"
WRAPPER_OUTPUT = "phase567/cpu/er567_board.c"
MANIFEST = "tools/native_cpu/wide_semantics_policy.json"
OLD_FAULT_INCLUDE = '#include "fast_fault.inc"'
NEW_FAULT_INCLUDE = '#include "../../project/logic/fast_fault.inc"'
RUN_ANCHOR = "#define ER09_HAVE_RUN 1"
ADAPTER_INSERTION = '#include "er_native_semantics.inc"\n\n'
OLD_CALL = "  int result=er09_instruction(pc,op,&pending);"
NEW_CALL = "  int result=er_aot_instruction(pc,op,&pending);"
ORIGINAL_BOARD_SELECTOR = '#include "../../project/logic/board.c"'
WIDE_BOARD_SELECTOR = '#include "er_wide_board.inc"'


def sha256(data):
    return hashlib.sha256(data.encode() if isinstance(data, str) else data).hexdigest()


def require(condition, message):
    if not condition:
        raise ValueError(message)


def once(text, old, new):
    require(text.count(old) == 1, "Missing or duplicate wide integration anchor: " + old)
    return text.replace(old, new, 1)


def load_module(path, name):
    spec = importlib.util.spec_from_file_location(name, path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def integrate_fast(original):
    require(sha256(original) == PINS["project/logic/fast_cpu.inc"], "Original fast CPU SHA256 pin mismatch")
    changed = once(original, OLD_FAULT_INCLUDE, NEW_FAULT_INCLUDE)
    changed = once(changed, RUN_ANCHOR, ADAPTER_INSERTION + RUN_ANCHOR)
    return once(changed, OLD_CALL, NEW_CALL)


def prove_fast(original, changed):
    require(sha256(original) == PINS["project/logic/fast_cpu.inc"], "Original fast CPU identity mismatch")
    inverse = once(changed, NEW_CALL, OLD_CALL)
    inverse = once(inverse, ADAPTER_INSERTION + RUN_ANCHOR, RUN_ANCHOR)
    inverse = once(inverse, NEW_FAULT_INCLUDE, OLD_FAULT_INCLUDE)
    require(inverse == original, "Wide fast inverse differs from the complete original CPU source")
    require(changed == integrate_fast(original), "Wide fast envelope differs")
    return {"original_sha256": sha256(original), "generated_sha256": sha256(changed),
            "inverse_sha256": sha256(inverse), "inverse_exact": True,
            "allowed_edits": ["relocate unchanged fault include", "insert pinned semantic include before ER09_HAVE_RUN",
                              "bind the sole er09_run instruction call to er_aot_instruction"],
            "original_instruction_and_step_preserved": True,
            "original_run_attribute_and_all_other_bytes_preserved": True}


def integrate_board(original):
    require(sha256(original) == PINS["project/logic/board.c"], "Original Board SHA256 pin mismatch")

    def relocate(match):
        name = match[1]
        selected = {"translated.inc": "er_native_translated.inc", "fast_cpu.inc": "er_wide_fast.inc"}.get(name)
        return '#include "' + (selected or "../../project/logic/" + name) + '"'

    return re.sub(r'^#include "([^"\n]+)"$', relocate, original, flags=re.M)


def prove_board(original, changed):
    require(sha256(original) == PINS["project/logic/board.c"], "Original Board identity mismatch")

    def restore(match):
        name = match[1]
        if name == "er_native_translated.inc":
            name = "translated.inc"
        elif name == "er_wide_fast.inc":
            name = "fast_cpu.inc"
        elif name.startswith("../../project/logic/"):
            name = name[len("../../project/logic/"):]
        return '#include "' + name + '"'

    inverse = re.sub(r'^#include "([^"\n]+)"$', restore, changed, flags=re.M)
    require(inverse == original, "Wide Board inverse differs from the complete original Board source")
    require(changed == integrate_board(original), "Wide Board include envelope differs")
    return {"original_sha256": sha256(original), "generated_sha256": sha256(changed),
            "inverse_sha256": sha256(inverse), "inverse_exact": True,
            "allowed_edits": ["relocate original quoted includes", "select proved unified translated include",
                              "select wide fast include"],
            "original_membership_and_dispatch_owners_preserved": True}


def integrate_wrapper(canonical):
    require(sha256(canonical) == WRAPPER_SHA256, "Original canonical wrapper SHA256 pin mismatch")
    return once(canonical, ORIGINAL_BOARD_SELECTOR, WIDE_BOARD_SELECTOR)


def prove_wrapper(canonical, changed):
    require(sha256(canonical) == WRAPPER_SHA256, "Original canonical wrapper identity mismatch")
    inverse = once(changed, WIDE_BOARD_SELECTOR, ORIGINAL_BOARD_SELECTOR)
    require(inverse == canonical, "Wide wrapper inverse differs from the pinned original wrapper")
    return {"original_sha256": sha256(canonical), "generated_sha256": sha256(changed),
            "inverse_sha256": sha256(inverse), "inverse_exact": True,
            "allowed_edit": "select er_wide_board.inc only",
            "existing_late_stage_overlay_gate_preserved": True}


def generate(root, output, check=False):
    root, output = Path(root).resolve(), Path(output).resolve()
    sources = {}
    # Reject source drift before loading components or creating any output.
    for name, expected in PINS.items():
        raw = (root / name).read_bytes()
        require(sha256(raw) == expected, "Original source SHA256 pin mismatch: " + name)
        sources[name] = raw.decode()
    unifier_path = root / "tools/native_cpu/unify_pages.py"
    semantics_path = root / "tools/native_cpu/gen_aot_semantics.py"
    unifier = load_module(unifier_path, "wide_semantics_unifier")
    semantics = load_module(semantics_path, "wide_semantics_adapter")
    # These component checks preserve the currently selected Board wrapper.
    unified = unifier.generate(root, root, check=True)
    semantic_manifest = semantics.generate(root, root, check=True)
    require(semantic_manifest["function_count"] == 15, "Semantic helper graph identity mismatch")
    require(semantic_manifest["generated_files_sha256"].get("phase567/cpu/er_native_semantics.inc") == SEMANTICS_SHA256,
            "The proven original inline semantic adapter identity differs")
    original_fast, original_board = (sources["project/logic/fast_cpu.inc"], sources["project/logic/board.c"])
    fast, board = integrate_fast(original_fast), integrate_board(original_board)
    canonical = unifier.canonical_wrapper((root / WRAPPER_OUTPUT).read_text())
    wrapper = integrate_wrapper(canonical)
    proofs = {"fast_cpu": prove_fast(original_fast, fast),
              "board": prove_board(original_board, board),
              "wrapper": prove_wrapper(canonical, wrapper)}
    # Independently confirm agreement with the component's own Board relocation.
    require(board == once(unifier.board_include(original_board),
                          '#include "../../project/logic/fast_cpu.inc"', '#include "er_wide_fast.inc"'),
            "Wide Board differs from the proved unifier Board plus its sole fast selector")
    files = {FAST_OUTPUT: fast.encode(), BOARD_OUTPUT: board.encode(), WRAPPER_OUTPUT: wrapper.encode()}
    manifest = {
        "format": "edrandy-wide-inline-semantics-1", "generator": "tools/native_cpu/apply_wide_semantics.py",
        "generator_sha256": sha256(Path(__file__).read_bytes()),
        "original_inputs_sha256": PINS, "canonical_original_wrapper_sha256": WRAPPER_SHA256,
        "generated_files_sha256": {name: sha256(data) for name, data in files.items()},
        "inverse_proofs": proofs,
        "semantic_adapter": {"function_count": 15, "generator_sha256": sha256(semantics_path.read_bytes()),
                             "manifest_sha256": sha256((root / semantics.MANIFEST).read_bytes()),
                             "generated_files_sha256": semantic_manifest["generated_files_sha256"]},
        "unifier": {"generator_sha256": sha256(unifier_path.read_bytes()),
                    "manifest_sha256": sha256((root / "tools/native_cpu/unify_manifest.json").read_bytes()),
                    "translated_sha256": unified["output_sha256"]},
        "generic_run_compiler_attribute": "Original Os",
        "opcode_policy": "Original dynamic ER09_FETCH16 for every instruction; no ROM opcode or extension replacement",
        "batch_protocol": {"0": "Original decline without progress", "1": "Original retirement and owner/budget checks",
                           "2": "Original pending opcode and goto execute", "3": "Original retired-prefix rejection ends batch"},
        "fault_sync_owner": "Original er09_run, exactly once if progressed; er09_step unchanged",
        "native_region_bodies": "Not included by this Board view",
        "membership_policy": "Original legacy_membership.inc; no added native candidate buckets",
        "publication_policy": "Validate everything; stage all files; atomically replace each file; select wrapper last",
        "performance_claim": "None until the original native build and paired measurements pass",
    }
    files[MANIFEST] = (json.dumps(manifest, indent=2, sort_keys=True) + "\n").encode()
    if check:
        for name, expected in files.items():
            path = output / name
            require(path.is_file() and path.read_bytes() == expected, "Generated output differs: " + name)
    else:
        staged = {}
        try:
            for name, data in files.items():
                path = output / name
                path.parent.mkdir(parents=True, exist_ok=True)
                with tempfile.NamedTemporaryFile(dir=path.parent, prefix=path.name + ".", delete=False) as temporary:
                    temporary.write(data)
                    staged[name] = Path(temporary.name)
            order = [name for name in files if name != WRAPPER_OUTPUT] + [WRAPPER_OUTPUT]
            for name in order:
                staged[name].replace(output / name)
        finally:
            for path in staged.values():
                path.unlink(missing_ok=True)
    return manifest


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    manifest = generate(args.root, args.output, check=args.check)
    print(json.dumps({"check": args.check, "manifest": str(args.output / MANIFEST),
                      "generated_files_sha256": manifest["generated_files_sha256"]}, sort_keys=True))


if __name__ == "__main__":
    main()
