#!/usr/bin/env python3
"""Read retained R07 evidence, rehash it, and inspect actual native snapshots.

This audit runs no test suite, compiler, build, emulator, or production mutation.
Only final-prefixed review artifacts are written.
"""
import hashlib
import importlib.util
import json
from pathlib import Path
import re
import struct
import subprocess
import sys

sys.dont_write_bytecode = True
W = Path('/tmp/cliffhanger-r07')
ROOT = Path('/tmp/cliffhanger-r05/work/Edward_Randy_R04_7_Fases_Fuentes')
OUT = W/'review'
EXPECTED_OVERLAY = 'f36f3efce777ed76b09232146983038b49b1ab71c474d92c401fd023423b27e6'


def read(path):
    return json.loads(Path(path).read_text())


def digest(path):
    with Path(path).open('rb') as f:
        return hashlib.file_digest(f,'sha256').hexdigest()


def load_module(name,path):
    spec=importlib.util.spec_from_file_location(name,path)
    module=importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def match(path,expected,size=None):
    path=Path(path)
    assert digest(path)==expected, ('hash',str(path))
    if size is not None:
        assert path.stat().st_size==size, ('size',str(path))


def source_and_tests():
    integration=read(W/'integration.json')
    previous=read(OUT/'independent_checks.json')['reviewed_sources_sha256']
    for row in integration['files']:
        p=ROOT/row['path'];match(p,row['sha256'],row['bytes'])
        candidate=(W/'memory/split_direct'/row['path'] if row['path'].endswith('er567_overlay.c')
                   else W/'actor_words/candidate'/row['path'])
        assert p.read_bytes()==candidate.read_bytes(),row['path']
        assert row['sha256']==previous[str(candidate)]
    report=read(W/'final_source_audit/report.json')
    assert report['passed'] and all(report['checks'].values())
    observed=read(report['observed_manifest']['path'])
    baseline=read(report['baseline_manifest']['path'])
    match(report['observed_manifest']['path'],report['observed_manifest']['sha256'])
    match(report['baseline_manifest']['path'],report['baseline_manifest']['sha256'])
    match(report['integration_manifest']['path'],report['integration_manifest']['sha256'])
    for name,pin in observed['files'].items():
        match(ROOT/name,pin['sha256'],pin['bytes'])
    current_names={str(p.relative_to(ROOT)) for p in ROOT.rglob('*')
                   if p.is_file() and '__pycache__' not in p.parts and p.suffix!='.pyc'}
    assert current_names==set(observed['files'])
    old=baseline['production_files'];new=observed['files']
    changed={p for p in old.keys()&new.keys() if old[p]!=new[p]}
    added=new.keys()-old.keys();removed=old.keys()-new.keys()
    assert changed==set(report['diff']['modified']) and added==set(report['diff']['added']) and not removed
    assert len(old.keys()&new.keys())-len(changed)==17592

    suite=read(W/'final_tests/summary.json')
    assert suite['passed'] and suite['complete']
    assert (suite['tests'],suite['modules'])==(197,43)
    assert all(suite[k]==0 for k in ['skipped','failures','errors','expected_failures','unexpected_successes'])
    assert len(suite['results'])==43 and sum(x['tests'] for x in suite['results'])==197
    for row in suite['results']:
        assert row['passed'] and row['exit_code']==0 and row['unittest_status']=='OK'
        assert all(row[k]==0 for k in ['skipped','failures','errors','expected_failures','unexpected_successes'])
        match(W/'final_tests'/row['log'],row['log_sha256'])
        match(ROOT/row['module'],row['source_sha256'])
        log=(W/'final_tests'/row['log']).read_text()
        assert re.search(r'Ran '+str(row['tests'])+r' tests? in ',log)
        assert re.search(r'^OK\s*$',log,re.M)
    before=read(W/'final_tests/inputs_before.json');after=read(W/'final_tests/inputs_after.json')
    assert before['sha256']==after['sha256'] and before['groups']==after['groups']
    pins={name:sha for group in after['sha256'].values() for name,sha in group.items()}
    for name,sha in pins.items():match(ROOT/name,sha)
    receipt=read(W/'final_tests/source_receipt.json')
    match(W/'final_tests/commands.json',receipt['commands_sha256'])
    return dict(integrated_files=6,exact_reviewed_A_plus_B=True,source_files_rehashed=len(new),
                source_bytes_rehashed=observed['bytes'],unchanged_from_R06=17592,
                modified=sorted(changed),added=sorted(added),removed=0,
                suite_tests=197,suite_modules=43,suite_log_hashes_verified=43,
                protected_test_source_hashes_verified=len(pins))


