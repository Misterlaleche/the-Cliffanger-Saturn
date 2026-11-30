#!/usr/bin/env python3
"""Preserve a frozen replay's flags/admission; change only the intro inputs."""
import argparse,json,shutil,subprocess
from pathlib import Path
from build_boot import OLD,NEW,sha,HERE

def main():
 parser=argparse.ArgumentParser();parser.add_argument('--source-receipt',required=True,type=Path);parser.add_argument('--baseline-intro',required=True,type=Path)
 parser.add_argument('--label',required=True);parser.add_argument('--output',type=Path);args=parser.parse_args()
 receipt_path=args.source_receipt.resolve();receipt=json.loads(receipt_path.read_text());snapshot=receipt_path.parents[2]
 original_source=receipt_path.parent/'replay.c';original_binary=receipt_path.parent/'replay'
 assert sha(original_binary)==receipt['binary_sha256'];assert receipt['trusted_install'] and not receipt['overlay_uninstalled'] and not receipt['disable_stage567_cpu']
 assert '-DER_SCALE_RESIDENT_KERNELS' in receipt['command']
 frozen={}
 for relative,value in receipt['frozen_inputs_sha256'].items():
  path=Path(relative) if Path(relative).is_absolute() else snapshot/relative
  assert sha(path)==value,path;frozen[str(path)]=value
 original=original_source.read_text();assert original.count(OLD)==1
 assert original.count('er_scale_install_trusted(erov_entry);')==1
 assert original.index('board_restore_native(state,0x7fbf)')<original.index('er_scale_install_trusted(erov_entry);')<original.index('for(unsigned t=start+1;t<=end;t++)')
 derived=original.replace(OLD,NEW,1);assert derived.replace(NEW,OLD,1)==original
 root=args.output.resolve() if args.output else HERE/'boot'/args.label;root.mkdir(parents=True,exist_ok=False)
 out=root/'candidate';out.mkdir();source=out/'replay.c';source.write_text(derived);binary=out/'replay'
 command=list(receipt['command']);assert command.count(str(original_source))==1 and command.count('-o')==1
 command[command.index(str(original_source))]=str(source);index=command.index('-o');assert command[index+1]==str(original_binary);command[index+1]=str(binary)
 with (out/'compile.log').open('wb') as log:result=subprocess.run(command,cwd=receipt['cwd'],stdout=log,stderr=subprocess.STDOUT)
 report={'label':args.label,'role':'candidate','command':command,'cwd':receipt['cwd'],'compile_exit':result.returncode,
  'source_receipt':str(receipt_path),'source_receipt_sha256':sha(receipt_path),'original_replay_source_sha256':sha(original_source),'original_binary_sha256':receipt['binary_sha256'],
  'input_recipe_inverse_exact':True,'trusted_install_preserved':True,'resident_kernel_flag_preserved':True,'all_other_compile_arguments_preserved':True,
  'frozen_inputs_sha256':frozen,'frozen_inputs_unchanged':all(sha(Path(path))==value for path,value in frozen.items())}
 if result.returncode==0:report['binary_sha256']=sha(binary)
 (out/'build_receipt.json').write_text(json.dumps(report,indent=2)+'\n')
 if result.returncode:raise SystemExit(result.returncode)
 previous=args.baseline_intro.resolve();baseline_receipt=json.loads((previous/'build_receipt.json').read_text())
 assert sha(previous/'replay')==baseline_receipt['binary_sha256']=='b92f1b9b9aafa1fa2925cad10fa65e29fdc454a063e549442542aa5a8535edfc'
 baseline=root/'baseline';baseline.mkdir();shutil.copyfile(previous/'replay',baseline/'replay');shutil.copymode(previous/'replay',baseline/'replay')
 copied={**baseline_receipt,'label':args.label,'reused_existing_binary':True,'original_receipt_path':str(previous/'build_receipt.json'),'original_receipt_sha256':sha(previous/'build_receipt.json')}
 (baseline/'build_receipt.json').write_text(json.dumps(copied,indent=2)+'\n')
 print(json.dumps({key:value for key,value in report.items() if key not in ('command','frozen_inputs_sha256')}),flush=True)
if __name__=='__main__':main()
