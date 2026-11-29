#!/usr/bin/env python3
"""Prepare and verify the text-only R06 Git tree. This script never uses Git/network."""
import argparse
import hashlib
import json
import os
import tempfile
from datetime import datetime, timezone
from pathlib import Path

REPOSITORY = 'Misterlaleche/the-Cliffanger-Saturn'
BRANCH = 'checkpoint/r06-rendimiento-20261129'
R05_COMMIT = '9c562f32795bc307633048497ab1714c04797efb'
R05_TREE = '199a991e5bb3768433ccded2c3b1b65af13fc9d8'
PARENT = 'e5a8485086ee47545f51ed9bb100ace317a29281'
PARENT_TREE = '1f274364ddf7f1fb1bf38812e6ba50252d5128a1'
PACKAGE_SHA = 'c941847c99624e6b12bcf348cdf26deb12ae6e424e2bd90d22b29cee02e204f2'
TEXT_SUFFIXES = {'.json', '.jsonl', '.log', '.txt', '.csv', '.tsv', '.cfg', '.ini', '.md', '.map', '.py', '.c', '.h', '.inc', '.diff', '.patch'}

def sha(data):
    return hashlib.sha256(data).hexdigest()

def git_blob(data):
    return hashlib.sha1(b'blob '+str(len(data)).encode()+b'\0'+data).hexdigest()

def encoded(value):
    return (json.dumps(value, ensure_ascii=False, indent=2, sort_keys=True)+'\n').encode()

def load_json(path):
    return json.loads(path.read_bytes())

def validate_text(data, path):
    assert '\0' not in data.decode('utf-8'), f'Non-text content: {path}'

def tree_id(files):
    return sha(encoded({path:sha(data) for path,data in sorted(files.items())}))

def git_tree_id(files):
    root={}
    for path,data in files.items():
        parts=path.split('/');node=root
        for part in parts[:-1]:node=node.setdefault(part,{})
        node[parts[-1]]=git_blob(data)
    def descend(node):
        entries=[]
        for name,value in node.items():
            folder=isinstance(value,dict);digest=descend(value) if folder else value
            entries.append((name.encode()+ (b'/' if folder else b''),
                            (b'40000' if folder else b'100644')+b' '+name.encode()+b'\0'+bytes.fromhex(digest)))
        raw=b''.join(record for key,record in sorted(entries))
        return hashlib.sha1(b'tree '+str(len(raw)).encode()+b'\0'+raw).hexdigest()
    return descend(root)

def directory_files(path):
    files={}
    for p in sorted(path.rglob('*')):
        if p.is_file():
            assert not p.is_symlink(), f'Symlink is not a checkpoint file: {p}'
            files[p.relative_to(path).as_posix()]=p.read_bytes()
    return files

parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument('--root',type=Path,default=Path('/tmp/cliffhanger-r05/work/Edward_Randy_R04_7_Fases_Fuentes'))
parser.add_argument('--work',type=Path,default=Path('/tmp/cliffhanger-r06'))
parser.add_argument('--r05-tree',type=Path,default=Path('/tmp/cliffhanger-r05/github_checkpoint_final'))
parser.add_argument('--r05-receipt',type=Path,default=Path('/tmp/cliffhanger-r05/github_checkpoint_final_receipt.json'))
parser.add_argument('--require-complete',action='store_true',help='Refuse staging while final documents or native comparison groups are pending.')
parser.add_argument('--verify-only',action='store_true',help='Verify the existing prepared tree and its retained R05/history contents; write nothing.')
args=parser.parse_args()
ROOT=args.root.resolve();WORK=args.work.resolve();OUT=WORK/'github_final';PREPARED=OUT/'prepared_tree'
historical_root=WORK/'github_working/prepared_tree'
working_receipt=load_json(WORK/'github_working_receipt.json')
base_receipt=load_json(args.r05_receipt)
assert base_receipt['commit_sha']==R05_COMMIT and base_receipt['tree_sha']==R05_TREE
assert working_receipt['commit_sha']==PARENT and working_receipt['tree_sha']==PARENT_TREE
assert working_receipt['all_42_remote_bytes_and_sha256_match']
base={};historical={}
for item in base_receipt['files']:
    data=(args.r05_tree/item['path']).read_bytes();validate_text(data,item['path'])
    assert sha(data)==item['local_sha256']==item['remote_sha256']
    assert git_blob(data)==item['git_blob_sha'] and len(data)==item['bytes']
    base[item['path']]=data