def routes():
    directory=W/'routes';summary=read(directory/'summary.json');receipt=read(directory/'validation_receipt.json')
    assert summary['passed'] and receipt['passed'] and all(receipt['checks'].values())
    match(directory/'summary.json',receipt['summary_sha256'])
    match(directory/'source_receipt.json',receipt['source_receipt_sha256'])
    match(W/'final_source_audit/report.json',receipt['full_source_audit_report_sha256'])
    match(receipt['execution_receipt'],receipt['execution_receipt_sha256'])
    match(receipt['control'],receipt['control_binary_sha256'])
    match(receipt['control_receipt'],receipt['control_receipt_sha256'])
    match(receipt['driver'],receipt['driver_sha256'])
    match(directory/'candidate',receipt['candidate_binary_sha256'])
    match(receipt['accepted_r06_route_summary'],receipt['accepted_r06_summary_sha256'])
    r06=read(receipt['accepted_r06_route_summary'])
    r06cases={x['checkpoint']:x for x in r06['cases']}
    files=read(directory/'evidence_manifest.json')['files']
    for name,pin in files.items():match(directory/name,pin['sha256'],pin['bytes'])
    sources=read(directory/'source_receipt.json')['candidate_source_sha256']
    for name,sha in sources.items():match(ROOT/name,sha)
    total=0
    for case in summary['cases']:
        actual=read(directory/case['checkpoint']/'comparison.json')
        assert actual==case
        assert case['passed'] and case['different_frames']==0 and not case['differing_components']
        assert case['sha256']['control']==case['sha256']['candidate']==r06cases[case['checkpoint']]['sha256']['candidate']
        assert case['exit_codes']=={'control':0,'candidate':0}
        assert (case['start'],case['end'],case['frames'])==(r06cases[case['checkpoint']]['start'],r06cases[case['checkpoint']]['end'],r06cases[case['checkpoint']]['frames'])
        total+=case['frames']
    assert total==summary['frames']==receipt['frames']==46770
    return dict(frames=total,different_frames=0,route_count=len(summary['cases']),
                compiled_sources_rehashed=len(sources),retained_evidence_files_rehashed=len(files),
                exact_original_R04_control=True,all_six_stream_hashes_match_R06=True,
                scope=receipt['scope'],inherited_wording_note=receipt['inherited_wording_note'])


PACKER=load_module('final_audit_original_packer',ROOT/'tools/phase2_overlay/pack_overlay.py')
NATIVE=load_module('final_audit_native_reader',ROOT/'tools/phase567_native/native_reader.py')
COMPARE=load_module('final_audit_original_compare',Path('/tmp/cliffhanger-r05/compare_native.py'))


def build(directory):
    receipt=read(directory/'rebuild_receipt.json')
    assert receipt['source_root']==str(ROOT)
    for name,sha in receipt['compiled_source_identity'].items():match(ROOT/name,sha)
    manifest=read(directory/'resources/S2CPU.manifest.json')
    overlay_build=read(directory/'resources/build.json')
    for name,sha in overlay_build['input_sha256'].items():
        p=Path(name);match(p if p.is_absolute() else ROOT/p,sha)
    package=directory/'resources/S2CPU.BIN'
    match(package,EXPECTED_OVERLAY,24216)
    assert manifest['package_sha256']==EXPECTED_OVERLAY
    assert (manifest['context_abi_version'],manifest['context_bytes'],manifest['entry_offset'])==(3,48,0)
    assert manifest['required_block_bytes']==24216 and manifest['max_block_bytes']==24576
    elf=Path(manifest['elf']);match(elf,manifest['elf_sha256'])
    repacked,recomputed=PACKER.make_package(PACKER.inspect_elf(elf.read_bytes()))
    assert repacked==package.read_bytes()
    for key in ['file_bytes','memory_bytes','entry_offset','relocation_count','context_abi_version','context_bytes','required_block_bytes']:
        assert recomputed[key]==manifest[key],key
    assert receipt['supplementary_resources']['S2CPU.BIN']['sha256']==EXPECTED_OVERLAY
    removed={}
    reclaim=directory/'generated_media_reclaimed.json'
    if reclaim.is_file():
        reclamation=read(reclaim)
        match(directory/'rebuild_receipt.json',reclamation['rebuild_receipt_sha256'])
        removed=reclamation['deleted_files']
    artifacts=0
    for name,pin in receipt['artifacts'].items():
        p=directory/name
        if p.exists():match(p,pin['sha256'],pin['bytes']);artifacts+=1
        else:
            assert name in removed and pin==removed[name],name
    if receipt['diagnostic_initialization'] is not None:
        assert receipt['disc_payloads_verified']['S2CPU.BIN']==EXPECTED_OVERLAY
    return dict(overlay_sha256=EXPECTED_OVERLAY,overlay_bytes=24216,overlay_margin=360,
                original_packer_recomputed=True,compiled_source_count=len(receipt['compiled_source_identity']),
                retained_artifacts_rehashed=artifacts,reclaimed_artifacts=sorted(removed),
                elf_sha256=digest(directory/'game.elf'),memory_admission=receipt['memory_admission'])


