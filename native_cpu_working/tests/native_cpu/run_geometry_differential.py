#!/usr/bin/env python3
"""Bounded, independent host differential test of the geometry native region.

The temporary fixture uses verbatim Board helpers/reset and accepted generic
instruction execution. Unrelated whole-game translations are not compiled.
No source in --baseline or in the generated candidate is edited.
"""
from pathlib import Path
import argparse
import hashlib
import json
import os
import re
import subprocess
import tempfile
import time


HERE = Path(__file__).resolve().parent
ROM_SHA256 = "899cda0a02f78a2adca384162d868a86c0523e904f99f68b64bcdab308538ffe"


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--baseline", type=Path, default=Path(os.environ.get("ER_NATIVE_SOURCE_ROOT", str(HERE.parents[1]))))
    parser.add_argument("--candidate", type=Path, default=HERE.parents[1] / "phase567/cpu")
    parser.add_argument("--semantics-path", type=Path, help="Generated semantic include; defaults to candidate/er_native_semantics.inc")
    parser.add_argument("--chunk-leak", action="store_true", help="RED: expose an actual private chunk return as the public result")
    parser.add_argument("--boundaries-only", action="store_true", help="Run the deterministic boundary cases without the broad matrix")
    parser.add_argument("--semantics-noop", action="store_true", help="Required semantic RED: native body calls an empty semantic primitive")
    parser.add_argument("--noop", action="store_true", help="Required RED check: deliberately retire nothing")
    parser.add_argument("--oracle-check", action="store_true", help="Validate the dynamic oracle against m68k_step, without a candidate")
    parser.add_argument("--smoke", action="store_true")
    parser.add_argument("--receipt", type=Path)
    args = parser.parse_args()
    if sum((args.noop, args.oracle_check, args.semantics_noop, args.chunk_leak)) > 1:
        parser.error("--noop, --oracle-check, --semantics-noop, and --chunk-leak are mutually exclusive")
    if args.smoke and (args.chunk_leak or args.boundaries_only):
        parser.error("--smoke cannot be combined with chunk-boundary modes")
    baseline = args.baseline.resolve()
    logic = baseline / "project/logic"
    rom = baseline / "project/cd/PROGRAM.BIN"
    rom_hash = hashlib.sha256(rom.read_bytes()).hexdigest()
    if rom_hash != ROM_SHA256:
        raise SystemExit(f"Unexpected real ROM SHA-256: {rom_hash}")
    fixture_source = (baseline / "tests/cpu/fast_cpu_differential.c").read_text()
    fixture = fixture_source.split("static unsigned size_from_bits", 1)[0]
    # The inherited generic CPU fixture normally creates synthetic instructions
    # at TEST_PC. This harness executes the pinned real ROM, so remove only
    # those two initialization statements from the temporary derived fixture.
    for statement in (
        "for(unsigned i=0;i<20;i+=2)word(TEST_PC+i,0x4e71);",
        "word(TEST_PC,opcode);",
    ):
        if fixture.count(statement) != 1:
            raise SystemExit("Accepted synthetic-ROM initialization anchor changed: " + statement)
        fixture = fixture.replace(statement, "", 1)
    fixture = fixture.replace('#include "../../project/logic/board.c"', '#include "board_subset.inc"')
    fixture = fixture.replace('"../../project/logic/fast_cpu.inc"', '"fast_cpu.inc"')
    fixture = fixture.replace("ACCESS_CAPACITY=256", "ACCESS_CAPACITY=2048")
    # Observe ROM operand reads too. Instruction/extension fetches are filtered
    # separately; the independent original-core oracle uses its FC callback.
    fixture = fixture.replace("if(address<sizeof(rom_data)&&!write)return;", "if(geometry_trace_fetch&&!write)return;")
    fast_source = (logic / "fast_cpu.inc").read_text()
    fast_observed = fast_source.replace("#define ER09_FETCH16(a) ER09_R2(a)",
                                        "#define ER09_FETCH16(a) geometry_extension_fetch(a)")
    if fast_source == fast_observed:
        raise SystemExit("Accepted host fetch instrumentation point changed")
    # One accepted optimized ROM *data* load shares the fetch helper. Classify
    # it as a data event while preserving the identical underlying fr2 read.
    if fast_observed.count("value=ER09_FETCH16(address);") != 1:
        raise SystemExit("Accepted ROM operand instrumentation point changed")
    fast_observed = fast_observed.replace("value=ER09_FETCH16(address);", "value=ER09_R2(address);")
    semantics_path = (args.semantics_path or args.candidate / "er_native_semantics.inc").resolve()
    semantics_source = semantics_path.read_text() if semantics_path.is_file() else None
    compile_semantics = not (args.noop or args.oracle_check or args.semantics_noop)
    semantics_observed = None
    if compile_semantics:
        if semantics_source is None:
            raise SystemExit("Missing semantic candidate input: " + str(semantics_path))
        if semantics_source.count("value=ER09_FETCH16(address);") != 1:
            raise SystemExit("Semantic ROM operand instrumentation point changed")
        semantics_observed = semantics_source.replace("value=ER09_FETCH16(address);", "value=ER09_R2(address);")
    board_source = (logic / "board.c").read_text()
    board_prefix = board_source.split('#include "sprite_chain.inc"', 1)[0]
    reset = board_source.split("void board_reset(", 1)[1].split("void board_step(", 1)[0]
    board_subset = (board_prefix + '\n#define D(n) cpu.d_regs[n].l\n#define A(n) cpu.a_regs[n].l\n'
                    '#include "legacy_membership.inc"\n#include "fast_cpu.inc"\n#endif\n'
                    'void board_reset(' + reset)
    started = time.monotonic()
    receipt = {"mode": "noop" if args.noop else "oracle-check" if args.oracle_check else "semantics-noop" if args.semantics_noop else "chunk-leak" if args.chunk_leak else "chunked-semantic-candidate", "baseline": str(baseline),
               "candidate": str(args.candidate.resolve()), "rom_sha256": rom_hash,
               "fixture_sha256": hashlib.sha256(fixture_source.encode()).hexdigest(),
               "board_sha256": hashlib.sha256(board_source.encode()).hexdigest(),
               "fast_cpu_sha256": hashlib.sha256(fast_source.encode()).hexdigest(),
               "runner_sha256": hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
               "native_fixture_sha256": hashlib.sha256((HERE / "geometry_differential.c").read_bytes()).hexdigest(),
               "effective_sources_sha256": {
                   "fixture.inc": hashlib.sha256(fixture.encode()).hexdigest(),
                   "fast_cpu.inc": hashlib.sha256(fast_observed.encode()).hexdigest(),
                   "board_subset.inc": hashlib.sha256(board_subset.encode()).hexdigest(),
               },
               "candidate_sources_compiled": not (args.noop or args.oracle_check),
               "candidate_sources_sha256": {},
               "synthetic_rom_initialization_removed": True,
               "semantics_path": str(semantics_path),
               "semantics_source_compiled": compile_semantics,
               "semantics_sha256": hashlib.sha256(semantics_source.encode()).hexdigest() if semantics_source is not None else None,
               "semantics_noop": args.semantics_noop, "chunk_leak": args.chunk_leak}
    if semantics_observed is not None:
        receipt["effective_sources_sha256"]["er_native_semantics.inc"] = hashlib.sha256(semantics_observed.encode()).hexdigest()
    for name in ("er_native_geometry_decl.inc", "er_native_geometry_aot.inc"):
        path = args.candidate.resolve() / name
        if not path.is_file() and receipt["candidate_sources_compiled"]:
            raise SystemExit("Missing native candidate input: " + str(path))
        receipt["candidate_sources_sha256"][name] = (
            hashlib.sha256(path.read_bytes()).hexdigest() if path.is_file() else None)
    if compile_semantics:
        body = (args.candidate.resolve() / "er_native_geometry_aot.inc").read_text()
        semantic_calls = len(re.findall(r"\ber_aot_instruction\s*\(", body))
        generic_calls = len(re.findall(r"\ber09_instruction\s*\(", body))
        if not semantic_calls or generic_calls:
            raise SystemExit("Candidate body must exercise er_aot_instruction exclusively")
        receipt["semantic_call_sites"] = semantic_calls
    with tempfile.TemporaryDirectory(prefix="geometry-test-", dir=HERE) as temporary:
        temp = Path(temporary)
        (temp / "fixture.inc").write_text(fixture)
        (temp / "board_subset.inc").write_text(board_subset)
        (temp / "fast_cpu.inc").write_text(fast_observed)
        if semantics_observed is not None:
            (temp / "er_native_semantics.inc").write_text(semantics_observed)
        command = ["cc", "-O2", "-std=gnu11", "-DER_TRANSLATE",
                   "-I" + str(temp), "-I" + str(logic), "-I" + str(logic / "core/include"),
                   "-I" + str(args.candidate.resolve()), str(HERE / "geometry_differential.c"),
                   *map(str, sorted((logic / "core/src/m68k").glob("*.c"))),
                   "-o", str(temp / "geometry_differential")]
        if args.noop:
            command.insert(1, "-DGEOMETRY_NOOP")
        if args.oracle_check:
            command.insert(1, "-DGEOMETRY_ORACLE_CHECK")
        if args.semantics_noop:
            command.insert(1, "-DER_AOT_SEMANTICS_NOOP")
        if args.chunk_leak:
            command.insert(1, "-DER_AOT_CHUNK_LEAK")
        receipt["compile_argv"] = command
        built = subprocess.run(command, text=True, capture_output=True)
        receipt.update(compile_exit=built.returncode, compile_stdout=built.stdout, compile_stderr=built.stderr)
        if built.returncode == 0:
            receipt["execute_argv"] = [str(temp / "geometry_differential"), str(rom),
                                       "smoke" if args.smoke else "boundaries" if args.boundaries_only else "full"]
            run = subprocess.run(receipt["execute_argv"], text=True, capture_output=True)
            receipt.update(run_exit=run.returncode, stdout=run.stdout, stderr=run.stderr)
            try:
                receipt["result"] = json.loads(run.stdout)
            except ValueError:
                pass
            status = run.returncode
        else:
            status = built.returncode
    receipt["elapsed_seconds"] = round(time.monotonic() - started, 3)
    output = json.dumps(receipt, indent=2) + "\n"
    if args.receipt:
        args.receipt.write_text(output)
    print(output, end="")
    raise SystemExit(status)


if __name__ == "__main__":
    main()
