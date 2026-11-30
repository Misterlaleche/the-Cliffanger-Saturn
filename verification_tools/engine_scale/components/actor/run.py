#!/usr/bin/env python3
"""Run the two accepted actor suites against a candidate's current helper.

The oracle remains the original R06 interpreter/Board. Only the two probe
include path prefixes were normalized; test cases and expectations are frozen.
"""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import subprocess

ROM_SHA256='899cda0a02f78a2adca384162d868a86c0523e904f99f68b64bcdab308538ffe'
ORIGINAL_OVERLAY_SHA256='f3dd16c2df9a1ed526dad3a21effc44480736a6f9bc28e233f2f2487e7d42185'

def sha(path):return hashlib.sha256(path.read_bytes()).hexdigest()

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--baseline',type=Path,required=True)
    p.add_argument('--candidate',type=Path,required=True)
    p.add_argument('--output',type=Path,required=True)
    a=p.parse_args();baseline=a.baseline.resolve();candidate=a.candidate.resolve();out=a.output.resolve()
    here=Path(__file__).resolve().parent
    logic=baseline/'project/logic';support=baseline/'tools/phase567_perf'
    original=baseline/'phase567/cpu/er567_overlay.c'
    helper=candidate/'phase567/cpu/er_scale_actor.inc'
    rom=baseline/'project/cd/PROGRAM.BIN'
    if sha(rom)!=ROM_SHA256:raise ValueError('Expected the unchanged World-v3 PROGRAM.BIN')
    if sha(original)!=ORIGINAL_OVERLAY_SHA256 or sha(candidate/'phase567/cpu/er567_overlay.c')!=ORIGINAL_OVERLAY_SHA256:
        raise ValueError('The baseline and candidate overlays must both remain original R06')
    provenance=json.loads((here/'provenance.json').read_text())
    for name,row in provenance.items():
        if sha(here/name)!=row['portable_sha256']:raise ValueError('Probe changed: '+name)
    out.mkdir(parents=True,exist_ok=False)
    generated=out/'generated';generated.mkdir()
    runroot=out/'runroot';runroot.mkdir();(runroot/'project').symlink_to(baseline/'project',target_is_directory=True)
    shutil.copy2(helper,generated/'er_scale_actor.inc')
    text=original.read_text();needle='int erov_entry('
    if text.count(needle)!=1:raise ValueError('Original overlay entry is ambiguous')
    text=text.replace(needle,'int er_scale_actor_original_entry(',1)
    text+='''
unsigned er_scale_actor_group_hits[9];
#define ER_SCALE_ACTOR_GROUP(id) (++er_scale_actor_group_hits[id])
#include "er_scale_actor.inc"
unsigned er_scale_actor_groups=0;
int erov_entry(u32 pc,const Er13OverlayContext *ctx,u32 op,unsigned *pending)
{
 if(!pending && er_scale_actor(pc,ctx)){
  er_scale_actor_groups++;
  if(ctx->cpu->cycles_remaining>0)er_scale_actor_original_entry(ctx->cpu->pc,ctx,op,0);
  return 1;
 }
 return er_scale_actor_original_entry(pc,ctx,op,pending);
}
'''
    shim=generated/'overlay_shim.c';shim.write_text(text)
    core=sorted((logic/'core/src/m68k').glob('*.c'))
    inputs={helper,original,candidate/'phase567/cpu/er567_overlay.c',rom,
            here/'run.py',here/'provenance.json',here/'actor_adversarial.c',here/'actor_groups_differential.c',
            support/'differential.c',support/'actor_full_original_pcs.inc',shim,generated/'er_scale_actor.inc'}
    for folder in (logic,baseline/'phase567/cpu'):
        inputs.update(path for path in folder.rglob('*') if path.is_file() and path.suffix in ('.c','.h','.inc'))
    before={str(path):sha(path) for path in sorted(inputs)}
    flags=['cc','-O2','-std=gnu99','-DER_TRANSLATE','-DER13_OVERLAY_HOST_TEST','-DER567_TEST_TRACE',
           '-I'+str(logic),'-I'+str(logic/'core/include'),'-I'+str(support),'-I'+str(baseline/'phase567/cpu')]
    frozen=out/'frozen.o'
    commands=[('compile_frozen',[*flags,'-c',str(logic/'phase34_overlay.c'),'-o',str(frozen)]),
              ('rename_frozen',['objcopy','--redefine-sym','erov_entry=er567_frozen_overlay',str(frozen)])]
    for name in ('actor_adversarial','actor_groups_differential'):
        binary=out/name
        commands.extend([(name+'_compile',[*flags,str(here/(name+'.c')),str(shim),str(frozen),*map(str,core),'-o',str(binary)]),
                         (name,[str(binary)])])
    receipt={'baseline':str(baseline),'candidate':str(candidate),'invocation_cwd':str(Path.cwd()),
             'execution_cwd':str(runroot),'source_pin':'9d0293255f759e2ef538429827c405714d16f093',
             'input_sha256':before,'probe_provenance':provenance,'results':[],
             'scope':'The two existing component oracles only; no native timing or integrated gateway claim.'}
    code=0
    for name,command in commands:
        result=subprocess.run(command,cwd=runroot,capture_output=True,text=True)
        (out/(name+'.stdout.log')).write_text(result.stdout)
        (out/(name+'.stderr.log')).write_text(result.stderr)
        row={'name':name,'command':command,'cwd':str(runroot),'exit':result.returncode,
             'stdout':result.stdout,'stderr':result.stderr}
        if name in ('actor_adversarial','actor_groups_differential') and result.returncode==0:
            row['coverage']=json.loads(result.stdout.splitlines()[-1]);row['binary_sha256']=sha(out/name)
        receipt['results'].append(row);code=result.returncode
        print(json.dumps({'name':name,'exit':code,'coverage':row.get('coverage')}),flush=True)
        if code:break
    receipt['inputs_unchanged']=before=={str(path):sha(path) for path in sorted(inputs)}
    receipt['passed']=not code and len(receipt['results'])==len(commands) and receipt['inputs_unchanged']
    (out/'receipt.json').write_text(json.dumps(receipt,indent=2)+'\n')
    return 0 if receipt['passed'] else (code or 1)

if __name__=='__main__':raise SystemExit(main())
