#!/usr/bin/env python3
"""Compare fixed-workload native receipts and exact final states, then timing."""
import argparse
import hashlib
import json
from pathlib import Path


def read(path):
    return json.loads(Path(path).read_text())


def compare(control_dir, candidate_dir):
    control_dir, candidate_dir = Path(control_dir), Path(candidate_dir)
    control = read(control_dir / 'benchmark_summary.json')
    candidate = read(candidate_dir / 'benchmark_summary.json')
    semantic = ('checkpoint', 'measurement', 'completed_jobs', 'terminal_tick',
                'terminal_displayed_tick', 'phase', 'input_hash', 'cpu_state',
                'board_state', 'cpu_cache_mode_active')
    for key in semantic:
        if control[key] != candidate[key]:
            raise ValueError('Paired semantic/workload field differs: ' + key)
    for label, summary, directory in (
            ('control', control, control_dir), ('candidate', candidate, candidate_dir)):
        required = {'passed': True, 'cache_drops': 0, 'omitted_states': 0,
                    'emulated_memory_writes': False, 'state_loads': False,
                    'controller_gameplay_presses': False, 'quit_acknowledged': True}
        for key, expected in required.items():
            if summary.get(key) != expected:
                raise ValueError(label + ' invalid terminal field: ' + key)
        timing = summary['timing']
        if timing['logic_frt_invalid'] or timing['presented_states'] != summary['completed_jobs']:
            raise ValueError(label + ' invalid timing or presentation count')
        data = (directory / summary['final_erb']['file']).read_bytes()
        if len(data) != summary['final_erb']['bytes'] or hashlib.sha256(data).hexdigest() != summary['final_erb']['sha256']:
            raise ValueError(label + ' final ERB identity mismatch')
    if (control_dir / 'final.erb').read_bytes() != (candidate_dir / 'final.erb').read_bytes():
        raise ValueError('Paired final ERB bytes differ')
    cm = read(control_dir / 'benchmark_manifest.json')
    nm = read(candidate_dir / 'benchmark_manifest.json')
    for key in ('bench_bin_sha256', 'main_diagnostic_sha256', 'diagnostic_renderer_sha256'):
        if cm[key] != nm[key]:
            raise ValueError('Paired diagnostic input differs: ' + key)
    # The executable and disc must differ; the emulator, BIOS, and observer must not.
    ci, ni = control['input_sha256'], candidate['input_sha256']
    stable = [p for p in ci if '/cliffhanger-runtime/' in p or p.endswith('/04-mpr-17933.bin')]
    if len(stable) < 3:
        raise ValueError('Missing runtime/BIOS identities in control receipt')
    for path in stable:
        if ci[path] != ni.get(path):
            raise ValueError('Paired runtime input differs: ' + path)
    before, after = control['timing'], candidate['timing']
    return {
        'passed': True, 'phase': control['phase'],
        'completed_jobs': control['completed_jobs'],
        'warmup_jobs': control['measurement']['warmup_jobs'],
        'control_logic_ms': before['logic_mean_ms'],
        'candidate_logic_ms': after['logic_mean_ms'],
        'logic_reduction_percent': 100 * (1 - after['logic_mean_ms'] / before['logic_mean_ms']),
        'control_presented_per_second': before['presented_states_per_emulated_second'],
        'candidate_presented_per_second': after['presented_states_per_emulated_second'],
        'presentation_increase_percent': 100 * (after['presented_states_per_emulated_second'] / before['presented_states_per_emulated_second'] - 1),
        'final_erb_sha256': control['final_erb']['sha256'],
        'exact_final_cpu_board_inputs_match': True,
        'same_diagnostic_sources': True, 'same_runtime_and_bios': True,
        'physical_saturn_tested': False,
        'control': str(control_dir), 'candidate': str(candidate_dir),
        'scope': '600 newly presented states after40 warmup, emulated Saturn FRT/VBlank. A bounded window, not a whole-phase average.'
    }


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('control', type=Path)
    parser.add_argument('candidate', type=Path)
    parser.add_argument('--output', type=Path)
    args = parser.parse_args()
    result = compare(args.control, args.candidate)
    content = json.dumps(result, indent=2) + '\n'
    if args.output:
        args.output.write_text(content)
    print(content, end='')
