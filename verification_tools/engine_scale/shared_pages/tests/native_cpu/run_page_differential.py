#!/usr/bin/env python3
"""Reconstructed original-versus-generated native-page runtime differential.

The original and candidate page functions are copied verbatim from separate
inputs into separate C translation units. Unrelated page functions and their
global dispatcher are omitted to bound compiler memory. Preserved Board/core
helpers, complete snapshots and ordered logical accesses implement the oracle.
"""
from __future__ import annotations

import argparse
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import subprocess
import tempfile
import time
import sys

sys.dont_write_bytecode = True


HERE = Path(__file__).resolve().parent
PROJECT = HERE.parents[1]
ROM_SHA256 = "899cda0a02f78a2adca384162d868a86c0523e904f99f68b64bcdab308538ffe"
spec = importlib.util.spec_from_file_location("page_probe_unifier", PROJECT / "tools/native_cpu/unify_pages.py")
unifier = importlib.util.module_from_spec(spec)
spec.loader.exec_module(unifier)

OBSERVATION = r'''
static ProbeOutput *observed;
static void record_access(unsigned write,unsigned width,unsigned raw,unsigned value)
{
 unsigned index=observed->event_count++;
 if(index>=EVENT_CAPACITY){observed->event_overflow=1;return;}
 observed->events[index]=(Event){write,width,raw,value};
}
#define ER_RAM_ACCESS(w,n,a,v) record_access((w),(n),(a),(v))
'''

WRAPPERS = r'''
static u8 observe_r1(u32 raw){u8 value=fr1(raw);record_access(0,1,raw,value);return value;}
static u16 observe_r2(u32 raw){u16 value=fr2(raw);record_access(0,2,raw,value);return value;}
static u32 observe_r4(u32 raw){u32 value=fr4(raw);record_access(0,4,raw,value);return value;}
static void observe_w1(u32 raw,u8 value){record_access(1,1,raw,value);fw1(raw,value);}
static void observe_w2(u32 raw,u16 value){record_access(1,2,raw,value);fw2(raw,value);}
static void observe_w4(u32 raw,u32 value){record_access(1,4,raw,value);fw4(raw,value);}
#define fr1 observe_r1
#define fr2 observe_r2
#define fr4 observe_r4
#define fw1 observe_w1
#define fw2 observe_w2
#define fw4 observe_w4
'''


def selected_source(text, original):
    """Retain every interstitial helper, and only the relevant page bodies."""
    result, cursor = [], 0
    found = unifier.functions(text)
    for name, function in found.items():
        result.append(text[cursor:function["start"]])
        if function["page"] in unifier.PAIRED_PAGES:
            if original or not name.endswith("_generic"):
                result.append(function["text"])
        cursor = function["end"]
    # All non-page helpers occur before the last page function. The remaining
    # tail is the global dispatch table, which references omitted pages.
    unifier.require(text[cursor:].startswith("\nstatic int er16_dispatch_miss"),
                    "Unexpected global translator tail")
    return "".join(result)


