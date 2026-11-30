#!/usr/bin/env python3
"""Record isolated extra-input oracle runs; host timing is not a result."""
import argparse,hashlib,json,subprocess
from pathlib import Path
def sha(p):return hashlib.sha256(Path(p).read_bytes()).hexdigest()
p=argparse.ArgumentParser();p.add_argument('mode',choices=['fuzz','angles','stacks']);p.add_argument('--build',default='bounds_v2');a=p.parse_args()
root=Path(__file__).resolve().parent;build=root/a.build
baseline=json.loads((build/'receipt.json').read_text());manifest=json.loads((build/'inputs.json').read_text())
exe=build/'oracle';command=[str(exe),a.mode]
before=sha(exe);r=subprocess.run(command,cwd=baseline['cwd'],capture_output=True,text=True)
out=root/(a.build+'_'+a.mode);out.mkdir(exist_ok=True)
(out/'stdout.log').write_text(r.stdout);(out/'stderr.log').write_text(r.stderr)
receipt={'command':command,'cwd':baseline['cwd'],'returncode':r.returncode,'stdout':r.stdout,'stderr':r.stderr,'executable_sha256':before,'executable_unchanged':before==sha(exe),'compiled_header_sha256':baseline['header_sha256'],'decoder_sha256':baseline['decoder_sha256'],'rom_sha256':baseline['rom_sha256'],'source_unchanged':manifest['original_inputs']=={n:sha(n) for n in manifest['original_inputs']},'compiled_input_unchanged':manifest['copied_inputs']=={n:sha(build/n) for n in manifest['copied_inputs']},'scope':'Additional entry-state tests against the pinned original decoder, CPU/Board/all ordered data access checks unchanged. No Saturn performance claim.'}
(out/'receipt.json').write_text(json.dumps(receipt,indent=2)+'\n');print(json.dumps(receipt,indent=2));raise SystemExit(r.returncode)
