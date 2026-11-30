#!/usr/bin/env python3
"""Compare the original portable intro, including credit/start, through F1."""
import argparse,hashlib,json,subprocess
from pathlib import Path
from run_windows import RECOVERY,HERE,sha,read_exact,read_scene,row_index

def intro_controls(t):
 pad,system=0xffff,0xfff7
 if 90<=t<96:system&=~1
 if 150<=t<156:pad&=~128
 if t>165:
  if t%12<6:pad&=~16
  if t>500 and t%105<5:pad&=~32
  if t>430:
   if t%154==0:system&=~1
   if t%146==0:pad&=~128
 return pad,system
def main():
 p=argparse.ArgumentParser();p.add_argument('--label',required=True);p.add_argument('--base',type=Path,default=RECOVERY/'r06_base');a=p.parse_args()
 base=a.base.resolve();root=HERE/'boot'/a.label;out=root/'validation';out.mkdir(exist_ok=False)
 start,end=85,725;fixture=base/'project/cd/BOOT.BIN';assert sha(fixture)=='b967533d0c521f20997d6b9fd1c220b0650d5b3e25811aa3bcd713e2ce889da3'
 original_inputs=row_index(base/'phase34/evidence/route/inputs.tsv')
 for tick in range(start+1,end+1):
  row=original_inputs[tick];assert intro_controls(tick)==(int(row['pad'],16),int(row['system'],16)),tick
 inputs_text='tick\tpad\tsystem\n'+''.join(f'{tick}\t{intro_controls(tick)[0]:04x}\t{intro_controls(tick)[1]:04x}\n' for tick in range(start+1,end+1))
 (out/'inputs.tsv').write_text(inputs_text)
 binaries={role:root/role/'replay' for role in ('baseline','candidate')};pins={role:sha(path) for role,path in binaries.items()}
 for role in binaries:assert pins[role]==json.loads((root/role/'build_receipt.json').read_text())['binary_sha256']
 processes={};errors={};schemas={};digests={};last={};different=[];scenes=[];phase_counts={};commands={}
 try:
  for role,binary in binaries.items():
   command=[str(binary),str(fixture),str(start),str(end),str(out/role)];commands[role]=command
   errors[role]=(out/f'{role}.stderr').open('wb');processes[role]=subprocess.Popen(command,cwd=base,stdout=subprocess.PIPE,stderr=errors[role])
   schemas[role]=json.loads(processes[role].stdout.readline());digests[role]=hashlib.sha256()
  assert schemas['baseline']==schemas['candidate'];schema=schemas['baseline'];assert schema['cpu_extra']==68
  size=sum(value for key,value in schema.items() if key!='board_ram_offset');previous=None
  for tick in range(start+1,end+1):
   states={role:read_exact(proc.stdout,size) for role,proc in processes.items()}
   for role,data in states.items():digests[role].update(data);last[role]=data
   if states['baseline']!=states['candidate']:
    different.append(tick)
    if len(different)<=3:
     for role,data in states.items():(out/f'mismatch_{tick}_{role}.state').write_bytes(data)
   scene=read_scene(states['baseline'],schema)
   if scene!=previous:scenes.append({'tick':tick,**scene});previous=scene
   phase_counts[scene['active_phase']]=phase_counts.get(scene['active_phase'],0)+1
  exits={role:proc.wait(timeout=30) for role,proc in processes.items()};assert not any(proc.stdout.read() for proc in processes.values())
  for role,data in last.items():(out/f'{role}.final.state').write_bytes(data)
  infos={role:json.loads((out/f'{role}.info.json').read_text()) for role in binaries};erbs={role:sha(out/f'{role}.final.erb') for role in binaries}
  report={'format':'r06-original-intro-exact-state-v1','label':a.label,'start':start,'end':end,'joined_frames_compared':end-start,'different_frames':len(different),'first_differences':different[:3],
   'fixture':str(fixture),'fixture_sha256':sha(fixture),'inputs_sha256':sha(out/'inputs.tsv'),'original_input_rows_verified':end-start,'input_source_sha256':sha(base/'phase34/evidence/route/inputs.tsv'),
   'binary_sha256':pins,'binaries_unchanged':all(sha(path)==pins[role] for role,path in binaries.items()),'commands':commands,'cwd':str(base),
   'schema':schema,'frame_bytes':size,'stream_sha256':{role:d.hexdigest() for role,d in digests.items()},'final_state_sha256':{role:hashlib.sha256(data).hexdigest() for role,data in last.items()},
   'final_erb_sha256':erbs,'exit_codes':exits,'run_info':infos,'scene_changes':scenes,'active_phase_jobs':phase_counts,
   'scope':'Portable BOOT.BIN checkpoint and original logic intro inputs only. Complete joined CPU/raw-fault/Board/device/dirty/raster state. Does not execute cold native boot, resident TITLE/SELECT/STARTING, or a continuous campaign.'}
  report['passed']=not different and all(code==0 for code in exits.values()) and len(set(erbs.values()))==1 and report['binaries_unchanged'] and phase_counts.get(1,0)>=300 and all(info['overlay_active_at_end'] and info['terminal_tick']==end for info in infos.values())
  (out/'validation.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({key:value for key,value in report.items() if key not in ('schema','commands','scene_changes')}),flush=True)
  return 0 if report['passed'] else 1
 finally:
  for proc in processes.values():
   if proc.poll() is None:proc.terminate()
   proc.wait()
  for f in errors.values():f.close()
if __name__=='__main__':raise SystemExit(main())
