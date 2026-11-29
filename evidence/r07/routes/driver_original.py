#!/usr/bin/env python3
"""Compare R05 with the exact previously built and pinned R04 host replay."""
import argparse
import hashlib
import json
from pathlib import Path
import sys

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--project', type=Path, required=True)
    p.add_argument('--control', type=Path, required=True)
    p.add_argument('--control-receipt', type=Path, required=True)
    p.add_argument('--output', type=Path, required=True)
    p.add_argument('--candidate-label', default='R05 current candidate')
    a = p.parse_args()
    root = a.project.resolve()
    sys.path.insert(0, str(root))
    from tools.phase567_perf.host_build import compile_probe
    from tools.phase567_perf.compare_routes import compare
    receipt = json.loads(a.control_receipt.read_text())
    assert sha(a.control) == receipt['binary_sha256'], 'R04 replay identity changed'
    output = a.output.resolve()
    output.mkdir(parents=True, exist_ok=False)
    sources = [path for base in (root/'project/logic', root/'phase567/cpu')
               for path in base.rglob('*') if path.is_file()]
    sources += [root/'tools/phase567_perf'/name for name in
                ('replay.c', 'host_build.py', 'compare_routes.py')]
    before = {str(path.relative_to(root)): sha(path) for path in sources}
    binary = compile_probe(root/'tools/phase567_perf/replay.c', output/'candidate',
                           ['-UER567_TEST_TRACE', '-DER_EXPORT', '-DGUEST_PROFILE'])
    (output/'source_receipt.json').write_text(json.dumps({
        'candidate_source_sha256': before,
        'candidate_binary_sha256': sha(binary),
        'control_binary_sha256': sha(a.control),
        'control_receipt_sha256': sha(a.control_receipt),
        'driver_sha256': sha(Path(__file__)),
    }, indent=2)+'\n')
    index = json.loads((root/'evidence/r03/route/checkpoint_index.json').read_text())
    cases = [('54382_active',93776),('68400_sample',69300),('76201_active',77101),
             ('79200_sample',80100),('cold_70500_sample',71400),('90000_sample',93776)]
    reports = []
    for name, end in cases:
        checkpoint = next(item for item in index['checkpoints'] if item['name']==name)
        r = compare({'control':a.control.resolve(), 'candidate':binary}, checkpoint, end, output/name)
        r['scope'] = 'Full joined host state: original R04 versus R05. Not SH2 timing.'
        r['control_identity'] = 'Original R04 pinned by the supplied control receipt and binary SHA256.'
        (output/name/'comparison.json').write_text(json.dumps(r,indent=2)+'\n')
        reports.append(r)
        print(json.dumps({k:r[k] for k in ('checkpoint','frames','different_frames','passed')}),flush=True)
        if not r['passed']:
            break
    stable = before == {str(path.relative_to(root)):sha(path) for path in sources}
    summary = {'passed':stable and len(reports)==len(cases) and all(r['passed'] for r in reports),
               'source_unchanged_during_validation':stable,
               'frames':sum(r['frames'] for r in reports), 'control':'Original R04',
               'candidate':a.candidate_label, 'cases':reports}
    (output/'summary.json').write_text(json.dumps(summary,indent=2)+'\n')
    print(json.dumps({k:v for k,v in summary.items() if k!='cases'}),flush=True)
    return 0 if summary['passed'] else 1

if __name__=='__main__':
    raise SystemExit(main())
