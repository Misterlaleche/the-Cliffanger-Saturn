#!/usr/bin/env python3
"""Package and verify the adopted R06 source checkpoint and selected native evidence."""
from pathlib import Path
import argparse
import difflib
import hashlib
import json
import shutil
import subprocess
import zipfile

B = Path('/tmp/cliffhanger-r06')
R05 = Path('/tmp/cliffhanger-r05')
ROOT = R05/'work/Edward_Randy_R04_7_Fases_Fuentes'
STAGED = B/'github_final/prepared_tree'
DELIVERY = Path('/workspace/scratch/dc8b8c2799bc/deliverables')
members = {}
modes = {}
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--preflight', action='store_true', help='Validate all available inputs without writing an archive or requiring the final Git receipt.')
args = parser.parse_args()

def read(p):
    return json.loads(Path(p).read_text())

def sha(data):
    return hashlib.sha256(data).hexdigest()

def add(path, name, override=False):
    path = Path(path)
    assert path.is_file(), str(path)
    assert not name.startswith('/') and '..' not in Path(name).parts, name
    data = path.read_bytes()
    if not override and name in members and members[name] != data:
        raise ValueError('Conflicting archive member: '+name)
    members[name] = data
    modes[name] = path.stat().st_mode & 0o777

def tree(path, name, suffixes=None):
    path = Path(path)
    assert path.is_dir(), str(path)
    for file in sorted(path.rglob('*')):
        if file.is_file() and '__pycache__' not in file.parts and (suffixes is None or file.suffix in suffixes):
            add(file, name+'/'+str(file.relative_to(path)))

def native(directory, name):
    summary = read(directory/'benchmark_summary.json')
    assert summary['passed'] and summary['completed_jobs']==600
    for path in sorted(directory.iterdir()):
        if path.is_file() and path.suffix in ('.json','.jsonl','.erb'):
            add(path,name+'/'+path.name)
    tree(directory/'sources',name+'/sources')
    add(directory/'native/command.json',name+'/native/command.json')
    final = Path(summary['final_capture'])
    assert sha(final.read_bytes())==summary['final_capture_sha256']
    add(final,name+'/native/checkpoints/'+final.name)
    snaps = directory/'native/snaps'
    if snaps.is_dir():
        tree(snaps,name+'/native/snaps',{'.png'})
    for filename in ('run.log','host_keys.c'):
        if (directory/'native'/filename).is_file():
            add(directory/'native'/filename,name+'/native/'+filename)

originals = {
    'phase567/cpu/er567_collision.inc': R05/'collision_dispatch/er567_collision.r04.inc',
    'phase567/cpu/er567_scroll.inc': R05/'scroll_fusion/er567_scroll.original.inc',
    'phase567/cpu/er567_board.c': R05/'actor_prefix/control_cpu/er567_board.c',
    'phase567/cpu/er567_overlay.c': R05/'actor_prefix/control_cpu/er567_overlay.c',
}

def build(directory, name):
    receipt = read(directory/'rebuild_receipt.json')
    assert read(directory/'memory_admission.json')['passed']
    for filename in ('rebuild_receipt.json','memory_admission.json','game.elf','game.map','game.res','game.raw','link.log','overlay.log','iso_capacity_receipt.json','stage567_pack.json'):
        if (directory/filename).is_file():
            add(directory/filename,name+'/'+filename)
    for filename in ('S2CPU.BIN','S2CPU.manifest.json','phase567_overlay.elf','phase567_overlay.map','build.json','er567_overlay.o','frozen_overlay.o','phase34_overlay.o'):
        if (directory/'resources'/filename).is_file():
            add(directory/'resources'/filename,name+'/resources/'+filename)
    if (directory/'diagnostic').is_dir():
        tree(directory/'diagnostic',name+'/diagnostic')
    for relative,pin in receipt['compiled_source_identity'].items():
        if not relative.startswith('phase567/cpu/'):
            continue
        choices = [ROOT/relative, B/'baseline_audit/r05_cpu_originals'/Path(relative).name]
        if relative in originals:
            choices.append(originals[relative])
        source = next((p for p in choices if p.is_file() and sha(p.read_bytes())==pin),None)
        assert source is not None, (str(directory),relative,pin)
        add(source,name+'/sources/'+relative)