assert len(base)==107 and set(directory_files(args.r05_tree))==set(base)
for item in working_receipt['files']:
    path=item['path'];assert path.startswith('r06_working/')
    data=(historical_root/path).read_bytes();validate_text(data,path)
    assert sha(data)==item['local_sha256']==item['remote_sha256']
    assert git_blob(data)==item['git_blob_sha'] and len(data)==item['bytes']
    historical[path]=data
assert len(historical)==42
parent_files={**base,**historical}
assert git_tree_id(base)==R05_TREE and git_tree_id(parent_files)==PARENT_TREE

def verify(files):
    assert all(files[path]==data for path,data in historical.items()), 'Historical R06 working snapshot changed'
    retained={}
    for path,data in base.items():
        destination=path if files.get(path)==data else 'evidence/r06/preserved_r05/'+path
        assert files.get(destination)==data, f'R05 original not preserved: {path}'
        retained[path]=destination
    manifest=json.loads(files['CHECKPOINT_SHA256.json'])['files']
    assert set(manifest)==set(files)-{'CHECKPOINT_SHA256.json'}
    for path,entry in manifest.items():
        data=files[path];validate_text(data,path)
        assert len(data)==entry['bytes'] and sha(data)==entry['sha256']
        assert git_blob(data)==entry['git_blob_sha']
    changes=json.loads(files['CHANGES_SHA256.json'])['files']
    assert {'changes/'+path for path in changes}=={path for path in files if path.startswith('changes/')}
    for path,entry in changes.items():
        data=files['changes/'+path]
        assert len(data)==entry['bytes'] and sha(data)==entry['sha256']
    r06=json.loads(files['R06_FILES_SHA256.json'])['files']
    assert len(r06)==14
    for path,entry in r06.items():
        data=files['changes/'+path]
        assert len(data)==entry['bytes'] and sha(data)==entry['sha256']
    return retained

if args.verify_only:
    files=directory_files(PREPARED);retained=verify(files)
    status=json.loads(files['STAGING_STATUS_R06.json'])
    if args.require_complete:assert status['final_inputs_complete'], status['pending_inputs']
    print(json.dumps({'verified':True,'files':len(files),'tree_content_sha256':tree_id(files),
                      'git_tree_sha':git_tree_id(files),
                      'r05_contents_retained':len(retained),'historical_working_files_unchanged':42,
                      'final_inputs_complete':status['final_inputs_complete'],'pending_inputs':status['pending_inputs']},indent=2))
    raise SystemExit(0)

files=dict(parent_files);sources={};destinations={};pending=[];gates={}

def capture(path):
    path=path.resolve();data=path.read_bytes();validate_text(data,path)
    if str(path) in sources:assert sources[str(path)]['sha256']==sha(data), f'Source changed during capture: {path}'
    sources[str(path)]={'bytes':len(data),'sha256':sha(data)}
    return data

def put(path,data,source=None):
    assert not path.startswith('r06_working/'), 'Historical working folder is immutable'
    assert not Path(path).is_absolute() and '..' not in Path(path).parts
    validate_text(data,path)
    if path in base and data!=base[path]:
        files['evidence/r06/preserved_r05/'+path]=base[path]
    files[path]=data
    if source:destinations[path]=str(source.resolve())

def add(source,destination,required=True):
    if not source.is_file():
        if required:raise FileNotFoundError(source)
        pending.append(str(source));return False
    put(destination,capture(source),source);return True

def add_text_directory(source,destination,recursive=False):
    assert source.is_dir(),source
    entries=source.rglob('*') if recursive else source.iterdir()
    for p in sorted(entries):
        if p.is_file() and p.suffix.lower() in TEXT_SUFFIXES and '__pycache__' not in p.parts:
            add(p,destination+'/'+p.relative_to(source).as_posix())

# Pin the final integrated sources to both integration receipts and the final test run.
integration_files={}
for name in ['compact_integration.json','actor_integration.json']:
    raw=capture(WORK/name);receipt=json.loads(raw)
    put('evidence/r06/validation/'+name,raw,WORK/name)
    for item in receipt['files']:
        path=item['path'];data=capture(ROOT/path)
        assert sha(data)==item['sha256'] and len(data)==item['bytes'],path
        assert path not in integration_files
        integration_files[path]={'bytes':len(data),'sha256':sha(data),'git_blob_sha':git_blob(data)}
        put('changes/'+path,data,ROOT/path)