def native_capture(phase):
    directory=W/f'bench/combined_f{phase}_native';compiled=W/f'bench/combined_f{phase}'
    summary=read(directory/'benchmark_summary.json');final=read(directory/'final.json')
    command=read(directory/'native/command.json');manifest=read(directory/'benchmark_manifest.json')
    assert summary['passed'] and not summary['state_loads'] and not summary['emulated_memory_writes']
    assert summary['completed_jobs']==600 and summary['measurement']['warmup_jobs']==40
    assert summary['timing']['logic_frt_invalid']==summary['timing']['logic_frt_wraps']==0
    assert summary['omitted_states']==summary['cache_drops']==0
    assert summary['input_sha256']==command['input_sha256']
    assert command['command'][command['command'].index('-ffspeed')+1]=='10'
    reclaimed=read(compiled/'generated_media_reclaimed.json')['deleted_files'] if (compiled/'generated_media_reclaimed.json').exists() else {}
    for name,sha in summary['input_sha256'].items():
        p=Path(name)
        if p.exists():match(p,sha)
        else:assert p.parent==compiled and p.name in reclaimed and reclaimed[p.name]['sha256']==sha,name
    for name,sha in command['source_sha256'].items():
        p=ROOT/'tools'/name if name.startswith('phase567_perf/') else ROOT/'tools/phase567_native'/name
        match(p,sha)
    for name,key in [('BENCH.BIN','bench_bin_sha256'),('main_diagnostic.c','main_diagnostic_sha256'),('render_diagnostic.c','diagnostic_renderer_sha256')]:
        match(compiled/'diagnostic'/name,manifest[key])
    checkpoint=Path(summary['final_capture']);match(checkpoint,summary['final_capture_sha256'])
    match(compiled/'game.elf',final['elf_sha256'])
    assert final['source_sha256']==summary['final_capture_sha256']
    match(directory/'final.erb',summary['final_erb']['sha256'],53902)
    reader=NATIVE.NativeReader(compiled/'game.elf')
    row=reader.read(checkpoint);assert row['code_loaded']
    raw=reader.reader.memory(checkpoint)
    def memory(address,size):
        i=address-0x06000000;assert 0<=i<=len(raw)-size
        return bytes(raw[i:i+size])
    def symbol(name,size):return memory(reader.sym[name],size)
    resident=struct.unpack('>10I',symbol('er13_overlay_resident',40))
    storage,capacity,file_bytes,entry,image_offset,image_bytes,memory_bytes,required,count,status=resident
    executor=int.from_bytes(symbol('er13_overlay_executor',4),'big')
    om=read(compiled/'resources/S2CPU.manifest.json');package=(compiled/'resources/S2CPU.BIN').read_bytes()
    assert capacity==24576 and file_bytes==required==24216 and status==5
    assert entry==executor==storage+64 and image_offset==64
    assert (image_bytes,memory_bytes,count)==(om['image_bytes'],om['memory_bytes'],om['relocation_count'])
    assert memory(storage,64)==package[:64]
    expected=bytearray(package[64:64+image_bytes]+bytes(memory_bytes-image_bytes))
    for relocation in om['relocations']:
        off=relocation['offset'];old=int.from_bytes(expected[off:off+4],'big')
        new=entry+old-om['link_base'];expected[off:off+4]=new.to_bytes(4,'big')
    assert memory(entry,memory_bytes)==expected,('relocated overlay mismatch',phase)
    cpu=symbol('cpu',100);board=symbol('board',53336)
    tail=[int.from_bytes(symbol(n,2 if n in ('bx','bmask','latchaddr','latchdata') else 1),'big')
          for n in ('bx','bmask','latchaddr','latchdata','bank','latched','region','raster','irqmode','irqv','irqr','vblank')]
    exported=b'ERB1'+cpu[:72]+cpu[96:100]+cpu[92:96]+cpu[72:74]+board[:53280]+symbol('banks',512)+struct.pack('>12H',*tail)
    assert exported==(directory/'final.erb').read_bytes()
    assert row['board_ticks']==summary['terminal_tick']==summary['terminal_displayed_tick']==row['displayed_tick']
    assert row['working_logic']==0
    assert row['perf']['logic']['count']==600 and row['perf']['logic']['total_ms']==summary['timing']['logic_frt_total_ms']
    assert row['omitted_states']==row['perf']['cache_drops']==row['logic_timer_invalid']==row['logic_timer_wraps']==0
    names=('status','first_tick','last_tick','first_vblank','logic_vblank',
           'present_vblank','first_presented','last_presented','input_hash','flags')
    bench=dict(zip(names,struct.unpack('>10I',symbol('er567_benchmark',40))))
    assert bench==summary['native_observation'] and bench['status']==3 and bench['flags']==0
    fields=bench['present_vblank']-bench['first_vblank']
    seconds=fields*37609/2250000
    presented=bench['last_presented']-bench['first_presented']
    assert presented==600 and bench['last_tick']-bench['first_tick']==600
    assert summary['timing']['logic_mean_ms']==row['perf']['logic']['total_ms']/600
    assert summary['timing']['emulated_seconds']==seconds
    assert summary['timing']['presented_states_per_emulated_second']==presented/seconds
    reader.reader.memory.cache_clear();reader.reader.state_fields.cache_clear()
    return dict(phase=phase,final_erb_sha256=summary['final_erb']['sha256'],
                actual_capture_rehashed=True,actual_elf_rehashed=True,code_loaded=True,
                actual_memory_export_matches_final_erb=True,installed_executor_matches_package_entry=True,
                full_relocated_overlay_memory_matches_package=True,
                raw_FRT_VBlank_summary_matches=True,
                resident_storage=hex(storage),resident_entry=hex(entry),resident_capacity=capacity,
                resident_status=status,overlay_bytes=file_bytes,relocations=count,
                timing=summary['timing'],scope=summary['scope'])


