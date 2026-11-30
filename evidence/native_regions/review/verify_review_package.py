#!/usr/bin/env python3
"""Verify the text-only evidence package using relative paths and SHA-256."""
import argparse,hashlib,json
from pathlib import Path
HERE=Path(__file__).resolve().parent
p=argparse.ArgumentParser();p.add_argument('--root',type=Path,default=HERE);a=p.parse_args()
root=a.root.resolve();manifest=json.loads((root/'PACKAGE_SHA256.json').read_text())
expected=manifest['files']
actual={str(f.relative_to(root)) for f in root.rglob('*') if f.is_file() and f.name!='PACKAGE_SHA256.json' and '__pycache__' not in f.parts}
assert actual==set(expected),{'missing':sorted(set(expected)-actual),'extra':sorted(actual-set(expected))}
total=0
for rel,entry in expected.items():
 f=root/rel;assert not f.is_symlink()
 data=f.read_bytes();data.decode('utf-8')
 assert b'\0' not in data and not data.startswith(b'\x7fELF')
 assert f.name!='core' and 'core' not in f.relative_to(root).parts
 assert len(data)==entry['bytes'] and hashlib.sha256(data).hexdigest()==entry['sha256'],rel
 total+=len(data)
assert total==manifest['total_bytes']
print(json.dumps({'passed':True,'files':len(expected),'bytes':total,'scope':'Relative-path text-only evidence inventory and SHA-256 verification.'},indent=2))
