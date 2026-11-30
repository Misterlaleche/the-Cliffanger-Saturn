#!/usr/bin/env python3
"""Fail closed if ANY ISO9660 directory exceeds the compiled Jo FS capacity.

Counts actual records including . and .., not unique filenames. Every input
receives a SHA-256 receipt, also on rejection. This checker has no emulator or
filesystem write side effect beyond its explicit receipt file.
"""
from pathlib import Path
import argparse
import hashlib
import json
import sys

SECTOR=2048
class InvalidIso(ValueError):pass
def sha(p):
 with Path(p).open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
def both(record,offset,width):
 lo=int.from_bytes(record[offset:offset+width],'little')
 hi=int.from_bytes(record[offset+width:offset+2*width],'big')
 if lo!=hi:raise InvalidIso('Inconsistent ISO endian copies')
 return lo
def audit_iso(path,limit):
 if not 3<=limit<=65535:raise InvalidIso('Capacity must be 3..65535')
 size=path.stat().st_size
 directories=[];visited={};active=set()
 with path.open('rb') as f:
  f.seek(16*SECTOR);pvd=f.read(SECTOR)
  if len(pvd)!=SECTOR or pvd[:7]!=b'\x01CD001\x01':raise InvalidIso('Missing primary ISO9660 volume descriptor')
  if both(pvd,128,2)!=SECTOR:raise InvalidIso('Unsupported logical sector size')
  sectors=both(pvd,80,4)
  if sectors*SECTOR>size:raise InvalidIso('Truncated ISO volume')
  def extent(record):
   if len(record)<34 or record[0]!=len(record) or record[1]!=0:raise InvalidIso('Unsupported or malformed directory record')
   start=both(record,2,4);length=both(record,10,4)
   if start*SECTOR+length>sectors*SECTOR:raise InvalidIso('Extent outside ISO volume')
   return start,length
  root=pvd[156:156+pvd[156]]
  if not root[25]&2:raise InvalidIso('Root is not a directory')
  def visit(pathname,record,parent_key):
   start,length=extent(record);key=(start,length)
   if key in active:raise InvalidIso('Non-dot directory cycle')
   if key in visited:
    if visited[key]['parent_extent']!=list(parent_key):raise InvalidIso('Directory alias has a different parent')
    visited[key]['aliases'].append(pathname);return
   if not length or length%SECTOR:raise InvalidIso('Invalid directory size')
   active.add(key);f.seek(start*SECTOR);data=f.read(length)
   if len(data)!=length:raise InvalidIso('Short directory read')
   entries=[];children=[];pos=0;dot=parent=0
   while pos<length:
    n=data[pos]
    if n==0:
     end=(pos//SECTOR+1)*SECTOR
     if any(data[pos:end]):raise InvalidIso('Nonzero directory padding')
     pos=end;continue
    if n<34 or pos%SECTOR+n>SECTOR or pos+n>length:raise InvalidIso('Directory record crosses a sector or is truncated')
    r=data[pos:pos+n];start2,size2=extent(r)
    namelen=r[32]
    if namelen==0 or 33+namelen>n:raise InvalidIso('Malformed directory filename')
    raw=r[33:33+namelen]
    if raw in (b'.',b'..'):raise InvalidIso('Literal dot filename cannot replace an ISO directory marker')
    is_dot=raw==b'\0';is_parent=raw==b'\1'
    name='.' if is_dot else '..' if is_parent else raw.decode('ascii')
    isdir=bool(r[25]&2)
    if is_dot:
     if not isdir or (start2,size2)!=key:raise InvalidIso('Invalid self-directory marker or extent')
     dot+=1
    elif is_parent:
     if not isdir or (start2,size2)!=parent_key:raise InvalidIso('Invalid parent-directory marker or extent')
     parent+=1
    elif isdir:children.append((pathname.rstrip('/')+'/'+name,r))
    entries.append({'index':len(entries),'name':name,'directory':isdir,'sector':start2,'bytes':size2})
    pos+=n
   if dot!=1 or parent!=1:raise InvalidIso('Directory must contain exactly one . and one .. entry')
   summary={'path':pathname,'aliases':[],'parent_extent':list(parent_key),'sector':start,'bytes':length,'record_count':len(entries),
            'capacity':limit,'fits':len(entries)<=limit,'sha256':hashlib.sha256(data).hexdigest(),'entries':entries}
   directories.append(summary);visited[key]=summary
   for name,child in children:visit(name,child,key)
   active.remove(key)
  visit('/',root,extent(root))
 return {'directories':directories,'directory_count':len(directories),
         'maximum_records':max(d['record_count'] for d in directories),'passed':all(d['fits'] for d in directories)}
def main():
 p=argparse.ArgumentParser(description=__doc__)
 p.add_argument('--iso',type=Path,required=True)
 p.add_argument('--limit',type=int,default=64)
 p.add_argument('--receipt',type=Path,required=True)
 a=p.parse_args();path=a.iso.resolve();out=a.receipt.resolve()
 if path==out:raise SystemExit('Receipt must not overwrite the ISO')
 report={'scope':'Every ISO9660 directory record, including . and ..; no silent truncation permitted',
         'iso':str(path),'limit':a.limit,'checker_sha256':sha(Path(__file__)),'passed':False}
 try:
  report.update(iso_bytes=path.stat().st_size,iso_sha256=sha(path))
  report.update(audit_iso(path,a.limit))
  if not report['passed']:report['error']='Directory record count exceeds compiled Jo FS capacity'
 except (ValueError,OSError,IndexError,RecursionError) as e:report['error']=str(e)
 out.parent.mkdir(parents=True,exist_ok=True)
 if out.exists() and out.stat().st_nlink>1:raise SystemExit('Refusing to overwrite a linked receipt')
 out.write_text(json.dumps(report,indent=2)+'\n')
 print(json.dumps({k:report[k]for k in ('iso','limit','passed','maximum_records','error')if k in report}))
 return 0 if report['passed'] else 1
if __name__=='__main__':sys.exit(main())
