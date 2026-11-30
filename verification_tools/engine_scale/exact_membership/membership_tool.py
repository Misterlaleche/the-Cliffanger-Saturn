#!/usr/bin/env python3
"""Generate and verify the fixed R06 exact-membership implementation.

Usage: python3 membership_tool.py --source R06_TREE --output NEW_DIRECTORY
Only the output directory is written. Production includes contain no absolute
paths. Test include paths are derived explicitly from these CLI arguments.
"""
import argparse,difflib,hashlib,json,re,subprocess
from pathlib import Path
from audit_selectors import audit,close_brace,LIMIT,TRANSLATED_SHA,MEMBERSHIP_SHA
from guarded_boundary import SOURCE_PINS,patch_fast
from render_exact import generate as render_exact

PACKAGE=Path(__file__).resolve().parent
SELECTED={
 'er_exact_legacy_membership.inc':'ae451f00b34c96e279faec8f460f077b5306c6574752457a4a3137befa1bc78e',
 'er_exact_fast.inc':'d3413b732db7dba69f22d040d77927f6d9fd87df0e9ec4f83044a451a918c726'}
DIFFERENTIAL_SHA='4440ff7f0a547fb6732aba0c904c04f166dda6dfa553992a8f1bbc73e857a22f'
def digest(data):return hashlib.sha256(data).hexdigest()
def sha(path):return digest(Path(path).read_bytes())
def dump(path,value):path.write_text(json.dumps(value,indent=2)+'\n')
def include(path):return '#include '+json.dumps(str(Path(path).resolve()))+'\n'
def source_pins(source):
 compiler_pins=json.loads((PACKAGE/'compiler_inputs_sha256.json').read_text())
 pins={**compiler_pins,**SOURCE_PINS,'project/logic/translated.inc':TRANSLATED_SHA,'project/logic/legacy_membership.inc':MEMBERSHIP_SHA,'tests/cpu/fast_cpu_differential.c':DIFFERENTIAL_SHA}
 for relative,expected in pins.items():
  if sha(source/relative)!=expected:raise ValueError('R06 input pin mismatch: '+relative)
 return pins
def prepare(source):
 pins=source_pins(source);proof,heads,witness=audit(source)
 files=render_exact(source);files['table_generation.json']=files.pop('generation.json')
 original=(source/'project/logic/fast_cpu.inc').read_text();fast=patch_fast(original)
 files['er_exact_fast.inc']=fast.encode()
 for name,expected in SELECTED.items():assert digest(files[name])==expected,(name,'Selected source identity changed')
 files['fast.diff']=''.join(difflib.unified_diff(original.splitlines(True),fast.splitlines(True),fromfile='R06/project/logic/fast_cpu.inc',tofile='selected/er_exact_fast.inc')).encode()
 old_text=(source/'project/logic/legacy_membership.inc').read_text()
 old_match=re.search(r'er_legacy_buckets_16\[3336\]=\{(.*?)\};',old_text,re.S);assert old_match
 old=bytes(int(h,16) for h in re.findall(r'0x([0-9a-f]{2})',old_match[1]));assert len(old)==3336
 exact_match=re.search(r'er_legacy_buckets_exact\[26688\]=\{(.*?)\};',files['er_exact_legacy_membership.inc'].decode(),re.S);assert exact_match
 exact=bytes(int(h,16) for h in re.findall(r'0x([0-9a-f]{2})',exact_match[1]));assert len(exact)==26688
 differences=[pc for pc in range(0,LIMIT,16) if bool(old[pc>>7]&(1<<((pc>>4)&7)))!=bool(exact[pc>>4])];assert not differences
 coarse={pc for pc in range(0,LIMIT,2) if old[pc>>7]&(1<<((pc>>4)&7))}
 intersection={pc for pc in coarse-heads if 0x518<=pc<=0xdbc or 0x5d1e0<=pc<=0x5df1c or 0x62b56<=pc<=0x62c66}
 assert intersection==set(range(0xdb0,0xdbe,2))
 metadata={'format':'r06-portable-exact-membership-generation-v1','base_commit':proof['base_commit'],'source_pins':pins,
  'selected_sources_sha256':SELECTED,'original_fast_inverse_exact':True,'table_bytes':26688,'old_table_bytes':3336,'data_delta_bytes':23352,'mask_bytes':8,
  'coarse_nonzero_equivalence':{'buckets_compared':26688,'differences':0,'nonzero_buckets':sum(bool(b) for b in exact)},
  'public_collision_priority_pcs':[f'{pc:06x}' for pc in sorted(intersection)],
  'source_path_required_explicitly':True,'production_headers_have_absolute_includes':False,
  'outputs':{name:{'bytes':len(raw),'sha256':digest(raw)} for name,raw in files.items()}}
 files['generation.json']=(json.dumps(metadata,indent=2)+'\n').encode()
 return files,metadata
