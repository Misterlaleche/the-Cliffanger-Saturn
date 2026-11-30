#!/usr/bin/env python3
"""Compare frozen R06 and a supplied host replay in bounded early/end windows.

No compilation, emulator, production edits, guest-state edits, or altered gates.
The supplied replay executable must expose the original four-argument interface
and complete joined-state stream from tools/phase567_perf/replay.c.
"""
import argparse,csv,hashlib,json,subprocess,sys,time
from pathlib import Path

HERE=Path(__file__).resolve().parent
RECOVERY=HERE.parent
BASELINE_SHA='f876cb04aef977b277231f659571b38f08b5976a632bc2d25b142ca3d15853e5'
WINDOWS=[
 ('f1_early',900,640,[1]),('f1_late',8400,640,[1]),
 ('f1_f2',11400,640,[1,2]),
 ('f2_early',12300,640,[2]),('f2_late',21900,640,[2]),
 ('f2_f3',25500,640,[2,3]),
 ('f3_early',26400,640,[3]),('f3_late',33000,640,[3]),
 ('f3_f4',35700,640,[3,4]),
 ('f4_early',36900,640,[4]),('f4_late',47100,640,[4]),
 ('f4_f5',49200,640,[4,5]),
 ('credits_middle',87712,640,[]),('credits_terminal',93000,840,[]),
]
def sha(path):return hashlib.sha256(Path(path).read_bytes()).hexdigest()
def read_exact(stream,size):
 data=bytearray()
 while len(data)<size:
  part=stream.read(size-len(data))
  if not part:raise RuntimeError(f'Truncated joined frame: {len(data)}/{size}')
  data.extend(part)
 return bytes(data)
def row_index(path):
 with path.open() as f:return {int(row['tick']):row for row in csv.DictReader(f,delimiter='\t')}
def expected_controls(tick,ending=False):
 pad,system=0xffff,0xfff7
 if not ending:
  if tick%12<6:pad&=~16
  if tick%105<5:pad&=~32
  if tick%154==0:system&=~1
  if tick%146==0:pad&=~128
 return pad,system
def read_scene(data,schema):
 offset=schema['cpu']+schema['cpu_extra']+schema['board_ram_offset']
 def word(index):return int.from_bytes(data[offset+index:offset+index+2],sys.byteorder)
 mode,selector,ordinal=word(0x100),word(0x106),word(0x11c)
 phase={8:1,12:2,16:3,20:4,0:5,4:6,24:7}.get(selector)
 active=phase if mode==8 and phase is not None and ordinal==(phase-1)*4 else 0
 return {'mode':mode,'selector':selector,'ordinal4':ordinal,'script':word(0x1e28),'ending_scene':word(0x140) if mode==0x14 and selector==24 and ordinal==28 else None,'active_phase':active}
def compare_window(base,binaries,window,out,inputs,known_states):
 name,start,length,required=window;end=start+length;late=start>50000
 fixture=base/(f'evidence/r03/route/{start:05}_'+('state' if start==87712 else 'sample')+'.erb' if late else f'phase34/evidence/route/{start:05}_sample.erb')
 if not fixture.is_file():raise FileNotFoundError(fixture)
 if not late:
  for tick in range(start+1,min(end,49617)+1):
   row=inputs[tick];assert (int(row['pad'],16),int(row['system'],16))==expected_controls(tick),(name,tick,'input mismatch')
 out.mkdir();processes={};errors={};commands={};schemas={};digests={};last={};different=[];details=[];scenes=[];phase_counts={};first_scene=None
 before={role:sha(binary) for role,binary in binaries.items()};begin=time.monotonic()
 try:
  for role,binary in binaries.items():
   command=[str(binary),str(fixture),str(start),str(end),str(out/role)];commands[role]=command
   errors[role]=(out/f'{role}.stderr').open('wb')
   processes[role]=subprocess.Popen(command,cwd=base,stdout=subprocess.PIPE,stderr=errors[role])
   schemas[role]=json.loads(processes[role].stdout.readline());digests[role]=hashlib.sha256()
  assert schemas['baseline']==schemas['candidate']
  schema=schemas['baseline'];assert schema['cpu_extra']==68
  size=sum(value for key,value in schema.items() if key!='board_ram_offset');previous=None
  for tick in range(start+1,end+1):
   states={role:read_exact(proc.stdout,size) for role,proc in processes.items()}
   for role,data in states.items():digests[role].update(data);last[role]=data
   if states['baseline']!=states['candidate']:
    different.append(tick)
    if len(different)<=3:
     offsets=[i for i,(x,y) in enumerate(zip(states['baseline'],states['candidate'])) if x!=y]
     details.append({'tick':tick,'bytes_different':len(offsets),'first_offsets':offsets[:32]})
     for role,data in states.items():(out/f'mismatch_{tick}_{role}.state').write_bytes(data)
   scene=read_scene(states['baseline'],schema)
   if first_scene is None:first_scene=scene
   if scene!=previous:scenes.append({'tick':tick,**scene});previous=scene
   phase_counts[scene['active_phase']]=phase_counts.get(scene['active_phase'],0)+1
  exits={role:proc.wait(timeout=30) for role,proc in processes.items()}
  assert not any(proc.stdout.read() for proc in processes.values()),'Unexpected stream tail'
  for role,data in last.items():(out/f'{role}.final.state').write_bytes(data)
  info_path=out/'candidate.info.json';info=json.loads(info_path.read_text()) if info_path.exists() else None
  erb_path=out/'candidate.final.erb'
  report={'format':'r06-early-complete-state-window-v1','name':name,'start':start,'end':end,'joined_frames':length,
   'required_active_phases':required,'observed_active_phase_jobs':phase_counts,'required_phases_observed':all(phase_counts.get(p,0)>0 for p in required),
   'fixture':str(fixture.relative_to(base)),'fixture_sha256':sha(fixture),'original_fixture_scene':known_states.get(start),
   'controls':'Original periodic route recipe after tick500' if not late else 'Neutral after original ending entry, matching frozen phase567 replay',
   'controls_verified_against_original_input_rows':min(end,49617)-start if not late else 0,
   'schema':schema,'frame_bytes':size,'different_frames':len(different),'first_differences':details,
   'stream_sha256':{role:digest.hexdigest() for role,digest in digests.items()},'final_state_sha256':{role:hashlib.sha256(data).hexdigest() for role,data in last.items()},
   'scene_changes':scenes,'first_scene':first_scene,'final_scene':read_scene(last['baseline'],schema),
   'exit_codes':exits,'commands':commands,'cwd':str(base),'binary_sha256':before,'binaries_unchanged':all(sha(binary)==before[role] for role,binary in binaries.items()),
   'candidate_run_info':info,'candidate_final_erb_sha256':sha(erb_path) if erb_path.exists() else None,
   'host_observer_elapsed_seconds':time.monotonic()-begin,
   'scope':'Complete CPU/raw fault/Board/device/dirty/raster host-state comparison. Independent checkpoint window; not a continuous campaign, resident menu, rendering/audio proof, or Saturn performance measurement.'}
  report['passed']=not different and all(code==0 for code in exits.values()) and report['binaries_unchanged'] and report['required_phases_observed'] and (info is None or info['overlay_active_at_end'] and info['terminal_tick']==end)
  (out/'validation.json').write_text(json.dumps(report,indent=2)+'\n')
  return report
 finally:
  for proc in processes.values():
   if proc.poll() is None:proc.terminate()
   proc.wait()
  for f in errors.values():f.close()
