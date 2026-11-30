#!/usr/bin/env python3
"""Build the isolated R04 late-phase adapter, chained overlay and optional disc.

Uses the supplied R17 compiler/SDK recipe. Recompiles every application and
68000 C unit plus the two SDK adapters; all remaining SDK objects have sources
and their original identities checked. Never writes into the original R17 tree.
"""
from pathlib import Path
import argparse
import importlib.util
import json
import re
import shutil
import subprocess
import sys
import rebuild17 as base
from tools.check_phase34_resources import verify as verify_resources
from tools.check_stage567_resources import verify as verify_new_resources
from phase567.tools.pack_resources import pack as pack_new_resources

ROOT=Path(__file__).resolve().parent
ALLOWED={
    'project/main.c','project/makefile','project/assets.c','project/assets.h',
    'project/render.c','project/render.h','project/scene_audio.c','project/scene_audio.h',
    'project/logic/board.c','sdk/jo_engine/audio.c','sdk/jo_engine/fs.c',
    'sdk/jo_engine/jo_options.txt','tests/test_render_memory.py',
    'project/color.h','project/disc.c','project/disc.h',
    'tests/test_rom_cache.py','tests/test_viewport.py',
}
EXTRA=['phase34/src/er_stage34.c','phase34/src/er_stage34_runner.c',
       'phase34/stages/stage3/stage3.c','phase34/stages/stage4/stage4.c',
       'project/phase34_color.c',
       'phase567/stages/stage5/stage5.c','phase567/stages/stage6/stage6.c',
       'phase567/stages/stage7/stage7.c','phase567/src/er567_pack.c']

def check_inputs():
    manifest=json.loads((ROOT/'FILES_R17_SHA256.json').read_text())
    changes=[]
    for name,pin in manifest['files'].items():
        path=ROOT/name
        if not path.is_file() or path.is_symlink():
            raise ValueError('Missing or symlinked pinned input: '+name)
        actual=base.sha(path)
        if actual!=pin['sha256']:
            if name not in ALLOWED:raise ValueError('Unexpected modified baseline input: '+name)
            changes.append(dict(path=name,original_sha256=pin['sha256'],sha256=actual))
    initial=json.loads((ROOT/'evidence/r03/r02_source_identity.json').read_text())['project_files']
    protected=[name for name in initial if name.startswith(('project/logic/','project/cd/','project/tracks/')) or
               name.startswith(('project/er16_cadence_trace.','project/perf.'))]
    for name in protected:
        if base.sha(ROOT/name)!=initial[name]:raise ValueError('Protected R02 source/resource changed: '+name)
    return changes

def compile_unit(source,target,cc,output,env,receipt):
    source=str(source)
    target.parent.mkdir(parents=True,exist_ok=True)
    command=list(cc);command[1]=str(ROOT/source)
    # Only the original assets unit publishes after original loader validation.
    # Public installation from every other translation unit revokes trust.
    if source=='project/assets.c' and '-DER_SCALE_RESIDENT_KERNELS' in command:
        command.append('-Dboard_overlay_install=er_scale_install_trusted')
    command[command.index('-o')+1]=str(target)
    command[command.index('-MF')+1]=str(target.with_suffix('.d'))
    if (source=='project/scene_audio.c' or source in EXTRA and source!='project/phase34_color.c'
        or source.endswith('/main_diagnostic.c')):
        command.append('-Os')
    base.run(command,output,'compile_'+source.replace('/','_')+'.log',env,receipt)

def source_identity(include_phase567_cpu=True):
    files=[]
    directories=('project','phase34/include','phase34/src','phase34/stages','phase34/audio',
                      'phase34/generated','phase567/include','phase567/src','phase567/stages',
                      'phase567/audio','phase567/generated')
    if include_phase567_cpu:directories+=('phase567/cpu',)
    for directory in directories:
        files.extend(p for p in (ROOT/directory).rglob('*') if p.is_file() and p.suffix in ('.c','.h','.inc'))
    return {str(path.relative_to(ROOT)):base.sha(path) for path in sorted(set(files))}

