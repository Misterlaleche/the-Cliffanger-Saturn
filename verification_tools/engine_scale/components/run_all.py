#!/usr/bin/env python3
"""Run the accepted portable component proofs; all products stay in --output."""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess
import sys

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--baseline',type=Path,required=True)
    p.add_argument('--candidate',type=Path,required=True)
    p.add_argument('--output',type=Path,required=True)
    p.add_argument('--with-matrices',action='store_true',help='Also run the unchanged ROM/RAM scroll matrices')
    a=p.parse_args();baseline=a.baseline.resolve();candidate=a.candidate.resolve();out=a.output.resolve()
    out.mkdir(parents=True,exist_ok=False);here=Path(__file__).resolve().parent
    suites=[('actor',here/'actor/run.py'),('scroll_page_reentry',here/'scroll/run_scroll.py')]
    if a.with_matrices:suites.append(('scroll_matrices',here/'scroll/run_matrices.py'))
    records=[]
    for name,runner in suites:
        command=[sys.executable,str(runner),'--baseline',str(baseline),
                 '--candidate',str(candidate),'--output',str(out/name)]
        result=subprocess.run(command,cwd=out,capture_output=True,text=True)
        (out/(name+'.stdout.log')).write_text(result.stdout)
        (out/(name+'.stderr.log')).write_text(result.stderr)
        record={'suite':name,'command':command,'cwd':str(out),'exit':result.returncode,
                'runner_sha256':hashlib.sha256(runner.read_bytes()).hexdigest()}
        records.append(record);print(json.dumps(record),flush=True)
        if result.returncode:break
    passed=len(records)==len(suites) and all(row['exit']==0 for row in records)
    receipt={'passed':passed,'baseline':str(baseline),'candidate':str(candidate),
             'invocation_cwd':str(Path.cwd()),'with_matrices':a.with_matrices,'results':records,
             'scope':'Existing component equivalence proofs; no native timing measurement.'}
    (out/'receipt.json').write_text(json.dumps(receipt,indent=2)+'\n')
    return 0 if passed else 1

if __name__=='__main__':raise SystemExit(main())