def probe_unit(board, translated, original):
    tag = "original" if original else "candidate"
    symbols = ("board", "cpu", "map_dirty", "pal_generation", "er_row_dirty", "er_pal_dirty",
               "board_raster_frame", "board_raster_rows", "er_poll_unchanged")
    prefix = '#include "page_probe.h"\n' + "\n".join(f"#define {s} {tag}_{s}" for s in symbols)
    prefix += f"\n#define ER_TRANSLATE 1\n#define PROBE_IS_ORIGINAL {int(original)}\n#define PROBE_FUNCTION {tag}_probe\n"
    board_prefix = board.split('#include "sprite_chain.inc"', 1)[0]
    unifier.require(board_prefix != board, "Missing Board subset anchor")
    common = '#include "sprite_chain.inc"\n#include "transfer.inc"\n#include "palette.inc"\n'
    body = (HERE / "page_probe_body.inc").read_text()
    body = body.replace(" PROBE_CASES", "\n".join(f" case {p}:out->accepted=fp{p}(in->pc);break;" for p in unifier.PAIRED_PAGES))
    return prefix + OBSERVATION + board_prefix + WRAPPERS + common + selected_source(translated, original) + "\n#endif\n" + body


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--baseline", type=Path, default=Path(os.environ.get("ER_NATIVE_SOURCE_ROOT", str(PROJECT))))
    parser.add_argument("--candidate-file", type=Path, default=PROJECT / "generated/phase567/cpu/er_native_pages.inc")
    parser.add_argument("--mutate-null-offset", action="store_true", help="Deliberate RED: incorrectly add the word offset to a null-base raw read")
    parser.add_argument("--mutate-base-offset", action="store_true", help="Deliberate RED: read the wrong admitted RAM word")
    parser.add_argument("--mutate-drop-write", action="store_true", help="Deliberate RED: omit an original fallback word write")
    parser.add_argument("--prepare-only", action="store_true", help="Generate and hash private sources without invoking a compiler")
    parser.add_argument("--receipt", type=Path)
    args = parser.parse_args()
    root = args.baseline.resolve()
    logic = root / "project/logic"
    original = unifier.read_text(logic / "translated.inc")
    board = unifier.read_text(logic / "board.c")
    unifier.require(unifier.sha(original) == unifier.TRANSLATED_SHA256, "Original translated SHA differs")
    unifier.require(unifier.sha(board) == unifier.BOARD_SHA256, "Original Board SHA differs")
    candidate = unifier.read_text(args.candidate_file)
    candidate_hash = unifier.sha(candidate)
    if args.mutate_null_offset:
        candidate = unifier.once(candidate, "return fr1(raw);", "return fr1(raw+2u*offset);")
    if args.mutate_base_offset:
        candidate = unifier.once(candidate, "ram_inv_r2(base+offset,raw)", "ram_inv_r2(base+offset+1,raw)")
    if args.mutate_drop_write:
        candidate = unifier.once(candidate, " fw2(raw,value);", " (void)raw;(void)value;")
    candidate_functions = unifier.functions(candidate)
    unifier.require(len(candidate_functions) == 125 and not any(n.endswith("_generic") for n in candidate_functions),
                    "Candidate primary inventory differs")
    original_functions = unifier.functions(original)
    heads = []
    for page in unifier.PAIRED_PAGES:
        _, admission = unifier.base_prologue(original_functions[f"fp{page}"]["text"], page)
        for pc in unifier.cases(original_functions[f"fp{page}_generic"]["text"]):
            heads.append((page, pc, admission["base_register"], admission["last_byte"]))
    unifier.require(len(heads) == 609, "Independent original head inventory differs")
    rom = logic.parent / "cd/PROGRAM.BIN"
    rom_hash = hashlib.sha256(rom.read_bytes()).hexdigest()
    unifier.require(rom_hash == ROM_SHA256, "Pinned real ROM differs")
    sources = {"original_probe.c": probe_unit(board, original, True),
               "candidate_probe.c": probe_unit(board, candidate, False),
               "page_heads.inc": "".join(" {%u,%u,%u,%u},\n" % values for values in heads)}
    modes = [name for flag,name in ((args.mutate_null_offset,"null-offset-mutant"),
                                   (args.mutate_base_offset,"base-offset-mutant"),
                                   (args.mutate_drop_write,"drop-write-mutant")) if flag]
    unifier.require(len(modes)<=1,"Select at most one deliberate mutation")
    receipt = {"format": "reconstructed-page-differential-1", "baseline": str(root),
               "candidate_file": str(args.candidate_file.resolve()), "mode": modes[0] if modes else "candidate",
               "original_translated_sha256": unifier.sha(original), "board_sha256": unifier.sha(board),
               "candidate_sha256": candidate_hash, "effective_candidate_sha256": unifier.sha(candidate),
               "rom_sha256": rom_hash, "runner_sha256": hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
               "fixture_sha256": {name: hashlib.sha256((HERE / name).read_bytes()).hexdigest()
                                   for name in ("page_probe.h", "page_probe_body.inc", "page_driver.c")},
               "effective_sources_sha256": {name: unifier.sha(text) for name, text in sources.items()},
               "prepare_only": args.prepare_only, "compiled": False,
               "comparison": "Full raw CPU, Board, device latches, dirty/raster state, normalized bus-map bindings, ordered logical accesses and return status"}
    started = time.monotonic()
    status = 0
    if not args.prepare_only:
        with tempfile.TemporaryDirectory(prefix="page-diff-", dir=PROJECT) as temporary:
            temp = Path(temporary)
            for name, text in sources.items():
                (temp / name).write_text(text)
            command = ["cc", "-O2", "-std=gnu11", "-I" + str(HERE), "-I" + str(temp),
                       "-I" + str(logic), "-I" + str(logic / "core/include"),
                       str(HERE / "page_driver.c"), str(temp / "original_probe.c"), str(temp / "candidate_probe.c"),
                       *map(str, sorted((logic / "core/src/m68k").glob("*.c"))), "-o", str(temp / "page_differential")]
            receipt["compile_argv"] = command
            compiled = subprocess.run(command, text=True, capture_output=True)
            receipt.update(compile_exit=compiled.returncode, compile_stdout=compiled.stdout, compile_stderr=compiled.stderr)
            status = compiled.returncode
            if compiled.returncode == 0:
                receipt["compiled"] = True
                receipt["execute_argv"] = [str(temp / "page_differential"), str(rom)]
                ran = subprocess.run(receipt["execute_argv"], text=True, capture_output=True)
                receipt.update(run_exit=ran.returncode, stdout=ran.stdout, stderr=ran.stderr)
                status = ran.returncode
                try:
                    receipt["result"] = json.loads(ran.stdout)
                except ValueError:
                    pass
    receipt["elapsed_seconds"] = round(time.monotonic() - started, 3)
    text = json.dumps(receipt, indent=2) + "\n"
    if args.receipt:
        args.receipt.parent.mkdir(parents=True,exist_ok=True)
        args.receipt.write_text(text)
    print(text, end="")
    raise SystemExit(status)


if __name__ == "__main__":
    main()
