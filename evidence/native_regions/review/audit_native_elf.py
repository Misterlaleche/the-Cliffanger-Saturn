#!/usr/bin/env python3
"""Read-only inspection of linked SH-2 code. This does not execute a CPU."""
import argparse,collections,hashlib,json,re,struct
from pathlib import Path
import capstone

def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def read_elf(p):
 b=p.read_bytes();endian='>' if b[5]==2 else '<'
 h=struct.unpack_from(endian+'16sHHIIIIIHHHHHH',b)
 assert b[:4]==b'\x7fELF' and b[4]==1 and h[2]==42
 ss=[struct.unpack_from(endian+'IIIIIIIIII',b,h[6]+i*h[11]) for i in range(h[12])]
 syms={}
 for s in ss:
  if s[1]!=2:continue
  t=ss[s[6]];strings=b[t[4]:t[4]+t[5]]
  for i in range(0,s[5],s[9]):
   no,val,size,info,other,sec=struct.unpack_from(endian+'IIIBBH',b,s[4]+i)
   name=strings[no:strings.find(b'\0',no)].decode()
   syms[name]={'address':val,'size':size,'section':sec,'type':info&15}
 def contents(address,size):
  for s in ss:
   if s[1]!=8 and s[3]<=address and address+size<=s[3]+s[5]:
    off=s[4]+address-s[3];return b[off:off+size]
  raise ValueError(hex(address))
 return syms,contents

p=argparse.ArgumentParser();p.add_argument('--elf',type=Path,required=True);p.add_argument('--out',type=Path,required=True);p.add_argument('--version',choices=['v1','v2','v3'],required=True);p.add_argument('--assembly',type=Path);a=p.parse_args()
a.out.mkdir(exist_ok=True);syms,contents=read_elf(a.elf)
symbol=syms['_er_native_objects'];start=symbol['address'];size=symbol['size'];body=contents(start,size)
md=capstone.Cs(capstone.CS_ARCH_SH,capstone.CS_MODE_BIG_ENDIAN|capstone.CS_MODE_SH2);md.skipdata=True
lines=[f'{ad:08x}: {mn:10} {ops}' for ad,n,mn,ops in md.disasm_lite(body,start)]
(a.out/'er_native_objects.asm.txt').write_text('Unreachable embedded literal pools are also decoded below; use recorded code intervals for instruction counts.\n'+'\n'.join(lines)+'\n')
report={'scope':'Read-only static inspection of the linked SH-2 ELF; no emulation, no performance timing claim.','version':a.version,'elf':str(a.elf),'elf_sha256':sha(a.elf),'kernel':symbol,'kernel_code_sha256':hashlib.sha256(body).hexdigest(),'core_symbols':{k:v for k,v in syms.items() if k.startswith(('_er09_run.','_er_scale_trusted_executor','_er13_overlay_executor','_cpu'))},'stack_local_reservation_bytes':248,'saved_registers':['r8','r9','r10','r11','r12','r13','r14','PR'],'total_stack_frame_bytes':280}
if a.version=='v3':
 report['stack_local_reservation_bytes']=20;report['total_stack_frame_bytes']=52
 assert a.assembly
 assembly_text=a.assembly.read_text()
 prologue=assembly_text.split('_er_native_objects:\n',1)[1].split('.L166:',1)[0]
 assert re.findall(r'add\s+#(-[0-9]+),r15',prologue)==['-20']
 preparation=prologue.split('.L1530:\n',1)[1]
 instructions=[s for s in preparation.splitlines() if s.startswith('\t') and not s.lstrip().startswith('.')]
 report['post_guard_pre_dispatch_instructions']=len(instructions)
 report['post_guard_pre_dispatch_assembly_labels']=['.L1530','.L166']
 report['post_guard_pre_dispatch_instructions_text']=instructions
if a.version=='v1':
 intervals=[(0x6015782,0x60158fa),(0x6015988,0x6015b5a)]
 counts=[]
 for begin,end in intervals:
  ins=list(md.disasm_lite(contents(begin,end-begin),begin))
  assert len(ins)==(end-begin)//2 and not any(x[2]=='.byte' for x in ins)
  counts.append({'start':hex(begin),'end_exclusive':hex(end),'instructions':len(ins),'mnemonics':dict(collections.Counter(x[2] for x in ins))})
 report['post_guard_pre_dispatch_intervals']=counts
 report['post_guard_pre_dispatch_instructions']=sum(x['instructions'] for x in counts)
 report['entry_through_success_guard_instructions']=(0x601577a-start)//2
 report['sampled_pcs']=[{'pc':'0x06015700','classification':'Function prologue; saves r11.'},{'pc':'0x06015788','classification':'After all guards; initializes local SR before preparatory address calculations.'},{'pc':'0x06015ae2','classification':'After all guards; preparatory address calculations before first PC switch comparison.'}]
if a.assembly:
 text=a.assembly.read_text().split('_er_native_objects:\n',1)[1].split('\n\t.size\t_er_native_objects,',1)[0]
 report['assembly_path']=str(a.assembly);report['assembly_sha256']=sha(a.assembly)
 report['assembly_external_literal_references']=dict(collections.Counter(re.findall(r'^\s*\.long\s+(_[^\n]+)',text,re.M)))
 report['assembly_jsr_sites']=len(re.findall(r'^\s*jsr\s',text,re.M))
(a.out/'receipt.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2))
