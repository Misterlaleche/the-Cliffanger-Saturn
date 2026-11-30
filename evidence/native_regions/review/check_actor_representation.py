#!/usr/bin/env python3
"""Independently reverse the V3 address representation and compare group code."""
from pathlib import Path
import re,hashlib,json,shutil,subprocess
r=Path(__file__).resolve().parent
old=(r/'v1.inc').read_text();new=(r/'v3.inc').read_text()
def region(s):return s.split(' for(;;){\n',1)[1].split('\ndone:',1)[0]
a,b=region(old),region(new)
b=re.sub(r'\beno_a([rw][124])\(actor_words,actor,(0x[0-9a-f]+|[0-9]+)(?=[,)])',r'eno_\1(actor+\2',b)
b=re.sub(r'\beno_apeek4\(actor_words,(0x[0-9a-f]+|[0-9]+)\)',r'eno_peek4(actor+\1)',b)
b=re.sub(r'actor_words\[(0x[0-9a-f]+|[0-9]+)/2\]',r'board.ram[(actor+\1-0x194000u)>>1]',b)
b=re.sub(r'\b(ADD_LONG|SUB_LONG|MASK_WORD)\((0x[0-9a-f]+|[0-9]+),',r'\1(actor+\2,',b)
assert a==b
accesses=[]
for kind,width,off in re.findall(r'\beno_a([rw])([124])\(actor_words,actor,(0x[0-9a-f]+|[0-9]+)',region(new)):
 size=int(width);offset=int(off,0)
 assert offset+size<=64 and (size==1 or offset%2==0)
 accesses.append((kind,size,offset))
for macro,off in re.findall(r'\b(ADD_LONG|SUB_LONG|MASK_WORD)\((0x[0-9a-f]+|[0-9]+),',region(new)):
 size=2 if macro=='MASK_WORD' else 4;offset=int(off,0)
 assert offset+size<=64 and offset%2==0
assert not re.search(r'NA\(5\)\s*(?:=|\+=|-=|\+\+|--)',region(new))
receipt={
 'v1_sha256':hashlib.sha256(old.encode()).hexdigest(),
 'v3_sha256':hashlib.sha256(new.encode()).hexdigest(),
 'inverse_actor_representation_restores_v1_group_body_exactly':a==b,
 'direct_actor_accesses':len(accesses),
 'all_actor_offsets_in_validated_64_byte_span':True,
 'all_actor_word_long_offsets_even':True,
 'a5_not_written_inside_kernel':True,
 'maximum_direct_actor_byte_address_offset':max(off+size-1 for _,size,off in accesses),
 'new_restrict_annotations':bool(re.search(r'\brestrict\b',new.split('static __attribute__((noinline')[1]))
}
(r/'v3_representation_receipt.json').write_text(json.dumps(receipt,indent=2)+'\n');print(json.dumps(receipt,indent=2))
g=r/'generation_v3';g.mkdir(exist_ok=True)
shutil.copy2(r/'v1.inc',g/'er_native_objects.inc');shutil.copy2(r/'make_actor_words.py',g/'make_actor_words.py')
p=subprocess.run(['python3',str(g/'make_actor_words.py')],capture_output=True,text=True);assert p.returncode==0
v=(g/'er_native_objects_actor_words.inc').read_bytes();assert v==(r/'v3.inc').read_bytes()
receipt={'command':['python3',str(g/'make_actor_words.py')],'returncode':p.returncode,'stdout':p.stdout,'generated_matches_v3':True,'generated_sha256':hashlib.sha256(v).hexdigest()}
(r/'v3_generation_receipt.json').write_text(json.dumps(receipt,indent=2)+'\n')
