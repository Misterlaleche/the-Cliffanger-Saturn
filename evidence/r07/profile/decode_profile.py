#!/usr/bin/env python3
"""Decode a qualified joined R07 profile snapshot against accepted R06 state."""
from pathlib import Path
import argparse
import hashlib
import json
import struct
import sys

sys.dont_write_bytecode = True
ROOT = Path('/tmp/cliffhanger-r05/work/Edward_Randy_R04_7_Fases_Fuentes')
HERE = Path(__file__).resolve().parent
MAGIC, VERSION, START, END, JOBS, WARMUP = 0x45525037, 3, 76241, 76841, 600, 40
SYMBOL_BYTES, CATEGORY_COUNT, FIELD_COUNT = 576, 28, 5
MS_PER_TICK = 39018/(32768*1000)


def digest(path):
    with Path(path).open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()


def load(path):
    return json.loads(Path(path).read_text())


def save(path, value):
    Path(path).write_text(json.dumps(value, indent=2, sort_keys=True)+'\n')


def decode_words(data, categories):
    """Typed schema-3 payload only; no heuristic symbol or address scanning."""
    if len(data) != SYMBOL_BYTES or len(categories) != CATEGORY_COUNT:
        raise ValueError('Schema 3 requires 576 bytes and 28 entry-PC categories')
    words = struct.unpack('>144I', data)
    if words[:4] != (MAGIC, VERSION, START, END):
        raise ValueError('Unexpected native profile header: '+repr(words[:4]))
    buckets = []
    for index, category in enumerate(categories):
        at = 4+index*FIELD_COUNT
        calls, declines, ticks, maximum, legacy = words[at:at+FIELD_COUNT]
        if (declines > calls or legacy > calls or maximum > 65535 or
            maximum > ticks or ticks > calls*maximum or
            (calls == 0 and any((declines, ticks, maximum, legacy)))):
            raise ValueError('Inconsistent profile counters in category '+str(index))
        buckets.append({**category, 'index': index, 'calls': calls, 'declines': declines,
                        'frt_ticks': ticks, 'max_frt_ticks': maximum,
                        'legacy_candidate_calls': legacy,
                        'decline_percent': 100*declines/calls if calls else None,
                        'legacy_candidate_percent': 100*legacy/calls if calls else None,
                        'measured_inner_ms': ticks*MS_PER_TICK,
                        'ms_per_measured_job': ticks*MS_PER_TICK/JOBS,
                        'calls_per_job': calls/JOBS,
                        'declines_per_job': declines/JOBS,
                        'mean_microseconds_per_call': ticks*MS_PER_TICK*1000/calls if calls else None,
                        'max_observed_residue_ms': maximum*MS_PER_TICK})
    return buckets


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--build', type=Path, default=HERE/'build01')
    parser.add_argument('--native', type=Path, default=HERE/'native01')
    parser.add_argument('--baseline', type=Path, default=Path('/tmp/cliffhanger-r06/bench/actor_f7_native'))
    args = parser.parse_args()
    build, native, baseline = (path.resolve() for path in (args.build, args.native, args.baseline))
    inputs = load(HERE/'profile_inputs.json')
    if inputs.get('status') != 'BUILT_REQUIRES_NATIVE_VALIDATION':
        raise ValueError('A successful full original-builder receipt is required before native decoding')
    if inputs['format'] != 'r07-r06-diagnostic-native-dispatch-frt-3':
        raise ValueError('This decoder accepts only R07 schema 3')
    if inputs['symbol_bytes'] != SYMBOL_BYTES or inputs['required_runtime_cache_mode'] != 'Full':
        raise ValueError('Unexpected profile ABI or cache policy')
    for path, expected in inputs['source_sha256'].items():
        if digest(path) != expected:
            raise ValueError('Prepared diagnostic input changed: '+path)
    identity = load(inputs['snapshot_receipt'])
    for relative in ('tools/phase567_native/native_reader.py',
                     'tools/phase567_native/originals/inspect_edrandy_state.py'):
        if digest(ROOT/relative) != identity['production_files'][relative]['sha256']:
            raise ValueError('Original typed native reader changed: '+relative)
    sys.path.insert(0, str(ROOT/'tools/phase567_native'))
    from native_reader import NativeReader

    summary = load(native/'benchmark_summary.json')
    old = load(baseline/'benchmark_summary.json')
    if digest(baseline/'benchmark_summary.json') != inputs['baseline_summary_sha256']:
        raise ValueError('Accepted R06 benchmark summary changed')
    if not summary.get('passed') or not old.get('passed'):
        raise ValueError('Both native diagnostics must pass original terminal qualification')
    if any(row.get('cpu_cache_mode_active') != 'Full' for row in (summary, old)):
        raise ValueError('Both runs must confirm actual Full cache mode')
    capture = Path(summary['final_capture'])
    if digest(capture) != summary['final_capture_sha256']:
        raise ValueError('Terminal capture identity changed')
    elf = build/'game.elf'
    if digest(elf) != inputs['elf_sha256']:
        raise ValueError('Profile ELF differs from its build receipt')
    receipt = load(build/'rebuild_receipt.json')
    if receipt.get('status') != 'BUILT_REQUIRES_NATIVE_VALIDATION':
        raise ValueError('Original builder did not finish successfully')
    for directory, row in ((native, summary), (baseline, old)):
        if digest(directory/'final.erb') != row['final_erb']['sha256']:
            raise ValueError('Final ERB identity differs: '+str(directory))
    reader = NativeReader(elf)
    observed = reader.read(capture)
    if (not observed['code_loaded'] or observed['working_logic'] or
        observed['board_ticks'] != END or observed['displayed_tick'] != END):
        raise ValueError('Capture is not the loaded, joined and displayed terminal')
    raw = reader.reader.memory(capture)
    address = reader.sym[inputs['symbol']]
    offset = address-0x06000000
    if address % 4 or not 0 <= offset <= len(raw)-SYMBOL_BYTES:
        raise ValueError('Typed profile symbol is unaligned or outside high WRAM')
    buckets = decode_words(raw[offset:offset+SYMBOL_BYTES], inputs['categories'])

    checks = {
        'final_erb_bytes': (native/'final.erb').read_bytes() == (baseline/'final.erb').read_bytes(),
        'cpu_state': summary['cpu_state'] == old['cpu_state'],
        'board_state_including_input_sound': summary['board_state'] == old['board_state'],
        'input_hash': summary['input_hash'] == old['input_hash'] == 3354877794,
        'completed_jobs': summary['completed_jobs'] == old['completed_jobs'] == JOBS,
        'terminal_tick': summary['terminal_tick'] == old['terminal_tick'] == END,
        'terminal_displayed_tick': summary['terminal_displayed_tick'] == old['terminal_displayed_tick'] == END,
        'checkpoint': all(summary['checkpoint'][key] == old['checkpoint'][key]
                          for key in ('name', 'tick', 'erb_sha256')),
        'measurement': all(summary['measurement'][key] == old['measurement'][key]
                           for key in ('jobs', 'warmup_jobs', 'start_tick', 'end_tick', 'measured_input_sha256')),
        'fixed_measurement_contract': (summary['measurement']['jobs'], summary['measurement']['warmup_jobs'],
                                       summary['measurement']['start_tick'], summary['measurement']['end_tick']) == (JOBS, WARMUP, START, END),
        'invalid_clock_zero': summary['timing']['logic_frt_invalid'] == 0,
        'omitted_states_zero': summary['omitted_states'] == 0,
        'actual_runtime_cache_full': summary['cpu_cache_mode_active'] == old['cpu_cache_mode_active'] == 'Full',
        'accepted_r06_overlay': digest(build/'resources/S2CPU.BIN') == inputs['accepted_overlay_sha256'],
        'accepted_r06_overlay_bytes': (build/'resources/S2CPU.BIN').stat().st_size == inputs['accepted_overlay_bytes'],
        'accepted_r06_compiled_sources': receipt['compiled_source_identity'] == inputs['compiled_project_source_identity'] == identity['compiled_source_identity'],
        'original_memory_admission': receipt['memory_admission']['passed'],
        'exactly_one_adapter_compile_replaced': inputs['adapter_compile_replacements'] == 1,
        'production_sources_unchanged': inputs['project_sources_unchanged'],
        'no_emulated_memory_writes': not summary['emulated_memory_writes'],
        'no_savestate_loads': not summary['state_loads'],
    }
    runtime_paths = [path for path in old['input_sha256']
                     if path.startswith('/tmp/cliffhanger-runtime/AppDir/') or path.endswith('/04-mpr-17933.bin')]
    checks['same_actual_runtime_and_bios'] = len(runtime_paths) == 3 and all(
        summary['input_sha256'].get(path) == old['input_sha256'][path] for path in runtime_paths)
    state_fields = ('d_regs', 'a_regs', 'pc', 'ppc', 'sr', 'usp', 'ssp', 'guest_tick',
                    'working_logic', 'scene', 'tail', 'board_pad', 'board_system', 'sound_count', 'sound_commands')
    exported, old_export = load(native/'final.json'), load(baseline/'final.json')
    checks['export_receipt_cpu_board_fields'] = all(exported[key] == old_export[key] for key in state_fields)
    total_ticks = sum(row['frt_ticks'] for row in buckets)
    total_ms = total_ticks*MS_PER_TICK
    logic_ms = summary['timing']['logic_frt_total_ms']
    for row in buckets:
        row['percent_of_measured_fast_inner_ticks'] = 100*row['frt_ticks']/total_ticks if total_ticks else None
        row['percent_of_instrumented_logic_time'] = 100*row['measured_inner_ms']/logic_ms if logic_ms else None
    checks['nonempty_profile'] = total_ticks > 0 and buckets[2]['calls'] > 0 and buckets[22]['calls'] > 0
    checks['nonoverlapping_inner_intervals_fit_logic_total'] = 0 < total_ms <= logic_ms
    result = {
        'format': 'r07-r06-native-dispatch-frt-result-3', 'passed': all(checks.values()),
        'scope': 'DIAGNOSTIC ONLY. Current R06 inclusive dispatcher batches classified by entry PC; neither production timing nor exclusive routine timing.',
        'checks': checks, 'profile_symbol': inputs['symbol'], 'profile_symbol_address': hex(address),
        'profile_symbol_bytes': SYMBOL_BYTES, 'profile_abi_version': VERSION,
        'snapshot': str(capture), 'snapshot_sha256': digest(capture),
        'elf': str(elf), 'elf_sha256': digest(elf), 'baseline_native_directory': str(baseline),
        'measured_jobs': JOBS, 'warmup_jobs': WARMUP,
        'profiled_overlay_sha256': digest(build/'resources/S2CPU.BIN'),
        'source_snapshot_receipt': inputs['snapshot_receipt'],
        'board_tick_gate': [START, END], 'categories': buckets,
        'totals': {'calls': sum(row['calls'] for row in buckets), 'declines': sum(row['declines'] for row in buckets),
                   'frt_ticks': total_ticks, 'measured_fast_inner_ms': total_ms,
                   'measured_fast_inner_ms_per_job': total_ms/JOBS,
                   'instrumented_logic_total_ms': logic_ms,
                   'instrumented_logic_ms_per_job': logic_ms/JOBS,
                   'unassigned_instrumented_logic_ms_per_job': (logic_ms-total_ms)/JOBS,
                   'accepted_r06_uninstrumented_logic_ms_per_job': old['timing']['logic_frt_total_ms']/JOBS},
        'limitations': [
            'Timed regions include partial FRT read overhead and altered cache/contention caused by instrumentation. No production speedup is inferred.',
            'Each category is the entry PC of an inclusive er_fast batch; execution inside the batch can reach other PC ranges and generic helpers.',
            'The full-actor bucket covers 62B56..62C67, which contains 77 admitted heads. It does not by itself prove successful overlay admission and would include any non-head entries in that range.',
            'Declined er_fast calls exclude the following original m68k_step. IRQ/stopped paths can bypass er_fast entirely. Unassigned time includes those paths, Board/core-loop work and observer overhead; it is not a measured generic-core subtotal.',
            'The 16-bit FRT delta requires every individual inner call to finish in less than 78.036 ms. Maximum residues cannot prove the absence of a complete wrap. The original whole-logic wrap extension is unchanged.',
            'Conservative legacy bitmap membership is counted, not actual successful legacy handling. False positives are possible.',
            'Classification reads the existing legacy bitmap before timing and can warm its cache line. Classification and uncached counter updates remain outside the measured intervals.',
            'All five bucket counters are unsigned 32-bit totals. The observation ABI is explicit; no sampled stack attribution or instruction-exclusive timing is claimed.',
            'Counter writes use uncached aliases. Board, core, callbacks, generic scheduling, input schedule and overlay code retain original implementations.',
            'These are Mednafen Full-cache observations, not physical-Saturn measurements.',
            'The old R05 profile is retained only as tool provenance. Its timings and counts are neither reused as R06 residuals nor required to match this profile.',
        ],
        'input_identity': {'profile_inputs_sha256': digest(HERE/'profile_inputs.json'),
                           'source_identity_sha256': digest(inputs['snapshot_receipt']),
                           'build_receipt_sha256': digest(build/'rebuild_receipt.json'),
                           'benchmark_summary_sha256': digest(native/'benchmark_summary.json'),
                           'baseline_summary_sha256': digest(baseline/'benchmark_summary.json'),
                           'decode_script_sha256': digest(Path(__file__))},
    }
    save(HERE/'profile_result.json', result)
    lines = ['# Current R06 native F7 dispatcher profile — diagnostic only', '',
             'Accepted R06 source and overlay identity, exact 600-job terminal, final ERB and CPU/Board/input/sound equality against accepted R06: **'+('PASS' if result['passed'] else 'FAIL')+'**.', '',
             'The original checkpoint is `76201_active`; 40 warmup jobs precede 600 measured jobs. The gate is `[76241, 76841)`, actual runtime cache mode is Full, and profile schema 3 has 28 entry-PC categories.', '',
             '| Entry category | Calls/job | Declines/job | Legacy candidates | Inner ms/job | Share of measured inner time | Max residue ms |',
             '|---|---:|---:|---:|---:|---:|---:|']
    for row in sorted(buckets, key=lambda value: value['frt_ticks'], reverse=True):
        lines.append(f"| {row['name']} | {row['calls_per_job']:.3f} | {row['declines_per_job']:.3f} | {row['legacy_candidate_calls']} | {row['ms_per_measured_job']:.4f} | {row['percent_of_measured_fast_inner_ticks'] or 0:.2f}% | {row['max_observed_residue_ms']:.4f} |")
    lines += ['', f'Measured inner dispatch intervals total {total_ms/JOBS:.4f} ms/job. Instrumented whole logic averages {logic_ms/JOBS:.4f} ms/job. The unassigned remainder is {(logic_ms-total_ms)/JOBS:.4f} ms/job and includes generic/core/Board work and observer overhead.', '',
              f'The accepted uninstrumented R06 logic measurement is {old["timing"]["logic_frt_total_ms"]/JOBS:.6f} ms/job. It is a separate production-performance baseline; diagnostic category shares are not assumed to apply to it.', '',
              '## Interpretation limits', '']
    lines.extend('- '+note for note in result['limitations'])
    lines += ['', '## Evidence', '',
              '- `source_identity.json` and `source_snapshot/phase567/cpu/`: complete input identities and independent accepted R06 CPU source copies.',
              '- `profile_inputs.json`: schema, frequencies, exact source pins, timer policy and original build gates.',
              '- `build01/rebuild_receipt.json`: actual original-builder compiler/linker/resource/disc commands.',
              '- `profile_result.json`: typed counters, exact-state checks and source/capture identities.',
              '- `native01/benchmark_summary.json`, `final.erb`, `final.json`: original fixed-input native harness outputs.', '']
    (HERE/'profile_report.md').write_text('\n'.join(lines))
    print(json.dumps({'passed': result['passed'], 'checks': checks, 'totals': result['totals']}, indent=2))
    if not result['passed']:
        raise SystemExit(1)


if __name__ == '__main__':
    main()
