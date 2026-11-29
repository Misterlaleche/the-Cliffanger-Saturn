#!/usr/bin/env python3
"""Isolated R06 layout experiments; original builder and all gates unchanged."""
import difflib
import hashlib
import importlib.util
import json
from pathlib import Path
import shutil
import subprocess
import sys

sys.dont_write_bytecode = True
WORK = Path('/tmp/cliffhanger-r07/memory')
ROOT = Path('/tmp/cliffhanger-r05/work/Edward_Randy_R04_7_Fases_Fuentes')


def module(name, path):
    spec = importlib.util.spec_from_file_location(name, path)
    obj = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(obj)
    return obj


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


name = sys.argv[1]
assert name in ('baseline', 'selected_os', 'collision_noinline', 'split_direct')
base = WORK / 'baseline/phase567/cpu'
cpu = WORK / name / 'phase567/cpu'
if name != 'baseline':
    assert not cpu.exists()
    shutil.copytree(base, cpu)
    target = cpu / 'er567_overlay.c'
    old = target.read_text()
    if name == 'selected_os':
        needle = 'int er567_selected(u32 pc,const Er13OverlayContext *ctx)'
        replacement = '__attribute__((optimize("Os")))\n' + needle
        assert old.count(needle) == 1
        new = old.replace(needle, replacement)
    elif name == 'collision_noinline':
        target = cpu / 'er567_collision.inc'
        old = target.read_text()
        needle = 'static int er567_collision(const Er13OverlayContext*ctx,unsigned pc)'
        replacement = 'static __attribute__((noinline)) int er567_collision(const Er13OverlayContext*ctx,unsigned pc)'
        assert old.count(needle) == 1
        new = old.replace(needle, replacement)
    else:
        start = old.index('int er567_selected(')
        end = old.index('\n__attribute__((used,section', start)
        new_selector = '''/* The public entry owns the whole actor range before this selector. Keep
 * the direct legacy-prefix interface below without retaining it in the image. */
static int er567_selected_nonactor(u32 pc,const Er13OverlayContext *ctx)
{
 if(!((pc>=0x518u&&pc<0xdbeu)||(pc>=0x5d1e0u&&pc<0x5d360u)||
      (pc>=0x5d38eu&&pc<0x5dd8eu)||(pc>=0x5de40u&&pc<0x5dedau)))return 0;
 if(!er567_ready(pc,ctx))return 0;
 if(pc>=0x518u&&pc<0xdbeu)return er567_collision(ctx,pc);
 if(pc>=0x5d1e0u&&pc<0x5d360u)return er567_scroll_word(ctx,pc);
 if(pc>=0x5d38eu&&pc<0x5dd8eu)return er567_scroll_long(ctx,pc);
 return er567_map_pairs(ctx,pc);
}

int er567_selected(u32 pc,const Er13OverlayContext *ctx)
{
 if(pc==0x62b56u||pc==0x62b5cu||pc==0x62b7cu){
  if(!er567_ready(pc,ctx))return 0;
  return er567_actor_prefix(ctx,pc);
 }
 return er567_selected_nonactor(pc,ctx);
}
'''
        new = old[:start] + new_selector + old[end:]
        needle = 'if(!pending && er567_selected(pc,ctx))return 1;'
        assert new.count(needle) == 1
        new = new.replace(needle, 'if(!pending && er567_selected_nonactor(pc,ctx))return 1;')
    target.write_text(new)
    (WORK / name / 'candidate.patch').write_text(''.join(difflib.unified_diff(
        old.splitlines(keepends=True), new.splitlines(keepends=True),
        fromfile='a/phase567/cpu/'+target.name, tofile='b/phase567/cpu/'+target.name)))

builder = module('r07_unchanged_builder', ROOT/'tools/phase567_perf/build_overlay.py')
packer = module('r07_unchanged_packer', ROOT/'tools/phase2_overlay/pack_overlay.py')
before = {p.name:digest(p) for p in cpu.iterdir() if p.is_file()}
out = WORK / name / 'build'
out.mkdir(parents=True,exist_ok=True)
error = None
manifest = None
try:
    manifest = builder.build(out, overlay_source=cpu/'er567_overlay.c')
except (subprocess.CalledProcessError, ValueError) as exc:
    error = str(exc)
after = {p.name:digest(p) for p in cpu.iterdir() if p.is_file()}
assert before == after
elf = out/'phase567_overlay.elf'
assert elf.is_file(), 'Build did not produce ELF'
description = packer.inspect_elf(elf.read_bytes())
metrics = {
    'image_bytes':description['image_bytes'],
    'memory_bytes':description['memory_bytes'],
    'executable_bytes':description['exec_bytes'],
    'relocation_count':len(description['relocations']),
    'file_bytes':packer.HEADER_BYTES+description['image_bytes']+4*len(description['relocations']),
}
metrics['required_block_bytes'] = max(metrics['file_bytes'],packer.HEADER_BYTES+metrics['memory_bytes'])
metrics['margin_bytes'] = packer.MAX_BLOCK_BYTES-metrics['required_block_bytes']
if manifest:
    for field in ('file_bytes','memory_bytes','executable_bytes','relocation_count','required_block_bytes'):
        assert metrics[field] == manifest[field]
records = sorted(description['elf'].symbols.values(),key=lambda item:(item['size'],item['name']))
symbols = ''.join(f"{item['value']:08x} {item['size']:08x} {item['name']}\n" for item in records)
(out/'symbols.txt').write_text(symbols)
result = {
    'variant':name,'gate_passed':manifest is not None,'gate_error':error,'metrics':metrics,
    'symbols':[item for item in records if item['name'].startswith('_er567_') or item['name']=='_erov_entry'],
    'source_sha256_before':before,'source_sha256_after':after,
    'build_tool_sha256':digest(ROOT/'tools/phase567_perf/build_overlay.py'),
    'packer_sha256':digest(ROOT/'tools/phase2_overlay/pack_overlay.py'),
    'compiler_sha256':digest(builder.DEFAULT_COMPILER),
    'frozen_original_sha256':digest(out/'phase34_overlay.o'),
    'frozen_renamed_sha256':digest(out/'frozen_overlay.o'),
    'elf_sha256':digest(elf),
    'scope':'Original global -O2, frozen input, ABI, linker, packer and gate unchanged. Sizing only; no native speed result.',
}
if manifest:
    result['package_sha256'] = manifest['package_sha256']
    if name == 'baseline':
        assert result['package_sha256'] == 'c941847c99624e6b12bcf348cdf26deb12ae6e424e2bd90d22b29cee02e204f2'
(WORK/name/'size_result.json').write_text(json.dumps(result,indent=2)+'\n')
print(json.dumps({key:result[key] for key in ('variant','gate_passed','gate_error','metrics')},indent=2))