def memory_gate(output,receipt):
    text=(output/'game.map').read_text()
    def symbol(name):
        found=re.findall(r'0x([0-9a-fA-F]+)\s+'+re.escape(name)+r'\s*=\s*\.',text)
        if len(found)!=1:raise ValueError('Ambiguous linker memory symbol: '+name)
        return int(found[0],16)
    end= symbol('__bend'); work_start=symbol('__jo_work_start'); work_end=symbol('__jo_work_end')
    auxiliary_start=(work_end+15)&~15
    middle=work_start-end; auxiliary=0x060fbc00-auxiliary_start
    diagnostic=receipt.get('diagnostic_initialization') is not None
    omit_trace=receipt.get('omit_legacy_phase1_trace',False) or diagnostic
    free=[middle if middle>=4096 else 0,auxiliary]
    passed=True
    for allocation in ([27300] if omit_trace else [7024,27300]):
        zone=next((i for i,size in enumerate(free) if size>=allocation),None)
        if zone is None:passed=False;break
        free[zone]-=allocation
    report=dict(program_end=hex(end),engine_work_start=hex(work_start),engine_work_end=hex(work_end),
        middle_bytes=middle,auxiliary_bytes=auxiliary,trace_allocation_bytes=0 if omit_trace else 7024,
        snapshot_allocation_bytes=27300,diagnostic_phase1_trace_disabled=diagnostic,
        legacy_phase1_trace_omitted=omit_trace,
        passed=passed,remaining_middle_auxiliary=free,
        scope='Linked WRAM admission; actual allocation is checked separately in native F5 observations.')
    base.save(output/'memory_admission.json',report);receipt['memory_admission']=report
    if not report['passed']:raise ValueError('Linked WRAM cannot hold the retained trace and render snapshot')

