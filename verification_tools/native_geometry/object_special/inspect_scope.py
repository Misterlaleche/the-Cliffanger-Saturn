#!/usr/bin/env python3
"""Reproduce the special path's selector proof and historical profile opportunity."""
import argparse,csv,hashlib,json,re
from pathlib import Path
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
p=argparse.ArgumentParser();p.add_argument('--source',type=Path,required=True);p.add_argument('--profiles',type=Path,required=True);p.add_argument('--out',type=Path,required=True);a=p.parse_args()
selector=a.source/'phase567/cpu/er_exact_legacy_membership.inc'
s=selector.read_text();body=re.search(r'er_legacy_buckets_exact\s*\[[^\]]*\]\s*=\s*\{(.*?)\};',s,re.S)[1]
values=[int(v,16) for v in re.findall(r'0x([0-9a-fA-F]+)',body)]
assert len(values)==0x6840,len(values)
buckets={f'{pc:06x}':values[pc>>4] for pc in range(0x60640,0x60730,16)}
assert not any(buckets.values())
rows={};pins={str(selector.resolve()):sha(selector)}
for name in ['f5','f6','f7']:
 path=a.profiles/name/'profile.native_pcs.tsv';pins[str(path.resolve())]=sha(path)
 with path.open() as f:rows[name]=[r for r in csv.DictReader(f,delimiter='\t') if 0x60640<=int(r['pc'],16)<=0x60722]
external={}
for pc in [0x110,0x6121c,0xc4ee,0x6058a]:
 v=values[pc>>4];external[f'{pc:06x}']={'bucket':v,'exact':bool(v&(1<<((pc>>1)&7)))}
mmio={0x60668,0x60712,0x60716,0x6071e}
r={'inputs':pins,'special_legacy_buckets':buckets,'external_destinations':external,'profile_rows':rows,'f7_attempts':sum(int(x['calls']) for x in rows['f7']),'f7_mmio_attempts':sum(int(x['calls']) for x in rows['f7'] if int(x['pc'],16) in mmio),'note':'Historical R07 attempts are opportunity counts, not measured R08 work removal or SH-2 time.'}
a.out.write_text(json.dumps(r,indent=2)+'\n');print(json.dumps({k:v for k,v in r.items() if k!='profile_rows'},indent=2))
