#!/usr/bin/env python3
"""Pinned read-only compact decoder oracle for the isolated geometry prototype."""
import argparse,hashlib,json,os,re,subprocess
from pathlib import Path
HERE=Path(__file__).resolve().parent
SOURCE=Path('/dev/shm/cliffanger_r08_8193/r07_source')
CONTROL=Path('/workspace/scratch/5ff592c17efa/performance_recovery/work')
ROM_SHA='899cda0a02f78a2adca384162d868a86c0523e904f99f68b64bcdab308538ffe'
DECODER_SHA='72c2c28092728e049f242e4afbcdf1065b048fa723cbb7eeaf9d1f42cf3b4ca1'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def absolute_includes(text,parent):
 return re.sub(r'#include "([^"]+)"',lambda m:'#include "'+str((parent/m[1]).resolve())+'"',text)
def dependencies(roots):
 found=set()
 def visit(p):
  p=p.resolve()
  if p in found:return
  found.add(p)
  for name in re.findall(r'^\s*#include "([^"]+)"',p.read_text(),re.M):
   q=(p.parent/name).resolve()
   if q.is_file():visit(q)
 for p in roots:visit(p)
 return {str(p):sha(p) for p in sorted(found)}
def main():
 p=argparse.ArgumentParser();p.add_argument('--label',required=True);p.add_argument('--mode',choices=['smoke','essentials','boundaries'],default='essentials')
 p.add_argument('--mutant',choices=['empty','debt','flags','order','raw_fault'])
 p.add_argument('--source',type=Path,default=SOURCE)
 p.add_argument('--control-source',type=Path,default=CONTROL)
 a=p.parse_args();source=a.source.resolve();control=a.control_source.resolve()
 out=HERE/a.label;out.mkdir(exist_ok=True)
 fast=control/'phase567/cpu/er_local_fast.inc';board=control/'phase567/cpu/er_native_board.inc'
 logic=source/'project/logic';core=sorted((logic/'core/src/m68k').glob('*.c'))
 original=fast.read_text();start=original.index('static __attribute__((always_inline)) inline int er09_instruction(');end=original.index('\n}\n',start)+3
 assert hashlib.sha256(original[start:end].encode()).hexdigest()==DECODER_SHA
 rom=source/'project/cd/PROGRAM.BIN';assert sha(rom)==ROM_SHA
 tracked=dependencies([fast,board,logic/'board.h',*core]);tracked[str(rom)]=ROM_SHA
 needle='#define ER09_FETCH16(a) ER09_R2(a)';assert original.count(needle)==1
 adapted=original.replace(needle,'#define ER09_FETCH16(a) fr2(a)')
 (out/'oracle_fast.inc').write_text(absolute_includes(adapted,fast.parent))
 board_text=board.read_text().replace('#include "er_local_fast.inc"','#include "'+str(out/'oracle_fast.inc')+'"')
 (out/'oracle_board.inc').write_text(absolute_includes(board_text,board.parent))
 # Only add the proposed private-gated hook to a second copy of the exact
 # original bounded run. Its readiness, legacy priorities and tail stay literal.
 run=original[original.index('static __attribute__((noinline,optimize("Os"))) int er09_run('):]
 run=run[:run.rindex('\n#endif')]
 run=run.replace('int er09_run(', 'int geometry_run(',1)
 hook='''#ifndef ER567_DISABLE_CPU
  if(pc-0x2902u<0x618u && er_scale_resident_enabled() && er_native_geometry(pc))goto geometry_retired;
#endif
'''
 assert run.count(' do{\n')==1;run=run.replace(' do{\n',' do{\n'+hook,1)
 needle='  progressed=1;pc=cpu.pc;\n  /* Preserve every original execution boundary.'
 assert run.count(needle)==1;run=run.replace(needle,'geometry_retired:\n'+needle,1)
 (out/'integrated_run.inc').write_text(run+'\n')
 header=(HERE/'er_native_geometry.inc').read_text()
 if a.mutant=='empty':header='static int er_native_geometry(unsigned pc){(void)pc;return 0;}\n'
 elif a.mutant:
  mutations={
   'debt':('COMMIT(base+0x46,212,','COMMIT(base+0x46,213,'),
   'flags':('sr=fnz2(sr,GW(3));\n   COMMIT(base+0x46','sr=fnz2(sr,GW(3))^16u;\n   COMMIT(base+0x46'),
   'order':('{eng_aw2(words,actor,o,v>>16);eng_aw2(words,actor,o+2,v);}','{eng_aw2(words,actor,o+2,v);eng_aw2(words,actor,o,v>>16);}'),
   'raw_fault':('if(pindex==5)er09_sync_fault(0x2f0c,0x1833);','if(0)er09_sync_fault(0x2f0c,0x1833);')}
  old,new=mutations[a.mutant];assert header.count(old)==1;header=header.replace(old,new)
 (out/'er_native_geometry.inc').write_text(header)
 (out/'oracle.c').write_bytes((HERE/'oracle.c').read_bytes())
 inputs={name:sha(out/name) for name in ('er_native_geometry.inc','oracle.c','oracle_fast.inc','oracle_board.inc','integrated_run.inc')}
 (out/'inputs.json').write_text(json.dumps({'original_inputs':tracked,'copied_inputs':inputs,'decoder_sha256':DECODER_SHA,'rom_sha256':ROM_SHA},indent=2)+'\n')
 command=['cc','-O2','-std=gnu99','-DER_TRANSLATE','-DER34_DISABLE_CPU','-DER13_OVERLAY_HOST_TEST','-DER_SCALE_RESIDENT_KERNELS','-I'+str(out),'-I'+str(logic),'-I'+str(logic/'core/include'),str(out/'oracle.c'),*map(str,core),'-o',str(out/'oracle')]
 env=dict(os.environ);env['TMPDIR']=str(out)
 c=subprocess.run(command,cwd=source,env=env,text=True,capture_output=True);(out/'compile.log').write_text(c.stdout+c.stderr)
 if c.returncode:print(c.stderr);return c.returncode
 run=[str(out/'oracle'),a.mode];r=subprocess.run(run,cwd=source,env=env,text=True,capture_output=True)
 (out/'stdout.log').write_text(r.stdout);(out/'stderr.log').write_text(r.stderr)
 receipt={'format':'r08-geometry-pinned-host-oracle-v1','compile_command':command,'run':run,'cwd':str(source),'control_source':str(control),'returncode':r.returncode,'stdout':r.stdout,'stderr':r.stderr,'source_unchanged':tracked=={name:sha(Path(name)) for name in tracked},'copied_inputs_unchanged':inputs=={name:sha(out/name) for name in inputs},'inputs_manifest_sha256':sha(out/'inputs.json'),'inputs':inputs,'decoder_sha256':DECODER_SHA,'rom_sha256':ROM_SHA,'mutant':a.mutant,'header_sha256':inputs['er_native_geometry.inc'],'oracle_sha256':inputs['oracle.c'],'runner_sha256':sha(Path(__file__)),'native_timing_claim':False}
 (out/'receipt.json').write_text(json.dumps(receipt,indent=2)+'\n')
 print(json.dumps({k:receipt[k] for k in ('returncode','stdout','stderr','source_unchanged','copied_inputs_unchanged','mutant','header_sha256','oracle_sha256')},indent=2));return r.returncode
if __name__=='__main__':raise SystemExit(main())