assert len(integration_files)==14
add(WORK/'collision_compact/portable/docs/r06_collision_compact.md','changes/docs/r06_collision_compact.md')
test_summary=load_json(WORK/'final_tests/summary.json')
assert test_summary['passed'] and test_summary['complete'] and test_summary['tests']==193 and test_summary['modules']==42
assert not any(test_summary[key] for key in ['failures','errors','skipped'])
test_sources=load_json(WORK/'final_tests/source_receipt.json')['source_sha256_after']
protected={path:value for group in test_sources.values() for path,value in group.items()}
for path,value in protected.items():assert sha((ROOT/path).read_bytes())==value, f'Protected source changed since final tests: {path}'
gates['final_test_suite']={'passed':True,'modules':42,'tests':193,'protected_source_files':len(protected)}
add_text_directory(WORK/'final_tests','evidence/r06/validation/final_tests')
add(WORK/'run_final_tests.py','evidence/r06/validation/final_tests/runner.py')
for name in ['r06_identity_audit.json','final_f7_generated_media_cleanup.json']:
    add(WORK/name,'evidence/r06/validation/'+name,required=(name=='r06_identity_audit.json'))
audit=load_json(WORK/'r06_identity_audit.json');assert audit['passed'] and audit['complete']
gates['identity_audit']={'passed':True,'verified_files':audit['verified_files'],'expected_modifications':audit['modified_files_count']}
add(WORK/'attachments_restored.json','evidence/r06/attachments_restored.json')
add(WORK/'final_build_review.json','evidence/r06/validation/final_build_review.json')
add(WORK/'final_build_review.md','evidence/r06/validation/final_build_review.md',required=False)
build_review=load_json(WORK/'final_build_review.json');assert build_review['passed']
gates['independent_final_build_review']={'passed':True,'format':build_review['format']}
add(WORK/'final_documents_review.json','evidence/r06/validation/final_documents_review.json')
assert sha((WORK/'final_documents_review.json').read_bytes())=='c512af8a6abaf971586aa3865f57a3e8b978247f7fe8a5c44d90f19e254c72ca'

# Preserve independent review and focused final probe sources, logs and receipts.
for name in ['report.md','report.json','abi_final_static_receipt.json','abi_final_independent_probe_receipt.json',
             'abi_final_snapshot_sha256.json','abi_final_delta.json','integrated_actor_pins.json',
             'final_data_and_oracle_review.json','audit_r06_identity.py']:
    add(WORK/'actor_review'/name,'evidence/r06/actor_review/'+name)
add_text_directory(WORK/'actor_review/abi_final_probe','evidence/r06/actor_review/abi_final_probe')
review=load_json(WORK/'actor_review/report.json');assert review['passed']
assert load_json(WORK/'actor_review/abi_final_static_receipt.json')['passed']
assert load_json(WORK/'actor_review/abi_final_independent_probe_receipt.json')['passed']
gates['independent_actor_review']={'passed':True,'result':review['result']}
for name in ['report.md','report.json','r05_host_control_receipt.json']:
    add(WORK/'baseline_audit'/name,'evidence/r06/baseline_audit/'+name)

# Actual actor RED/ABI RED/final GREEN and retained regression evidence, all text only.
add(WORK/'actor_full/handoff_manifest.json','evidence/r06/actor_full/handoff_manifest.json')
for directory in ['red','abi_red','green04','regression']:
    add_text_directory(WORK/'actor_full'/directory,'evidence/r06/actor_full/'+directory,recursive=True)
for name in ['design.md','plan.md']:
    add(WORK/name,'evidence/r06/'+name)
for name in ['report.md','integration_manifest.json','portable_sources.json','candidate_collision.diff']:
    add(WORK/'collision_compact'/name,'evidence/r06/collision_compact/'+name)
for directory in ['red','baseline_oracle','green']:
    add_text_directory(WORK/'collision_compact'/directory,'evidence/r06/collision_compact/'+directory,recursive=True)
add(WORK/'bench/compact_summary.json','evidence/r06/native/compact_summary.json')
add_text_directory(WORK/'routes','evidence/r06/routes',recursive=True)
route=load_json(WORK/'routes/summary.json');assert route['passed'] and route['source_unchanged_during_validation']
gates['routes']={'passed':True,'frames':route['frames']}

