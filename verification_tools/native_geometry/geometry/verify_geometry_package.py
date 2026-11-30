#!/usr/bin/env python3
"""Portable read-only verification of the frozen geometry evidence inventory."""
import hashlib,json
from pathlib import Path
HERE=Path(__file__).resolve().parent
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def read(p):return json.loads(p.read_text())
manifest=read(HERE/'PACKAGE_SHA256.json')
assert manifest['format']=='r08-geometry-relative-text-sha256-v1'
for name,row in manifest['files'].items():
 p=HERE/name;assert not p.is_symlink(),name
 blob=p.read_bytes();blob.decode('utf-8');assert b'\0' not in blob,name
 assert len(blob)==row['bytes'] and sha(p)==row['sha256'],name
assert manifest['file_count']==len(manifest['files'])
assert manifest['total_bytes']==sum(r['bytes'] for r in manifest['files'].values())
frozen=read(HERE/'FROZEN_V1.json')
expected='24924bfc390a50deb86096340d386028573e8e389af2c1b94110ff88489b406e'
assert frozen['header_sha256']==expected==sha(HERE/'er_native_geometry_v1.inc')==sha(HERE/'er_native_geometry.inc')
assert frozen['head_count']==len(frozen['heads'])==len(set(frozen['heads']))==84
disasm={row['pc'] for row in read(HERE/'disassembly.json')}
assert set(frozen['heads'])<=disasm
for name in ('essentials_v1','boundaries_v1'):
 receipt=read(HERE/name/'receipt.json')
 assert receipt['returncode']==0 and receipt['source_unchanged']
 assert receipt['header_sha256']==expected
 counts=json.loads(receipt['stdout'].splitlines()[-1])
 assert [int(pc,16) for pc in counts['group_heads']]==frozen['heads']
 assert counts['groups']==84
assert counts['cases']==571575 and counts['original_steps']==4209437
for name in ('red_empty_built','red_flags','red_debt','red_order','red_raw_fault'):
 receipt=read(HERE/name/'receipt.json')
 assert receipt['returncode']==1 and receipt['stderr'] and receipt['source_unchanged']
 assert receipt['mutant'] in ('empty','flags','debt','order','raw_fault')
print(json.dumps({'passed':True,'files':manifest['file_count'],'bytes':manifest['total_bytes'],
                  'header_sha256':expected,'heads':84,'cases_cumulative':counts['cases'],
                  'original_steps':counts['original_steps'],'negative_controls':5,
                  'scope':'Archived text identity/result verification only; no tests or emulator executed.'},indent=2))
