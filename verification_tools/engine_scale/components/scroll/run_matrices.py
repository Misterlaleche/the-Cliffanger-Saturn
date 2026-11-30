#!/usr/bin/env python3
"""Run the three unchanged ROM/RAM matrices with original R06 oracles.

Writes only a new external --output directory. Requires Python, cc and objcopy;
no emulator, SH2 compiler, vendored oracle or modified expectations are used.
"""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import subprocess

HERE=Path(__file__).resolve().parent

def sha(path):return hashlib.sha256(path.read_bytes()).hexdigest()

def identities(roots,pins):
    return {role:{name:sha(roots[role]/name) for name in entries}
            for role,entries in pins.items()}

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--baseline',type=Path,required=True)
    p.add_argument('--candidate',type=Path,required=True)
    p.add_argument('--output',type=Path,required=True)
    a=p.parse_args();baseline=a.baseline.resolve();candidate=a.candidate.resolve();output=a.output.resolve()
    if output.exists():raise ValueError('Output must be a new directory')
    if output==HERE or HERE in output.parents:raise ValueError('Output must be outside the source package')
    pins=json.loads((HERE/'matrix_pins.json').read_text())
    expected={role:pins[role] for role in ('baseline','candidate','probe')}
    roots={'baseline':baseline,'candidate':candidate,'probe':HERE}
    before=identities(roots,expected)
    if before!=expected:
        changed=[role+'/'+name for role in expected for name in expected[role]
                 if before[role][name]!=expected[role][name]]
        raise ValueError('Pinned inputs differ: '+', '.join(changed))
    output.mkdir(parents=True)
    runtime=output/'runtime';(runtime/'project/cd').mkdir(parents=True)
    (runtime/'project/cd/PROGRAM.BIN').symlink_to(baseline/'project/cd/PROGRAM.BIN')
    (output/'fixtures').mkdir()
    original_scroll=baseline/'phase567/cpu/er567_scroll.inc'
    copied_scroll=output/'fixtures/er567_scroll_r06.inc'
    shutil.copy2(original_scroll,copied_scroll)
    if copied_scroll.read_bytes()!=original_scroll.read_bytes():raise ValueError('R06 fixture copy differs')
    logic=baseline/'project/logic';support=baseline/'tools/phase567_perf'
    helper=candidate/'phase567/cpu/er567_scroll_bulk.c'
    common=['cc','-O2','-std=gnu99','-DER_TRANSLATE','-DER13_OVERLAY_HOST_TEST',
            '-DER567_TEST_TRACE','-DER567_TEST_FUSION','-DER567_TEST_BULK',
            '-I'+str(logic),'-I'+str(logic/'core/include'),'-I'+str(support),'-I'+str(output)]
    core=[str(baseline/name) for name in sorted(pins['baseline'])
          if name.startswith('project/logic/core/src/m68k/') and name.endswith('.c')]
    receipt={'source_pin':pins['source_pin'],'baseline':str(baseline),'candidate':str(candidate),
             'caller_cwd':str(Path.cwd()),'execution_cwd':str(runtime),
             'input_sha256':before,'runner_sha256':sha(Path(__file__)),
             'pins_sha256':sha(HERE/'matrix_pins.json'),
             'generated_fixture':{'source':'phase567/cpu/er567_scroll.inc',
                                  'output':'fixtures/er567_scroll_r06.inc','sha256':sha(copied_scroll)},
             'suites':[],'scope':'Existing differential matrices only; no native timing claim.'}
    for name in ('rom_callbacks','rom_pages','ram'):
        folder=output/name;folder.mkdir()
        flags=common+(['-DER567_TEST_ROM_PAGES'] if name=='rom_pages' else [])
        matrix=HERE/('scroll_ram_compat_differential.c' if name=='ram' else 'scroll_rom_bulk_differential.c')
        frozen=folder/'frozen.o';binary=folder/'test'
        commands=[[*flags,'-c',str(logic/'phase34_overlay.c'),'-o',str(frozen)],
                  ['objcopy','--redefine-sym','erov_entry=er567_frozen_overlay',str(frozen)],
                  [*flags,str(matrix),str(HERE/'scroll_bulk_r06.c'),
                   str(baseline/'phase567/cpu/er567_overlay.c'),str(HERE/'scroll_bulk_gateway.c'),
                   str(helper),str(frozen),*core,'-o',str(binary)],[str(binary)]]
        result={'name':name,'commands':commands,'results':[]}
        for i,command in enumerate(commands):
            run=subprocess.run(command,cwd=runtime,text=True,capture_output=True)
            (folder/('%d.log'%i)).write_text(run.stdout+run.stderr)
            result['results'].append({'exit':run.returncode,'stdout':run.stdout,'stderr':run.stderr})
            if run.returncode:break
        report=None
        if len(result['results'])==4 and not result['results'][-1]['exit']:
            report=json.loads(result['results'][-1]['stdout'].splitlines()[-1])
            result['binary_sha256']=sha(binary)
        result['report']=report;result['passed']=report==pins['expected_reports'][name]
        (folder/'receipt.json').write_text(json.dumps(result,indent=2)+'\n')
        receipt['suites'].append(result)
        print(json.dumps({'suite':name,'passed':result['passed'],'report':report}),flush=True)
    receipt['inputs_unchanged']=identities(roots,expected)==before
    receipt['generated_fixture_unchanged']=sha(copied_scroll)==before['baseline']['phase567/cpu/er567_scroll.inc']
    receipt['passed']=receipt['inputs_unchanged'] and receipt['generated_fixture_unchanged'] and all(suite['passed'] for suite in receipt['suites'])
    (output/'receipt.json').write_text(json.dumps(receipt,indent=2)+'\n')
    raise SystemExit(0 if receipt['passed'] else 1)

if __name__=='__main__':main()
