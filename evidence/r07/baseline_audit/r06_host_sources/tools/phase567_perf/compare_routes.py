#!/usr/bin/env python3
"""Compare all joined state bytes with identical tick inputs, streaming to RAM."""
import argparse
from collections import Counter
import hashlib
import json
from pathlib import Path
import subprocess
import sys
import time

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))
from tools.phase567_perf.host_build import compile_probe


def read_exact(stream, length):
    result = bytearray()
    while len(result) < length:
        block = stream.read(length-len(result))
        if not block:
            raise RuntimeError('Truncated state stream')
        result.extend(block)
    return bytes(result)


def compare(binaries, checkpoint, end, output):
    output.mkdir(parents=True, exist_ok=False)
    processes = {}; metadata = {}; errors = {}; commands = {}
    digests = {name: hashlib.sha256() for name in binaries}
    try:
        for name, binary in binaries.items():
            command = [str(binary), str(ROOT/checkpoint['erb']), str(checkpoint['tick']),
                       str(end), str(output/(name+'_entries.tsv'))]
            commands[name] = command
            errors[name] = (output/(name+'.stderr')).open('wb')
            processes[name] = subprocess.Popen(command, cwd=ROOT, stdout=subprocess.PIPE, stderr=errors[name])
            metadata[name] = json.loads(processes[name].stdout.readline())
        if metadata['control'] != metadata['candidate']:
            raise RuntimeError('State schemas differ')
        meta = metadata['control']; parts = {k:v for k,v in meta.items() if k!='board_ram_offset'}
        size = sum(parts.values()); positions=[]
        for name, length in parts.items():positions.extend((name,i) for i in range(length))
        checked=0; different=0; components=Counter(); first=[]; started=time.monotonic()
        for tick in range(checkpoint['tick']+1,end+1):
            pair={name:read_exact(process.stdout,size) for name,process in processes.items()}
            for name, data in pair.items():digests[name].update(data)
            checked+=1
            if pair['control']!=pair['candidate']:
                different+=1
                offsets=[i for i,(a,b) in enumerate(zip(pair['control'],pair['candidate'])) if a!=b]
                components.update(set(positions[i][0] for i in offsets))
                if len(first)<4:
                    first.append({'tick':tick,'differences':len(offsets),'bytes':[
                        {'component':positions[i][0],'offset':positions[i][1],
                         'control':pair['control'][i],'candidate':pair['candidate'][i]} for i in offsets[:48]]})
                    for name,data in pair.items():(output/f'{tick}_{name}.state').write_bytes(data)
            if checked%4000==0:
                print(json.dumps({'checkpoint':checkpoint['name'],'compared':checked,
                                  'different':different,'host_seconds':round(time.monotonic()-started,1)}),flush=True)
        exits={name:process.wait() for name,process in processes.items()}
        report={'format':'edrandy-r04-route-comparison-1','checkpoint':checkpoint['name'],
                'start':checkpoint['tick'],'end':end,'frames':checked,'frame_bytes':size,'schema':meta,
                'different_frames':different,'differing_components':dict(components),'first_differences':first,
                'sha256':{name:d.hexdigest() for name,d in digests.items()},'exit_codes':exits,
                'passed':not different and all(code==0 for code in exits.values()),'commands':commands,
                'scope':'Exact full joined-frame host CPU, Board, device, dirty and raster state. Both use frozen R03 and identical generic_lockstep input words. Control retains the R04 gateway but declines new kernels. ER_SATURN-only native loads/scheduling are covered separately.',
                'initial_erb_sha256':hashlib.sha256((ROOT/checkpoint['erb']).read_bytes()).hexdigest()}
        (output/'comparison.json').write_text(json.dumps(report,indent=2)+'\n')
        return report
    finally:
        for process in processes.values():
            if process.poll() is None:process.terminate()
            process.wait()
        for handle in errors.values():handle.close()


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output',type=Path,required=True)
    parser.add_argument('--full',action='store_true')
    args=parser.parse_args();output=args.output.resolve();output.mkdir(parents=True,exist_ok=False)
    binaries={}
    for name,flags in [('control',['-DER567_DISABLE_CPU']),('candidate',[])]:
        with (output/(name+'_compile.log')).open('w') as log:
            # Build helper keeps every original source unchanged and records the
            # actual object symbol rename; compiler output remains visible on error.
            binaries[name]=compile_probe(ROOT/'tools/phase567_perf/replay.c',output/name,
                                         ['-UER567_TEST_TRACE','-DER_EXPORT',*flags])
    index=json.loads((ROOT/'evidence/r03/route/checkpoint_index.json').read_text())
    cases=[('54382_active',93776 if args.full else 55282),
           ('68400_sample',69300),('76201_active',77101),('79200_sample',80100),
           ('cold_70500_sample',71400),('90000_sample',93776)]
    reports=[]
    for name,end in cases:
        checkpoint=next(item for item in index['checkpoints'] if item['name']==name)
        report=compare(binaries,checkpoint,end,output/name);reports.append(report)
        print(json.dumps({k:report[k] for k in ('checkpoint','frames','different_frames','passed')}),flush=True)
        if not report['passed']:break
    summary={'passed':len(reports)==len(cases) and all(r['passed'] for r in reports),
             'full_canonical_route':args.full,'frames':sum(r['frames'] for r in reports),
             'cases':[{k:r[k] for k in ('checkpoint','frames','different_frames','passed','sha256')} for r in reports]}
    (output/'summary.json').write_text(json.dumps(summary,indent=2)+'\n')
    return 0 if summary['passed'] else 1


if __name__=='__main__':raise SystemExit(main())