def disc(output,env,receipt):
    base.stage_disc_inputs(output,receipt)
    if receipt.get('diagnostic_initialization') is not None:
        shutil.copy2(output/'diagnostic/BENCH.BIN',output/'cd/BENCH.BIN')
    copied={}
    resources=verify_resources(ROOT)
    for record in resources['active']:
        path=Path(record['source'])
        target=output/record['folder']/record['name']
        if target.exists():target.unlink()
        base.link_or_copy(path,target);copied[path.name]=base.sha(path)
    new=verify_new_resources(ROOT)
    receipt['stage567_resource_inputs']=new
    packed=pack_new_resources(new['members'],output/'cd/S567DATA.BIN')
    base.save(output/'stage567_pack.json',packed);receipt['stage567_pack']=packed
    for record in new['music']:
        target=output/'tracks'/record['name']
        # stage_disc_inputs may hardlink immutable source WAVs. Unlink the
        # staged alias before the R03-only track8 correction; never truncate it.
        if target.exists():target.unlink()
        base.link_or_copy(Path(record['source']),target)
    header=(ROOT/'bootstrap/game.ip.bin').read_bytes()
    header=header.replace(b'ER-SAT-R15V0.150',b'ER-SAT-R07V0.070')
    header=header.replace(b'20261123CD-1/1',b'20261129CD-1/1')
    header=header.replace(b'EDWARD RANDY R15',b'EDWARD RANDY R07')
    (output/'game.ip.bin').write_bytes(header)
    commands=[
        [str(ROOT/'tools/iso/usr/bin/genisoimage'),'-quiet','-sysid','SEGA SATURN',
         '-volid','SaturnApp','-volset','SaturnApp','-publisher','SEGA ENTERPRISES, LTD.',
         '-preparer','SEGA ENTERPRISES, LTD.','-appid','SaturnApp','-abstract','./cd/ABS.TXT',
         '-copyright','./cd/CPY.TXT','-biblio','./cd/BIB.TXT','-generic-boot','game.ip.bin',
         '-full-iso9660-filenames','-o','game.iso','./cd'],
        [str(ROOT/'sdk/Compiler/LINUX/Other Utilities/JoEngineCueMaker'),'game.iso','tracks'],
        [str(ROOT/'sdk/Compiler/LINUX/Other Utilities/JoEngineIsoToBin'),'game.iso','game.bin','game.cue'],
    ]
    for i,command in enumerate(commands):
        base.run(command,output,f'disc_step{i}.log',env,receipt)
        if i==0:base.check_iso_capacity(output,env,receipt)
    def module(name,relative):
        spec=importlib.util.spec_from_file_location(name,ROOT/relative)
        m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m);return m
    reader=module('er34_disc','tools/disc_resources.py')
    checked={}
    import hashlib
    for path in sorted((output/'cd').iterdir()):
        content,_=reader.read_resource(output/'game.bin',path.name.upper(),path.stat().st_size)
        if hashlib.sha256(content).hexdigest()!=base.sha(path):
            raise ValueError('Disc readback differs: '+path.name)
        checked[path.name]=base.sha(path)
    cue=(output/'game.cue').read_text()
    if 'FILE "game.bin" BINARY' not in cue or cue.count(' AUDIO')!=12 or 'TRACK 01 MODE1/2352' not in cue:
        raise ValueError('Expected one BIN with data plus twelve audio tracks')
    receipt['disc_payloads_verified']=checked
    receipt['phase34_resource_sha256']=copied
    receipt['cdda_payloads_verified']=module('er567_cdda','tools/verify_cdda_all_stages.py').verify(
        output/'game.cue',output/'tracks',output/'game.iso')
    # Verify every virtual member from the actual ISO payload, independently
    # of the packer, including its exact length and SHA256.
    import struct
    container,_=reader.read_resource(output/'game.bin','S567DATA.BIN',packed['bytes'])
    count=struct.unpack_from('>I',container,8)[0]
    if count!=len(packed['members']):raise ValueError('Packed member count differs')
    member_checks={}
    for index in range(count):
        name,offset,size,crc,reserved=struct.unpack_from('>16s4I',container,32+index*32)
        name=name.split(b'\0',1)[0].decode('ascii')
        data=container[offset:offset+size]
        pin=packed['members'][name]
        if offset!=pin['offset'] or size!=pin['bytes'] or hashlib.sha256(data).hexdigest()!=pin['sha256']:
            raise ValueError('Virtual disc member differs: '+name)
        member_checks[name]=pin['sha256']
    receipt['virtual_members_verified']=member_checks
    check_inputs()

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--output',type=Path,required=True)
    p.add_argument('--disc',action='store_true')
    p.add_argument('--retain-phase1-trace',action='store_true',
                   help='Require the optional R16 phase1 cadence ring; memory admission remains strict')
    diagnostic=p.add_mutually_exclusive_group()
    diagnostic.add_argument('--diagnostic-phase',type=int,choices=(3,4),
                   help='Separate synthetic checkpoint disc; never an ordinary cold-boot proof')
    diagnostic.add_argument('--diagnostic-recovery',type=Path,
                   help='Separate one-shot diagnostic from a verified exported guest Board receipt')
    diagnostic.add_argument('--diagnostic-checkpoint',
                   help='Separate phase5–7 diagnostic from checkpoint_index.json, e.g. 68400_sample')
    p.add_argument('--disable-stage34-cpu',action='store_true',
                   help='Native comparison control; keep the same shared overlay and resources')
    p.add_argument('--disable-stage567-cpu',action='store_true',help='Same resident wrapper; decline late-phase resident and overlay kernels')
    p.add_argument('--frozen-baseline',action='store_true',help='Exact R03 Board translation unit and original overlay; deterministic native control')
    p.add_argument('--benchmark-jobs',type=int,help='Generate a separate fixed-input native benchmark')
    p.add_argument('--benchmark-warmup-jobs',type=int,default=0)
    a=p.parse_args()
    if a.benchmark_jobs is not None and not a.diagnostic_checkpoint:
        p.error('--benchmark-jobs requires --diagnostic-checkpoint')
    output=a.output.resolve()
    if output.exists():raise ValueError('A new output directory is required')
    changes=check_inputs()
    resource_verification=verify_resources(ROOT)
    recipe=json.loads((ROOT/'recipe22b.json').read_text())
    capacity=base.read_fs_capacity()
    output.mkdir(parents=True);(output/'tmp').mkdir()
    env=base.tool_environment(output)
    cc,ld,objcopy=[[base.expand(x,output) for x in cmd] for cmd in recipe['commands']]
    cc=base.with_fs_capacity(cc,capacity)+['-I'+str(ROOT/'phase34/include'),
        '-I'+str(ROOT/'project'),'-I'+str(ROOT/'phase567/include'),'-DER34_COMPACT_COLOR_TABLE','-DER_PHASE567']
    if not a.retain_phase1_trace:cc+=['-DER567_OMIT_LEGACY_TRACE']
    if a.disable_stage34_cpu:cc+=['-DER34_DISABLE_CPU']
    if a.disable_stage567_cpu:cc+=['-DER567_DISABLE_CPU']
    if not a.frozen_baseline:cc+=['-DER_SCALE_RESIDENT_KERNELS']
    receipt=dict(format='edrandy-late-performance-source-build-1',status='BUILDING',source_root=str(ROOT),
        executed_commands=[],fs_capacity=capacity,changed_baseline_inputs=changes,
        emulator_run=False,physical_saturn_tested=False,phase34_acceleration=not a.disable_stage34_cpu,
        phase567_acceleration=not (a.disable_stage567_cpu or a.frozen_baseline),
        phase567_resident_adapter=not a.frozen_baseline,frozen_r03_baseline=a.frozen_baseline,
        diagnostic_initialization=None,resource_inputs=resource_verification,
        omit_legacy_phase1_trace=not a.retain_phase1_trace)
    receipt['compiled_source_identity']=source_identity(not a.frozen_baseline)
    try:
        main_source='project/main.c'
        if a.diagnostic_phase or a.diagnostic_recovery or a.diagnostic_checkpoint:
            relative=('tools/phase567_perf/benchmark.py' if a.benchmark_jobs is not None else 'tools/phase567_benchmark/prepare.py') if a.diagnostic_checkpoint else 'tools/phase34_benchmark/prepare.py'
            spec=importlib.util.spec_from_file_location('er_diagnostic',ROOT/relative)
            module=importlib.util.module_from_spec(spec);spec.loader.exec_module(module)
            if a.diagnostic_checkpoint:
                kwargs=dict(jobs=a.benchmark_jobs,warmup_jobs=a.benchmark_warmup_jobs) if a.benchmark_jobs is not None else {}
                receipt['diagnostic_initialization']=module.generate(a.diagnostic_checkpoint,output/'diagnostic',**kwargs)
            elif a.diagnostic_recovery:
                receipt['diagnostic_initialization']=module.generate_recovered(a.diagnostic_recovery,output/'diagnostic')
            else:
                receipt['diagnostic_initialization']=module.generate(a.diagnostic_phase,output/'diagnostic')
            main_source=output/'diagnostic/main_diagnostic.c'
        for record in recipe['objects']:
            source=record['source']
            if not source.startswith('project/'):continue
            target=output/'app_objects'/Path(source).relative_to('project').with_suffix('.o')
            compiled=main_source if source=='project/main.c' else ('phase567/cpu/er567_board.c' if source=='project/logic/board.c' and not a.frozen_baseline else source)
            if source=='project/render.c' and a.benchmark_jobs is not None:
                compiled=output/'diagnostic/render_diagnostic.c'
            compile_unit(compiled,target,cc,output,env,receipt)
            old=str(output/'board.o') if record['recompiled_by_supported_recipe'] else str(ROOT/record['object'])
            if ld.count(old)!=1:raise ValueError('Ambiguous object mapping: '+source)
            ld[ld.index(old)]=str(target)
        for source in ('sdk/jo_engine/audio.c','sdk/jo_engine/fs.c'):
            target=output/'sdk_objects'/Path(source).with_suffix('.o').name
            compile_unit(source,target,cc,output,env,receipt)
            old=str(ROOT/'bootstrap'/Path(source).with_suffix('.o'))
            if ld.count(old)!=1:raise ValueError('Ambiguous SDK adapter: '+source)
            ld[ld.index(old)]=str(target)
        for source in EXTRA:
            target=output/'phase34_objects'/Path(source).with_suffix('.o').name
            compile_unit(source,target,cc,output,env,receipt)
            ld.insert(ld.index('-lgcc'),str(target))
        base.run(ld,output,'link.log',env,receipt)
        if source_identity(not a.frozen_baseline)!=receipt['compiled_source_identity']:
            raise ValueError('A compiled source/header changed during this build; use a fresh build')
        diagnostic_inputs=receipt.get('diagnostic_initialization')
        if diagnostic_inputs:
            pins={'main_diagnostic.c':diagnostic_inputs['main_diagnostic_sha256'],
                  'BENCH.BIN':diagnostic_inputs['bench_bin_sha256']}
            if 'diagnostic_renderer_file' in diagnostic_inputs:
                pins[diagnostic_inputs['diagnostic_renderer_file']]=diagnostic_inputs['diagnostic_renderer_sha256']
            for filename,pinned in pins.items():
                if base.sha(output/'diagnostic'/filename)!=pinned:
                    raise ValueError('Generated diagnostic source changed during build: '+filename)
        memory_gate(output,receipt)
        base.run(objcopy,output,'objcopy.log',env,receipt)
        overlay_builder='tools/phase34_perf/build_overlay.py' if a.frozen_baseline else 'tools/phase567_perf/build_overlay.py'
        command=[sys.executable,str(ROOT/overlay_builder),str(output/'resources')]
        if a.disable_stage567_cpu and not a.frozen_baseline:command.append('--disable-stage567-cpu')
        base.run(command,output,'overlay.log',env,receipt)
        resource=output/'resources/S2CPU.BIN'
        receipt['supplementary_resources']={'S2CPU.BIN':dict(name='S2CPU.BIN',path='resources/S2CPU.BIN',
            bytes=resource.stat().st_size,sha256=base.sha(resource))}
        if a.disc:disc(output,env,receipt)
        receipt['artifacts']={name:dict(bytes=(output/name).stat().st_size,sha256=base.sha(output/name))
            for name in ('game.elf','game.raw','game.map','game.bin','game.cue') if (output/name).exists()}
        receipt['status']='BUILT_REQUIRES_NATIVE_VALIDATION'
        base.save(output/'rebuild_receipt.json',receipt)
        print(json.dumps(dict(status=receipt['status'],output=str(output),artifacts=receipt['artifacts']),indent=2))
    except Exception as error:
        receipt.update(status='FAILED_OUTPUTS_PRESERVED',error=str(error))
        base.save(output/'rebuild_receipt.json',receipt)
        raise
if __name__=='__main__':
    main()
