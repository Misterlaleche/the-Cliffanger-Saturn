#!/usr/bin/env python3
"""Unify the 28 exact R06 RAM/generic page pairs without changing semantics.

Inputs are immutable and pinned. Every shared page reconstructs both original
versions byte for byte; the generated Board adapter also has an exact inverse.
No parser result is accepted as a substitute for that proof.
"""
from __future__ import annotations

import argparse
import hashlib
import importlib.util
import json
from pathlib import Path
import re
import sys

sys.dont_write_bytecode = True

TRANSLATED_SHA256 = "4d3e95cb1a1c4e35a66b8f76f9a677a7942d2609d3f3c342cca3382329527f4c"
BOARD_SHA256 = "f86468822b7035cb5c4dc1475b0819a7f745b49332f3b536ea78e770183ff466"
WRAPPER_SHA256 = "712728fd82f29de2f8ea1abdbd2f9347b787ee13f4dbcbb28b649a3048bca753"
DISPATCH_SHA256 = "9bbc17ca889c7b3df00b3e4de2b7f12cf02fa37901d3563406c44b5cd084d250"
PAIRED_PAGES = (3, 4, 6, 11, 113, 237, 243, 257, 258, 259, 262, 263, 270,
                271, 273, 276, 310, 311, 312, 325, 330, 393, 404, 405, 408,
                409, 410, 411)
COMPACT_PAGES = (4, 6, 259, 276, 311, 393, 405, 408, 409, 410)
PAGE = re.compile(r"^static[^\n]* int (fp(\d+)(_generic)?)\(unsigned pc\)\{", re.M)
PAGE_END = "done:cpu.sr=sr;cpu.cycles_remaining-=cycles;return 1;}"
PROLOGUE = "unsigned sr=cpu.sr;int cycles=0;"
GENERATED_HEADER = "/* Generated R06 shared pages; reproduce with tools/native_cpu/unify_pages.py. */\n"
BOARD_HEADER = "/* Generated location adapter for the exact protected R06 Board source. */\n"
READ_SITE = re.compile(r"\bram_inv_r([124])\(ram_base\+\((-?\d+)\),([A-Za-z_]\w*)\)")
WRITE_SITE = re.compile(r"\bram_inv_w([124])\(ram_base\+\((-?\d+)\),([A-Za-z_]\w*),([^;\n]+)\);")
SHARED_READ = re.compile(r"\ber_native_r([124])\(ram_base,(-?\d+),([A-Za-z_]\w*)\)")
SHARED_WRITE = re.compile(r"\ber_native_w([124])\(ram_base,(-?\d+),([A-Za-z_]\w*),([^;\n]+)\);")

HELPERS = r'''/* Shared R06 page accesses. Never form base+offset until base is nonnull.
 * A null base preserves the original raw address, including its high aliases. */
static __attribute__((noinline,noclone)) u8 er_native_r1(u16 *base,int offset,u32 raw)
{
 if(base)return ram_inv_r1(base+offset,raw);
 return fr1(raw);
}
static __attribute__((noinline,noclone)) u16 er_native_r2(u16 *base,int offset,u32 raw)
{
 if(base)return ram_inv_r2(base+offset,raw);
 return fr2(raw);
}
static __attribute__((noinline,noclone)) u32 er_native_r4(u16 *base,int offset,u32 raw)
{
 if(base)return ram_inv_r4(base+offset,raw);
 return fr4(raw);
}
static __attribute__((noinline,noclone)) void er_native_w1(u16 *base,int offset,u32 raw,u8 value)
{
 if(base){ram_inv_w1(base+offset,raw,value);return;}
 fw1(raw,value);
}
static __attribute__((noinline,noclone)) void er_native_w2(u16 *base,int offset,u32 raw,u16 value)
{
 if(base){ram_inv_w2(base+offset,raw,value);return;}
 fw2(raw,value);
}
static __attribute__((noinline,noclone)) void er_native_w4(u16 *base,int offset,u32 raw,u32 value)
{
 if(base){ram_inv_w4(base+offset,raw,value);return;}
 fw4(raw,value);
}
'''


