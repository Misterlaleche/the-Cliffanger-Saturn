#!/usr/bin/env python3
"""Run the unchanged 292-case ROM-page reentry proof against selected sources.

Needs a C compiler and the supplied R06 source/PROGRAM.BIN. No SDK or emulator.
Only --output is written; it must be a new directory outside this source package.
"""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess

HERE=Path(__file__).resolve().parent

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def identities(roots,pins):
    return {role:{name:sha(roots[role]/name) for name in entries}
            for role,entries in pins.items()}

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--baseline',type=Path,required=True)
    parser.add_argument('--candidate',type=Path,required=True)
    parser.add_argument('--output',type=Path,required=True)
    args=parser.parse_args()
    baseline=args.baseline.resolve();candidate=args.candidate.resolve();output=args.output.resolve()
    if output.exists():raise ValueError('Output must be a new directory: '+str(output))
    if HERE==output or HERE in output.parents:
        raise ValueError('Keep generated binaries outside the source package')
    pins=json.loads((HERE/'pins.json').read_text())
    expected={role:pins[role] for role in ('baseline','candidate','probe')}
    roots={'baseline':baseline,'candidate':candidate,'probe':HERE}
    before=identities(roots,expected)
    if before!=expected:
        changed=[role+'/'+name for role in expected for name in expected[role]
                 if before[role][name]!=expected[role][name]]
        raise ValueError('Pinned inputs differ: '+', '.join(changed))
    output.mkdir(parents=True)
    runtime=output/'runtime';(runtime/'project/cd').mkdir(parents=True)
    # The fixture's original relative fopen is preserved. Its execution root is
    # isolated and contains only a link to the verified original PROGRAM.BIN.
    (runtime/'project/cd/PROGRAM.BIN').symlink_to(baseline/'project/cd/PROGRAM.BIN')
    logic=baseline/'project/logic';helper=candidate/'phase567/cpu/er567_scroll_bulk.c'
    binary=output/'page_reentry'
    command=['cc','-O2','-std=gnu99','-DER_TRANSLATE','-DER13_OVERLAY_HOST_TEST',
             '-DER567_TEST_TRACE','-DER567_TEST_ROM_PAGES',
             '-I'+str(logic),'-I'+str(logic/'core/include'),
             '-I'+str(baseline/'tools/phase567_perf'),str(HERE/'page_reentry.c'),str(helper),
             *map(str,sorted((logic/'core/src/m68k').glob('*.c'))),'-o',str(binary)]
    receipt={'baseline':str(baseline),'candidate':str(candidate),'source_pin':pins['source_pin'],
             'caller_cwd':str(Path.cwd()),'execution_cwd':str(runtime),
             'input_sha256':before,'runner_sha256':sha(Path(__file__)),
             'pins_sha256':sha(HERE/'pins.json'),'commands':[command,[str(binary)]],
             'results':[],'scope':'Unchanged host page lifetime differential; no native timing claim.'}
    for number,argv in enumerate(receipt['commands']):
        result=subprocess.run(argv,cwd=runtime,text=True,capture_output=True)
        record={'exit':result.returncode,'stdout':result.stdout,'stderr':result.stderr}
        receipt['results'].append(record)
        (output/('compile.log' if number==0 else 'run.log')).write_text(result.stdout+result.stderr)
        if result.returncode:break
    after=identities(roots,expected)
    receipt['inputs_unchanged']=after==before
    report=None
    if len(receipt['results'])==2 and not receipt['results'][-1]['exit']:
        report=json.loads(receipt['results'][-1]['stdout'].splitlines()[-1])
        receipt['binary_sha256']=sha(binary)
    receipt['report']=report
    receipt['passed']=receipt['inputs_unchanged'] and report==pins['expected_report']
    (output/'receipt.json').write_text(json.dumps(receipt,indent=2)+'\n')
    print(json.dumps({'passed':receipt['passed'],'report':report,'receipt':str(output/'receipt.json')},indent=2))
    raise SystemExit(0 if receipt['passed'] else 1)

if __name__=='__main__':main()
