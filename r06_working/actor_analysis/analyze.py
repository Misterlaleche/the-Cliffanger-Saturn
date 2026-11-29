#!/usr/bin/env python3
"""Read-only ROM/core/retirement analysis; writes only beside this script."""
from pathlib import Path
import csv
import hashlib
import json
from functools import lru_cache

HERE=Path(__file__).resolve().parent
ROOT=Path('/tmp/cliffhanger-r05/work/Edward_Randy_R04_7_Fases_Fuentes')
PROFILE=Path('/tmp/cliffhanger-r05/native_profile/profile02')
def sha(p):return hashlib.sha256(Path(p).read_bytes()).hexdigest()
rom=(ROOT/'project/cd/PROGRAM.BIN').read_bytes()
instructions=json.loads((HERE/'listing_base.json').read_text())
probes=list(csv.DictReader((HERE/'core_probe.tsv').open(),delimiter='\t'))
coverage=list(csv.DictReader((PROFILE/'host_groups/coverage.tsv').open(),delimiter='\t'))
total=283866
groups=[
 (0x62b56,0x62b6e,'Flag and X integration'),
 (0x62b6e,0x62b7c,'X velocity decrement'),
 (0x62b7c,0x62b8e,'Y integration'),
 (0x62b8e,0x62b9c,'Y velocity decrement'),
 (0x62b9c,0x62bac,'Velocity test and actor pointer store'),
 (0x62bac,0x62bde,'ROM lookup and X correction'),
 (0x62bde,0x62c34,'Y target selection and correction'),
 (0x62c34,0x62c66,'Sprite lookup and animation'),
 (0x62c66,0x62c68,'Return'),
]

def data_contract(i):
 pc=i['pc'];asm=i['assembly'];op=i['opcode']
 if pc==0x62b56:return ['W8(A5+0x11,1)']
 if pc in (0x62b64,0x62b84,0x62bd4,0x62c2a):
  off=4 if pc in (0x62b64,0x62bd4) else 8;src='D0' if pc<0x62bac else 'D1'
  return [f'R16(A5+0x{off:x})',f'R16(A5+0x{off+2:x})',f'W16(A5+0x{off:x},(old32+{src})>>16)',f'W16(A5+0x{off+2:x},old32+{src})']
 if pc in (0x62b68,0x62b88,0x62bd8,0x62c2e):
  off=4 if pc in (0x62b68,0x62bd8) else 8
  return [f'R16(A5+0x{off:x})',f'W16(A5+0x{off:x},read16&0x01ff)']
 if pc in (0x62b72,0x62b92):
  off=0x20 if pc==0x62b72 else 0x22
  return [f'R16(A5+0x{off:x})',f'W16(A5+0x{off:x},read16-D1.W)']
 if pc in (0x62b78,0x62b98):return [f'W16(A5+0x{0x2c if pc==0x62b78 else 0x2e:x},D7.W)']
 if pc==0x62baa:return ['W16(A5,D7>>16)','W16(A5+2,D7)']
 if pc==0x62bb4:return ['R16(A0+sign_extend16(D0.W)+2)']
 if pc==0x62bbc:return ['R16(A0+sign_extend16(D0.W))']
 if pc==0x62c4e:return ['R16(A0+sign_extend16(D0.W))','R16(A0+sign_extend16(D0.W)+2)','W16(A5+0x0c,read32>>16)','W16(A5+0x0e,read32)']
 if pc in (0x62c54,0x62c60):return ['R16(A5+0x24)','W16(A5+0x24,read16+0x80)']
 if pc==0x62c66:return ['R16(A7)','R16(A7+2)','A7 += 4; PC = read32']
 # One-read forms have one data access, except TST.L with two ordered words.
 import re
 m=re.search(r'\(0x([0-9a-f]+),A([56])\)',asm)
 if m:
  address=f'A{m[2]}+0x{int(m[1],16):x}'
  if asm.startswith('tst.l'):return [f'R16({address})',f'R16({address}+2)']
  return [f'R{8 if asm.startswith(("move.b","tst.b")) else 16}({address})']
 return []

