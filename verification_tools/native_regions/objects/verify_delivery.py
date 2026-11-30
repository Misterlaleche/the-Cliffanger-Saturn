#!/usr/bin/env python3
"""Verify this delivered inventory and all supplied hash-reference targets."""
import argparse,hashlib,json
from pathlib import Path

HERE=Path(__file__).resolve().parent
def sha(path):return hashlib.sha256(path.read_bytes()).hexdigest()
def main():
 p=argparse.ArgumentParser();p.add_argument('--repo-root',type=Path,default=HERE.parents[2]);a=p.parse_args()
 root=a.repo_root.resolve();base=root/'evidence/native_regions/object_oracles'
 manifest=json.loads((base/'DELIVERY_MANIFEST.json').read_text())
 for entry in manifest['files']:
  path=root/entry['path']
  assert path.is_file(),f'missing delivered file: {path}'
  assert path.stat().st_size==entry['bytes'],f'size mismatch: {path}'
  assert sha(path)==entry['sha256'],f'hash mismatch: {path}'
 expected={entry['path'] for entry in manifest['files']}
 actual={str(q.relative_to(root)) for scope in manifest['scope'] for q in (root/scope).rglob('*') if q.is_file()}
 ignored=set(manifest['inventory_exclusions'])
 assert actual-ignored==expected,{'unrecorded':sorted(actual-ignored-expected),'missing':sorted(expected-actual)}
 delivered_refs=0;omitted_refs=0
 for reference in manifest['hash_references']:
  if reference['status']=='verified_delivered_content':
   assert reference['delivered_paths']
   for name in reference['delivered_paths']:assert sha(root/name)==reference['sha256'],name
   delivered_refs+=1
  else:
   assert reference['status'] in {'omitted_rebuildable','external_input','unavailable_historical'}
   assert reference['reasons'];omitted_refs+=1
 for check in manifest['receipt_checks']:
  directory=root/check['directory'];receipt=json.loads((directory/'receipt.json').read_text())
  assert receipt['returncode']==check['expected_returncode'],directory
  assert receipt['stdout']==(directory/'stdout.log').read_text(),directory
  assert receipt['stderr']==(directory/'stderr.log').read_text(),directory
  for name,digest in check['delivered_input_hashes'].items():assert sha(directory/name)==digest,(directory,name)
  for flag in ['source_unchanged','input_unchanged','kernel_unchanged','copied_inputs_unchanged']:
   if flag in receipt:assert receipt[flag],(directory,flag)
 summary={'status':'PASS','files_verified':len(manifest['files']),'bytes_verified':sum(e['bytes'] for e in manifest['files']),'delivered_hashes_verified':delivered_refs,'explicit_omitted_external_or_unavailable_hashes':omitted_refs,'receipts_verified':len(manifest['receipt_checks']),'delivery_manifest_sha256':sha(base/'DELIVERY_MANIFEST.json')}
 print(json.dumps(summary,indent=2));return 0
if __name__=='__main__':raise SystemExit(main())
