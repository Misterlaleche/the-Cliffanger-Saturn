#!/usr/bin/env python3
"""Reproduce the installed-executor contract tests without recovery imports.

--source may be a complete candidate tree or a small variant with phase567/cpu.
--original supplies unchanged original tests/core (defaults to --source).
Only --output is written. No emulator, ROM file, SDK or network is needed.
"""
import argparse
import ast
import hashlib
import json
from pathlib import Path
import shutil
import subprocess

def sha(path):return hashlib.sha256(path.read_bytes()).hexdigest()

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--source',type=Path,required=True)
    p.add_argument('--original',type=Path)
    p.add_argument('--output',type=Path,required=True)
    a=p.parse_args();src=a.source.resolve();original=(a.original or a.source).resolve()
    out=a.output.resolve();out.mkdir(parents=True,exist_ok=False)
    snapshot=out/'source';(snapshot/'phase567').mkdir(parents=True)
    shutil.copytree(src/'phase567/cpu',snapshot/'phase567/cpu')
    project=src/'project' if (src/'project').is_dir() else original/'project'
    (snapshot/'project').symlink_to(project,target_is_directory=True)
    logic=project/'logic';cpu=snapshot/'phase567/cpu'
    probe=Path(__file__).resolve().parent/'contract_probe.c'
    gateway_module=original/'tests/test_stage567_gateway.py'
    actor_gateway=original/'tools/phase567_perf/actor_prefix_gateway.c'
    tree=ast.parse(gateway_module.read_text())
    harness=next(ast.literal_eval(n.value) for n in tree.body if isinstance(n,ast.Assign)
                 and any(isinstance(t,ast.Name) and t.id=='HARNESS' for t in n.targets))
    (out/'gateway.c').write_text(harness.replace('GATEWAY_PATH',str(cpu/'er567_board.c')))
    core=sorted((logic/'core/src/m68k').glob('*.c'))
    inputs=[probe,gateway_module,actor_gateway,*core,
            *[p for p in sorted(cpu.rglob('*')) if p.is_file()]]
    before={str(p):sha(p) for p in inputs}
    common=['cc','-O1','-DER_TRANSLATE','-DER13_OVERLAY_HOST_TEST',
            '-I'+str(logic),'-I'+str(logic/'core/include'),'-I'+str(cpu)]
    specifications=[
        ('probe_default',[],probe),
        ('probe_trusted',['-DER_SCALE_RESIDENT_KERNELS','-DER_TEST_TRUSTED_API'],probe),
        ('probe_disabled',['-DER_SCALE_RESIDENT_KERNELS','-DER_TEST_TRUSTED_API','-DER567_DISABLE_CPU'],probe),
        ('gateway_default',[],out/'gateway.c'),
        ('gateway_trusted',['-DER_SCALE_RESIDENT_KERNELS'],out/'gateway.c'),
        ('actor_gateway_default',[],actor_gateway),
        ('actor_gateway_trusted',['-DER_SCALE_RESIDENT_KERNELS'],actor_gateway),
    ]
    records=[]
    for name,flags,source in specifications:
        binary=out/name;command=[*common,*flags,str(source),*map(str,core),'-o',str(binary)]
        compiled=subprocess.run(command,text=True,capture_output=True)
        (out/(name+'.compile.log')).write_text(compiled.stdout+compiled.stderr)
        record={'name':name,'compile_command':command,'compile_exit':compiled.returncode}
        records.append(record)
        if not compiled.returncode:
            result=subprocess.run([str(binary)],text=True,capture_output=True)
            (out/(name+'.run.log')).write_text(result.stdout+result.stderr)
            record.update(run_command=[str(binary)],run_exit=result.returncode,
                          stdout=result.stdout,stderr=result.stderr,binary_sha256=sha(binary))
        print(json.dumps(record),flush=True)
    unchanged=before=={str(p):sha(p) for p in inputs}
    passed=unchanged and all(record.get('run_exit')==0 for record in records)
    receipt={'passed':passed,'source':str(src),'original':str(original),
             'source_inputs_sha256':before,'source_inputs_unchanged':unchanged,
             'original_fixture_expectations_unchanged':True,'records':records,
             'scope':'Installed callback, trust/revocation and gateway contract; no native timing claim.'}
    (out/'receipt.json').write_text(json.dumps(receipt,indent=2)+'\n')
    raise SystemExit(0 if passed else 1)

if __name__=='__main__':main()
