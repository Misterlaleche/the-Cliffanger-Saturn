#!/usr/bin/env python3
"""Decode only a joined terminal snapshot using its exact ELF and original reader."""
from pathlib import Path
import argparse
import hashlib
import json
import struct
import sys

ROOT = Path('/tmp/cliffhanger-r05/native_profile/profile02/source_snapshot')
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT/'tools/phase567_native'))
from native_reader import NativeReader, digest


def load(path):
    return json.loads(Path(path).read_text())


def save(path, value):
    Path(path).write_text(json.dumps(value, indent=2, sort_keys=True)+'\n')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--build', type=Path, default=HERE/'build01')
    parser.add_argument('--native', type=Path, default=HERE/'native01')
    parser.add_argument('--baseline', type=Path, default=Path('/tmp/cliffhanger-r05/bench/r04_f7_native'))
    args = parser.parse_args()
    build, native, baseline = (p.resolve() for p in (args.build, args.native, args.baseline))
    summary = load(native/'benchmark_summary.json')
    old = load(baseline/'benchmark_summary.json')
    inputs = load(HERE/'profile_inputs.json')
    if not summary.get('passed') or not old.get('passed'):
        raise ValueError('Both native diagnostics must have passed terminal qualification')
    capture = Path(summary['final_capture'])
    if digest(capture) != summary['final_capture_sha256']:
        raise ValueError('Terminal snapshot identity changed')
    elf = build/'game.elf'
    if digest(elf) != inputs['elf_sha256']:
        raise ValueError('Profile ELF differs from build receipt')
    reader = NativeReader(elf)
    observed = reader.read(capture)
    if not observed['code_loaded'] or observed['working_logic'] or observed['board_ticks'] != 76841:
        raise ValueError('Profile snapshot is not the qualified joined terminal')
    raw = reader.reader.memory(capture)
    address = reader.sym[inputs['symbol']]
    offset = address-0x06000000
    if not 0 <= offset <= len(raw)-inputs['symbol_bytes']:
        raise ValueError('Exported profile symbol is outside high WRAM')
    words = struct.unpack_from('>'+str(inputs['symbol_bytes']//4)+'I', raw, offset)
    if words[:4] != (0x45525036, 2, 76241, 76841):
        raise ValueError('Unexpected native profile header: '+repr(words[:4]))
    checks = {
        'final_erb_bytes': (native/'final.erb').read_bytes() == (baseline/'final.erb').read_bytes(),
        'cpu_state': summary['cpu_state'] == old['cpu_state'],
        'board_state_including_input_sound': summary['board_state'] == old['board_state'],
        'input_hash': summary['input_hash'] == old['input_hash'],
        'completed_jobs': summary['completed_jobs'] == old['completed_jobs'] == 600,
        'terminal_tick': summary['terminal_tick'] == old['terminal_tick'] == 76841,
        'terminal_displayed_tick': summary['terminal_displayed_tick'] == old['terminal_displayed_tick'] == 76841,
        'checkpoint': all(summary['checkpoint'][key] == old['checkpoint'][key]
                          for key in ('name', 'tick', 'erb_sha256')),
        'measurement': all(summary['measurement'][key] == old['measurement'][key]
                           for key in ('jobs', 'warmup_jobs', 'start_tick', 'end_tick', 'measured_input_sha256')),
        'invalid_clock_zero': summary['timing']['logic_frt_invalid'] == 0,
        'omitted_states_zero': summary['omitted_states'] == 0,
    }
    state_fields = ('d_regs','a_regs','pc','ppc','sr','usp','ssp','guest_tick',
                    'working_logic','scene','tail','board_pad','board_system','sound_count','sound_commands')
    current_export, old_export = load(native/'final.json'), load(baseline/'final.json')
    checks['export_receipt_cpu_board_fields'] = all(current_export[k] == old_export[k] for k in state_fields)
    conversion = 39018/(32768*1000)
    buckets = []
    for i, category in enumerate(inputs['categories']):
        calls, declines, ticks, maximum, legacy = words[4+i*5:9+i*5]
        if declines > calls or legacy > calls or (calls and maximum > ticks):
            raise ValueError('Inconsistent profile counters')
        buckets.append({**category, 'calls': calls, 'declines': declines, 'frt_ticks': ticks,
                        'max_frt_ticks': maximum, 'legacy_candidate_calls': legacy,
                        'legacy_candidate_percent': 100*legacy/calls if calls else None,
                        'measured_inner_ms': ticks*conversion,
                        'ms_per_measured_job': ticks*conversion/600,
                        'calls_per_job': calls/600,
                        'mean_microseconds_per_call': ticks*conversion*1000/calls if calls else None,
                        'max_observed_residue_ms': maximum*conversion})
    total_ticks = sum(x['frt_ticks'] for x in buckets)
    total_ms = total_ticks*conversion
    logic_ms = summary['timing']['logic_frt_total_ms']
    for row in buckets:
        row['percent_of_measured_fast_inner_ticks'] = 100*row['frt_ticks']/total_ticks if total_ticks else None
        row['percent_of_instrumented_logic_time'] = 100*row['measured_inner_ms']/logic_ms
    checks['nonempty_profile'] = total_ticks > 0 and buckets[2]['calls'] > 0
    prior = load(HERE.parent/'profile_result.json')
    checks['same_total_calls_as_profile01'] = sum(row['calls'] for row in buckets) == prior['totals']['calls']
    checks['same_total_declines_as_profile01'] = sum(row['declines'] for row in buckets) == prior['totals']['declines']
    checks['same_overlay_as_profile01'] = digest(build/'resources/S2CPU.BIN') == load(HERE.parent/'profile_inputs.json')['overlay_sha256']
    prior_categories = {row['name']:row for row in prior['categories']}
    checks['same_common_category_counts_as_profile01'] = all(
        (row['calls'], row['declines']) == (prior_categories[row['name']]['calls'], prior_categories[row['name']]['declines'])
        for row in buckets if row['name'] in prior_categories)

    result = {
        'format': 'r05-native-dispatch-frt-result-2', 'passed': all(checks.values()),
        'scope': 'DIAGNOSTIC ONLY. Inclusive fast-dispatch batches classified by entry PC; not production timings or exclusive routine timings.',
        'checks': checks, 'profile_symbol': inputs['symbol'], 'profile_symbol_address': hex(address),
        'snapshot': str(capture), 'snapshot_sha256': digest(capture), 'elf': str(elf), 'elf_sha256': digest(elf),
        'baseline_native_directory': str(baseline), 'measured_jobs': 600, 'warmup_jobs': 40,
        'profiled_overlay_sha256': digest(build/'resources/S2CPU.BIN'),
        'source_snapshot_receipt': inputs['snapshot_receipt'],
        'board_tick_gate': [76241, 76841], 'categories': buckets,
        'totals': {'calls': sum(x['calls'] for x in buckets), 'declines': sum(x['declines'] for x in buckets),
                   'frt_ticks': total_ticks, 'measured_fast_inner_ms': total_ms,
                   'measured_fast_inner_ms_per_job': total_ms/600,
                   'instrumented_logic_total_ms': logic_ms,
                   'instrumented_logic_ms_per_job': logic_ms/600,
                   'outside_measured_fast_inner_ms_per_job': (logic_ms-total_ms)/600},
        'limitations': [
            'Timed regions include timer-call cost and altered cache/contention from instrumentation; no production speedup is claimed.',
            'The category is the entry PC of a whole er_fast batch; generic execution may run into other address ranges inside it.',
            'A declined er_fast excludes the subsequent original m68k_step; outside-fast residual also includes Board work and observer overhead.',
            'Each call uses a 16-bit FRT delta; a complete 65536-tick wrap within one call would undercount. Maximum residues do not independently prove absence of such wraps.',
            'Conservative legacy membership is counted, not actual successful legacy handling; the bitmap can have false positives.',
            'The classification reads the existing legacy bitmap before timing and may warm its cache line. Treat profile shares as diagnostic observations.',
            'Counter writes use uncached aliases; ordinary guest CPU and Board writes occur only inside the unchanged inner dispatcher.',
            'These measurements run under Mednafen Full cache, not a physical Saturn.',
        ],
        'input_identity': {'profile_inputs_sha256': digest(HERE/'profile_inputs.json'),
                           'build_receipt_sha256': digest(build/'rebuild_receipt.json'),
                           'benchmark_summary_sha256': digest(native/'benchmark_summary.json'),
                           'decode_script_sha256': digest(Path(__file__))},
    }
    save(HERE/'profile_result.json', result)
    lines = ['# Detailed native F7 dispatch profile (diagnostic only)', '',
             'The profile uses the same dense-dispatch overlay as profile 1 and the captured pre-fusion source tree. The final ERB, CPU/Board/input/sound receipt and exact 600-job terminal match the unchanged R04 benchmark: **'+('PASS' if result['passed'] else 'FAIL')+'**.', '',
             '| Entry category | Calls | Declines | Legacy candidates | Inner ms/job | Share of measured fast time | Max residue ms |',
             '|---|---:|---:|---:|---:|---:|---:|']
    for row in sorted(buckets, key=lambda x:x['frt_ticks'], reverse=True):
        lines.append(f"| {row['name']} | {row['calls']} | {row['declines']} | {row['legacy_candidate_calls']} | {row['ms_per_measured_job']:.4f} | {row['percent_of_measured_fast_inner_ticks']:.2f}% | {row['max_observed_residue_ms']:.4f} |")
    lines += ['', f'Measured fast-dispatch intervals sum to {total_ms/600:.4f} ms/job. The instrumented whole-logic mean is {logic_ms/600:.4f} ms/job; their {((logic_ms-total_ms)/600):.4f} ms/job difference includes original-core fallbacks, Board work and observer overhead.', '',
              '## Interpretation limits', '']
    lines.extend('- '+note for note in result['limitations'])
    lines += ['', '## Evidence', '',
              '- `profile_inputs.json`: exact source identities, category definitions, timer implementation and unchanged build gates.',
              '- `build01/rebuild_receipt.json`: actual compiler/linker/disc commands.',
              '- `profile_result.json`: decoded counters, all final-state checks and source/capture identities.',
              '- `native01/benchmark_summary.json`, `final.erb`, `final.json`: qualified original fixed-input native harness outputs.', '']
    (HERE/'profile_report.md').write_text('\n'.join(lines))
    print(json.dumps({'passed': result['passed'], 'checks': checks, 'totals': result['totals'], 'categories': buckets}, indent=2))
    if not result['passed']:
        raise SystemExit(1)


if __name__ == '__main__':
    main()