by_pc={}
for i in instructions:
 pc=i['pc'];rows=[r for r in probes if int(r['pc'],16)==pc]
 assert len(rows)==64 and all(int(r['exception'])==0 and int(r['target_cycles'])==12345 for r in rows)
 assert all(int(r['opcode'],16)==i['opcode'] and int(r['ppc'],16)==pc for r in rows)
 next_cost=sorted({(int(r['next_pc'],16),int(r['cost'])) for r in rows})
 valid={int(r['fault_valid']) for r in rows};raw={int(r['fault_pc'],16) for r in rows}
 assert len(valid)==1 and len(raw)==1
 fv=next(iter(valid));fp=next(iter(raw))
 i['next']=[{'pc':n,'pc_hex':f'{n:06x}','guest_cycles':c} for n,c in next_cost]
 i['fault']={'valid':bool(fv),'raw_action':'set' if fv else 'preserve','raw_pc':fp if fv else None,'raw_pc_hex':f'{fp:06x}' if fv else None}
 i['bus_order']=data_contract(i)
 i['probe_sample_bus']=rows[0]['bus']
 observed=next((r for r in coverage if r['kind']=='instruction' and r['group']=='1' and int(r['pc'],16)==pc),None)
 entry=next((r for r in coverage if r['kind']=='entry' and r['group']=='1' and int(r['pc'],16)==pc),None)
 i['observed_retired']=int(observed['retired']) if observed else 0
 i['observed_guest_cycles']=int(observed['guest_cycles']) if observed else 0
 i['public_entries']=int(entry['attempts']) if entry else 0
 if observed:i['instruction_budget']={k:int(observed[k]) for k in ('min_budget','max_budget','at_least_65','at_least_81')}
 if entry:i['entry_budget']={k:int(entry[k]) for k in ('min_budget','max_budget','at_least_65','at_least_81')}
 if i['opcode']>>12==6 and observed:
  if (i['opcode']>>8)&15:
   taken=(i['observed_guest_cycles']-8*i['observed_retired'])//2
   assert i['observed_guest_cycles']==8*i['observed_retired']+2*taken
   i['observed_branch']={'taken':taken,'not_taken':i['observed_retired']-taken}
  else:i['observed_branch']={'taken':i['observed_retired'],'not_taken':0}
 else:
  if observed:assert i['observed_guest_cycles']==i['observed_retired']*next_cost[0][1]
 by_pc[pc]=i

@lru_cache(None)
def paths(pc,end=0x62c68):
 if pc==end or pc not in by_pc:return (0,0,0,0)
 data=[]
 for edge in by_pc[pc]['next']:
  lo,hi,nlo,nhi=paths(edge['pc'],end)
  data.append((edge['guest_cycles']+lo,edge['guest_cycles']+hi,nlo+1,nhi+1))
 return min(x[0] for x in data),max(x[1] for x in data),min(x[2] for x in data),max(x[3] for x in data)

group_rows=[]
for start,end,name in groups:
 sub=[i for i in instructions if start<=i['pc']<end]
 group_rows.append({'name':name,'start':start,'end_exclusive':end,'bytes':end-start,'static_heads':len(sub),'observed_heads':sum(i['observed_retired']>0 for i in sub),'retirements':sum(i['observed_retired'] for i in sub),'guest_cycles':sum(i['observed_guest_cycles'] for i in sub),'public_entries':sum(i['public_entries'] for i in sub),'path_bounds':paths(start,end)})
assert sum(g['retirements'] for g in group_rows)==total
assert sum(g['guest_cycles'] for g in group_rows)==3596474

pins=[]
for start,end,meaning in [(0x62b56,0x62c68,'Complete actor routine'),(0x62c68,0x62ce8,'Reachable sprite-pointer table after the original mask/add sequence'),(0x5a8ee,0x6a8f0,'All bytes reachable by both X-table word reads for any even signed 16-bit index after canonical LEA')]:
 data=rom[start:end]
 pins.append({'meaning':meaning,'start':start,'end_exclusive':end,'byte_count':len(data),'sha256':hashlib.sha256(data).hexdigest(),'bytes':data.hex() if len(data)<=512 else None})

