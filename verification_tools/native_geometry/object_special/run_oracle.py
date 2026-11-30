#!/usr/bin/env python3
"""Pinned, portable R08 special-object oracle; all generated files stay in --out."""
import argparse, hashlib, json, re, subprocess
from pathlib import Path
HERE=Path(__file__).resolve().parent
ROM_SHA256='899cda0a02f78a2adca384162d868a86c0523e904f99f68b64bcdab308538ffe'
DECODER_SHA256='72c2c28092728e049f242e4afbcdf1065b048fa723cbb7eeaf9d1f42cf3b4ca1'
R07_GATE_SHA256='28eb8d8972d288370e2e34a9a394a1696c2919dfeb618a58442f33cb68139ba4'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def absolute_includes(text,parent):
 return re.sub(r'#include "([^"]+)"',lambda m:'#include "'+(str((parent/m[1]).resolve()) if (parent/m[1]).is_file() else m[1])+'"',text)
def source_manifest(roots):
 files=set()
 def visit(path):
  path=path.resolve()
  if path in files:return
  assert path.is_file(),f'missing dependency: {path}'
  files.add(path)
  for name in re.findall(r'^\s*#include "([^"]+)"',path.read_text(),re.M):
   candidate=(path.parent/name).resolve()
   if candidate.is_file():visit(candidate)
 for path in roots:visit(path)
 return {str(path):sha(path) for path in sorted(files)}
