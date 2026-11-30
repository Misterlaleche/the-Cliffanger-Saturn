#!/usr/bin/env python3
"""Compare fresh host builds with fixed current-checkpoint state/count pins.

By default use build_profile.py's freshly compiled baseline. An explicit pair
--baseline-replay/--baseline-receipt may use native_regions/build_replay.py.
Neither mode needs a historical executable, object, or workspace directory.
"""
import argparse
import hashlib
import json
import subprocess
from pathlib import Path

HERE=Path(__file__).resolve().parent

def sha(p):return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def require(condition,message):
    if not condition:raise ValueError(message)
def exact(stream,n):
    data=bytearray()
    while len(data)<n:
        part=stream.read(n-len(data))
        if not part:raise RuntimeError(f'Truncated replay: {len(data)}/{n}')
        data.extend(part)
    return bytes(data)

def check_control(binary,receipt_path,pins):
    receipt=json.loads(receipt_path.read_text())
    require(receipt.get('format') in ('cliffanger-portable-current-host-control-v1',
                                    'edrandy-native-regions-host-build-v1'),
            'Unknown baseline build receipt format')
    require(receipt.get('passed') is True and receipt.get('originals_unchanged') is True,
            'Baseline must have a passing, source-preserving build receipt')
    require(receipt.get('trusted_install') is True and receipt.get('disabled') is False,
            'Baseline must preserve trusted publication with stage567 CPU enabled')
    require(sha(binary)==receipt.get('binary_sha256'),'Baseline binary differs from its build receipt')
    # Normalize lexically: the receipt may have been copied with a build to a
    # different machine. Current --source is verified independently below.
    recorded_root=Path(receipt['source'])
    recorded={}
    for path,value in receipt['input_sha256'].items():
        try:rel=str(Path(path).relative_to(recorded_root))
        except ValueError:continue
        recorded[rel]=value
    required={rel:value for rel,value in pins['source_files'].items()
              if Path(rel).suffix in ('.c','.h','.inc')}
    for rel,value in required.items():
        require(recorded.get(rel)==value,'Baseline source identity differs: '+rel)
    if receipt['format']=='edrandy-native-regions-host-build-v1':
        snapshot=receipt.get('snapshot_sha256',{})
        for rel,value in required.items():
            if rel.startswith('phase567/cpu/'):
                require(snapshot.get('source/'+rel)==value,'Baseline snapshot identity differs: '+rel)
    tokens=[str(token) for command in receipt.get('commands',[]) for token in command]
    require('-DER_SCALE_RESIDENT_KERNELS' in tokens and '-DER_TRANSLATE' in tokens,
            'Baseline receipt lacks the required activation flags')
    require(not any('ER567_DISABLE_CPU' in t or 'ER34_DISABLE_CPU' in t for t in tokens),
            'Baseline receipt contains a CPU-disable flag')
    return receipt

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--profile',required=True,type=Path)
    p.add_argument('--output',required=True,type=Path)
    p.add_argument('--source',type=Path,
                   help='Identical pinned source tree after relocating a build; default is its receipt source')
    p.add_argument('--baseline-replay',type=Path)
    p.add_argument('--baseline-receipt',type=Path)
    p.add_argument('--phase',type=int,choices=[5,6,7],action='append')
    a=p.parse_args();a.profile=a.profile.resolve();a.output=a.output.resolve()
    require(bool(a.baseline_replay)==bool(a.baseline_receipt),
            'Provide --baseline-replay and --baseline-receipt together')
    build_path=a.profile.parent/'build_receipt.json';build=json.loads(build_path.read_text())
    pins_path=HERE/'pins.json';pins=json.loads(pins_path.read_text())
    require(build.get('format')=='cliffanger-portable-current-host-profile-build-v1',
            'Profile was not produced by this portable builder')
    require(build.get('passed') is True and build.get('originals_unchanged') is True,
            'Profile build did not pass source-preservation checks')
    require(sha(a.profile)==build.get('binary_sha256'),'Profile binary differs from its build receipt')
    require(build.get('pins_sha256')==sha(pins_path),'Profile build uses different fixed expectations')
    require(build.get('source_file_sha256')==pins['source_files'],'Profile build source pins differ')
    source=(a.source or Path(build['source'])).resolve()
    require(not a.output.is_relative_to(source),'Keep results outside the pinned source tree')
    local_inputs={str(source/rel):value for rel,value in pins['source_files'].items()}
    for fixture in pins['phases'].values():
        local_inputs[str(source/fixture['checkpoint_path'])]=fixture['checkpoint_sha256']
    for path,value in local_inputs.items():
        require(Path(path).is_file() and sha(path)==value,'Pinned source/fixture differs: '+path)
    control=(a.baseline_replay or a.profile.parent/'baseline').resolve()
    control_receipt=(a.baseline_receipt or a.profile.parent/'baseline_receipt.json').resolve()
    baseline=check_control(control,control_receipt,pins)
    a.output.mkdir(parents=True,exist_ok=False)
    reports=[]
    for phase in a.phase or [7,5,6]:
        expected=pins['phases'][str(phase)];start=expected['start'];end=expected['end']
        out=a.output/f'f{phase}';out.mkdir()
        processes={};logs={};meta={};digests={};measured={};last={};commands={}
        try:
            for role,binary in [('current',control),('profile',a.profile)]:
                commands[role]=[str(binary),str(source/expected['checkpoint_path']),str(start),str(end),str(out/role)]
                logs[role]=(out/f'{role}.stderr').open('wb')
                processes[role]=subprocess.Popen(commands[role],cwd=source,stdout=subprocess.PIPE,stderr=logs[role])
                line=processes[role].stdout.readline()
                if not line:raise RuntimeError(f'{role} produced no schema; inspect {role}.stderr')
                meta[role]=json.loads(line);digests[role]=hashlib.sha256();measured[role]=hashlib.sha256()
            require(meta['current']==meta['profile']==pins['schema'],
                    'Full-state schema differs; the fixed expectations require the documented host ABI')
            size=sum(v for k,v in pins['schema'].items() if k!='board_ram_offset')
            mismatch=[]
            for tick in range(start+1,end+1):
                pair={role:exact(proc.stdout,size) for role,proc in processes.items()}
                for role,data in pair.items():
                    digests[role].update(data)
                    if tick>start+40:measured[role].update(data)
                    last[role]=data
                if pair['current']!=pair['profile']:
                    mismatch.append(tick)
                    if len(mismatch)<=3:
                        for role,data in pair.items():(out/f'mismatch_{tick}_{role}.state').write_bytes(data)
            exits={role:proc.wait(timeout=60) for role,proc in processes.items()}
            require(not any(proc.stdout.read() for proc in processes.values()),'Unexpected bytes after final state')
            for role,data in last.items():(out/f'{role}.final.state').write_bytes(data)
            stats=json.loads((out/'profile.summary.json').read_text())
            infos={role:json.loads((out/f'{role}.info.json').read_text()) for role in processes}
            full_hash={k:v.hexdigest() for k,v in digests.items()};measured_hash={k:v.hexdigest() for k,v in measured.items()}
            final_hash={k:sha(out/f'{k}.final.erb') for k in processes}
            final_state_hash={k:sha(out/f'{k}.final.state') for k in processes}
            tables={name:sha(out/name) for name in expected['profile_output_sha256']}
            table_mismatches=[name for name,value in tables.items() if value!=expected['profile_output_sha256'][name]]
            report={'format':'cliffanger-portable-current-residual-validation-v1',
                'checkpoint_commit':pins['checkpoint_commit'],'phase':phase,'checkpoint':expected['checkpoint'],
                'checkpoint_sha256':expected['checkpoint_sha256'],'start':start,'end':end,
                'warmup_jobs':40,'measured_jobs':600,'joined_states':640,
                'schema':pins['schema'],'frame_bytes':size,'different_frames':len(mismatch),'first_differences':mismatch[:3],
                'stream_sha256':full_hash,'measured_stream_sha256':measured_hash,'final_erb_sha256':final_hash,
                'final_state_sha256':final_state_hash,'profile_output_sha256':tables,'profile_output_mismatches':table_mismatches,
                'native_accepted_final_erb_sha256':expected['final_erb_sha256'],'commands':commands,'cwd':str(source),
                'exit_codes':exits,'run_info':infos,'counts':stats,
                'baseline_binary_sha256':sha(control),'baseline_receipt_sha256':sha(control_receipt),
                'profile_binary_sha256':sha(a.profile),'pins_sha256':sha(pins_path),
                'scope':'Fresh host builds compared to fixed current-checkpoint states and count tables; no native timing attribution.'}
            report['passed']=(not mismatch and all(v==0 for v in exits.values()) and stats['measured_jobs']==600
                and stats['first_pre_step_tick']==start+40 and stats['end_pre_step_tick_exclusive']==end
                and set(full_hash.values())=={expected['stream_sha256']}
                and set(measured_hash.values())=={expected['measured_stream_sha256']}
                and set(final_hash.values())=={expected['final_erb_sha256']}
                and set(final_state_hash.values())=={expected['final_state_sha256']}
                and not table_mismatches
                and all(v.get('overlay_active_at_end') is True and v.get('terminal_tick')==end
                        and not v.get('native_object_groups') for v in infos.values()))
            (out/'validation.json').write_text(json.dumps(report,indent=2)+'\n');reports.append(report)
            print(json.dumps({'phase':phase,'passed':report['passed'],'measured_jobs':stats['measured_jobs'],
                              'fixed_tables_matched':len(tables)-len(table_mismatches),'output':str(out)}),flush=True)
            require(report['passed'],'Profile/control differs from fixed state or count expectations')
        finally:
            for proc in processes.values():
                if proc.poll() is None:proc.terminate()
                proc.wait()
            for f in logs.values():f.close()
    originals_unchanged=all(sha(path)==value for path,value in local_inputs.items())
    summary={'format':'cliffanger-portable-profile-validation-summary-v1',
        'passed':all(r['passed'] for r in reports) and originals_unchanged,'originals_unchanged':originals_unchanged,
        'build_receipt_sha256':sha(build_path),'profile_sha256':sha(a.profile),
        'baseline_sha256':sha(control),'baseline_receipt_sha256':sha(control_receipt),
        'baseline_receipt_format':baseline['format'],'pins_sha256':sha(pins_path),
        'phases':[{'phase':r['phase'],'passed':r['passed'],'measured_jobs':600,
                   'fixed_tables_matched':len(r['profile_output_sha256'])} for r in reports]}
    (a.output/'validation_summary.json').write_text(json.dumps(summary,indent=2)+'\n')
    require(summary['passed'],'Pinned inputs changed during replay')

if __name__=='__main__':main()