def require(condition: bool, message: str) -> None:
    if not condition:
        raise ValueError(message)


def sha(text: str) -> str:
    return hashlib.sha256(text.encode()).hexdigest()


def read_text(path: Path) -> str:
    return Path(path).read_bytes().decode("utf-8")


def once(source: str, old: str, new: str) -> str:
    require(source.count(old) == 1, "Non-unique transformation anchor: " + old[:100])
    return source.replace(old, new, 1)


def functions(text: str) -> dict:
    result = {}
    matches = list(PAGE.finditer(text))
    for index, match in enumerate(matches):
        end = text.find(PAGE_END, match.end())
        require(end >= 0, "Missing original page epilogue: " + match[1])
        end += len(PAGE_END)
        require(index + 1 == len(matches) or end <= matches[index + 1].start(),
                "Page epilogue crossed another declaration: " + match[1])
        require(match[1] not in result, "Duplicate page function: " + match[1])
        result[match[1]] = {"start": match.start(), "end": end,
                            "page": int(match[2]), "text": text[match.start():end]}
    return result


def cases(function: str) -> tuple[int, ...]:
    start = function.index("switch(pc){\n") + len("switch(pc){\n")
    end = function.index("default:return 0;}", start)
    entries = []
    for line in function[start:end].splitlines():
        if line == "R15DispatchMiss:" or re.fullmatch(r"R15Native\d+:", line):
            continue
        match = re.fullmatch(r"case (\d+):(goto L\d+;|return [^;\n]+;)", line)
        require(match is not None, "Unrecognized page dispatch entry: " + line)
        entries.append(int(match[1]))
    require(len(set(entries)) == len(entries), "Duplicate page dispatch entry")
    return tuple(entries)


def base_prologue(function: str, page: int) -> tuple[str, dict]:
    pattern = (r"u16 \*ram_base=ram_inv_base\(A\((\d+)\),(\d+)u,(\d+)u\);\n"
               r"if\(!ram_base\)return fp" + str(page) + r"_generic\(pc\);\n")
    match = re.search(pattern, function)
    require(match is not None, f"Missing original base guard in fp{page}")
    return match[0], {"base_register": int(match[1]), "first_byte": int(match[2]),
                       "last_byte": int(match[3])}


def normalize_dispatch(function: str, page: int) -> str:
    start = function.index(PROLOGUE) + len(PROLOGUE)
    switch = function.index("switch(pc){\n", start)
    if start == switch:
        return function
    between = function[start:switch]
    require(between.startswith(f"\n/* R15 compact dispatch: fp{page} */\n"),
            f"Unknown dispatch normalization in fp{page}")
    function = function[:start] + function[switch:]
    function = once(function, "R15DispatchMiss:\n", "")
    function = re.sub(r"^R15Native\d+:\n", "", function, flags=re.M)
    return function


def restore_variants(shared: str, page: int) -> tuple[str, str]:
    """Invert exactly; do not reference the input original to create a result."""
    declaration = re.search(r"^u16 \*ram_base=ram_inv_base\(A\(\d+\),\d+u,\d+u\);\n", shared, re.M)
    require(declaration is not None, f"Missing shared base in fp{page}")
    fast = SHARED_READ.sub(lambda m: f"ram_inv_r{m[1]}(ram_base+({m[2]}),{m[3]})", shared)
    fast = SHARED_WRITE.sub(lambda m: f"ram_inv_w{m[1]}(ram_base+({m[2]}),{m[3]},{m[4]});", fast)
    fast = once(fast, declaration[0], declaration[0] + f"if(!ram_base)return fp{page}_generic(pc);\n")
    generic = SHARED_READ.sub(lambda m: f"fr{m[1]}({m[3]})", shared)
    generic = SHARED_WRITE.sub(lambda m: f"fw{m[1]}({m[3]},{m[4]});", generic)
    generic = once(generic, declaration[0], "")
    generic = normalize_dispatch(generic, page)
    generic = once(generic, f" int fp{page}(unsigned pc)", f" int fp{page}_generic(unsigned pc)")
    return fast, generic


