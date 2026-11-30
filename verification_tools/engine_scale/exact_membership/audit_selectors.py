#!/usr/bin/env python3
"""Fail-closed extraction of every reachable frozen translated() entry.

The pinned source has 417 page routes, 125 live page functions and 28 RAM
specializations with identical generic selectors. Both plain switches and
computed-goto tables are consumed and checked completely.
"""
import hashlib,json,re
from pathlib import Path

TRANSLATED_SHA='4d3e95cb1a1c4e35a66b8f76f9a677a7942d2609d3f3c342cca3382329527f4c'
MEMBERSHIP_SHA='8916733fd547c46e2dbca99905eea122598568de62f90a68acf8c3c024902a03'
LIMIT=0x68400
def sha(data):return hashlib.sha256(data).hexdigest()
def no_comments(text):return re.sub(r'/\*.*?\*/|//[^\n]*','',text,flags=re.S)
def compact(text):return re.sub(r'\s+','',no_comments(text))
def close_brace(text,opening):
 # The entry-selector regions contain no braces inside string literals.
 # Replace comments/strings before scanning complete function bodies.
 masked=re.sub(r'/\*.*?\*/|//[^\n]*|"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'',lambda m:' '*len(m.group()),text,flags=re.S)
 depth=0
 for index in range(opening,len(text)):
  if masked[index]=='{':depth+=1
  elif masked[index]=='}':
   depth-=1
   if not depth:return index
 raise ValueError('Unclosed source brace')
def audit(root):
 root=Path(root);path=root/'project/logic/translated.inc';raw=path.read_bytes()
 if sha(raw)!=TRANSLATED_SHA:raise ValueError('Frozen translated source pin mismatch')
 source=raw.decode();definitions={};rows=[];shadows=[]
 pattern=r'^static[^\n]*\bint\s+(fp\d+(?:_generic)?)\(unsigned pc\)\{'
 matches=list(re.finditer(pattern,source,re.M));assert len(matches)==153
 allowed_helpers={'transfer_words','copy_longs','fill_longs','sprite_chain_28_0','sprite_chain_34_1','palette_loop','clear_unused_sprites'}
 for match in matches:
  name=match[1];opening=match.end()-1;ending=close_brace(source,opening);body=source[opening+1:ending]
  selector=re.search(r'switch\s*\(pc\)\s*\{',body);assert selector,name
  switch_end=close_brace(body,selector.end()-1)
  prefix=body[:selector.start()];selection=body[selector.end():switch_end]
  flat=compact(prefix);fallback=None
  ram=re.match(r'u16\*ram_base=ram_inv_base\(A\(([56])\),0u,(\d+)u\);if\(!ram_base\)return(fp\d+_generic)\(pc\);',flat)
  if ram:fallback=ram[3];flat=flat[ram.end():]
  initial='unsignedsr=cpu.sr;intcycles=0;';assert flat.startswith(initial),(name,'unexpected prelude')
  flat=flat[len(initial):]
  entries=[];offset_table=None
  if flat:
   header=re.match(r'#ifdefER_SATURN_Static_assert\(sizeof\(signedshort\)==2,"SH-2dispatchoffsetsmustbe16bits"\);staticconstsignedshort(er15_offsets_\w+)\[(\d+)\]=#elsestaticconst__PTRDIFF_TYPE__\1\[\2\]=#endif\{',flat)
   assert header,(name,'unknown compact prefix',flat[:160])
   table_name,count=header[1],int(header[2]);end=flat.index('};',header.end());values=flat[header.end():end]
   table={};position=0
   term=re.compile(r'\[(\d+)\]=&&((?:L|R15Native)\d+)-&&R15DispatchMiss,')
   while position<len(values):
    item=term.match(values,position);assert item,(name,'unconsumed compact initializer',values[position:position+80])
    index=int(item[1]);assert index<count and index not in table;table[index]=item[2];position=item.end()
   rest=flat[end+2:];delta=re.match(r'unsigneder15_delta=pc-(\d+)u;if\(\(er15_delta&1u\)\|\|er15_delta>=(\d+)u\)return0;',rest)
   assert delta,(name,'unknown range guard');base,span=int(delta[1]),int(delta[2]);assert span==count*2
   expected=f'#ifdefER_SATURNgoto*(&&R15DispatchMiss+*(constsignedshort*)((constunsignedchar*){table_name}+er15_delta));#elsegoto*(&&R15DispatchMiss+{table_name}[er15_delta>>1]);#endif'
   assert rest[delta.end():]==expected,(name,'unknown computed dispatch')
   offset_table={'name':table_name,'base':base,'count':count,'entries':table}
  content=compact(selection);position=0;actions={};native_labels=set();default_seen=False
  action=re.compile(r'case(\d+):(gotoL\d+;|return([a-zA-Z_][a-zA-Z0-9_]*)\([^;{}]*\);)')
  while position<len(content):
   native=re.match(r'R15Native(\d+):',content[position:])
   if native:native_labels.add(int(native[1]));position+=native.end();continue
   if content.startswith('R15DispatchMiss:',position):position+=len('R15DispatchMiss:');continue
   if content.startswith('default:return0;',position):
    assert not default_seen;default_seen=True;position+=len('default:return0;');continue
   item=action.match(content,position);assert item,(name,'unconsumed switch selector',content[position:position+100])
   pc=int(item[1]);assert not(pc&1) and pc not in actions
   if item[2].startswith('goto'):assert item[2]==f'gotoL{pc};'
   else:assert item[3] in allowed_helpers,(name,'unrecognized native helper',item[3])
   actions[pc]=item[2];position=item.end()
  assert default_seen and actions,name
  if offset_table:
   table=offset_table['entries'];base=offset_table['base']
   assert {base+2*index for index in table}==set(actions),(name,'native/portable head mismatch')
   for index,label in table.items():
    pc=base+index*2
    expected=f'L{pc}' if actions[pc].startswith('goto') else f'R15Native{pc}'
    assert label==expected,(name,pc,label,expected)
   assert native_labels=={pc for pc,a in actions.items() if a.startswith('return')}
  else:assert not native_labels,name
  definitions[name]={'heads':set(actions),'fallback':fallback,'compact':bool(offset_table)}
  # Independent C selector witness: preserve the original switch text and
  # labels, replace only a proved terminal action with `return 1`.
  shadow_selection=re.sub(r'case (\d+):(goto L\d+;|return [^;{}]+;)',lambda m:'case '+m[1]+':return 1;',selection)
  assert len(re.findall(r'case \d+:return 1;',shadow_selection))==len(actions)
  shadows.append(f'static int witness_{name}(unsigned pc){{switch(pc){{{shadow_selection}}}}}\n')
  rows.append({'function':name,'source_first_line':source.count('\n',0,match.start())+1,'source_function_sha256':sha(source[match.start():ending+1].encode()),'head_count':len(actions),'heads':sorted(actions),'ram_fallback':fallback,'computed_selector_checked':bool(offset_table)})
 vector=re.search(r'static er16_page_fn const er16_pages\[417\]=\{(.*?)\};',source,re.S);assert vector
 mapping=[];cursor=0
 term=re.compile(r'\s*(fp\d+|er16_dispatch_miss),\s*/\*\s*(\d+)\s*\*/')
 while cursor<len(vector[1]):
  if not vector[1][cursor:].strip():break
  item=term.match(vector[1],cursor);assert item,'Unconsumed page table entry';assert int(item[2])==len(mapping);mapping.append(item[1]);cursor=item.end()
 assert len(mapping)==417
 expected_dispatch='staticinttranslated(unsignedintpc){if(pc>=427008u)return0;#ifdefER_SATURN_Static_assert(sizeof(er16_page_fn)==4,"Nativepagepointersize");return(*(er16_page_fnconst*)((constunsignedchar*)er16_pages+((pc>>8)&~3u)))(pc);#elsereturner16_pages[pc>>10](pc);#endif}'
 assert compact(source[source.index('static int translated(unsigned int pc)'):])==expected_dispatch
 assert 'staticinter16_dispatch_miss(unsignedpc){(void)pc;return0;}' in compact(source)
 heads=set();live_pages=0;fallbacks=0
 for page,name in enumerate(mapping):
  if name=='er16_dispatch_miss':continue
  live_pages+=1;record=definitions[name];current=record['heads']
  if record['fallback']:
   fallbacks+=1;assert definitions[record['fallback']]['heads']==current,(name,'RAM/generic selector mismatch')
  assert all(pc>>10==page for pc in current),(name,'cross-page dispatch entry')
  heads.update(current)
 assert len(heads)==2141 and live_pages==125 and fallbacks==28
 old=(root/'project/logic/legacy_membership.inc').read_bytes();assert sha(old)==MEMBERSHIP_SHA
 old_text=old.decode();start=old_text.index('er_legacy_buckets_16[3336]');end=old_text.index('static inline int')
 buckets=bytes(int(value,16) for value in re.findall(r'0x([0-9a-f]{2})',old_text[start:end]));assert len(buckets)==3336
 coarse={pc for pc in range(0,LIMIT,2) if buckets[pc>>7]&(1<<((pc>>4)&7))};assert heads<=coarse
 proof={'format':'r06-exact-legacy-selector-proof-v1','base_commit':'9d0293255f759e2ef538429827c405714d16f093','translated_sha256':TRANSLATED_SHA,'membership_sha256':MEMBERSHIP_SHA,'page_count':417,'live_pages':live_pages,'functions_fully_parsed':len(rows),'ram_fallback_pairs_with_identical_heads':fallbacks,'real_even_heads':len(heads),'coarse_even_candidates':len(coarse),'removable_false_positive_even_pcs':len(coarse-heads),'omitted_heads':0,'unresolved_conservative_pages':[],'logical_bitmap_bytes':LIMIT//16,'functions':rows}
 witness=''.join(shadows)+'static int witness_miss(unsigned pc){(void)pc;return 0;}\ntypedef int(*witness_fn)(unsigned);\nstatic witness_fn const witness_pages[417]={\n'+','.join('witness_miss' if name=='er16_dispatch_miss' else 'witness_'+name for name in mapping)+'};\nstatic int witness_translated(unsigned pc){return pc>=427008u?0:witness_pages[pc>>10](pc);}\n'
 return proof,heads,witness