# Canonical build folders: retain top-level logs/maps/receipts and explicit resources/diagnostic metadata.
for name in ['actor_production','actor_f5','actor_f6','actor_f7','compact_f5','compact_f7']:
    source=WORK/'bench'/name;dest='evidence/r06/builds/'+name
    add_text_directory(source,dest)
    for sub in ['resources','diagnostic']:
        if (source/sub).is_dir():add_text_directory(source/sub,dest+'/'+sub)
production=load_json(WORK/'bench/actor_production/resources/S2CPU.manifest.json')
assert production['package_sha256']==PACKAGE_SHA and production['required_block_bytes']==24496
assert production['required_block_bytes']<=24576
assert load_json(WORK/'bench/actor_production/memory_admission.json')['passed']
gates['production_build']={'passed':True,'required_block_bytes':24496,'max_block_bytes':24576,'margin_bytes':80,'package_sha256':PACKAGE_SHA}

# Capture a native group only after both completed comparisons and its final summary exist and pass.
for name in ['actor_f5','actor_f6','actor_f7','compact_f5','compact_f7']:
    source=WORK/'bench'/(name+'_native')
    required=['benchmark_manifest.json','benchmark_summary.json','paired_r04_comparison.json','paired_r05_comparison.json']
    missing=[str(source/x) for x in required if not (source/x).is_file()]
    if missing:
        pending.extend(missing);gates[name]={'complete':False};continue
    summary=load_json(source/'benchmark_summary.json')
    comparisons={key:load_json(source/key) for key in required[2:]}
    assert summary['passed'] and summary['completed_jobs']==600,name
    assert all(x['passed'] and x['completed_jobs']==600 for x in comparisons.values()),name
    add_text_directory(source,'evidence/r06/native/'+name,recursive=True)
    gates[name]={'complete':True,'passed':True,'completed_jobs':600}

# Coordinator-owned final documents are the only optional editorial inputs.
document_mapping={
    'README.md':['README.md'],
    'README_R06.md':['README_R06.md','changes/README_R06.md'],
    'adoption_decision.json':['evidence/r06/validation/adoption_decision.json'],
    'final_summary.json':['evidence/r06/final_summary.json'],
}
for name,targets in document_mapping.items():
    path=WORK/'final_documents'/name
    if not path.is_file():pending.append(str(path));continue
    data=capture(path)
    if path.suffix=='.json':assert isinstance(json.loads(data),dict),path
    for target in targets:put(target,data,path)

add(Path(__file__).resolve(),'verification_tools/stage_r06_checkpoint.py')
add(WORK/'package_checkpoint.py','verification_tools/package_r06.py')
add(WORK/'write_final_documents.py','evidence/r06/validation/write_final_documents.py')
add(WORK/'github_final/STAGING_SPEC.md','evidence/r06/staging/STAGING_SPEC.md')
for source in sources:
    assert sha(Path(source).read_bytes())==sources[source]['sha256'], f'Source changed during capture: {source}'
for path,value in protected.items():assert sha((ROOT/path).read_bytes())==value, f'Protected source changed during capture: {path}'
pending=sorted(set(pending))
status={'schema':'edrandy-r06-staging-status-1','status':'PREPARED_LOCALLY_NOT_PUBLISHED',
        'final_inputs_complete':not pending,'pending_inputs':pending,'repository':REPOSITORY,'branch':BRANCH,
        'expected_parent_sha':PARENT,'expected_parent_tree':PARENT_TREE,'accepted_r05_commit':R05_COMMIT,
        'accepted_r05_tree':R05_TREE,'r05_original_contents_preserved':107,'historical_working_files_unchanged':42,
        'integrated_code_and_test_files':14,'gate_evidence':gates,'publication_performed':False,
        'scope':'Text-only staging. A later explicitly authorized publication must re-read the remote branch and use expected parent with force=false.'}
if args.require_complete:assert not pending, 'Final inputs are pending: '+', '.join(pending)
put('STAGING_STATUS_R06.json',encoded(status))
put('BASE_R05.json',encoded({'repository':REPOSITORY,'commit':R05_COMMIT,'tree':R05_TREE,'files':107,
                            'experimental_parent':PARENT,'experimental_tree':PARENT_TREE,
                            'preserved_working_directory':'r06_working/','scope':'R05 is retained as historical baseline; changes/ is the cumulative R04-to-current source union.'}))