def restore_source(generated: str) -> str:
    source = once(generated, GENERATED_HEADER, "")
    source = once(source, HELPERS, "")
    found = functions(source)
    for page in reversed(PAIRED_PAGES):
        function = found[f"fp{page}"]
        fast, generic = restore_variants(function["text"], page)
        source = source[:function["start"]] + generic + "\n" + fast + source[function["end"]:]
    return source


def shared_pages(original: str, dispatch) -> tuple[str, list[dict]]:
    require(sha(original) == TRANSLATED_SHA256, "R06 translated SHA256 pin mismatch")
    found = functions(original)
    require(len(found) == 153, "Original page inventory differs")
    paired = tuple(function["page"] for name, function in found.items() if name.endswith("_generic"))
    require(paired == PAIRED_PAGES, "Original paired-page inventory differs")
    require(dispatch.compact_dispatch(original) == original, "Frozen compact tables did not revalidate")
    rows, replacements = [], []
    for page in PAIRED_PAGES:
        fast, generic = found[f"fp{page}"], found[f"fp{page}_generic"]
        require(original[generic["end"]:fast["start"]] == "\n", "Pair is not adjacent")
        guard, admission = base_prologue(fast["text"], page)
        shared = once(fast["text"], guard, guard.splitlines(keepends=True)[0])
        read_count = len(READ_SITE.findall(shared))
        write_count = len(WRITE_SITE.findall(shared))
        shared = READ_SITE.sub(lambda m: f"er_native_r{m[1]}(ram_base,{m[2]},{m[3]})", shared)
        shared = WRITE_SITE.sub(lambda m: f"er_native_w{m[1]}(ram_base,{m[2]},{m[3]},{m[4]});", shared)
        require("ram_inv_r" not in shared and "ram_inv_w" not in shared,
                f"Unrecognized direct access in fp{page}")
        restored_fast, restored_generic = restore_variants(shared, page)
        require(restored_fast == fast["text"], f"Fast inverse differs in fp{page}")
        require(restored_generic == generic["text"], f"Generic inverse differs in fp{page}")
        heads = cases(generic["text"])
        require(cases(shared) == heads, f"Dispatch heads differ in fp{page}")
        compact = f"/* R15 compact dispatch: fp{page} */" in shared
        require(compact == (page in COMPACT_PAGES), f"Compact-page inventory differs at fp{page}")
        rows.append({"page": page, **admission, "entry_heads": list(heads),
                     "read_sites": read_count, "write_sites": write_count,
                     "compact_dispatch_preserved": compact,
                     "original_fast_sha256": sha(fast["text"]),
                     "original_generic_sha256": sha(generic["text"]),
                     "shared_sha256": sha(shared), "fast_inverse_exact": True,
                     "generic_inverse_exact": True})
        replacements.append((generic["start"], fast["end"], shared))
    source = original
    for start, end, replacement in reversed(replacements):
        source = source[:start] + replacement + source[end:]
    first = next(iter(functions(source).values()))["start"]
    source = GENERATED_HEADER + source[:first] + HELPERS + source[first:]
    require(restore_source(source) == original, "Whole translated-source inverse differs")
    require(sum(row["read_sites"] for row in rows) == 662, "Read-site inventory differs")
    require(sum(row["write_sites"] for row in rows) == 460, "Write-site inventory differs")
    require(sum(len(row["entry_heads"]) for row in rows) == 609, "Head inventory differs")
    require(len(functions(source)) == 125, "Generated page inventory differs")
    return source, rows


