#!/usr/bin/env python3
"""Portable exhaustive membership/lookup-safety test; never changes the kernel."""
import argparse,hashlib,json,re,subprocess
from pathlib import Path

HERE=Path(__file__).resolve().parent
KERNEL_SHA256='79b6f2e3c352906a31982d231413d5c5574b825a4dcd7f2a2d1e9d230889a852'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
 p=argparse.ArgumentParser()
 p.add_argument('--candidate',type=Path,default=HERE/'er_native_object_heads.inc')
 p.add_argument('--kernel',type=Path,default=HERE/'er_native_objects_actor_words.inc')
 p.add_argument('--label',default='heads_current')
 p.add_argument('--mutant',choices=['missing','extra'])
 a=p.parse_args();kernel=a.kernel.resolve();assert sha(kernel)==KERNEL_SHA256
 out=HERE/a.label;out.mkdir(exist_ok=True)
 header=a.candidate.read_text()
 if a.mutant:
  pattern=r'(er_native_object_head_bits\[137\]\s*=\s*\{)(.*?)(\};)'
  m=re.search(pattern,header,re.S);assert m,'table initializer not found'
  tokens=list(re.finditer(r'0x[0-9a-fA-F]{2}(?![0-9a-fA-F])',m[2]));assert len(tokens)==137
  pc=0x6090a if a.mutant=='missing' else 0x60512
  index=(pc-0x60510)>>4;mask=1<<((pc>>1)&7);token=tokens[index]
  old=int(token[0],16);new=old&~mask if a.mutant=='missing' else old|mask;assert old!=new
  table=m[2][:token.start()]+f'0x{new:02x}'+m[2][token.end():]
  header=header[:m.start(2)]+table+header[m.end(2):]
 (out/'er_native_object_heads.inc').write_text(header)
 (out/'heads_oracle.c').write_text((HERE/'heads_oracle.c').read_text())
 inputs={name:sha(out/name) for name in ['er_native_object_heads.inc','heads_oracle.c']}
 manifest={'kernel':str(kernel),'kernel_sha256':KERNEL_SHA256,'copied_inputs':inputs,'runner_sha256':sha(Path(__file__)),'mutant':a.mutant}
 (out/'inputs.json').write_text(json.dumps(manifest,indent=2)+'\n')
 command=['cc','-O2','-std=c11','-Wall','-Wextra','-I'+str(out),str(out/'heads_oracle.c'),'-o',str(out/'heads_oracle')]
 c=subprocess.run(command,text=True,capture_output=True);(out/'compile.log').write_text(c.stdout+c.stderr)
 if c.returncode:print(c.stderr);return c.returncode
 run=[str(out/'heads_oracle')];r=subprocess.run(run,text=True,capture_output=True)
 (out/'stdout.log').write_text(r.stdout);(out/'stderr.log').write_text(r.stderr)
 receipt={'command':command,'run':run,'returncode':r.returncode,'stdout':r.stdout,'stderr':r.stderr,'kernel_unchanged':sha(kernel)==KERNEL_SHA256,'copied_inputs_unchanged':inputs=={name:sha(out/name) for name in inputs},'manifest_sha256':sha(out/'inputs.json'),**manifest}
 (out/'receipt.json').write_text(json.dumps(receipt,indent=2)+'\n')
 print(json.dumps(receipt,indent=2));return r.returncode
if __name__=='__main__':raise SystemExit(main())