def comparisons(phases):
    original=Path('/tmp/cliffhanger-r05/compare_native.py')
    match(original,digest(Path('/tmp/cliffhanger-r06/github_final/prepared_tree/verification_tools/compare_native.py')))
    results=[]
    for phase in phases:
        for control in ['r06','r04']:
            saved=read(W/f'bench/combined_f{phase}_vs_{control}.json')
            recomputed=COMPARE.compare(saved['control'],saved['candidate'])
            assert saved==recomputed
            results.append(recomputed)
    for name in ['combined_f7_vs_split.json','split_f7_vs_r06.json']:
        saved=read(W/'bench'/name);actual=COMPARE.compare(saved['control'],saved['candidate'])
        assert saved==actual;results.append(actual)
    try:
        COMPARE.compare('/tmp/cliffhanger-r06/bench/actor_f7_native',W/'bench/split_f7_native')
    except ValueError as error:
        assert str(error)=='Paired native environment, observer or configuration differs'
        failed_attempt=str(error)
    else:raise AssertionError('Original failed split attempt unexpectedly passed strict comparator')
    return dict(comparator_sha256=digest(original),strict_read_only_recomputations=results,
                original_failed_split_still_rejected=failed_attempt)


def main():
    sources=source_and_tests();route=routes();production=build(W/'bench/combined_production')
    memory=production['memory_admission'];assert memory['passed']
    syms={m.group(3):int(m.group(1),16) for m in re.finditer(r'^([0-9a-fA-F]+)\s+([A-Za-z])\s+(\S+)$',
          subprocess.check_output(['nm','-n',str(W/'bench/combined_production/game.elf')],text=True),re.M)}
    assert syms['_end']==int(memory['program_end'],16)
    assert syms['__jo_work_start']==int(memory['engine_work_start'],16)
    assert syms['__jo_work_end']==int(memory['engine_work_end'],16)
    assert memory['middle_bytes']==112 and memory['remaining_middle_auxiliary']==[0,6060]
    phases=[phase for phase in [5,6,7] if (W/f'bench/combined_f{phase}_vs_r06.json').exists() and (W/f'bench/combined_f{phase}_vs_r04.json').exists()]
    builds={str(p):build(W/f'bench/combined_f{p}') for p in phases}
    natives=[native_capture(p) for p in phases]
    comparison=comparisons(phases)
    profile=read(W/'profile/environment_qualification.json')
    assert not profile['original_strict_comparator_pass_claimed'] and not profile['literal_normalized_command_identity']
    result=dict(format='r07-independent-final-evidence-audit-1',audit_checks_passed=True,
                native_phases_reviewed=phases,all_three_native_phases_available=phases==[5,6,7],
                source_and_suite=sources,routes=route,production=production,
                normal_resident_elf_symbols_verified=True,diagnostic_builds=builds,native_captures=natives,
                comparisons=comparison,profile_scope='Diagnostic-only: disclosed literal 10 versus 10.0 mismatch; no strict production comparison or predicted speedup.',
                method='Read-only hashes, original packer/comparator over existing artifacts, original native decoder over retained captures; no new tests, builds or emulator.',
                root_modified=False)
    (OUT/'final_audit.json').write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps({k:v for k,v in result.items() if k not in ['diagnostic_builds','comparisons','native_captures']},indent=2))
    print(json.dumps({'native_memory_linkage':[{k:v for k,v in x.items() if k not in ['timing']} for x in natives]},indent=2))


if __name__=='__main__':main()