def namespaced_membership(path,prefix):
 names=('er_legacy_candidate','er_legacy_masks','er_legacy_buckets_exact','er_legacy_buckets_16')
 return '#undef ER09_LEGACY_MEMBERSHIP_INCLUDED\n'+''.join(f'#define {name} {prefix}_{name}\n' for name in names)+include(path)+''.join(f'#undef {name}\n' for name in names)
def compile_c(command,out):
 with (out/'compile.log').open('wb') as log:result=subprocess.run(command,stdout=log,stderr=subprocess.STDOUT)
 dump(out/'compile.json',{'command':command,'returncode':result.returncode})
 if result.returncode:raise RuntimeError('Host compile failed; see '+str(out/'compile.log'))
def execute(binary,args,out,label):
 result=subprocess.run([str(binary),*args],capture_output=True)
 (out/f'{label}.stdout.log').write_bytes(result.stdout);(out/f'{label}.stderr.log').write_bytes(result.stderr)
 receipt={'command':[str(binary),*args],'returncode':result.returncode,'result':json.loads(result.stdout),'binary_sha256':sha(binary)}
 dump(out/f'{label}.json',receipt);return receipt
def selector_tests(source,output,compiler):
 out=output/'tests/selector';out.mkdir(parents=True)
 text=(output/'er_exact_legacy_membership.inc').read_text();match=re.search(r'er_legacy_buckets_exact\[26688\]=\{(.*?)\};',text,re.S);assert match
 table=bytearray(int(h,16) for h in re.findall(r'0x([0-9a-f]{2})',match[1]));pc=0x9b48
 assert table[pc>>4]&(1<<((pc>>1)&7));table[pc>>4]&=~(1<<((pc>>1)&7))
 mutant=text[:match.start(1)]+'\n'+','.join(f'0x{x:02x}' for x in table)+'\n'+text[match.end(1):]
 (out/'omitted_head.inc').write_text(mutant)
 c='#include <stdio.h>\n#include <string.h>\n'
 c+=namespaced_membership(source/'project/logic/legacy_membership.inc','coarse')
 c+=namespaced_membership(output/'er_exact_legacy_membership.inc','exact')
 c+=namespaced_membership(out/'omitted_head.inc','omitted')
 c+=include(output/'original_selector_witness.inc')
 c+=r'''
int main(int argc,char **argv){
 int (*candidate)(unsigned)=exact_er_legacy_candidate;
 if(argc==2&&!strcmp(argv[1],"coarse"))candidate=coarse_er_legacy_candidate;
 else if(argc==2&&!strcmp(argv[1],"omitted"))candidate=omitted_er_legacy_candidate;
 else if(argc!=1)return 2;
 unsigned cases=0,heads=0,fp=0,fn=0;
 for(unsigned pc=0;pc<0x100000u;pc+=2){
  int original=witness_translated(pc),actual=!!candidate(pc);++cases;heads+=original;
  if(original&&!actual)++fn;if(actual&&!original)++fp;
 }
 const unsigned outside[]={0x100000u,0x68400u,0xab000000u,0xfffffffeu,0xffffffffu};
 for(unsigned i=0;i<sizeof outside/sizeof *outside;++i){++cases;if(candidate(outside[i]))++fp;}
 printf("{\"passed\":%s,\"cases\":%u,\"original_even_heads\":%u,\"false_positive_even\":%u,\"false_negative_even\":%u}\n",fp||fn?"false":"true",cases,heads,fp,fn);
 return fp||fn?1:0;
}
'''
 c_path=out/'selector.c';c_path.write_text(c);binary=out/'selector'
 compile_c([compiler,'-O2','-std=gnu99',str(c_path),'-o',str(binary)],out)
 green=execute(binary,[],out,'green');red=execute(binary,['coarse'],out,'red_coarse');omitted=execute(binary,['omitted'],out,'red_omitted_head')
 assert green['returncode']==0 and green['result']['passed'] and green['result']['cases']==524293 and green['result']['original_even_heads']==2141
 assert red['returncode']==1 and red['result']['false_positive_even']==10379 and red['result']['false_negative_even']==0
 assert omitted['returncode']==1 and omitted['result']['false_negative_even']==1 and omitted['result']['false_positive_even']==0
 return {'green':green['result'],'original_coarse_negative':red['result'],'omitted_real_head_negative':omitted['result']}
def run_body(text):
 start=text.index('static __attribute__((noinline,optimize("Os"))) int er09_run(unsigned pc)');opening=text.index('{',start)
 return text[start:close_brace(text,opening)+1]
