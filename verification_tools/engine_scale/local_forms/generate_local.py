#!/usr/bin/env python3
"""Inject six specializations only at their original R06 family branches."""
import argparse,difflib,hashlib,json,re
from pathlib import Path
from local_forms import FORMS,MEMORY_FORMS

HERE=Path(__file__).resolve().parent
PINS={'project/logic/fast_cpu.inc':'ab418ab892402c73ddccc90231efb0981e5da1e5bd8634c3340a0fd43e82ef1c',
 'project/logic/board.c':'f86468822b7035cb5c4dc1475b0819a7f745b49332f3b536ea78e770183ff466',
 'phase567/cpu/er567_board.c':'712728fd82f29de2f8ea1abdbd2f9347b787ee13f4dbcbb28b649a3048bca753'}
FINISH=' cpu.pc=next;cpu.ppc=pc;cpu.ir=op;cpu.sr=sr;cpu.cycles_remaining-=cost;\n return 1;\n'
def sha(data):return hashlib.sha256(data).hexdigest()
def admission_proof():
 counts=[0]*6
 for op in range(65536):
  f=op>>12;mode=(op>>3)&7;dm=(op>>6)&7;size=[1,2,4,8][(op>>6)&3];kind=(op>>8)&15
  local=[f==0 and kind==2 and size==2 and mode==0,f==0 and kind==2 and size==2 and mode==5,
         f==3 and dm==5 and mode==0,f==1 and dm==0 and mode==5,
         f==13 and size==4 and mode==5 and bool(op&0x100),f==13 and size==2 and mode==0 and not(op&0x100)]
  exact=[op&0xfff8==0x0240,op&0xfff8==0x0268,op&0xf1f8==0x3140,op&0xf1f8==0x1028,op&0xf1f8==0xd1a8,op&0xf1f8==0xd040]
  assert local==exact,hex(op)
  counts=[a+int(b) for a,b in zip(counts,local)]
 return counts
def outlined_source(forms):
 text='''/* Optional split layout: each caller has already proved its exact form.
 * These helpers perform no family/size/mode selector or readiness test. */
'''
 for name,metadata in MEMORY_FORMS.items():
  fragment=forms[name];arguments='unsigned pc,unsigned op'+(',unsigned source' if metadata['source_arg'] else '')
  values={'reg':'reg=op&7u','dreg':'dreg=(op>>9)&7u','source':'source','dest':'dest','result':'result'}
  used=set(re.findall(r'\b(reg|dreg|source|dest|result)\b',fragment))
  if metadata['source_arg']:used.discard('source')
  declarations=','.join(values[key] for key in values if key in used)
  text+=f'static __attribute__((noinline,noclone,optimize("Os"))) int er_local_{name}({arguments})\n{{\n unsigned next=pc+{metadata["next"]}u,sr=cpu.sr,cost=0;\n'
  if declarations:text+=' unsigned '+declarations+';\n'
  text+=fragment+' return 0;\nfinish:\n'+FINISH+'}\n'
 return text