result={
 'format':'r06-actor-routine-contract-1',
 'status':'Read-only design; independent core pins, not a candidate correctness or performance acceptance',
 'program':{'path':str(ROOT/'project/cd/PROGRAM.BIN'),'byte_count':len(rom),'sha256':sha(ROOT/'project/cd/PROGRAM.BIN')},
 'routine':{'start':0x62b56,'end_exclusive':0x62c68,'byte_count':274,'static_instruction_heads':77,'observed_instruction_heads':74,'full_path_cost_bounds':paths(0x62b56),'path_bounds_scope':'Conservative syntactic CFG bounds ignoring correlated branch conditions, not a claim that all extrema are reachable from one consistent data state.','unobserved_heads':[i['pc_hex'] for i in instructions if not i['observed_retired']]},
 'rom_pins':pins,
 'trace':{'file':str(PROFILE/'host_groups/coverage.tsv'),'sha256':sha(PROFILE/'host_groups/coverage.tsv'),'measured_jobs':600,'actor_calls':4470,'public_entries':9251,'public_entry_heads':70,'retired':total,'guest_cycles':3596474,'mean_guest_cycles_per_actor':3596474/4470,'scope':'Pre-fusion dense-collision F7 host coverage. Address/phase admission of a new kernel was not measured; guest cycles and retirements are not SH2 timing.'},
 'groups':group_rows,
 'candidates':[
  {'name':'Full resumable exact-head actor executor','heads':[i['pc'] for i in instructions],'potential_retirements':total,'potential_percent':100,'cycle_rule':'Execute an instruction iff budget>0 before it; subtract its exact cost, permit only that instruction to overshoot; stop at actual PC on exhaustion or safe per-instruction admission failure. Return after RTS even if budget remains.','maximum_original_instructions_per_call':paths(0x62b56)[3],'size_status':'No SH2 code size measured. Requires recovered overlay space beyond current 604-byte margin; may replace or supersede R05 prefix.'},
  {'name':'Shared X/Y update block through 62BAC','heads':[i['pc'] for i in instructions if i['pc']<0x62bac],'potential_retirements':sum(i['observed_retired'] for i in instructions if i['pc']<0x62bac),'potential_percent':sum(i['observed_retired'] for i in instructions if i['pc']<0x62bac)/total*100,'cycle_rule':'Same instruction-boundary resumption; stop before 62BAC.','path_bounds':paths(0x62b56,0x62bac),'size_status':'Not measured. Shared axis handlers plus existing math helpers reduce duplication, but do not claim fit without object/link size.'},
  {'name':'Resumable actor excluding RTS','heads':[i['pc'] for i in instructions if i['pc']<0x62c66],'potential_retirements':total-4470,'potential_percent':(total-4470)/total*100,'cycle_rule':'Same instruction-boundary resumption; leave stack/target handling at 62C66 to frozen core.','size_status':'Avoids stack and target checks; adds one early dispatcher return per completed actor.'},
  {'name':'Existing three-head R05 prefix','potential_retirements':25158,'potential_percent':25158/total*100,'cycle_rule':'Budgets>=81 at62B56 or>=65 at62B5C/62B7C; charges100/84 and early return.'}
 ],
 'admission':{
  'shared':'Preserve original er567_ready ABI, phase/order, model, PC, positive budget, interrupt, trace, stopped, exception, fault, callback and bus gates.',
  'heads':'Exactly the 77 ROM-verified starts; reject every other byte/word address. New internal heads must not be assumed to trigger inside the frozen generic batch.',
  'actor':'Conservative canonical even A5 span[0x194000,0x197fd0], covering0x30bytes; no 24-bit canonicalization unless explicitly proved and tested. Can narrow per-instruction spans for broader admission.',
  'world':'A6==0x194000 is a simple conservative guard and gives valid RAM for all A6 reads. Alternative: validate each actual access. A5/A6 overlap remains permitted and must retain ordered effects.',
  'indexed_reads':'Use current A0 and signed current D0.W at each instruction. Validate entire actual read before any read/store for that original instruction. Canonical LEAs imply ROM ranges, but arbitrary internal entry does not.',
  'rts':'Safest bounded alternative leaves RTS to generic. To admit RTS, validate even canonical A7 span4 and an even mapped return target; a conservative target==0xC4EE guard is justified by observed trace but must decline other targets before guest bus/state mutation. Guard peek must not emit duplicate data reads.',
  'decline':'Before any completed instruction return0 with CPU/raw fault/bus/board unchanged. After progress, commit the last completed original boundary and return1; do not execute or partially mutate the rejected instruction.'
 },
 'instructions':instructions,
 'independent_probe':json.loads((HERE/'core_probe_receipt.json').read_text()),
 'validation_needed':[
  'Drive candidate via production erov_entry/public gateway, not only a bypass helper; retain R05 prefix oracle unchanged.',
  'Differential versus unchanged m68k_step for every static head including the three unobserved heads; compare every original budget boundary and forced branch path.',
  'Compare serialized CPU plus raw fault_pc/fault_pc_valid and all auxiliary fault/exception fields; compare complete board/device/dirty state and ordered byte/word data accesses.',
  'Cover all CCRs, signed endpoints, unsigned carry, word overflow, D0/D1 high-half preservation, nonzero D7, intermediate unmasked long writes, same-RAM A5/A6/A7 aliasing, odd/indexed/edge addresses and safe mid-run fallback.',
  'Run the isolated production gateway membership proof for every screened PC and unchanged legacy exclusions.',
  'Size gate, joined full-state route and uninstrumented native A/B remain separate acceptance requirements.'
 ]
}
(HERE/'actor_contract.json').write_text(json.dumps(result,indent=2)+'\n')
with (HERE/'actor_listing.tsv').open('w') as f:
 f.write('pc\tbytes\tassembly\tguest_cycles\tnext_pc\tfault_valid\tfault_raw\tobserved_retired\tpublic_entries\tbus_order\n')
 for i in instructions:f.write('\t'.join([i['pc_hex'],i['bytes'],i['assembly'],','.join(str(e['guest_cycles']) for e in i['next']),','.join(e['pc_hex'] for e in i['next']),str(int(i['fault']['valid'])),i['fault']['raw_pc_hex'] or 'preserve',str(i['observed_retired']),str(i['public_entries']),'; '.join(i['bus_order'])])+'\n')
before=json.loads((HERE/'source_hashes_before.json').read_text())
unchanged={p:sha(p)==value for p,value in before.items()}
(HERE/'read_only_receipt.json').write_text(json.dumps({'source_unchanged':all(unchanged.values()),'sources':unchanged},indent=2)+'\n')
assert all(unchanged.values())
print(json.dumps({'static_heads':77,'observed_heads':74,'unobserved_heads':result['routine']['unobserved_heads'],'path_bounds_cycles_min_max_instructions_min_max':paths(0x62b56),'groups':group_rows,'candidates':[{k:c[k] for k in ('name','potential_retirements','potential_percent')} for c in result['candidates']],'read_only':True},indent=2))
