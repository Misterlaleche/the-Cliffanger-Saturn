#!/usr/bin/env python3
"""Small isolated host harness for the original BOOT.BIN input sequence."""
import argparse,hashlib,json,subprocess
from pathlib import Path

HERE=Path(__file__).resolve().parent
RECOVERY=HERE.parent
OLD='  if(!ending){if(t%12<6)p&=~16;if(t%105<5)p&=~32;if(t%154==0)s&=~1;if(t%146==0)p&=~128;}'
NEW='''  if(t>=90u && t<96u)s&=~1u;
  if(t>=150u && t<156u)p&=~128u;
  if(t>165u){
   if(t%12u<6u)p&=~16u;
   if(t>500u && t%105u<5u)p&=~32u;
   if(t>430u){if(t%154u==0u)s&=~1u;if(t%146u==0u)p&=~128u;}
  }'''
def sha(path):return hashlib.sha256(path.read_bytes()).hexdigest()
def main():
 p=argparse.ArgumentParser();p.add_argument('role',choices=['baseline','candidate']);p.add_argument('--label',required=True)
 p.add_argument('--base',type=Path,default=RECOVERY/'r06_base');p.add_argument('--adapter',type=Path)
 p.add_argument('--frozen-object',type=Path,default=RECOVERY/'generic_profile/frozen.o');a=p.parse_args()
 base=a.base.resolve();logic=base/'project/logic';out=HERE/'boot'/a.label/a.role;out.mkdir(parents=True,exist_ok=False)
 adapter=(a.adapter or (base/'phase567/cpu/er567_board.c' if a.role=='baseline' else RECOVERY/'combined_host/kernels_exact/source/phase567/cpu/er567_board.c')).resolve()
 original=base/'tools/phase567_perf/replay.c';text=original.read_text();assert text.count(OLD)==1
 text=text.replace(OLD,NEW,1);assert text.replace(NEW,OLD,1)==original.read_text()
 include='#include "../../phase567/cpu/er567_board.c"';assert text.count(include)==1
 text=text.replace(include,'#include "'+str(adapter)+'"',1)
 finish=r''' char final_path[4096];if(snprintf(final_path,sizeof final_path,"%s.final.erb",argv[4])>=(int)sizeof final_path)return 11;
 board_capture(final_path);
 char info_path[4096];if(snprintf(info_path,sizeof info_path,"%s.info.json",argv[4])>=(int)sizeof info_path)return 12;
 FILE *info=fopen(info_path,"w");if(!info)return 13;
 fprintf(info,"{\"overlay_active_at_end\":%s,\"terminal_tick\":%u}\n",er13_overlay_executor==erov_entry?"true":"false",board.ticks);
 if(fclose(info))return 14;
'''
 assert text.count(' return ferror(stdout)?8:0;')==1;text=text.replace(' return ferror(stdout)?8:0;',finish+' return ferror(stdout)?8:0;',1)
 source=out/'replay.c';source.write_text(text)
 frozen=a.frozen_object.resolve();assert sha(frozen)=='7a4d7463325890660de3b358739bc238af483941a1d684edfdfb71815fe475dd'
 command=['cc','-O2','-std=gnu99','-DER_TRANSLATE','-DER13_OVERLAY_HOST_TEST','-DER_EXPORT','-I'+str(logic),'-I'+str(logic/'core/include'),str(source),str(base/'phase567/cpu/er567_overlay.c'),str(frozen),*[str(path) for path in sorted((logic/'core/src/m68k').glob('*.c'))],'-o',str(out/'replay')]
 original_hashes=json.loads((RECOVERY/'generic_profile/original_source_sha256.json').read_text());assert all(sha(base/path)==value for path,value in original_hashes.items())
 sources=[source,adapter,frozen,base/'phase34/tools/capture_stages.c',base/'phase34/evidence/route/inputs.tsv',base/'project/cd/BOOT.BIN',*[base/path for path in original_hashes]]
 if a.role=='candidate':sources+=sorted(path for path in adapter.parent.iterdir() if path.suffix in ('.c','.inc'))
 pins={str(path):sha(path) for path in sources}
 with (out/'compile.log').open('wb') as log:result=subprocess.run(command,cwd=base,stdout=log,stderr=subprocess.STDOUT)
 receipt={'role':a.role,'label':a.label,'command':command,'cwd':str(base),'returncode':result.returncode,'input_sha256':pins,
  'inputs_unchanged':all(sha(Path(path))==value for path,value in pins.items()),'source_replay_sha256':sha(original),
  'input_recipe_source':'phase34/tools/capture_stages.c','input_replacement_inverse_exact':True,
  'scope':'Only the input recipe and observation export differ from the frozen host replay. CPU, Board, adapters, overlay, guards and game data are unchanged.'}
 if not result.returncode:receipt['binary_sha256']=sha(out/'replay')
 (out/'build_receipt.json').write_text(json.dumps(receipt,indent=2)+'\n');print(json.dumps({key:value for key,value in receipt.items() if key not in ('input_sha256','command')}),flush=True)
 return result.returncode
if __name__=='__main__':raise SystemExit(main())
