#!/usr/bin/env python3
"""Measure independently copied actor-word and combined candidates unchanged."""
import hashlib
import importlib.util
import json
from pathlib import Path
import shutil
import struct
import subprocess
import sys

sys.dont_write_bytecode = True
WORK = Path('/tmp/cliffhanger-r07/memory')
ROOT = Path('/tmp/cliffhanger-r05/work/Edward_Randy_R04_7_Fases_Fuentes')
SOURCE = Path('/tmp/cliffhanger-r07/actor_words/candidate/phase567/cpu')
SPLIT = WORK/'split_direct/phase567/cpu/er567_overlay.c'
name = sys.argv[1]
assert name in ('actor_words_only','combined')
target = WORK/name
assert not target.exists(), 'Preserve existing experiment outputs'


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def directory_hashes(path):
    return {p.name:digest(p) for p in path.iterdir() if p.is_file()}


def module(name,path):
    spec=importlib.util.spec_from_file_location(name,path)
    obj=importlib.util.module_from_spec(spec)
    spec.loader.exec_module(obj)
    return obj


accepted=json.loads((WORK/'capture.json').read_text())['source_sha256']
root_before=directory_hashes(ROOT/'phase567/cpu')
assert root_before==accepted, 'ROOT must remain accepted R06'
source_before=directory_hashes(SOURCE)
split_before=digest(SPLIT)
assert source_before['er567_overlay.c']==accepted['er567_overlay.c']
cpu=target/'phase567/cpu'
shutil.copytree(SOURCE,cpu)
assert directory_hashes(cpu)==source_before
if name=='combined':
    shutil.copy2(SPLIT,cpu/'er567_overlay.c')
candidate_before=directory_hashes(cpu)
assert candidate_before==dict(source_before,**({'er567_overlay.c':split_before} if name=='combined' else {}))
(target/'capture.json').write_text(json.dumps({
    'variant':name,'source':str(SOURCE),'source_sha256':source_before,
    'split_overlay_source':str(SPLIT) if name=='combined' else None,
    'split_overlay_sha256':split_before if name=='combined' else None,
    'candidate_sha256':candidate_before,'copied_independently':True,
    'root_sha256_before':root_before,
},indent=2)+'\n')

builder=module('r07_original_overlay_builder',ROOT/'tools/phase567_perf/build_overlay.py')
packer=module('r07_original_overlay_packer',ROOT/'tools/phase2_overlay/pack_overlay.py')
out=target/'build'
out.mkdir()
original_run=subprocess.run
commands=[]


def logged_run(command,*args,**kwargs):
    check=kwargs.pop('check',False)
    kwargs.update(capture_output=True,text=True)
    result=original_run(command,*args,**kwargs)
    index=len(commands)
    (out/f'{index}.stdout.log').write_text(result.stdout)
    (out/f'{index}.stderr.log').write_text(result.stderr)
    commands.append({'command':[str(arg) for arg in command],'returncode':result.returncode})
    if check:
        result.check_returncode()
    return result


subprocess.run=logged_run
manifest=None
error=None
try:
    manifest=builder.build(out,overlay_source=cpu/'er567_overlay.c')
except (subprocess.CalledProcessError,ValueError) as exc:
    error=str(exc)
finally:
    subprocess.run=original_run
(out/'commands.json').write_text(json.dumps(commands,indent=2)+'\n')
assert directory_hashes(SOURCE)==source_before, 'Author input changed during measurement'
assert digest(SPLIT)==split_before, 'Split input changed during measurement'
assert directory_hashes(cpu)==candidate_before, 'Candidate input changed during measurement'
assert directory_hashes(ROOT/'phase567/cpu')==root_before, 'ROOT changed during measurement'
result={'variant':name,'gate_passed':manifest is not None,'gate_error':error,
        'source_cpu':str(cpu),'candidate_source_sha256':candidate_before,
        'changed_from_r06':[k for k,v in candidate_before.items() if accepted.get(k)!=v],
        'all_input_sources_unchanged':True,
        'build_tool_sha256':digest(ROOT/'tools/phase567_perf/build_overlay.py'),
        'packer_sha256':digest(ROOT/'tools/phase2_overlay/pack_overlay.py'),
        'compiler_sha256':digest(builder.DEFAULT_COMPILER),
        'frozen_original_sha256':digest(out/'phase34_overlay.o'),
        'frozen_renamed_sha256':digest(out/'frozen_overlay.o'),
        'scope':'Original SH2 build and package gates only; no emulator or runtime timing.'}
