#!/usr/bin/env python3
"""Verify delivered local inputs and test outcomes; original large trees are external dependencies."""
import argparse,hashlib,json
from pathlib import Path
HERE=Path(__file__).resolve().parent
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
p=argparse.ArgumentParser();p.add_argument('--out',type=Path,default=HERE/'VERIFICATION.json');a=p.parse_args()
expected={
 'red_r07_scope':(1,'coverage missing pc=060640'),
 'red_stub':(1,'coverage missing pc=060640'),
 'green_smoke_v1':(0,None),'green_directed_v1':(0,None),
 'green_full_v1':(0,None),'green_boundaries_v1':(0,None),'green_run_v1':(0,None),
 'negative_flags_v1':(1,'sr=2704/2714'),
 'negative_debt_v1':(1,'debt=3829/3822'),
 'negative_order_v1':(1,'event3 got 1/2/19520e'),
 'negative_fault_v1':(1,'mismatch start=06065c'),
 'negative_admission_v1':(1,'budget overshoot pc=060640')}
rows=[]
for name,(code,needle) in expected.items():
 d=HERE/name;r=json.loads((d/'receipt.json').read_text())
 assert r['returncode']==code,(name,r['returncode'])
 assert r.get('compile_returncode',0)==0,name
 assert r['source_unchanged'] and r['input_unchanged'],name
 assert r['stdout']==(d/'stdout.log').read_text(),name
 assert r['stderr']==(d/'stderr.log').read_text(),name
 if needle:assert needle in r['stderr'],name
 build=d
 if 'build_receipt' in r:
  # A historical absolute path is metadata; resolve within this deliverable
  # by the captured build directory name, so verification remains portable.
  build=HERE/Path(r['build_receipt']).parent.name
  assert sha(build/'receipt.json')==r['build_receipt_sha256'],name
 if 'inputs_manifest_sha256' in r:assert sha(build/'inputs.json')==r['inputs_manifest_sha256'],name
 for filename,digest in r['inputs'].items():assert sha(build/filename)==digest,(name,filename)
 rows.append({'name':name,'returncode':code,'receipt_sha256':sha(d/'receipt.json'),'verified_inputs':len(r['inputs'])})
assert sha(HERE/'er_native_objects.inc')=='9423c3ac3e1090091da6002c9ae40b621c9f5ba102fca4d6257fac548e6e4b58'
assert sha(HERE/'oracle.c')=='35ec9b85b449765985fe9c7813f5bfe4f26ec1054813505436b7293521d17671'
assert (HERE/'oracle.c').read_bytes()==(HERE/'oracle_rebuilt.c').read_bytes()
r={'pass':True,'verified_receipts':rows,'candidate_sha256':sha(HERE/'er_native_objects.inc'),'oracle_sha256':sha(HERE/'oracle.c'),'dependency_note':'Original core/ROM dependency pins are retained in inputs.json, not delivered as full trees. Original-path current equality is not reasserted after parent integration.'}
a.out.write_text(json.dumps(r,indent=2)+'\n');print(json.dumps(r,indent=2))
