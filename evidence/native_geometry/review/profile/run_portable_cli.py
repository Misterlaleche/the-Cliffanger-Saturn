#!/usr/bin/env python3
"""Run one repository CLI portability check, without editing archived inputs."""
import hashlib
import json
import os
from pathlib import Path
import subprocess

HERE = Path(__file__).resolve().parent
REPO = Path('/workspace/scratch/8193d2d3004a/repository')
TOOLS = Path('verification_tools/native_geometry/post_profile')
BASELINE = Path('/tmp/cliffanger_portable_profile_8193/baseline')


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def inputs():
    paths = []
    for name in ('verification_tools/native_geometry/post_profile',
                 'evidence/native_geometry/post_profile',
                 'verification_tools/native_regions/profile'):
        paths.extend(p for p in (REPO / name).rglob('*') if p.is_file())
    paths.extend([BASELINE, REPO / 'evidence/native_regions/post_profile/oracle/portable_control_receipt.json'])
    return {str(p): sha(p) for p in sorted(paths)}


def main():
    before = inputs()
    assert sha(BASELINE) == '4f425560ccc6f97b98972c27e136d7dd8829d87a68fd4917b4e3faebafb375df'
    build, results = HERE / 'portable_build', HERE / 'portable_results'
    assert not build.exists() and not results.exists(), 'use a fresh output directory'
    commands = [
        ['python3', '-B', str(TOOLS / 'build_post_profile.py'),
         '--baseline-source', '/workspace/scratch/5ff592c17efa/performance_recovery/work',
         '--portable-tools', 'verification_tools/native_regions/profile',
         '--variant', str(TOOLS / 'variant_geometry_only_v1.json'),
         '--variant-source-root', str(TOOLS / 'variant_sources/geometry_only_v1'),
         '--output', str(build)],
        ['python3', '-B', str(TOOLS / 'run_post_profile.py'),
         '--build', str(build), '--baseline-replay', str(BASELINE),
         '--baseline-receipt', 'evidence/native_regions/post_profile/oracle/portable_control_receipt.json',
         '--output', str(results), '--phase', '7'],
    ]
    env = os.environ.copy()
    env['TMPDIR'] = str(HERE)
    completed = []
    try:
        for number, command in enumerate(commands):
            print('Running repository CLI step', number, flush=True)
            with (HERE / f'cli_{number}.stdout.log').open('w') as out, (HERE / f'cli_{number}.stderr.log').open('w') as err:
                result = subprocess.run(command, cwd=REPO, env=env, stdout=out, stderr=err)
            completed.append({'step': number, 'returncode': result.returncode})
            assert result.returncode == 0, f'CLI step {number} failed; inspect its logs'
        validation = json.loads((results / 'f7/validation.json').read_text())
        archived = REPO / 'evidence/native_geometry/post_profile/geometry_only_v1/results/f7'
        equal_sidecars = {name: sha(results / 'f7' / name) == sha(archived / name)
                          for name in ('profile.post_counts.json', 'profile.native_pcs.tsv', 'profile.geometry_pcs.tsv')}
        assert all(equal_sidecars.values()), equal_sidecars
        assert validation['passed'] and validation['joined_states'] == 640
        assert json.loads((results / 'summary.json').read_text())['passed']
    finally:
        unchanged = inputs() == before
        receipt = {
            'format': 'r08-independent-repository-profile-cli-review-v1',
            'cwd': str(REPO), 'commands': commands, 'completed': completed,
            'archived_inputs_unchanged': unchanged, 'input_sha256': before,
            'script_sha256': sha(Path(__file__)),
            'scope': 'One host F7 replay only: 640 states, including 40 warmup and 600 measured. No Saturn timing or emulator.',
            'passed': len(completed) == 2 and all(r['returncode'] == 0 for r in completed) and unchanged,
        }
        if results.exists() and (results / 'f7/validation.json').exists():
            receipt['validation_sha256'] = sha(results / 'f7/validation.json')
            receipt['summary_sha256'] = sha(results / 'summary.json') if (results / 'summary.json').exists() else None
            receipt['archived_sidecars_byte_identical'] = locals().get('equal_sidecars', {})
            receipt['passed'] = receipt['passed'] and locals().get('validation', {}).get('passed', False) and all(locals().get('equal_sidecars', {}).values())
        (HERE / 'portable_cli_receipt.json').write_text(json.dumps(receipt, indent=2) + '\n')
    assert receipt['passed'] and unchanged
    print(json.dumps({'passed': True, 'states': 640, 'relative_repository_paths': True,
                      'archived_inputs_unchanged': unchanged,
                      'sidecars_byte_identical': equal_sidecars}, indent=2), flush=True)


if __name__ == '__main__':
    main()
