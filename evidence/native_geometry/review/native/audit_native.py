#!/usr/bin/env python3
"""Authenticate completed native receipts and decode retained cold saves only.

Does not start an emulator, change source/state, or overwrite historical files.
The original read-only NativeReader is imported from the retained run sources.
"""
import argparse
import hashlib
import importlib.util
import json
from pathlib import Path
import sys

sys.dont_write_bytecode = True


def sha(path):
    with Path(path).open('rb') as f:
        return hashlib.file_digest(f, 'sha256').hexdigest()


def load(path):
    return json.loads(path.read_text())


def require(value, message):
    if not value:
        raise ValueError(message)


def authenticate_run(path):
    plan = load(path / 'plan.json')
    result = load(path / 'controller_result.json')
    inputs = {}
    for name, expected in plan['input_sha256'].items():
        actual = sha(name)
        require(actual == expected, 'Run input changed: ' + name)
        inputs[name] = actual
    sources = {}
    for name, expected in plan['source_sha256'].items():
        actual = sha(path / 'sources' / name)
        require(actual == expected, 'Retained observer changed: ' + name)
        sources[name] = actual
    require(sha(path / 'native/host_keys.so') == plan['backend_library_sha256'], 'Backend library changed')
    require(result['input_sha256'] == plan['input_sha256'], 'Controller and plan input identity differ')
    return plan, result, {'input_sha256': inputs, 'observer_sha256': sources,
                          'plan_sha256': sha(path / 'plan.json'), 'controller_result_sha256': sha(path / 'controller_result.json')}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--native', type=Path, required=True)
    parser.add_argument('--builds', type=Path, required=True)
    parser.add_argument('--cpu-pins', type=Path, required=True)
    parser.add_argument('--out', type=Path, required=True)
    args = parser.parse_args()
    native, builds = args.native.resolve(), args.builds.resolve()
    require(not args.out.exists(), 'Use a fresh output file')
    pins = load(args.cpu_pins)
    report = {'format': 'cliffanger-r08-native-receipt-audit-v1', 'new_emulation': False,
              'physical_saturn_tested': False, 'script_sha256': sha(__file__), 'windows': {}, 'passed': False}
    for phase, name in [(5, 'geometry_v1_only_f5'), (6, 'geometry_v1_only_f6_repeat'), (7, 'geometry_v1_only_f7')]:
        path = native / name
        plan, controller, authenticated = authenticate_run(path)
        summary = load(path / 'benchmark_summary.json')
        build = builds / ('geometry_v1_only_f6' if phase == 6 else name)
        receipt = load(build / 'rebuild_receipt.json')
        require(all(receipt['compiled_source_identity'].get(k) == v for k, v in pins.items()), 'Window CPU pins differ')
        for artifact in ('game.bin', 'game.cue', 'game.elf'):
            require(plan['input_sha256'][str(build / artifact)] == receipt['artifacts'][artifact]['sha256'], 'Window/build identity mismatch')
        require(controller['passed'] and summary['passed'] and controller['inputs_unchanged'], 'Window failed')
        require(summary['completed_jobs'] == summary['timing']['presented_states'] == 600, 'Wrong measured state count')
        require(summary['measurement']['warmup_jobs'] == 40 and summary['measurement']['admission']['flags'] == 0, 'Window admission')
        require(summary['terminal_tick'] == summary['terminal_displayed_tick'], 'Final state not displayed')
        require(summary['omitted_states'] == summary['cache_drops'] == summary['graphics_requests'] == 0, 'Incomplete measured window')
        require(summary['timing']['logic_frt_invalid'] == summary['timing']['logic_frt_wraps'] == 0, 'Invalid timer')
        require(not summary['state_loads'] and not summary['emulated_memory_writes'], 'State/memory intervention')
        require(sha(summary['final_capture']) == summary['final_capture_sha256'], 'Final native capture identity')
        require(sha(path / 'final.erb') == summary['final_erb']['sha256'], 'Final ERB identity')
        export = load(path / 'final.json')
        require(export['elf_sha256'] == receipt['artifacts']['game.elf']['sha256'], 'Export ELF identity')
        comparisons = {}
        for role in ('r07', '808d'):
            file = native / (name + '_vs_' + role + '.json')
            comparison = load(file)
            for flag in ('passed', 'exact_final_cpu_board_inputs_match', 'same_diagnostic_sources',
                         'same_runtime_and_bios', 'same_native_observer_and_configuration'):
                require(comparison[flag], 'Comparator failed: ' + flag)
            require(comparison['candidate'] == str(path), 'Comparator candidate mismatch')
            require(sha(Path(comparison['control']) / 'final.erb') == sha(path / 'final.erb') == comparison['final_erb_sha256'], 'Control ERB differs')
            require(comparison['candidate_logic_ms'] == summary['timing']['logic_mean_ms'], 'Comparator timing differs')
            comparisons[role] = {'path': str(file), 'sha256': sha(file), 'result': comparison}
        report['windows'][str(phase)] = {'path': str(path), 'authenticated': authenticated,
            'benchmark_summary_sha256': sha(path / 'benchmark_summary.json'),
            'build_receipt_sha256': sha(build / 'rebuild_receipt.json'), 'compiled_cpu_pins': pins,
            'timing': summary['timing'], 'jobs': 600, 'warmup': 40, 'final_erb_sha256': summary['final_erb']['sha256'],
            'comparisons': comparisons, 'passed': True}
    failed = native / 'geometry_v1_only_f6'
    repeat = native / 'geometry_v1_only_f6_repeat'
    a, b = load(failed / 'plan.json'), load(repeat / 'plan.json')
    require(a['input_sha256'] == b['input_sha256'] and a['source_sha256'] == b['source_sha256']
            and a['backend_library_sha256'] == b['backend_library_sha256'] and a['cache_mode'] == b['cache_mode'], 'F6 repeat inputs/observer changed')
    failure = load(failed / 'CAPTURE_FAILURE_ANALYSIS.json')
    require(not load(failed / 'benchmark_summary.json')['passed'], 'Failed F6 history was rewritten')
    report['excluded_failed_f6'] = {'path': str(failed), 'benchmark_summary_sha256': sha(failed / 'benchmark_summary.json'),
        'failure_analysis_sha256': sha(failed / 'CAPTURE_FAILURE_ANALYSIS.json'), 'analysis': failure,
        'repeat_same_inputs_observer_backend_and_cache': True, 'performance_claim': False}
    cold = native / 'geometry_v1_only_cold'
    plan, controller, authenticated = authenticate_run(cold)
    ordinary = builds / 'geometry_v1_only_ordinary'
    receipt = load(ordinary / 'rebuild_receipt.json')
    require(all(receipt['compiled_source_identity'].get(k) == v for k, v in pins.items()), 'Ordinary CPU pins')
    for artifact in ('game.bin', 'game.cue', 'game.elf'):
        require(plan['input_sha256'][str(ordinary / artifact)] == receipt['artifacts'][artifact]['sha256'], 'Cold start build mismatch')
    require(controller['passed'] and controller['inputs_unchanged'], 'Cold start failed')
    for flag in ('diagnostic_initialization', 'state_loads', 'state_bytes_modified', 'emulated_memory_writes'):
        require(plan[flag] is False and controller[flag] is False, 'Cold start intervention: ' + flag)
    decoder_path = cold / 'sources/native_reader.py'
    spec = importlib.util.spec_from_file_location('cold_reader', decoder_path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    reader = module.NativeReader(ordinary / 'game.elf')
    observations = [json.loads(line) for line in (cold / 'observations.jsonl').read_text().splitlines()]
    decoded = []
    for row in observations:
        if not row.get('checkpoint_retained') or not row.get('file'):
            continue
        path = Path(row['file'])
        require(sha(path) == row['sha256'], 'Retained cold capture identity')
        current = reader.read(path)
        raw = reader.reader.memory(path)
        def at(address, width=4):
            offset = address - 0x06000000
            require(0 <= offset <= len(raw) - width, 'RAM read bounds')
            return int.from_bytes(raw[offset:offset + width], 'big')
        pointer = at(reader.sym['frame_state'])
        item = {k: current[k] for k in ('file', 'sha256', 'code_loaded', 'screen', 'screen_name', 'board_ticks',
                                       'displayed_tick', 'resources', 'working_logic', 'active_track') if k in current}
        item['snapshot_pointer'] = hex(pointer)
        item['trusted_executor'] = hex(at(reader.sym['er_scale_trusted_executor']))
        item['overlay_executor'] = hex(at(reader.sym['er13_overlay_executor']))
        if pointer and current['code_loaded']:
            require(pointer >= 0x060ef9a8 and pointer + 27292 <= 0x060fbc00, 'Snapshot outside auxiliary RAM')
            item['snapshot'] = {'ticks': at(pointer + 26656), 'valid': at(pointer + 26729, 1),
                                'block_zone': at(pointer - 8, 2), 'block_bytes': at(pointer - 4),
                                'payload_bytes': 27292, 'payload_end': hex(pointer + 27292),
                                'auxiliary_bytes_after_payload': 0x060fbc00 - pointer - 27292}
            require(item['snapshot']['block_bytes'] == 27300, 'Snapshot block size changed')
        decoded.append(item)
        reader.reader.memory.cache_clear()
        reader.reader.state_fields.cache_clear()
    require(len(decoded) == controller['retained_checkpoints'], 'Cold retained count differs')
    ready = [v for v in decoded if v.get('resources') and v.get('snapshot') and v['code_loaded']]
    require(ready and all(v['snapshot_pointer'] == '0x60ef9b8' for v in ready), 'Observed snapshot location')
    require(decoded[-1]['screen_name'] == 'play' and decoded[-1]['board_ticks'] >= 300, 'Cold stop boundary not reached')
    report['cold_start'] = {'path': str(cold), 'authenticated': authenticated,
        'ordinary_artifacts': receipt['artifacts'], 'observations_sha256': sha(cold / 'observations.jsonl'),
        'retained_decoded': decoded, 'passed': True,
        'scope': 'Ordinary cold title/menu/start into phase 1, bounded after tick 300; no whole-game or physical-hardware claim.',
        'actual_snapshot_pointer': '0x60ef9b8', 'snapshot_bytes_including_allocator_header': 27300,
        'diagnostic_initialization': False, 'state_loads': False, 'state_bytes_modified': False, 'emulated_memory_writes': False}
    report['passed'] = True
    args.out.write_text(json.dumps(report, indent=2) + '\n')
    print(json.dumps({'passed': True, 'windows': 3, 'cold_retained_saves': len(decoded),
                      'snapshot_pointer': '0x60ef9b8', 'report': str(args.out)}))


if __name__ == '__main__':
    main()
