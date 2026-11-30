#!/usr/bin/env python3
"""Build a focused, pinned host oracle without changing either source tree."""
import argparse,hashlib,json,re,subprocess
from pathlib import Path

HERE=Path(__file__).resolve().parent
ROM_SHA256='899cda0a02f78a2adca384162d868a86c0523e904f99f68b64bcdab308538ffe'
DECODER_SHA256='72c2c28092728e049f242e4afbcdf1065b048fa723cbb7eeaf9d1f42cf3b4ca1'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def absolute_includes(text,parent):
 return re.sub(r'#include "([^"]+)"',lambda m:'#include "'+str((parent/m[1]).resolve())+'"',text)
def source_manifest(roots):
 files=set()
 def visit(path):
  path=path.resolve()
  if path in files:return
  assert path.is_file(),f'missing source dependency: {path}'
  files.add(path)
  for name in re.findall(r'^\s*#include "([^"]+)"',path.read_text(),re.M):
   candidate=(path.parent/name).resolve()
   # Sources use local quoted headers, except generated harness includes.
   if candidate.is_file():visit(candidate)
 for path in roots:visit(path)
 return {str(path):sha(path) for path in sorted(files)}
def main():
 p=argparse.ArgumentParser()
 p.add_argument('--source',type=Path,required=True,help='tree providing core headers, C sources and World-v3 ROM')
 p.add_argument('--control-source','--original',type=Path,help='tree providing the pinned original decoder/board; defaults to --source')
 p.add_argument('--candidate',type=Path,default=HERE/'er_native_objects.inc')
 p.add_argument('--label',default='current');p.add_argument('--smoke',action='store_true');p.add_argument('--directed',action='store_true');p.add_argument('--boundaries',action='store_true');p.add_argument('--mutant',choices=['flags','debt','order']);a=p.parse_args()
 source=a.source.resolve();control=(a.control_source or source).resolve()
 out=HERE/a.label;out.mkdir(exist_ok=True)
 fast=control/'phase567/cpu/er_local_fast.inc';board=control/'phase567/cpu/er_native_board.inc'
 logic=source/'project/logic';core=sorted((logic/'core/src/m68k').glob('*.c'))
 original=fast.read_text();start=original.index('static __attribute__((always_inline)) inline int er09_instruction(');end=original.index('\n}\n',start)+3
 decoder_sha256=hashlib.sha256(original[start:end].encode()).hexdigest()
 assert decoder_sha256==DECODER_SHA256,'reference decoder does not match the independent original'
 rom=source/'project/cd/PROGRAM.BIN';assert sha(rom)==ROM_SHA256,'wrong World-v3 ROM'
 originals=source_manifest([fast,board,logic/'board.h',*core])
 originals[str(rom)]=ROM_SHA256
 # The only test adaptation separates real opcode fetches from data events.
 text=original;needle='#define ER09_FETCH16(a) ER09_R2(a)';assert text.count(needle)==1
 text=text.replace(needle,'#define ER09_FETCH16(a) fr2(a)')
 (out/'oracle_fast.inc').write_text(absolute_includes(text,fast.parent))
 text=board.read_text().replace('#include "er_local_fast.inc"','#include "'+str(out/'oracle_fast.inc')+'"')
 (out/'oracle_board.inc').write_text(absolute_includes(text,board.parent))
 header=a.candidate.read_text()
 mutations={
  'flags':('sr=fnz2(sr,vv);','sr=fnz2(sr,vv)^16u;'),
  'debt':('COMMIT(0x6092c,164,','COMMIT(0x6092c,165,'),
  'order':('{eno_w2(a,v>>16);eno_w2(a+2,v);}','{eno_w2(a+2,v);eno_w2(a,v>>16);}')}
 if 'eno_aw4(' in header:
  mutations['order']=('{eno_aw2(words,actor,offset,v>>16);eno_aw2(words,actor,offset+2,v);}',
   '{eno_aw2(words,actor,offset+2,v);eno_aw2(words,actor,offset,v>>16);}')
 if a.mutant:
  old,new=mutations[a.mutant];assert header.count(old)==1;header=header.replace(old,new)
 (out/'er_native_objects.inc').write_text(header)
 (out/'oracle.c').write_text((HERE/'oracle.c').read_text())
 inputs={name:sha(out/name) for name in ['er_native_objects.inc','oracle.c','oracle_fast.inc','oracle_board.inc']}
 (out/'inputs.json').write_text(json.dumps({'original_inputs':originals,'copied_inputs':inputs,'decoder_sha256':decoder_sha256,'rom_sha256':ROM_SHA256},indent=2)+'\n')
 command=['cc','-O2','-std=gnu99','-DER_TRANSLATE','-DER34_DISABLE_CPU','-I'+str(out),'-I'+str(HERE),'-I'+str(logic),'-I'+str(logic/'core/include'),str(out/'oracle.c'),*map(str,core),'-o',str(out/'oracle')]
 c=subprocess.run(command,cwd=source,text=True,capture_output=True);(out/'compile.log').write_text(c.stdout+c.stderr)
 if c.returncode:print(c.stderr);return c.returncode
 run=[str(out/'oracle')]+(['smoke'] if a.smoke else ['boundaries'] if a.boundaries else ['directed'] if a.directed else [])
 r=subprocess.run(run,cwd=source,text=True,capture_output=True)
 (out/'stdout.log').write_text(r.stdout);(out/'stderr.log').write_text(r.stderr)
 receipt={'command':command,'run':run,'cwd':str(source),'control_source':str(control),'returncode':r.returncode,'stdout':r.stdout,'stderr':r.stderr,'source_unchanged':originals=={p:sha(Path(p)) for p in originals},'input_unchanged':inputs=={name:sha(out/name) for name in inputs},'inputs_manifest_sha256':sha(out/'inputs.json'),'inputs':inputs,'decoder_sha256':decoder_sha256,'rom_sha256':ROM_SHA256,'mutant':a.mutant,'header_sha256':inputs['er_native_objects.inc'],'oracle_sha256':inputs['oracle.c']}
 (out/'receipt.json').write_text(json.dumps(receipt,indent=2)+'\n')
 print(json.dumps(receipt,indent=2));return r.returncode
if __name__=='__main__':raise SystemExit(main())