def batch_tests(source,output,compiler):
 out=output/'tests/batches';out.mkdir(parents=True)
 fixture=(source/'tests/cpu/fast_cpu_differential.c').read_text()
 prefix=fixture.split('static int compare(const char *name,int required)')[0]
 for name in ('board.c','fast_cpu.inc'):prefix=prefix.replace('../../project/logic/'+name,str(source/'project/logic'/name))
 membership=(output/'er_exact_legacy_membership.inc').read_text().replace('ER09_LEGACY_MEMBERSHIP_INCLUDED','ER_EXACT_TEST_MEMBERSHIP_INCLUDED').replace('er_legacy_candidate','er_exact_test_candidate').replace('er_legacy_masks','er_exact_test_masks').replace('er_legacy_buckets_exact','er_exact_test_buckets')
 selected=run_body((output/'er_exact_fast.inc').read_text()).replace('er09_run(unsigned pc)','candidate_run(unsigned pc)',1).replace('er_legacy_candidate','er_exact_test_candidate').replace('er_legacy_masks','er_exact_test_masks').replace('er_legacy_buckets_exact','er_exact_test_buckets')
 sync='   er09_sync_fault(cpu.ppc,cpu.ir);\n';guard='   if(pc-0xdb0u<=0xcu)break;\n'
 assert selected.count(sync)==selected.count(guard)==1
 no_sync=selected.replace(sync,'',1).replace('candidate_run(unsigned pc)','missing_sync_run(unsigned pc)',1)
 no_guard=selected.replace(guard,'',1).replace('candidate_run(unsigned pc)','missing_collision_run(unsigned pc)',1)
 c=prefix+'\n'+membership+'\n'+selected+'\n'+no_sync+'\n'+no_guard+'\n'
 c+='static int (*selected_run)(unsigned)=candidate_run;\n#define candidate_run selected_run\n'
 c+=(PACKAGE/'batch_driver.inc').read_text()
 c_path=out/'batches.c';c_path.write_text(c);binary=out/'batches';logic=source/'project/logic'
 command=[compiler,'-O2','-std=gnu99','-DER_TRANSLATE','-I'+str(logic),'-I'+str(logic/'core/include'),str(c_path),*[str(path) for path in sorted((logic/'core/src/m68k').glob('*.c'))],'-o',str(binary)]
 compile_c(command,out)
 green=execute(binary,[],out,'green');no_sync_result=execute(binary,['missing-sync'],out,'red_missing_sync');no_guard_result=execute(binary,['missing-collision'],out,'red_missing_collision')
 assert green['returncode']==0 and green['result']['passed'] and green['result']['cases']==23318 and green['result']['priority_cases']==7
 assert no_sync_result['returncode']==1 and no_sync_result['result']['failures']==22024 and no_sync_result['result']['priority_failures']==0
 assert no_guard_result['returncode']==1 and no_guard_result['result']['failures']==0 and no_guard_result['result']['priority_failures']==7
 return {'green':green['result'],'missing_virtual_sync_negative':no_sync_result['result'],'missing_collision_priority_negative':no_guard_result['result']}
def main():
 parser=argparse.ArgumentParser(description=__doc__);parser.add_argument('--source',required=True,type=Path);parser.add_argument('--output',required=True,type=Path)
 parser.add_argument('--check',action='store_true',help='Verify existing generated files and receipts without rerunning tests or writing output.');parser.add_argument('--cc',default='cc')
 args=parser.parse_args();source=args.source.resolve();output=args.output.resolve()
 files,metadata=prepare(source)
 if args.check:
  for name,raw in files.items():assert (output/name).read_bytes()==raw,name
  receipt=json.loads((output/'verification.json').read_text());assert receipt['passed'] and receipt['selected_sources_sha256']==SELECTED
  for path,row in receipt['test_artifacts'].items():assert sha(output/path)==row['sha256'],path
  print(json.dumps({'passed':True,'check_only':True,'selected_sources_sha256':SELECTED}),flush=True);return 0
 output.mkdir(parents=True,exist_ok=False)
 for name,raw in files.items():(output/name).write_bytes(raw)
 source_before=source_pins(source)
 selector=selector_tests(source,output,args.cc);batches=batch_tests(source,output,args.cc)
 assert source_pins(source)==source_before
 artifacts={str(path.relative_to(output)):{'bytes':path.stat().st_size,'sha256':sha(path)} for path in sorted((output/'tests').rglob('*')) if path.is_file()}
 package_files={path.name:sha(path) for path in sorted(PACKAGE.iterdir()) if path.is_file() and path.suffix in ('.py','.inc','.json')}
 receipt={'format':'r06-portable-membership-verification-v1','passed':True,'source':str(source),'output':str(output),'source_pins':source_before,
  'selected_sources_sha256':SELECTED,'selector':selector,'batches':batches,'test_artifacts':artifacts,'package_sources_sha256':package_files,
  'original_sources_changed':False,'native_or_emulator_execution':False,'gameplay_replay_scope':'This portable suite verifies selectors and batch semantics. The fixed full-game host replays and native integration gates remain separate.'}
 dump(output/'verification.json',receipt)
 print(json.dumps({'passed':True,'selected_sources_sha256':SELECTED,'selector_cases':selector['green']['cases'],'batch_cases':batches['green']['cases'],'priority_cases':batches['green']['priority_cases'],'verification_sha256':sha(output/'verification.json')}),flush=True)
 return 0
if __name__=='__main__':raise SystemExit(main())
