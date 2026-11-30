#!/usr/bin/env python3
"""Run another mode against an already built immutable oracle and record exact inputs."""
import argparse,hashlib,json,subprocess
from pathlib import Path
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
p=argparse.ArgumentParser();p.add_argument('--build',type=Path,required=True);p.add_argument('--out',type=Path,required=True);p.add_argument('--mode',required=True);a=p.parse_args()
b=a.build.resolve();out=a.out.resolve();out.mkdir(parents=True,exist_ok=True)
r=json.loads((b/'receipt.json').read_text());assert r['compile_returncode']==0
inputs={name:sha(b/name) for name in r['inputs']};assert inputs==r['inputs']
originals=json.loads((b/'inputs.json').read_text())['original_inputs'];assert originals=={path:sha(Path(path)) for path in originals}
command=[str(b/'oracle'),a.mode];binary_sha=sha(b/'oracle')
z=subprocess.run(command,cwd=r['cwd'],text=True,capture_output=True)
(out/'stdout.log').write_text(z.stdout);(out/'stderr.log').write_text(z.stderr)
receipt={'build_receipt':str(b/'receipt.json'),'build_receipt_sha256':sha(b/'receipt.json'),'build_binary_sha256':binary_sha,'inputs':inputs,'run':command,'cwd':r['cwd'],'returncode':z.returncode,'stdout':z.stdout,'stderr':z.stderr,'source_unchanged':originals=={path:sha(Path(path)) for path in originals},'input_unchanged':inputs=={name:sha(b/name) for name in inputs},'runner_sha256':sha(Path(__file__))}
(out/'receipt.json').write_text(json.dumps(receipt,indent=2)+'\n');print(json.dumps(receipt,indent=2));raise SystemExit(z.returncode)
