#!/usr/bin/env python3
"""Run every preserved R06 test module in its original isolated process.

The inventory pins all 42 original modules (193 tests), including the three
directories outside tests/. Candidate-specific differential proofs are separate.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import time


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def source_identity(root):
    directories = ('project', 'phase34', 'phase567', 'tests', 'tools')
    paths = {p for name in directories for p in (root / name).rglob('*')
             if p.is_file() and p.suffix in ('.c', '.h', '.inc', '.py')}
    paths.update(root.glob('*.py'))
    return {str(p.relative_to(root)): sha(p) for p in sorted(paths)}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--source', type=Path, required=True)
    parser.add_argument('--output', type=Path, required=True)
    parser.add_argument('--inventory', type=Path, default=Path(__file__).with_name(
        'engine_scale_test_inventory.json'))
    args = parser.parse_args()
    root, output = args.source.resolve(), args.output.resolve()
    inventory = json.loads(args.inventory.read_text())
    modules = inventory['modules']
    assert len(modules) == 42 and sum(m['expected_tests'] for m in modules) == 193
    for module in modules:
        if sha(root / module['path']) != module['sha256']:
            raise ValueError('Preserved test changed: ' + module['path'])
    output.mkdir(parents=True, exist_ok=False)
    before = source_identity(root)
    (output / 'source_before.json').write_text(json.dumps(before, indent=2) + '\n')
    environment = dict(os.environ, PYTHONDONTWRITEBYTECODE='1')
    results = []
    for module in modules:
        path = Path(module['path'])
        command = [sys.executable, '-B', '-m', 'unittest', 'discover',
                   '-s', str(path.parent), '-p', path.name, '-v']
        logfile = output / (module['path'].replace('/', '_') + '.log')
        started = time.monotonic()
        with logfile.open('wb') as log:
            result = subprocess.run(command, cwd=root, env=environment,
                                    stdout=log, stderr=subprocess.STDOUT)
        text = logfile.read_text(errors='replace')
        counts = re.findall(r'^Ran (\d+) tests? in ', text, re.M)
        count = int(counts[-1]) if len(counts) == 1 else None
        passed = result.returncode == 0 and count == module['expected_tests']
        record = dict(module=module['path'], command=command,
                      exit_code=result.returncode, tests=count,
                      expected_tests=module['expected_tests'], passed=passed,
                      elapsed_host_seconds=time.monotonic() - started,
                      log=logfile.name, log_sha256=sha(logfile))
        results.append(record)
        print(json.dumps({k: record[k] for k in ('module', 'tests', 'passed')}),
              flush=True)
    after = source_identity(root)
    changed = sorted(p for p in before.keys() | after.keys()
                     if before.get(p) != after.get(p))
    summary = dict(passed=all(r['passed'] for r in results) and not changed,
                   original_test_count=193, executed_test_count=sum(
                       r['tests'] or 0 for r in results),
                   source_root=str(root), source_unchanged=not changed,
                   changed_sources=changed, modules=results,
                   scope='Original project tests only; no native timing claim.')
    (output / 'summary.json').write_text(json.dumps(summary, indent=2) + '\n')
    print(json.dumps({k: summary[k] for k in (
        'passed', 'executed_test_count', 'source_unchanged')}), flush=True)
    raise SystemExit(0 if summary['passed'] else 1)


if __name__ == '__main__':
    main()