put('R06_FILES_SHA256.json',encoded({'format':'edrandy-r06-integrated-files-1','files':integration_files}))
put('evidence/r06/staging/source_capture.json',encoded({'format':'edrandy-r06-text-capture-1','sources':sources,'destinations':destinations}))
put('CHANGES_SHA256.json',encoded({'format':'edrandy-r06-incremental-union-1','base':'R04 complete source/reference union plus preserved R05 checkpoint',
                                 'r05_commit':R05_COMMIT,'scope':'All cumulative project-relative files under changes/. Fourteen integrated R06 files are separately pinned by R06_FILES_SHA256.json.',
                                 'files':{path.removeprefix('changes/'):{'bytes':len(data),'sha256':sha(data)} for path,data in sorted(files.items()) if path.startswith('changes/')}}))
# Preserve the old complete-checkpoint manifest before constructing the new complete manifest.
files['evidence/r06/preserved_r05/CHECKPOINT_SHA256.json']=base['CHECKPOINT_SHA256.json']
manifest={'scope':'Final R06 text staging, cumulative changes, preserved R05 evidence and immutable experimental r06_working history. Excludes this manifest itself.',
          'files':{path:{'bytes':len(data),'sha256':sha(data),'git_blob_sha':git_blob(data)} for path,data in sorted(files.items()) if path!='CHECKPOINT_SHA256.json'}}
put('CHECKPOINT_SHA256.json',encoded(manifest))
retained=verify(files)
added=sorted(set(files)-set(parent_files));deleted=sorted(set(parent_files)-set(files))
modified=sorted(path for path in set(files)&set(parent_files) if files[path]!=parent_files[path])
assert not deleted
allowed_modified={'CHANGES_SHA256.json','CHECKPOINT_SHA256.json','README.md'}|{'changes/'+path for path in integration_files}
assert set(modified)<=allowed_modified, modified
assert all(not path.startswith('r06_working/') for path in added+modified)
delta={'format':'edrandy-r06-final-prepared-delta-1','repository':REPOSITORY,'branch':BRANCH,'expected_parent':PARENT,
       'tree_content_sha256':tree_id(files),'git_tree_sha':git_tree_id(files),'file_count':len(files),'total_bytes':sum(map(len,files.values())),
       'added':added,'modified':modified,'deleted':deleted,'unchanged_parent_files':len(parent_files)-len(modified),
       'all_r05_original_contents_retained':retained,'r06_working_unchanged':True,
       'files':{path:{'bytes':len(data),'sha256':sha(data),'git_blob_sha':git_blob(data),'mode':'100644','type':'blob'} for path,data in sorted(files.items())}}
OUT.mkdir(parents=True,exist_ok=True)
tmp_parent=OUT/'tmp';tmp_parent.mkdir(exist_ok=True)
candidate=Path(tempfile.mkdtemp(prefix='prepared-',dir=tmp_parent))
for path,data in files.items():
    target=candidate/path;target.parent.mkdir(parents=True,exist_ok=True);target.write_bytes(data);target.chmod(0o644)
assert directory_files(candidate)==files
verify(directory_files(candidate))
if PREPARED.exists():
    old=directory_files(PREPARED);old_id=tree_id(old);history=OUT/'history';history.mkdir(exist_ok=True)
    backup=history/old_id;counter=0
    while backup.exists():counter+=1;backup=history/(old_id+'.'+str(counter))
    os.replace(PREPARED,backup)
os.replace(candidate,PREPARED)
(OUT/'prepared_delta.json').write_bytes(encoded(delta))
# A content-free, bounded plan for a later explicitly authorized sequential upload.
# SHA references are used only for blobs already present in the parent or an earlier batch.
known={git_blob(data) for data in parent_files.values()};batches=[];batch=[];batch_bytes=0;introduced=set()
tree_element_budget=1024*1024-4096  # Reserve room for API argument keys, repository and base-tree SHA.
def flush_batch():
    global batch,batch_bytes,introduced
    if not batch:return
    batches.append({'number':len(batches)+1,'encoded_tree_elements_bytes':batch_bytes,'elements':batch})
    known.update(introduced);batch=[];batch_bytes=0;introduced=set()