assert read(B/'final_documents/adoption_decision.json')['decision']=='adopted_as_incremental_source_checkpoint'
assert args.preflight or (B/'github_final_receipt.json').is_file(), 'Final verified Git receipt required before archive'
for path in sorted(STAGED.rglob('*')):
    if path.is_file():
        add(path,str(path.relative_to(STAGED)))
changes = read(STAGED/'CHANGES_SHA256.json')['files']
for relative,pin in changes.items():
    data = (ROOT/relative).read_bytes()
    assert len(data)==pin['bytes'] and sha(data)==pin['sha256'], relative
    assert members['changes/'+relative]==data, relative

for filename in ('compare_native.py','verify_routes_r05.py','verify_native_comparison.py'):
    add(R05/filename,'verification_tools/'+filename)
add(B/'package_checkpoint.py','verification_tools/package_r06.py')
for filename in ('github_working_receipt.json','github_final_receipt.json'):
    if (B/filename).is_file():
        add(B/filename,'evidence/checkpoints/r06_'+filename)
add(R05/'github_checkpoint_final_receipt.json','evidence/checkpoints/r05_final_receipt.json')
add(B/'attachments_restored.json','evidence/r06/attachments_restored.json')
add(B/'final_build_review.json','evidence/r06/validation/final_build_review.json')
add(B/'final_build_review.md','evidence/r06/validation/final_build_review.md')
add(B/'r06_identity_audit.json','evidence/r06/validation/r06_identity_audit.json')
for filename in ('f7_generated_media_retention_review.json','final_f7_generated_media_cleanup.json'):
    add(B/filename,'evidence/r06/validation/'+filename)
tree(B/'final_tests','evidence/r06/validation/final_tests')
tree(B/'routes','evidence/r06/routes',{'.json','.tsv','.stderr'})
add(B/'routes/candidate','evidence/r06/routes/candidate')
add(R05/'current_profile/replay','evidence/r04_control/replay')
add(R05/'current_profile/receipt.json','evidence/r04_control/receipt.json')

patch=[]
for relative,source in originals.items():
    add(source,'evidence/originals/'+relative)
    patch.extend(difflib.unified_diff(source.read_text().splitlines(True),(ROOT/relative).read_text().splitlines(True),fromfile='a/'+relative,tofile='b/'+relative))
members['patches/r04_to_r06_existing_files.patch']=''.join(patch).encode()

for phase in (5,6,7):
    for kind in ('r04','r05_actor'):
        stem=f'{kind}_f{phase}'
        native(R05/'bench'/(stem+'_native'),'evidence/native/'+stem)
        build(R05/'bench'/stem,'evidence/builds/'+stem)
    stem=f'actor_f{phase}'
    native(B/'bench'/(stem+'_native'),'evidence/r06/native/'+stem)
    build(B/'bench'/stem,'evidence/r06/builds/'+stem)
for phase in (5,7):
    stem=f'compact_f{phase}'
    native(B/'bench'/(stem+'_native'),'evidence/r06/native/'+stem)
    build(B/'bench'/stem,'evidence/r06/builds/'+stem)
build(B/'bench/actor_production','evidence/r06/builds/actor_production')
add(B/'bench/compact_summary.json','evidence/r06/experiments/compact_summary.json')
add(B/'bench/compact_experiment.md','evidence/r06/experiments/compact_experiment.md')
for part in ('red','abi_red','green04'):
    tree(B/'actor_full'/part,'evidence/r06/actor_full/'+part,{'.json','.log','.txt'})
tree(B/'actor_review','evidence/r06/actor_review',{'.json','.md','.c','.inc','.py','.log'})
tree(B/'collision_compact','evidence/r06/collision_compact',{'.json','.log','.md','.diff'})
tree(B/'actor_analysis','evidence/r06/actor_analysis',{'.json','.md','.tsv','.c','.inc','.py','.log'})

# The README and report identify this archive as the union of tested R05/R06
# changes over R04. A prior checkpoint manifest remains historical evidence.
members.pop('FILES_SHA256.json', None)
manifest = {'format':'edrandy-r06-evidence-1','files':{
    name:{'bytes':len(data),'sha256':sha(data),'mode':oct(modes.get(name,0o644))}
    for name,data in sorted(members.items())}}