def board_include(original: str) -> str:
    require(sha(original) == BOARD_SHA256, "R06 Board SHA256 pin mismatch")
    def adapted(match):
        path = match[1]
        return '#include "' + ("er_native_pages.inc" if path == "translated.inc"
                                else "../../project/logic/" + path) + '"'
    generated = BOARD_HEADER + re.sub(r'^#include "([^"]+)"$', adapted, original, flags=re.M)
    require(restore_board(generated) == original, "Board adapter inverse differs")
    return generated


def restore_board(generated: str) -> str:
    source = once(generated, BOARD_HEADER, "")
    source = once(source, '#include "er_native_pages.inc"', '#include "translated.inc"')
    return re.sub(r'^#include "../../project/logic/([^"]+)"$', r'#include "\1"', source, flags=re.M)


def restore_wrapper(generated: str) -> str:
    return once(generated, '#include "er_native_board.inc"', '#include "../../project/logic/board.c"')


def generate(root: Path, output: Path, check: bool = False) -> dict:
    root, output = Path(root).resolve(), Path(output).resolve()
    require(root != output and root not in output.parents,
            "Output must be isolated outside the protected source tree")
    original = read_text(root / "project/logic/translated.inc")
    require(sha(original) == TRANSLATED_SHA256, "R06 translated SHA256 pin mismatch")
    board = read_text(root / "project/logic/board.c")
    require(sha(board) == BOARD_SHA256, "R06 Board SHA256 pin mismatch")
    wrapper = read_text(root / "phase567/cpu/er567_board.c")
    require(sha(wrapper) == WRAPPER_SHA256, "R06 wrapper SHA256 pin mismatch")
    dispatch_path = root / "project/tools/compact_dispatch.py"
    require(sha(read_text(dispatch_path)) == DISPATCH_SHA256, "R15 dispatch emitter SHA256 pin mismatch")
    spec = importlib.util.spec_from_file_location("frozen_r15_dispatch", dispatch_path)
    dispatch = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(dispatch)
    pages, rows = shared_pages(original, dispatch)
    files = {"phase567/cpu/er_native_pages.inc": pages,
             "phase567/cpu/er_native_board.inc": board_include(board),
             "phase567/cpu/er567_board.c": once(wrapper, '#include "../../project/logic/board.c"',
                                              '#include "er_native_board.inc"')}
    require(restore_wrapper(files["phase567/cpu/er567_board.c"]) == wrapper,
            "Resident wrapper inverse differs")
    manifest = {"format": "r06-shared-pages-v1", "paired_page_count": 28,
                "original_primary_functions": 125, "generated_primary_functions": 125,
                "entry_head_count": 609, "read_sites": 662, "write_sites": 460,
                "original_translated_sha256": sha(original), "original_board_sha256": sha(board),
                "original_wrapper_sha256": sha(wrapper), "dispatch_emitter_sha256": DISPATCH_SHA256,
                "output_sha256": sha(pages), "whole_source_inverse_exact": True,
                "board_inverse_exact": True, "wrapper_inverse_exact": True,
                "helpers": "Original direct helpers when base is nonnull; original raw bus helper otherwise",
                "generated_files_sha256": {name: sha(value) for name, value in files.items()},
                "pairs": rows, "performance_claim": "None; enabling resident-space recovery only"}
    files["manifest.json"] = json.dumps(manifest, indent=2, sort_keys=True) + "\n"
    if check:
        for relative, expected in files.items():
            target = output / relative
            require(target.is_file() and read_text(target) == expected,
                    "Generated output differs or is missing: " + relative)
    else:
        for relative, text in files.items():
            target = output / relative
            target.parent.mkdir(parents=True, exist_ok=True)
            temporary = target.with_name(target.name + ".tmp")
            temporary.write_bytes(text.encode())
            temporary.replace(target)
    return manifest


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", required=True, type=Path)
    parser.add_argument("--output", required=True, type=Path)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    manifest = generate(args.root, args.output, args.check)
    print(json.dumps({key: manifest[key] for key in ("paired_page_count", "entry_head_count",
                                                   "read_sites", "write_sites", "output_sha256")}, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