def generate(root,output,layout='inline',check=False,address_layout='physical'):
 root=Path(root).resolve();output=Path(output).resolve();assert layout in ('inline','split')
 source={name:(root/name).read_bytes() for name in PINS}
 for name,pin in PINS.items():
  if sha(source[name])!=pin:raise ValueError('R06 source pin mismatch: '+name)
 assert address_layout in ('physical','offset')
 forms=dict(FORMS)
 if address_layout=='offset':
  for name in MEMORY_FORMS:
   fragment=forms[name]
   fragment=fragment.replace('unsigned local_physical=local_address&0xffffffu;','unsigned local_offset=(local_address&0xffffffu)-0x194000u;')
   fragment=fragment.replace('local_physical-0x194000u','local_offset').replace('(local_physical&0x3fffu)','local_offset').replace('local_physical&','local_offset&')
   assert 'local_physical' not in fragment
   forms[name]=fragment
 original=source['project/logic/fast_cpu.inc'].decode();fast=original;changes=[]
 def replace_once(old,new):
  nonlocal fast
  if fast.count(old)!=1:raise ValueError('Ambiguous original insertion: '+old[:90])
  fast=fast.replace(old,new,1);changes.append((old,new))
 def body(name):
  if layout=='inline' or name not in MEMORY_FORMS:return forms[name]
  args='pc,op'+(',source' if MEMORY_FORMS[name]['source_arg'] else '')
  return f'\n   if(er_local_{name}({args}))return 1;\n'
 define='''/* Only the six local form branches below evaluate these specializations.
 * The optional observer is compiled away in ordinary builds. */
#ifndef ER_LOCAL_HIT
#define ER_LOCAL_HIT(id) ((void)0)
#endif
'''
 helper=define+(outlined_source(forms) if layout=='split' else '')
 signature='static __attribute__((always_inline)) inline int er09_instruction(unsigned pc,unsigned op,unsigned *pending)'
 replace_once(signature,'#include "er_local_forms.inc"\n'+signature)
 anchor='  if(dmode<=1){\n'
 replace_once(anchor,anchor+'   if(size==1&&mode==5&&dmode==0){'+body('move_byte')+'   }\n')
 anchor='  if(mode<=1){\n   source=mode==0?D(reg):A(reg);\n'
 replace_once(anchor,anchor+'   if(size==2&&mode==0&&dmode==5){'+body('move_word')+'   }\n')
 anchor='  if(!er10_operand(&ea,code,size,&next,kind==12?1:2))return 0;\n'
 insertion='  if(kind==2&&size==2){\n   if(mode==0){'+body('andi_reg')+'   }\n   if(mode==5){'+body('andi_mem')+'   }\n  }\n'
 replace_once(anchor,insertion+anchor)
 anchor=' case 8:case 9:case 11:case 12:case 13:{\n'
 insertion=' case 13:\n  if(size==2&&mode==0&&!(op&0x100u)){'+body('add_word')+'  }\n  if(size==4&&mode==5&&(op&0x100u)){'+body('add_long')+'  }\n  /* Other ADD shapes retain the common arithmetic path below. */\n case 8:case 9:case 11:case 12:{\n'
 replace_once(anchor,insertion)
 inverse=fast
 for old,new in reversed(changes):
  if inverse.count(new)!=1:raise ValueError('Ambiguous inverse')
  inverse=inverse.replace(new,old,1)
 if inverse!=original:raise ValueError('Original exact inverse failed')
 board=source['project/logic/board.c'].decode().replace('#include "fast_cpu.inc"','#include "er_local_fast.inc"',1)
 adapter=source['phase567/cpu/er567_board.c'].decode().replace('#include "../../project/logic/board.c"','#include "er_local_board.inc"',1)
 files={'er_local_fast.inc':fast,'er_local_forms.inc':helper,'er_local_board.inc':board,'er_local_adapter.c':adapter,
 'fast_cpu.diff':''.join(difflib.unified_diff(original.splitlines(True),fast.splitlines(True),fromfile='R06/fast_cpu.inc',tofile=layout+'/er_local_fast.inc'))}
 manifest={'format':'r06-local-generic-forms-v1','base_commit':'9d0293255f759e2ef538429827c405714d16f093','layout':layout,'address_layout':address_layout,'input_sha256':PINS,'original_inverse_exact':True,'opcode_truth_table_cases':65536,'selected_encodings_per_form':admission_proof(),
 'generator_sha256':sha(Path(__file__).read_bytes()),'forms_source_sha256':sha((HERE/'local_forms.py').read_bytes()),
 'shared_finish':layout=='inline','global_opcode_gate':False,'second_shape_selector':False,
 'fallback':'RAM-only specialization; misses leave operand/state unchanged and may repeat immutable extension reads in the original body.',
 'outputs_sha256':{name:sha(text.encode()) for name,text in files.items()}}
 files['manifest.json']=json.dumps(manifest,indent=2)+'\n'
 if check:
  for name,text in files.items():
   if not (output/name).is_file() or (output/name).read_text()!=text:raise ValueError('Generated output mismatch: '+name)
 else:
  output.mkdir(parents=True,exist_ok=True)
  for name,text in files.items():(output/name).write_text(text)
 return manifest
def main():
 p=argparse.ArgumentParser();p.add_argument('--root',type=Path,required=True);p.add_argument('--output',type=Path,required=True);p.add_argument('--layout',choices=['inline','split'],default='inline');p.add_argument('--address-layout',choices=['physical','offset'],default='physical');p.add_argument('--check',action='store_true');a=p.parse_args()
 print(json.dumps(generate(a.root,a.output,a.layout,a.check,a.address_layout),indent=2))
if __name__=='__main__':main()
