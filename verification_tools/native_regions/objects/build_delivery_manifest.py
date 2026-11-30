#!/usr/bin/env python3
"""Index supplied artifacts, validate historical references, declare omissions.

This does not rerun execution matrices or change historical files. Run only
after intentionally assembling the two delivery directories.
"""
import argparse,hashlib,json,re
from collections import defaultdict
from pathlib import Path

HERE=Path(__file__).resolve().parent
TOOLS='verification_tools/native_regions/objects'
EVIDENCE='evidence/native_regions/object_oracles'
EXCLUSIONS=[EVIDENCE+'/DELIVERY_MANIFEST.json',EVIDENCE+'/DELIVERY_VERIFY.json']
HASH=re.compile(r'(?<![0-9a-fA-F])([0-9a-fA-F]{64})(?![0-9a-fA-F])')
def sha(path):return hashlib.sha256(path.read_bytes()).hexdigest()
def main():
 p=argparse.ArgumentParser();p.add_argument('--repo-root',type=Path,default=HERE.parents[2]);a=p.parse_args()
 root=a.repo_root.resolve();tools=root/TOOLS;evidence=root/EVIDENCE
 paths=sorted(q for scope in [tools,evidence] for q in scope.rglob('*') if q.is_file() and str(q.relative_to(root)) not in EXCLUSIONS)
 inventory=[];delivered=defaultdict(list);references=defaultdict(list)
 for path in paths:
  content=path.read_bytes();assert content[:4]!=b'\x7fELF',f'binary in source/evidence delivery: {path}'
  relative=str(path.relative_to(root));digest=sha(path)
  inventory.append({'path':relative,'sha256':digest,'bytes':len(content)});delivered[digest].append(relative)
  text=content.decode('utf-8')
  for line,textline in enumerate(text.splitlines(),1):
   for match in HASH.finditer(textline):references[match[1].lower()].append({'path':relative,'line':line})
 omissions=defaultdict(list);external=defaultdict(list);unavailable=defaultdict(list)
 provenance=json.loads((evidence/'COPY_PROVENANCE.json').read_text())
 for copy in provenance['copied']:
  assert sha(root/copy['destination'])==copy['sha256'],copy['destination']
 for omitted in provenance['omitted_or_unavailable']:
  target=unavailable if 'not preserved' in omitted['reason'] else omissions
  target[omitted['sha256']].append(omitted)
 receipt_checks=[]
 for directory in sorted(q for q in evidence.iterdir() if q.is_dir()):
  if not (directory/'receipt.json').is_file():continue
  receipt=json.loads((directory/'receipt.json').read_text())
  expected=1 if 'negative_' in directory.name or directory.name in {'red_stub','first_kernel','commit_fixed','heads_red_stub','current_oracle_red_stub'} else 0
  assert receipt['returncode']==expected,directory
  assert receipt['stdout']==(directory/'stdout.log').read_text(),directory
  assert receipt['stderr']==(directory/'stderr.log').read_text(),directory
  supplied={}
  def check_input(name,digest):
   if (directory/name).is_file():
    assert sha(directory/name)==digest,(directory,name);supplied[name]=digest
   else:assert digest in omissions or digest in unavailable,(directory,name,digest)
  for name,digest in receipt.get('inputs',receipt.get('copied_inputs',{})).items():check_input(name,digest)
  for field,name in [('header_sha256','er_native_objects.inc'),('oracle_sha256','oracle.c')]:
   if field in receipt:check_input(name,receipt[field])
  if (directory/'inputs.json').is_file():
   inputs=json.loads((directory/'inputs.json').read_text())
   for name,digest in inputs.get('copied_inputs',{}).items():check_input(name,digest)
   for name,digest in inputs.get('original_inputs',{}).items():
    external[digest].append({'source':name,'reason':'Original source tree or ROM is an explicit runner input, not included in this focused delivery.'})
   for field in ['inputs_manifest_sha256','manifest_sha256']:
    if field in receipt:assert sha(directory/'inputs.json')==receipt[field]
  receipt_checks.append({'directory':str(directory.relative_to(root)),'expected_returncode':expected,'delivered_input_hashes':supplied,'historical_input_snapshot':directory.name not in {'red_stub','first_kernel','commit_fixed','sine_x_charge'}})
 # Explicit filename associations in historical top-level manifests.
 for name,kind in [('verification_manifest.json','body'),('heads_verification_manifest.json','heads'),('heads_masks_verification_manifest.json','heads')]:
  data=json.loads((tools/name).read_text())
  if kind=='body':
   files={**data['headers'],**data['tools']};runs=data['results']
  else:files=data['files'];runs=data['runs']
  for filename,digest in files.items():assert sha(tools/filename)==digest,(name,filename)
  for run,result in runs.items():assert sha(evidence/run/'receipt.json')==result['receipt_sha256'],(name,run)
 manifest=json.loads((tools/'analysis/rom_analysis_manifest.json').read_text())
 for filename,entry in manifest['files'].items():assert sha(tools/'analysis'/filename)==entry['sha256']
 for path in (tools/'analysis').glob('*.asm.txt'):
  for match in re.finditer(r'^(REGION [^\n]+) SHA256 ([0-9a-f]{64})$',path.read_text(),re.M):
   external[match[2]].append({'source':match[1],'reason':'Digest of original ROM bytes; disassembly is supplied, ROM bytes are external.'})
 cfg=(tools/'analysis/CFG.md').read_text()
 for pattern,region in [(r'SHA bytes `([0-9a-f]{64})`','PROGRAM.BIN[0x6090a:0x6092c]'),(r'SHA de los8bytes `([0-9a-f]{64})`','PROGRAM.BIN[0x9b40:0x9b48]')]:
  digest=re.search(pattern,cfg)[1]
  external[digest].append({'source':region,'reason':'Small original-ROM fixture digest recorded in historical analysis; ROM bytes are external.'})
 runner=(tools/'run_oracle.py').read_text()
 for variable,reason in [('DECODER_SHA256','Pinned original er09_instruction function body; reconstruct from explicit control source.'),('ROM_SHA256','Pinned original World-v3 PROGRAM.BIN; explicitly supplied by the caller.')]:
  digest=re.search(variable+r"='([0-9a-f]{64})'",runner)[1]
  external[digest].append({'source':variable,'reason':reason})
 # Generation manifests refer to these named source and output files.
 generators=[('er_native_object_heads.manifest.json',{'kernel_sha256':'er_native_objects_actor_words.inc','header_sha256':'er_native_object_heads.inc','generator_sha256':'make_object_heads.py'}),('er_native_object_heads_masks.manifest.json',{'base_selector_sha256':'er_native_object_heads.inc','header_sha256':'er_native_object_heads_masks.inc','generator_sha256':'make_object_heads_masks.py'})]
 for filename,fields in generators:
  data=json.loads((tools/filename).read_text())
  for field,target in fields.items():assert sha(tools/target)==data[field],(filename,field,target)
 resolved=[];unresolved=[]
 for digest,locations in sorted(references.items()):
  entry={'sha256':digest,'references':locations}
  if digest in delivered:entry.update(status='verified_delivered_content',delivered_paths=delivered[digest])
  elif digest in unavailable:entry.update(status='unavailable_historical',reasons=unavailable[digest])
  elif digest in omissions:entry.update(status='omitted_rebuildable',reasons=omissions[digest])
  elif digest in external:entry.update(status='external_input',reasons=external[digest])
  else:unresolved.append(entry)
  resolved.append(entry)
 assert not unresolved,json.dumps({'unclassified_hash_references':unresolved},indent=2)
 result={'schema':1,'scope':[TOOLS,EVIDENCE],'inventory_exclusions':EXCLUSIONS,'files':inventory,'hash_references':resolved,'receipt_checks':receipt_checks,'fresh_test_only':'current_oracle_red_stub; no positive matrix rerun during packaging','historical_limits':'Original red_stub/first_kernel/commit_fixed candidates are unavailable. Early runs predate private input snapshotting; their receipts are diagnostic history. Exact matching old harness and V1 source were recovered where possible; provenance is explicit. Historical absolute paths and status prose are preserved.'}
 (evidence/'DELIVERY_MANIFEST.json').write_text(json.dumps(result,indent=2)+'\n')
 print(json.dumps({'files':len(inventory),'bytes':sum(e['bytes'] for e in inventory),'hash_references':len(resolved),'receipts':len(receipt_checks)},indent=2))
if __name__=='__main__':main()