def main():
 p=argparse.ArgumentParser();p.add_argument('--base',type=Path,default=RECOVERY/'r06_base');p.add_argument('--baseline',type=Path,default=RECOVERY/'generic_profile/baseline')
 p.add_argument('--candidate',type=Path,default=RECOVERY/'combined_host/kernels_exact/host/candidate/replay');p.add_argument('--candidate-receipt',type=Path)
 p.add_argument('--label',required=True);p.add_argument('--output',type=Path);a=p.parse_args()
 base=a.base.resolve();binaries={'baseline':a.baseline.resolve(),'candidate':a.candidate.resolve()}
 assert sha(binaries['baseline'])==BASELINE_SHA,'Original baseline identity changed'
 if a.candidate_receipt:
  receipt=json.loads(a.candidate_receipt.read_text());assert sha(binaries['candidate'])==receipt['binary_sha256']
 out=a.output.resolve() if a.output else HERE/'runs'/a.label;out.mkdir(parents=True,exist_ok=False)
 inputs=row_index(base/'phase34/evidence/route/inputs.tsv');known=row_index(base/'phase34/evidence/route/states.tsv')
 pins={str(path):sha(path) for path in [binaries['baseline'],binaries['candidate'],base/'project/cd/PROGRAM.BIN',base/'phase34/evidence/route/inputs.tsv',base/'phase34/evidence/route/states.tsv',Path(__file__)]}
 plan={'format':'r06-early-regression-plan-v1','base_commit':'9d0293255f759e2ef538429827c405714d16f093','label':a.label,
  'binary_sha256':{role:sha(path) for role,path in binaries.items()},'pins':pins,'windows':[{'name':name,'start':start,'end':start+length,'frames':length,'required_active_phases':required} for name,start,length,required in WINDOWS],
  'planned_joined_frames_per_binary':sum(row[2] for row in WINDOWS),'compiled':False,'native_or_emulator_execution':False}
 (out/'plan.json').write_text(json.dumps(plan,indent=2)+'\n');reports=[]
 for window in WINDOWS:
  report=compare_window(base,binaries,window,out/window[0],inputs,known);reports.append(report)
  print(json.dumps({k:report[k] for k in ['name','passed','different_frames','observed_active_phase_jobs','final_scene']}),flush=True)
 original_hashes=json.loads((RECOVERY/'generic_profile/original_source_sha256.json').read_text());originals_unchanged=all(sha(base/path)==value for path,value in original_hashes.items())
 summary={'format':'r06-early-regression-summary-v1','label':a.label,'base_commit':plan['base_commit'],'passed':all(r['passed'] for r in reports) and originals_unchanged,
  'binary_sha256':plan['binary_sha256'],'windows':len(reports),'joined_frames_compared':sum(r['joined_frames'] for r in reports),'different_frames':sum(r['different_frames'] for r in reports),
  'reports':[{k:r[k] for k in ['name','start','end','passed','different_frames','observed_active_phase_jobs','candidate_final_erb_sha256']} for r in reports],
  'originals_unchanged':originals_unchanged,'originals_hashed':len(original_hashes),'pins_unchanged':all(sha(Path(path))==value for path,value in pins.items()),
  'main_menu_cycle_covered':False,'continuous_campaign_covered':False,'native_performance_claim':False}
 (out/'summary.json').write_text(json.dumps(summary,indent=2)+'\n');print(json.dumps({k:v for k,v in summary.items() if k!='reports'}),flush=True)
 return 0 if summary['passed'] and summary['pins_unchanged'] else 1
if __name__=='__main__':raise SystemExit(main())
