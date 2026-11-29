#!/usr/bin/env python3
"""Compare fixed-workload native receipts and exact final states, then timing."""
import argparse
import hashlib
import json
from pathlib import Path


def read(path):
    return json.loads(Path(path).read_text())


def native_environment(summary, directory):
    """Identify immutable inputs by their recorded roles, independently of paths."""
    command_receipt = read(directory / 'native/command.json')
    command = list(command_receipt['command'])
    inputs = summary['input_sha256']
    if command_receipt.get('input_sha256') != inputs:
        raise ValueError('Native command and summary input identities differ')
    observer_sources = command_receipt.get('source_sha256', {})
    required_sources = {'controller.py', 'native_reader.py', 'run_route.py',
                        'transport.py', 'originals/host_keys.c',
                        'originals/inspect_edrandy_state.py',
                        'phase567_perf/benchmark.py', 'phase567_perf/run_benchmark.py'}
    if not required_sources.issubset(observer_sources):
        raise ValueError('Missing native observer source identities')
    launcher = command[0]
    executable = str(Path(launcher).parent.parent / 'shared/bin/mednafen')
    bios_options = [i for i, value in enumerate(command)
                    if value in ('-ss.bios_na_eu', '-ss.bios_jp')]
    if len(bios_options) != 1 or bios_options[0] + 1 >= len(command):
        raise ValueError('Missing or ambiguous recorded BIOS argument')
    bios_index = bios_options[0] + 1
    roles = {'runtime_launcher': launcher, 'runtime_executable': executable,
             'bios': command[bios_index]}
    for name in ('benchmark.py', 'run_benchmark.py'):
        candidates = [path for path in inputs
                      if path.endswith('/tools/phase567_perf/' + name)]
        if len(candidates) != 1:
            raise ValueError('Missing or ambiguous benchmark tool identity: ' + name)
        roles[name] = candidates[0]
    if any(path not in inputs for path in roles.values()):
        raise ValueError('Recorded runtime or BIOS lacks an input hash')
    for name in ('benchmark.py', 'run_benchmark.py'):
        if observer_sources['phase567_perf/'+name] != inputs[roles[name]]:
            raise ValueError('Benchmark tool identities disagree between receipts')
    if command[-1] not in inputs or not command[-1].endswith('.cue'):
        raise ValueError('Recorded disc argument lacks an input hash')
    backend = command_receipt.get('backend_library_sha256')
    if not isinstance(backend, str) or len(backend) != 64:
        raise ValueError('Missing observer backend identity')
    command[0] = '<runtime-launcher>'
    command[bios_index] = '<bios>'
    command[-1] = '<diagnostic-disc>'
    return {'input_sha256_by_role': {role: inputs[path] for role, path in roles.items()},
            'observer_backend_sha256': backend, 'normalized_command': command,
            'observer_source_sha256': observer_sources,
            'cache_mode': command_receipt['cache_mode']}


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
    final_states = {}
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
        final_states[label] = data
    if final_states['control'] != final_states['candidate']:
        raise ValueError('Paired final ERB bytes differ')
    cm = read(control_dir / 'benchmark_manifest.json')
    nm = read(candidate_dir / 'benchmark_manifest.json')
    for key in ('bench_bin_sha256', 'main_diagnostic_sha256', 'diagnostic_renderer_sha256'):
        if cm[key] != nm[key]:
            raise ValueError('Paired diagnostic input differs: ' + key)
    # An overlay-only change can retain the resident ELF. Compare the emulator,
    # BIOS, benchmark tools, observer and options by role, allowing relocated files.
    if native_environment(control, control_dir) != native_environment(candidate, candidate_dir):
        raise ValueError('Paired native environment, observer or configuration differs')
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
        'same_native_observer_and_configuration': True,
        'physical_saturn_tested': False,
        'control': str(control_dir), 'candidate': str(candidate_dir),
        'scope': (str(control['completed_jobs']) + ' newly presented states after ' +
                  str(control['measurement']['warmup_jobs']) + ' warmup, emulated Saturn FRT/VBlank. '
                  'A bounded window, not a whole-phase average.')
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