def main():
 p=argparse.ArgumentParser()
 p.add_argument('--source',type=Path,required=True)
 p.add_argument('--control-source',type=Path,required=True)
 p.add_argument('--gate-source',type=Path)
 p.add_argument('--candidate',type=Path,default=HERE/'er_native_objects.inc')
 p.add_argument('--out',type=Path)
 p.add_argument('--label',default='current')
 p.add_argument('--mode',choices=['smoke','costs','directed','boundaries','run','full'],default='full')
 p.add_argument('--mutant',choices=['flags','debt','order','fault','admission'])
 a=p.parse_args()
 source=a.source.resolve();control=a.control_source.resolve();gate=(a.gate_source or source).resolve()
 out=(a.out or HERE/a.label).resolve();out.mkdir(parents=True,exist_ok=True)
 fast=control/'phase567/cpu/er_local_fast.inc';board=control/'phase567/cpu/er_native_board.inc'
 gatefast=gate/'phase567/cpu/er_local_fast.inc';context=gate/'phase567/cpu/er_scale_overlay_context.inc'
 assert sha(gatefast)==R07_GATE_SHA256,'gate source is not frozen R07'
 logic=source/'project/logic';core=sorted((logic/'core/src/m68k').glob('*.c'))
 original=fast.read_text();start=original.index('static __attribute__((always_inline)) inline int er09_instruction(');end=original.index('\n}\n',start)+3
 decoder_sha256=hashlib.sha256(original[start:end].encode()).hexdigest()
 assert decoder_sha256==DECODER_SHA256,'reference decoder changed'
 rom=source/'project/cd/PROGRAM.BIN';assert sha(rom)==ROM_SHA256,'wrong World-v3 ROM'
 originals=source_manifest([fast,board,context,logic/'board.h',logic/'overlay_api.h',*core]);originals[str(rom)]=ROM_SHA256
 # Only the literal run function is taken from gatefast; its native-header include
 # is outside that function and is not a compilation dependency of this oracle.
 originals[str(gatefast)]=sha(gatefast)
 text=original;needle='#define ER09_FETCH16(a) ER09_R2(a)';assert text.count(needle)==1
 text=text.replace(needle,'#define ER09_FETCH16(a) fr2(a)')
 (out/'oracle_fast.inc').write_text(absolute_includes(text,fast.parent))
 text=board.read_text().replace('#include "er_local_fast.inc"','#include "'+str(out/'oracle_fast.inc')+'"')
 (out/'oracle_board.inc').write_text(absolute_includes(text,board.parent))
 (out/'oracle_context.inc').write_text(absolute_includes(context.read_text(),context.parent))
 gate_text=gatefast.read_text();start=gate_text.index('static __attribute__((noinline,optimize("Os"))) int er09_run(');end=gate_text.index('\n}\n',start)+3
 run=gate_text[start:end].replace('int er09_run(','int special_candidate_run(',1)
 (out/'oracle_run.inc').write_text(run)
 header=a.candidate.read_text()
 mutations={
 'flags':('sr=(sr&~4u)|((ND(1)&0x80u)?0:4);','sr=(sr&~4u)|((ND(1)&0x80u)?0:4);sr^=16u;'),
 'debt':('COMMIT(ND(1)&0x80u?0x6065c:0x60678,ND(1)&0x80u?88:90,','COMMIT(ND(1)&0x80u?0x6065c:0x60678,ND(1)&0x80u?89:91,'),
 'order':('v=eno_r4(NA(0)+ND(0));eno_aw4(actor_words,actor,0xc,v);','v=eno_r4(NA(0)+ND(0));eno_aw2(actor_words,actor,0xe,v);eno_aw2(actor_words,actor,0xc,v>>16);'),
 'fault':('if(progress){cpu.pc=pc;','if(progress){er09_sync_fault(last,op);cpu.pc=pc;'),
 'admission':('NEED(80);i=actor_words[0x24/2]', 'NEED(79);i=actor_words[0x24/2]')}
 if a.mutant:
  old,new=mutations[a.mutant];assert header.count(old)==1,(a.mutant,header.count(old));header=header.replace(old,new)
 (out/'er_native_objects.inc').write_text(header)
 (out/'oracle.c').write_text((HERE/'oracle.c').read_text())
 names=['er_native_objects.inc','oracle.c','oracle_fast.inc','oracle_board.inc','oracle_context.inc','oracle_run.inc']
 inputs={name:sha(out/name) for name in names}
 (out/'inputs.json').write_text(json.dumps({'original_inputs':originals,'copied_inputs':inputs,'decoder_sha256':decoder_sha256,'rom_sha256':ROM_SHA256,'r07_gate_sha256':R07_GATE_SHA256,'driver_sha256':sha(Path(__file__))},indent=2)+'\n')
 command=['cc','-O2','-std=gnu99','-DER_TRANSLATE','-DER34_DISABLE_CPU','-DER_SCALE_RESIDENT_KERNELS','-I'+str(out),'-I'+str(HERE),'-I'+str(logic),'-I'+str(logic/'core/include'),str(out/'oracle.c'),*map(str,core),'-o',str(out/'oracle')]
 c=subprocess.run(command,cwd=source,text=True,capture_output=True)
 (out/'compile.stdout.log').write_text(c.stdout);(out/'compile.stderr.log').write_text(c.stderr)
 run=[str(out/'oracle'),a.mode]
 if c.returncode:r=c
 else:r=subprocess.run(run,cwd=source,text=True,capture_output=True)
 (out/'stdout.log').write_text(r.stdout);(out/'stderr.log').write_text(r.stderr)
 receipt={'command':command,'run':run,'cwd':str(source),'control_source':str(control),'gate_source':str(gate),'compile_returncode':c.returncode,'returncode':r.returncode,'stdout':r.stdout,'stderr':r.stderr,'source_unchanged':originals=={p:sha(Path(p)) for p in originals},'input_unchanged':inputs=={name:sha(out/name) for name in inputs},'inputs_manifest_sha256':sha(out/'inputs.json'),'inputs':inputs,'decoder_sha256':decoder_sha256,'rom_sha256':ROM_SHA256,'mutant':a.mutant,'header_sha256':inputs['er_native_objects.inc'],'oracle_sha256':inputs['oracle.c']}
 (out/'receipt.json').write_text(json.dumps(receipt,indent=2)+'\n')
 print(json.dumps(receipt,indent=2));return r.returncode
if __name__=='__main__':raise SystemExit(main())
