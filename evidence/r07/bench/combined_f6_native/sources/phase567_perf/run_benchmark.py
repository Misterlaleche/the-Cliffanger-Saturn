#!/usr/bin/env python3
"""Run a fixed-job diagnostic using the original read-only Mednafen transport.

The adapter replaces only the in-memory observer/controller classes. It sends
no gameplay presses: the generated diagnostic itself supplies original input
words at board-tick boundaries. A terminal capture requires the final state to
be presented and the diagnostic's immutable status3 marker to be committed.
"""
from pathlib import Path
import argparse
import hashlib
import importlib.util
import json
import shutil
import sys

ROOT = Path(__file__).resolve().parents[2]
NATIVE = ROOT/'tools/phase567_native'
FIELDS = ('status','first_tick','last_tick','first_vblank','logic_vblank',
          'present_vblank','first_presented','last_presented','input_hash','flags')
STAGES = ('logic','maps','sprites','slave','sound','vram','cd')
SCOPE = 'Separate deterministic native diagnostic; not release continuity or physical Saturn'


def digest(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def write_json(path,value):
    Path(path).write_text(json.dumps(value,indent=2,sort_keys=True)+'\n')


def load_transport():
    """Import original modules without stealing another test's bare module names."""
    names = ('controller','native_reader','transport')
    saved = {name:sys.modules.pop(name,None) for name in names}
    sys.path.insert(0,str(NATIVE))
    try:
        def load(name,file):
            spec=importlib.util.spec_from_file_location(name,NATIVE/file)
            module=importlib.util.module_from_spec(spec)
            spec.loader.exec_module(module)
            return module
        route=load('r04_original_native_route','run_route.py')
        route.export_board=load('r04_original_native_export','export_guest_board.py').export
        return route
    finally:
        sys.path.remove(str(NATIVE))
        for name,previous in saved.items():
            sys.modules.pop(name,None)
            if previous is not None:sys.modules[name]=previous


def decode_benchmark(raw,address):
    offset=address-0x06000000
    if not 0<=offset<=len(raw)-40:
        raise ValueError('Benchmark observation lies outside native high WRAM')
    return {name:int.from_bytes(raw[offset+4*i:offset+4*i+4],'big') for i,name in enumerate(FIELDS)}


def reader_class(base):
    class BenchmarkReader(base):
        def __init__(self,elf):
            super().__init__(elf)
            if 'er567_benchmark' not in self.sym:
                raise ValueError('Exact ELF has no deterministic benchmark observation symbol')

        def _decode(self,path,signature):
            row=super()._decode(path,signature)
            row['benchmark']=decode_benchmark(self.reader.memory(path),self.sym['er567_benchmark'])
            return row
    return BenchmarkReader


def validate_terminal(row,manifest):
    """False means still running; a claimed but invalid terminal is an error."""
    observed=row.get('benchmark',{})
    if observed.get('flags') and row.get('code_loaded') and row.get('screen')==4:
        raise ValueError('Benchmark rejected job order, phase/mode/ordinal, or FRT: flags='+str(observed['flags']))
    if observed.get('status')!=3:return False
    expected=manifest['benchmark'];end=expected['end_tick'];jobs=expected['jobs']
    required={'code_loaded':True,'application_state_valid':True,'screen':4,
        'game_phase':manifest['source']['phase'],'asset_phase':manifest['source']['phase'],
        'resident_phase':manifest['source']['phase'],'bank_hidden':0,'incomplete_bank':0,
        'demo':0,'paused':0,'diagnostic_panel':0,'working_logic':0,
        'board_ticks':end,'displayed_tick':end,'logic_timer_invalid':0,'omitted_states':0}
    for name,value in required.items():
        if row.get(name)!=value:raise ValueError(f'Terminal {name}: {row.get(name)!r}, expected {value!r}')
    for name,value in {'first_tick':expected['start_tick'],'last_tick':end,'flags':0,
                       'input_hash':expected['expected_measured_input_fnv1a32']}.items():
        if observed.get(name)!=value:raise ValueError(f'Terminal benchmark {name} differs')
    if row['perf']['logic']['count']!=jobs:
        raise ValueError('Terminal completed logic count differs from fixed measurement range')
    if row['perf']['cache_drops']:
        raise ValueError('Benchmark dropped original sprite groups')
    if observed['last_presented']-observed['first_presented']!=jobs:
        raise ValueError('Terminal presented-state count differs from exact completed jobs')
    if row.get('presented_states')!=observed['last_presented']:
        raise ValueError('Terminal presented-state count changed after the committed marker')
    if not observed['first_vblank']<=observed['logic_vblank']<=observed['present_vblank']:
        raise ValueError('Terminal benchmark VBlank endpoints are not ordered')
    if observed['present_vblank']<=observed['first_vblank']:
        raise ValueError('Terminal benchmark has no elapsed emulated fields')
    return True


def controller_class(base,manifest):
    class BenchmarkController(base):
        def __init__(self,stop_phase=None,stop_tick=None,diagnostic=False,continuation=None):
            if continuation:raise ValueError('Benchmark requires a fresh diagnostic boot')
            super().__init__(stop_phase,stop_tick,True,None)

        def captured_target(self,row):
            return validate_terminal(row,manifest)

        def observe(self,row):
            if not row.get('application_state_valid') or not row.get('code_loaded'):
                if self.phase!='TITLE':raise ValueError('Lost valid loaded diagnostic state')
                return []
            if row.get('screen')==6:raise ValueError('Native diagnostic reported a loading error')
            if row.get('screen')!=4:
                if self.phase=='TITLE':return []
                raise ValueError('Benchmark left PLAY before terminal admission')
            terminal=validate_terminal(row,manifest)
            if not terminal and (row.get('game_phase')!=manifest['source']['phase'] or
                row.get('asset_phase')!=row.get('game_phase') or row.get('resident_phase')!=row.get('game_phase') or
                row.get('bank_hidden') or not row.get('displayed_tick')):
                return []
            if row.get('paused') or row.get('demo') or row.get('diagnostic_panel'):
                raise ValueError('Benchmark observed a pause, demo, or panel')
            tick,clock=row['board_ticks'],row['video_clock']
            if self.last_tick is not None and (tick<self.last_tick or clock<self.last_clock):
                raise ValueError('Benchmark counters regressed')
            self.last_tick,self.last_clock=tick,clock
            if not self.stages:
                self.stages=[row['game_phase']];self.progression=[(4,row['game_phase'])]
            if self.pending:return []
            if terminal:
                self.bounded_terminal=dict(row);self.phase='CAPTURED'
                return self.emit(row,[(769,key) for key in sorted(self.held)],
                    'Release emulator fast-forward after exact joined and presented benchmark marker')
            if self.phase=='TITLE':
                self.phase='HOLD'
                return self.emit(row,[(768,43)],'Emulator fast-forward only; diagnostic supplies board-tick inputs')
            return []
    return BenchmarkController


def summarize(row,manifest):
    if not validate_terminal(row,manifest):raise ValueError('No committed terminal benchmark')
    b=row['benchmark'];jobs=row['perf']['logic']['count']
    fields=b['present_vblank']-b['first_vblank'];seconds=fields*37609/2250000
    presents=b['last_presented']-b['first_presented']
    return dict(schema='r04-fixed-input-native-benchmark-result-1',passed=True,scope=SCOPE,
        checkpoint=manifest['source'],measurement=manifest['benchmark'],completed_jobs=jobs,
        native_observation=b,terminal_tick=row['board_ticks'],terminal_displayed_tick=row['displayed_tick'],
        phase=row['game_phase'],input_hash=b['input_hash'],timing=dict(
            logic_mean_ms=row['perf']['logic']['total_ms']/jobs,
            logic_frt_total_ms=row['perf']['logic']['total_ms'],
            logic_frt_invalid=row['logic_timer_invalid'],logic_frt_wraps=row['logic_timer_wraps'],
            vblank_fields_to_last_join=b['logic_vblank']-b['first_vblank'],
            vblank_fields_to_final_presentation=fields,emulated_seconds=seconds,
            presented_states=presents,presented_states_per_emulated_second=presents/seconds,
            mean_present_interval_ms=seconds*1000/presents,
            stage_ms_per_job={name:row['perf'][name]['total_ms']/jobs for name in STAGES},
            note='Concurrent worker and master timings are not additive; CD and VRAM are nested graphics measurements.'),
        perf=row['perf'],graphics_requests=row['perf']['cd']['count'],
        all_boot_graphics_requests=row['misses'],cache_drops=row['perf']['cache_drops'],
        omitted_states=row['omitted_states'],final_capture=row.get('file'),
        final_capture_sha256=row.get('sha256'),emulated_memory_writes=False,state_loads=False,
        controller_gameplay_presses=False,physical_saturn_tested=False)


def read_manifest(path):
    path=Path(path).resolve();value=json.loads(path.read_text())
    if value.get('format')!='edrandy-phase567-fixed-input-benchmark-1':
        raise ValueError('Not a deterministic benchmark manifest')
    b=value['benchmark']
    if b['end_tick']-b['start_tick']!=b['jobs'] or b['start_tick']!=value['source']['tick']+b['warmup_jobs']:
        raise ValueError('Manifest tick range is inconsistent')
    required={'main_diagnostic.c':value['main_diagnostic_sha256'],
              'BENCH.BIN':value['bench_bin_sha256'],'inputs.tsv':b['input_trace_sha256']}
    if 'diagnostic_renderer_file' in value:
        required[value['diagnostic_renderer_file']]=value['diagnostic_renderer_sha256']
    for name,expected in required.items():
        if digest(path.parent/name)!=expected:raise ValueError('Benchmark input changed: '+name)
    return path,value


def run(args):
    manifest_path,manifest=read_manifest(args.manifest or args.cue.parent/'diagnostic/manifest.json')
    args.manifest=manifest_path
    args.stop_after_phase=manifest['source']['phase'];args.stop_after_tick=manifest['benchmark']['end_tick']
    args.diagnostic_initialization=True;args.verify_restart=False;args.continue_interrupted_run=None
    route=load_transport()
    route.NativeReader=reader_class(route.NativeReader)
    route.Controller=controller_class(route.Controller,manifest)
    # Sample frequency can change host overhead, but cannot change board inputs.
    route.interval=lambda _args,_controller,_row:0.5
    original_prepare=route.prepare
    def prepare(current):
        out,native,reader,command,plan=original_prepare(current)
        plan['controller']='fixed-board-tick-benchmark-v1'
        plan['benchmark_manifest_sha256']=digest(manifest_path)
        plan['benchmark']=manifest['benchmark']
        plan['controller_gameplay_presses']=False
        paths=[manifest_path,manifest_path.parent/'inputs.tsv',manifest_path.parent/'main_diagnostic.c',
               manifest_path.parent/'BENCH.BIN',Path(__file__),Path(__file__).with_name('benchmark.py')]
        if 'diagnostic_renderer_file' in manifest:
            paths.append(manifest_path.parent/manifest['diagnostic_renderer_file'])
        plan['input_sha256'].update({str(p.resolve()):digest(p) for p in paths})
        extra=out/'sources/phase567_perf';extra.mkdir()
        for source in (Path(__file__),Path(__file__).with_name('benchmark.py')):
            shutil.copy2(source,extra/source.name)
            plan['source_sha256'][str((extra/source.name).relative_to(out/'sources'))]=digest(source)
        shutil.copy2(manifest_path,out/'benchmark_manifest.json')
        write_json(out/'plan.json',plan)
        write_json(native/'command.json',dict(command=command,fast_forward=args.fast_forward,**plan))
        return out,native,reader,command,plan
    route.prepare=prepare
    status=route.run(args)
    if args.prepare_only:return status
    output=args.output.resolve();result=json.loads((output/'controller_result.json').read_text())
    if status:
        write_json(output/'benchmark_summary.json',dict(passed=False,scope=SCOPE,
            failure=result['failure'],measurement=manifest['benchmark']))
        return status
    captures=[json.loads(line) for line in (output/'observations.jsonl').read_text().splitlines()]
    terminal=captures[-1]
    summary=summarize(terminal,manifest)
    state=Path(terminal['file'])
    if not state.is_file() or digest(state)!=terminal['sha256']:
        raise ValueError('Final retained F5 identity differs')
    # This original exporter is read-only. The status/working_logic checks above
    # establish the joined boundary it requires before CPU/Board serialization.
    exported=route.export_board(args.elf,state,output/'final.erb')
    summary['final_erb']=dict(file='final.erb',sha256=exported['sha256'],bytes=(output/'final.erb').stat().st_size)
    summary['cpu_state']={key:exported[key] for key in ('d_regs','a_regs','pc','ppc','sr','usp','ssp')}
    summary['board_state']={key:exported[key] for key in ('scene','tail','guest_tick','board_pad','board_system','sound_count','sound_commands')}
    summary['cpu_board_export_receipt']='final.json'
    summary['export_scope']='ERB1 architectural CPU, original board/device memory; input/tick/sounds retained in receipt. SH2 state, live SCSP and prior raster history are not ERB fields.'
    summary['input_sha256']=result['input_sha256']
    summary['cpu_cache_mode_active']=result['cpu_cache_mode_active']
    summary['quit_acknowledged']=result['quit_acknowledged']
    write_json(output/'benchmark_summary.json',summary)
    print(json.dumps({key:summary[key] for key in ('passed','completed_jobs','terminal_tick','timing','final_erb')},indent=2))
    return 0


def parse_args():
    parser=argparse.ArgumentParser(description=__doc__)
    for name in ('cue','elf','output'):parser.add_argument('--'+name,type=Path,required=True)
    parser.add_argument('--manifest',type=Path,help='Defaults to CUE directory/diagnostic/manifest.json')
    parser.add_argument('--runtime',type=Path,default=ROOT.parent/'runtime_mednafen/AppDir')
    parser.add_argument('--bios',type=Path,default=ROOT.parent/'project_sources/04-mpr-17933.bin')
    parser.add_argument('--maximum-host-seconds',type=float,default=900)
    parser.add_argument('--fast-forward',type=float,default=10)
    parser.add_argument('--record-audio',action='store_true')
    parser.add_argument('--prepare-only',action='store_true')
    return parser.parse_args()


if __name__=='__main__':
    raise SystemExit(run(parse_args()))