if manifest:
    description=packer.inspect_elf((out/'phase567_overlay.elf').read_bytes())
    metrics={k:manifest[k] for k in ('file_bytes','image_bytes','memory_bytes','executable_bytes','relocation_count','required_block_bytes','context_abi_version','context_bytes')}
    metrics['margin_bytes']=24576-manifest['required_block_bytes']
    result.update(metrics=metrics,package_sha256=manifest['package_sha256'],
                  elf_sha256=digest(out/'phase567_overlay.elf'))
    symbols=sorted(description['elf'].symbols.values(),key=lambda item:(item['size'],item['name']))
    (out/'symbols.txt').write_text(''.join(f"{s['value']:08x} {s['size']:08x} {s['name']}\n" for s in symbols))
    assert digest(out/'S2CPU.BIN')==manifest['package_sha256']
    assert (out/'S2CPU.BIN').stat().st_size==manifest['file_bytes']
else:
    result['failed_commands']=[c for c in commands if c['returncode']]
    result['package_written']=False
    assert not (out/'S2CPU.BIN').exists()
    # Read the rejected linked ELF without relaxing or re-running any gate.
    # These are format-derived requirements, never an admitted package.
    elf_path=out/'phase567_overlay.elf'
    if elf_path.exists():
        elf=packer.Elf(elf_path.read_bytes())
        base=elf.symbol('__erov_start')['value']
        image=elf.symbol('__erov_init_end')['value']-base
        memory=elf.symbol('__erov_end')['value']-base
        relocations=[]
        for section in elf.sections:
            if section['type'] not in (4,9):
                continue
            assert section['type']==4 and section['entry_size']==12 and section['size']%12==0
            for offset in range(0,section['size'],12):
                site,info,addend=struct.unpack_from('>IIi',elf.data,section['offset']+offset)
                assert info&255==1
                relocations.append(site)
        assert len(set(relocations))==len(relocations)
        metrics={'image_bytes':image,'memory_bytes':memory,
                 'executable_bytes':sum(s['size'] for s in elf.sections if s['flags']&4),
                 'relocation_count':len(relocations),
                 'format_derived_file_bytes':packer.HEADER_BYTES+image+4*len(relocations),
                 'header_plus_memory_bytes':packer.HEADER_BYTES+memory}
        metrics['format_derived_required_block_bytes']=max(metrics['format_derived_file_bytes'],metrics['header_plus_memory_bytes'])
        metrics['margin_bytes']=packer.MAX_BLOCK_BYTES-metrics['format_derived_required_block_bytes']
        result.update(unadmitted_elf_metrics=metrics,elf_sha256=digest(elf_path),
                      measurement_note='Rejected by unchanged packer before any package write. Exact format-derived size from original Elf parser and retained R_SH_DIR32 records; no oversized package was generated or admitted.')
        symbols=sorted(elf.symbols.values(),key=lambda item:(item['size'],item['name']))
        (out/'symbols.txt').write_text(''.join(f"{s['value']:08x} {s['size']:08x} {s['name']}\n" for s in symbols))
    result['gate_stderr']=''.join((out/f'{i}.stderr.log').read_text() for i,c in enumerate(commands) if c['returncode'])
(target/'size_result.json').write_text(json.dumps(result,indent=2)+'\n')
print(json.dumps({k:result[k] for k in ('variant','gate_passed','gate_error','metrics','unadmitted_elf_metrics','package_sha256','changed_from_r06') if k in result},indent=2))
