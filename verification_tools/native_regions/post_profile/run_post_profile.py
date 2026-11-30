#!/usr/bin/env python3
"""Validate explicit post-optimization counters against the unchanged full-state oracle."""
import argparse
import csv
import hashlib
import importlib.util
import json
from pathlib import Path
import subprocess


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def require(condition, message):
    if not condition:
        raise ValueError(message)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--build', type=Path, required=True)
    parser.add_argument('--baseline-replay', type=Path, required=True)
    parser.add_argument('--baseline-receipt', type=Path, required=True)
    parser.add_argument('--output', type=Path, required=True)
    parser.add_argument('--phase', type=int, choices=(5, 6, 7), action='append')
    args = parser.parse_args()
    build_dir, control, control_receipt, output = (getattr(args, k).resolve()
        for k in ('build', 'baseline_replay', 'baseline_receipt', 'output'))
    build_path = build_dir / 'build_receipt.json'
    build = json.loads(build_path.read_text()); profile = build_dir / 'profile'
    require(build['format'] == 'cliffanger-explicit-post-profile-build-v1', 'Not an explicit post profile')
    require(build['passed'] and build['originals_unchanged'], 'Profile build did not pass')
    require(sha(profile) == build['binary_sha256'], 'Profile binary changed')
    portable = Path(build['portable_tools']); pins_path = portable / 'pins.json'
    pins = json.loads(pins_path.read_text())
    require(sha(pins_path) == build['baseline_pins_sha256'], 'Baseline state pins changed')
    spec = importlib.util.spec_from_file_location('unchanged_portable_profile_oracle', portable / 'run_profile.py')
    oracle = importlib.util.module_from_spec(spec); spec.loader.exec_module(oracle)
    baseline = oracle.check_control(control, control_receipt, pins)
    source = Path(build['source'])
    for path, value in build['input_sha256'].items():
        require(Path(path).is_file() and sha(path) == value, 'Build input changed: ' + path)
    output.mkdir(parents=True, exist_ok=False)
    reports = []
    for phase in args.phase or [7, 5, 6]:
        expected = pins['phases'][str(phase)]; start, end = expected['start'], expected['end']
        directory = output / f'f{phase}'; directory.mkdir()
        processes = {}; logs = {}; meta = {}; streams = {}; measured = {}; last = {}; commands = {}
        try:
            for role, binary in [('oracle', control), ('profile', profile)]:
                commands[role] = [str(binary), str(source / expected['checkpoint_path']),
                                  str(start), str(end), str(directory / role)]
                logs[role] = (directory / f'{role}.stderr').open('wb')
                processes[role] = subprocess.Popen(commands[role], cwd=source,
                                                  stdout=subprocess.PIPE, stderr=logs[role])
                line = processes[role].stdout.readline()
                require(bool(line), role + ' produced no schema')
                meta[role] = json.loads(line)
                streams[role] = hashlib.sha256(); measured[role] = hashlib.sha256()
            require(meta['oracle'] == meta['profile'] == pins['schema'], 'Full-state schema differs')
            frame_size = sum(v for k, v in pins['schema'].items() if k != 'board_ram_offset')
            mismatches = []
            for tick in range(start + 1, end + 1):
                pair = {role: oracle.exact(proc.stdout, frame_size) for role, proc in processes.items()}
                for role, state in pair.items():
                    streams[role].update(state)
                    if tick > start + 40:
                        measured[role].update(state)
                    last[role] = state
                if pair['oracle'] != pair['profile']:
                    mismatches.append(tick)
                    if len(mismatches) <= 3:
                        for role, state in pair.items():
                            (directory / f'mismatch_{tick}_{role}.state').write_bytes(state)
            exits = {role: proc.wait(timeout=60) for role, proc in processes.items()}
            require(not any(proc.stdout.read() for proc in processes.values()), 'Bytes after final state')
            for role, state in last.items():
                (directory / f'{role}.final.state').write_bytes(state)
            infos = {role: json.loads((directory / f'{role}.info.json').read_text()) for role in processes}
            counts_path = directory / 'profile.post_counts.json'
            counts = json.loads(counts_path.read_text())
            rows = list(csv.DictReader((directory / 'profile.native_pcs.tsv').open(), delimiter='\t'))
            native_rows = [{**row, **{k: int(row[k]) for k in ('calls', 'declines', 'accepts', 'groups')}} for row in rows]
            heads = set(build['native_implemented_heads'])
            for row in native_rows:
                row['implemented_entry'] = int(row['pc'], 16) in heads
            unsupported_calls = sum(row['calls'] for row in native_rows if not row['implemented_entry'])
            unsupported_declines = sum(row['declines'] for row in native_rows if not row['implemented_entry'])
            full_hash = {role: digest.hexdigest() for role, digest in streams.items()}
            measured_hash = {role: digest.hexdigest() for role, digest in measured.items()}
            final_erb = {role: sha(directory / f'{role}.final.erb') for role in processes}
            final_state = {role: sha(directory / f'{role}.final.state') for role in processes}
            checks = {
                'all_states_identical': not mismatches,
                'exit_codes_zero': all(v == 0 for v in exits.values()),
                'fixed_complete_streams_match': set(full_hash.values()) == {expected['stream_sha256']},
                'fixed_measured_streams_match': set(measured_hash.values()) == {expected['measured_stream_sha256']},
                'fixed_final_erb_match': set(final_erb.values()) == {expected['final_erb_sha256']},
                'fixed_final_state_match': set(final_state.values()) == {expected['final_state_sha256']},
                'active_and_terminal': all(v.get('overlay_active_at_end') is True and v.get('terminal_tick') == end for v in infos.values()),
                'measured_window_exact': counts['measured_jobs'] == 600 and counts['first_pre_step_tick'] == start + 40 and counts['end_pre_step_tick_exclusive'] == end,
                'native_accounting_exact': counts['native_kernel_calls'] == counts['native_kernel_declines'] + counts['native_kernel_accepts'] and counts['native_pc_outside_region'] == 0,
                'native_pc_tables_exact': all(sum(row[field] for row in native_rows) == counts[key] for field, key in
                    [('calls', 'native_kernel_calls'), ('declines', 'native_kernel_declines'),
                     ('accepts', 'native_kernel_accepts'), ('groups', 'native_object_groups')]),
                'generic_return_accounting_exact': counts['generic_instruction_calls'] == sum(counts[f'generic_instruction_return_{n}'] for n in range(4)),
            }
            expect_groups = build['variant']['expected_native_groups']
            checks['variant_activation_verified'] = (counts['native_object_groups'] > 0 and counts['native_kernel_accepts'] > 0
                                                     if expect_groups == 'positive' else counts['native_object_groups'] == counts['native_kernel_calls'] == 0)
            control_expected = build['variant'].get('expected_control_counts', {}).get(str(phase), {})
            checks['pinned_control_work_counts_match'] = all(counts[k] == v for k, v in control_expected.items())
            report = {'format': 'cliffanger-explicit-post-profile-validation-v1', 'label': build['variant']['label'],
                      'phase': phase, 'passed': all(checks.values()), 'checks': checks,
                      'joined_states': 640, 'warmup_jobs': 40, 'measured_jobs': 600,
                      'different_frames': len(mismatches), 'first_differences': mismatches[:3],
                      'schema': pins['schema'], 'frame_bytes': frame_size, 'exit_codes': exits,
                      'stream_sha256': full_hash, 'measured_stream_sha256': measured_hash,
                      'final_erb_sha256': final_erb, 'final_state_sha256': final_state,
                      'counts': counts, 'native_pc_rows': native_rows,
                      'unsupported_entry_attempts': unsupported_calls, 'unsupported_entry_declines': unsupported_declines,
                      'commands': commands, 'cwd': str(source), 'run_info': infos,
                      'build_receipt_sha256': sha(build_path), 'baseline_receipt_sha256': sha(control_receipt),
                      'baseline_binary_sha256': sha(control), 'profile_binary_sha256': sha(profile),
                      'baseline_pins_sha256': sha(pins_path), 'variant_manifest_sha256': build['variant_manifest_sha256'],
                      'count_files_sha256': {p.name: sha(p) for p in (counts_path, directory / 'profile.native_pcs.tsv')},
                      'scope': 'Explicit post-optimization work counts; unchanged full-state expectations. No host timing or work percentage is Saturn performance.'}
            (directory / 'validation.json').write_text(json.dumps(report, indent=2) + '\n')
            reports.append(report)
            print(json.dumps({'label': report['label'], 'phase': phase, 'passed': report['passed'],
                              'generic_calls': counts['generic_instruction_calls'], 'native_attempts': counts['native_kernel_calls'],
                              'native_declines': counts['native_kernel_declines'], 'native_groups': counts['native_object_groups'],
                              'unsupported_entry_attempts': unsupported_calls}), flush=True)
            require(report['passed'], 'Post profile failed: ' + str({k: v for k, v in checks.items() if not v}))
        finally:
            for proc in processes.values():
                if proc.poll() is None:
                    proc.terminate()
                proc.wait()
            for stream in logs.values():
                stream.close()
    unchanged = all(Path(p).is_file() and sha(p) == h for p, h in build['input_sha256'].items())
    summary = {'format': 'cliffanger-explicit-post-profile-summary-v1', 'label': build['variant']['label'],
               'passed': all(report['passed'] for report in reports) and unchanged, 'inputs_unchanged': unchanged,
               'phases': [{'phase': r['phase'], 'passed': r['passed'], 'measured_jobs': 600} for r in reports],
               'build_receipt_sha256': sha(build_path), 'baseline_pins_sha256': sha(pins_path),
               'baseline_format': baseline['format'], 'runner_sha256': sha(Path(__file__).resolve())}
    (output / 'summary.json').write_text(json.dumps(summary, indent=2) + '\n')
    require(summary['passed'], 'Diagnostic inputs changed')


if __name__ == '__main__':
    main()