for path in sorted(added+modified):
    data=files[path];digest=git_blob(data)
    def element():
        if digest in known:
            wire={'path':path,'mode':'100644','type':'blob','sha':digest}
            record=dict(wire,upload='sha')
        else:
            wire={'path':path,'mode':'100644','type':'blob','content':data.decode('utf-8')}
            record={'path':path,'mode':'100644','type':'blob','upload':'content','sha':digest,
                    'sha256':sha(data),'bytes':len(data),'source':str(PREPARED/path)}
        return wire,record
    wire,record=element();size=len(json.dumps(wire,ensure_ascii=True,separators=(',',':')).encode())+2
    if batch and batch_bytes+size>tree_element_budget:
        flush_batch();wire,record=element();size=len(json.dumps(wire,ensure_ascii=True,separators=(',',':')).encode())+2
    assert size<=tree_element_budget, f'One source exceeds the bounded upload element: {path}'
    batch.append(record);batch_bytes+=size
    if record['upload']=='content':introduced.add(digest)
flush_batch()
upload_plan={'format':'edrandy-r06-sequential-tree-upload-plan-1','repository':REPOSITORY,'branch':BRANCH,
             'expected_parent':PARENT,'initial_base_tree':PARENT_TREE,'expected_final_tree':delta['git_tree_sha'],
             'force':False,'publication_performed':False,'max_batch_payload_bytes':1024*1024,'tree_element_budget_bytes':tree_element_budget,
             'rule':'Apply each create_tree batch sequentially on the previously returned tree. Create no commit/ref until the final tree and all bytes are verified. Re-read remote branch before commit/ref; reject a moved expected parent.',
             'batches':batches}
(OUT/'upload_plan.json').write_bytes(encoded(upload_plan))
receipt={'prepared_at_utc':datetime.now(timezone.utc).isoformat(),'prepared_tree':str(PREPARED),
         'tree_content_sha256':delta['tree_content_sha256'],'git_tree_sha':delta['git_tree_sha'],'file_count':len(files),'total_bytes':delta['total_bytes'],
         'added':len(added),'modified':len(modified),'deleted':0,'final_inputs_complete':not pending,
         'pending_inputs':pending,'source_files_captured':len(sources),'all_source_pins_stable':True,
         'protected_final_test_sources_unchanged':len(protected),'r05_contents_preserved':107,
         'historical_working_files_unchanged':42,'publication_performed':False}
(OUT/'staging_receipt.json').write_bytes(encoded(receipt))
report=f'''# R06 — staging textual final

**Preparado localmente; no publicado.** El árbol está en `{PREPARED}`.

- Archivos: {len(files)}; bytes: {delta['total_bytes']}.
- Delta frente al checkpoint experimental: {len(added)} añadidos, {len(modified)} modificados, 0 eliminados.
- Los 42 archivos de `r06_working/` permanecen idénticos al commit `{PARENT}`.
- Los 107 contenidos originales de R05 se conservan en su ruta o en `evidence/r06/preserved_r05/`.
- Los 14 archivos R06 integrados están verificados contra sus recibos y forman parte de `changes/`.
- Los {len(protected)} archivos protegidos por la suite final mantienen sus hashes.
- Entradas finales completas: {'sí' if not pending else 'no'}.
- Identidad de contenido del árbol: `{delta['tree_content_sha256']}`.
- Árbol Git calculado: `{delta['git_tree_sha']}`.
- Plan de carga: {len(batches)} lotes secuenciales; `upload_plan.json` no ejecuta la publicación.

`prepared_delta.json` enumera todas las rutas y hashes. `staging_receipt.json`
registra esta preparación. `CHECKPOINT_SHA256.json` verifica todo el árbol
salvo el propio manifiesto; `CHANGES_SHA256.json` verifica la unión de cambios.

## Entradas pendientes

'''
report+='\n'.join('- `'+x+'`' for x in pending) if pending else 'Ninguna. La publicación sigue reservada al paso explícito del coordinador.'
report+='''

## Actualización y verificación

```text
python /tmp/cliffhanger-r06/github_final/stage_checkpoint.py --require-complete
python /tmp/cliffhanger-r06/github_final/stage_checkpoint.py --verify-only --require-complete
```

La regeneración conserva cada árbol de staging anterior bajo `history/`.
No modifica ROOT, R05, el checkpoint experimental ni los artefactos fuente.
El script no contiene operaciones Git, GitHub, red, envío de mensajes o
publicación. El commit posterior deberá comprobar de nuevo el remoto y usar
el padre esperado con `force=false`.
'''
(OUT/'staging_report.md').write_text(report)
print(json.dumps(receipt,indent=2))