members['FILES_SHA256.json']=(json.dumps(manifest,indent=2)+'\n').encode()
for name in members:
    assert Path(name).name.lower() not in ('game.bin','game.cue','game.iso','mpr-17933.bin','04-mpr-17933.bin','program.bin'),name

if args.preflight:
    print(json.dumps({'preflight_passed':True,'members':len(members),'uncompressed_bytes':sum(len(data) for data in members.values()),'source_changes_match_tested_root':True,'archive_written':False,'git_receipt_required_for_final':True},indent=2))
    raise SystemExit(0)

archive_path = B/'Edward_Randy_R06_Rendimiento_Incremental.zip'
with zipfile.ZipFile(archive_path,'w',zipfile.ZIP_DEFLATED,compresslevel=9) as archive:
    for name,data in sorted(members.items()):
        info=zipfile.ZipInfo(name,date_time=(2026,11,29,0,0,0))
        info.create_system=3
        info.compress_type=zipfile.ZIP_DEFLATED
        info.external_attr=(0o100000|modes.get(name,0o644))<<16
        archive.writestr(info,data,compresslevel=9)

VERIFY=B/'archive_verification'
VERIFY.mkdir(exist_ok=True)
with zipfile.ZipFile(archive_path) as archive:
    assert archive.testzip() is None
    assert len(archive.infolist())==len(members)
    for name,pin in manifest['files'].items():
        data=archive.read(name)
        assert len(data)==pin['bytes'] and sha(data)==pin['sha256'],name
        assert (archive.getinfo(name).external_attr>>16)&0o777==int(pin['mode'],8),name
    minimal=['verification_tools/compare_native.py','patches/r04_to_r06_existing_files.patch']
    for relative in originals:
        minimal.append('evidence/originals/'+relative)
    for phase in (5,6,7):
        directories=[f'evidence/native/r04_f{phase}',f'evidence/native/r05_actor_f{phase}',f'evidence/r06/native/actor_f{phase}']
        for directory in directories:
            for filename in ('benchmark_summary.json','benchmark_manifest.json','final.erb','native/command.json'):
                minimal.append(directory+'/'+filename)
    for name in minimal:
        archive.extract(name,VERIFY)

comparison_results=[]
for phase in (5,6,7):
    for kind in ('r04','r05_actor'):
        command=['python3',str(VERIFY/'verification_tools/compare_native.py'),str(VERIFY/f'evidence/native/{kind}_f{phase}'),str(VERIFY/f'evidence/r06/native/actor_f{phase}')]
        proc=subprocess.run(command,text=True,capture_output=True,check=True)
        result=json.loads(proc.stdout);assert result['passed']
        comparison_results.append(result)
patch_root=VERIFY/'evidence/originals'
proc=subprocess.run(['patch','--batch','-p1','-i',str(VERIFY/'patches/r04_to_r06_existing_files.patch')],cwd=patch_root,text=True,capture_output=True,check=True)
assert all((patch_root/relative).read_bytes()==(ROOT/relative).read_bytes() for relative in originals)
validation={'passed':True,'six_packaged_comparisons_passed':True,'patch_applied_to_originals':True,'patch_stdout':proc.stdout,'comparisons':comparison_results,'source_changes_match_tested_root':True}
(B/'archive_portability_validation.json').write_text(json.dumps(validation,indent=2)+'\n')

DELIVERY.mkdir(exist_ok=True)
destination=DELIVERY/archive_path.name
shutil.copyfile(archive_path,destination)
shutil.copyfile(B/'final_documents/README_R06.md',DELIVERY/'Edward_Randy_R06_Informe_Rendimiento.md')
receipt={'path':str(destination),'bytes':destination.stat().st_size,'sha256':sha(destination.read_bytes()),'members':len(members),'all_member_hashes_verified':True,'zip_crc_verified':True,'member_modes_verified':True,'packaged_comparisons':6,'four_file_patch_validated':True,'source_changes_match_tested_root':True,'scope':'R05+R06 union over R04; selected native/control evidence; no playable release disc, ROM, BIOS or runtime.'}
(B/'package_receipt.json').write_text(json.dumps(receipt,indent=2)+'\n')
print(json.dumps(receipt,indent=2))
