#!/usr/bin/env python3
"""Check archived closure evidence; --live also rehashes original artifacts.

This reads existing evidence. It never runs a compiler, fuzz harness, emulator,
or contract/test executable. The optional output is a new review receipt.
"""
import argparse
import hashlib
import importlib.util
import json
from pathlib import Path
import subprocess
import sys

sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
EXPECTED = {
    'er_local_fast.inc': '28eb8d8972d288370e2e34a9a394a1696c2919dfeb618a58442f33cb68139ba4',
    'er_native_objects.inc': '79b6f2e3c352906a31982d231413d5c5574b825a4dcd7f2a2d1e9d230889a852',
}
FINAL_SELECTED_SHA = '1cbdb93dd6d663250e4b3eb29c29a932959aab7ca4279e1af123217273ac972a'
F7_ELF_SHA = 'd972341f4ef4d3424b1bd94248e4c5aa0fdd98d27fb181a54e905ecbeedd86e9'
PROGRAM_SHA = '899cda0a02f78a2adca384162d868a86c0523e904f99f68b64bcdab308538ffe'


def sha(path):
    with Path(path).open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()


def read(path):
    return json.loads(Path(path).read_text())


def require(condition, label):
    if not condition:
        raise ValueError(label)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--live', action='store_true', help='Check original files and binary hashes, read-only.')
    parser.add_argument('--output', type=Path, help='Write receipt inside this review directory.')
    args = parser.parse_args()
    if args.output:
        require(args.output.resolve().is_relative_to(HERE), 'Output must remain inside review')
        require(not args.output.exists(), 'Refuse to replace an existing receipt')

    index = read(HERE / 'closure/input_index.json')
    records = index['files']
    def path(label):
        return HERE / records[label]['packaged_path']
    def data(label):
        return read(path(label))
    def original(label):
        return Path(records[label]['original_path'])

    for label, item in records.items():
        p = path(label)
        require((p.stat().st_size, sha(p)) == (item['bytes'], item['sha256']), 'Archive hash: '+label)
        if args.live:
            require(sha(original(label)) == item['sha256'], 'Original evidence hash: '+label)
    require(sha(HERE / 'closure/manifest_before.json') == index['prior_manifest_sha256'], 'Prior manifest hash')
    prior = read(HERE / 'closure/manifest_before.json')
    for name, item in prior['files'].items():
        require(sha(HERE/name) == item['sha256'], 'Historical file changed: '+name)
    require(sha(HERE/'FINAL_SELECTED.md') == FINAL_SELECTED_SHA, 'Historical selected report changed')

    validation = data('final_validation')
    require(validation['passed'] and validation['source_frozen_and_unchanged_at_close'], 'Final validation gate')
    require(validation['identity']['source_sha256'] == EXPECTED, 'Validation selected source identity')
    require(validation['identity']['head_selector_absent'], 'Validation has a head selector')
    source = Path(validation['identity']['source'])
    for label, ref in validation['evidence'].items():
        require(ref['sha256'] == records['host_'+label]['sha256'], 'Validation evidence link: '+label)

    static_command = [sys.executable, '-B', str(HERE/'check_selected.py')]
    if args.live:
        static_command += ['--source', str(source), '--elf', str(original('build_f7').parent/'game.elf')]
    static_check = subprocess.run(static_command, text=True, capture_output=True, check=True)
    static_result = json.loads(static_check.stdout)
    # Historical check_selected.py retains the pending list from its creation.
    # The new closure gates below, not that historical list, determine closure.
    static_keys = (
        'selected_source_and_kernel_match', 'head_selector_absent',
        'strip_only_native_hook_recovers_whole_control_fast_source',
        'private_publication_and_revocation_source_unchanged',
        'no_legacy_bucket_inside_native_interval', 'selected_build_source_identity_matches',
    )
    for key in static_keys:
        require(static_result[key] is True, 'Selected static check: '+key)

    tests = data('host_original_tests')
    require(tests['passed'] and tests['source_unchanged'] and not tests['changed_sources'], 'Original tests pass/freeze')
    require(tests['executed_test_count'] == tests['original_test_count'] == 193, '193 original tests')
    require(len(tests['modules']) == 42 and sum(m['tests'] for m in tests['modules']) == 193, 'Module/test counts')
    for row in tests['modules']:
        require(row['passed'] and row['exit_code'] == 0 and row['tests'] == row['expected_tests'], 'Original module result')
        require(records['testlog_'+row['module']]['sha256'] == row['log_sha256'], 'Original test log hash')
    frozen = data('host_source_before')
    require(len(frozen) == 308, 'Tracked source count')
    require(records['host_source_before']['sha256'] == validation['original_tests']['source_before_sha256'], 'Source freeze manifest')
    if args.live:
        for rel, wanted in frozen.items():
            require(sha(source/rel) == wanted, 'Frozen source: '+rel)

    contract_counts = {}
    for label, expected_count in [('original_contract', 7), ('object_contract', 3)]:
        contract = data('host_'+label)
        require(contract['passed'] and contract['source_inputs_unchanged'], 'Contract gate: '+label)
        rows = contract['records']
        require(len(rows) == expected_count, 'Contract configuration count')
        for row in rows:
            require(row['compile_exit'] == row['run_exit'] == 0, 'Contract result: '+row['name'])
            if args.live:
                require(sha(row['run_command'][0]) == row['binary_sha256'], 'Contract binary: '+row['name'])
        if args.live:
            for name, wanted in contract['source_inputs_sha256'].items():
                p = Path(name)
                if not p.is_absolute():
                    p = original('host_'+label).parent/'source'/name
                require(sha(p) == wanted, 'Contract input: '+name)
        contract_counts[label] = {'configurations': len(rows), 'source_inputs': len(contract['source_inputs_sha256'])}
    original_contract = data('host_original_contract')
    objects = data('host_object_contract')
    require(original_contract['original_fixture_expectations_unchanged'], 'Original contract expectations')
    require(objects['original_expectations_unchanged'], 'Object contract original expectations')
    require(records['object_contract_probe.c']['sha256'] == objects['new_probe_sha256'], 'Object probe identity')
    require(records['original_contract_probe.c']['sha256'] == objects['original_probe_sha256'], 'Original probe identity')
    admissions = {}
    for row in objects['records']:
        result = [json.loads(line) for line in row['stdout'].splitlines()][-1]
        require(result['raw_cpu_board_reference'] and result['original_contract_expectations_unchanged'], 'Raw contract oracle')
        require(result['callback_priority_cases'] == 21, 'Callback priority coverage')
        admissions[row['name']] = result['object_admissions']
    require(admissions == {'default': 0, 'trusted': 2, 'disabled': 0}, 'Private object admission gate')

    disabled = data('host_disabled_replay')
    require(disabled['passed'] and disabled['states_compared'] == 1920 and disabled['different_states'] == 0, 'Disabled replay')
    require(all(not phase['run_info']['native_object_groups'] for phase in disabled['phases']), 'Disabled native groups')
    profile = data('host_profile_comparison')
    require(profile['passed'] and profile['states_compared'] == 1920, 'Profile replay')
    require(profile['all_counters_and_pc_rows_identical_to_v1'], 'Profile structural equality')
    require(records['host_profile_comparison']['sha256'] == validation['profile']['comparative_report_sha256'], 'Profile comparison hash')
    for label in ('disabled_build', 'profile_build'):
        build = data('host_'+label)
        require(build['passed'] and build['originals_unchanged'], 'Host build: '+label)
        if args.live:
            command = build['commands'][-1]
            binary = command[command.index('-o')+1]
            require(sha(binary) == build['binary_sha256'], 'Host binary: '+label)

    builds, build_results = {}, {}
    shared_sources = data('build_f7')['compiled_source_identity']
    require(len(shared_sources) == 112, 'Compiled identity count')
    for label in ('f5', 'f6', 'f7', 'production'):
        build = data('build_'+label)
        builds[label] = build
        identities = build['compiled_source_identity']
        require(identities == shared_sources, 'Compiled source set differs: '+label)
        for name, wanted in EXPECTED.items():
            require(identities['phase567/cpu/'+name] == wanted, 'Build selected source: '+label)
        require('phase567/cpu/er_native_object_heads.inc' not in identities, 'Head selector included: '+label)
        for key in ('resource_inputs', 'stage567_resource_inputs', 'memory_admission', 'iso_capacity_verified', 'cdda_payloads_verified'):
            require(build[key]['passed'], 'Build admission: '+label+'/'+key)
        require(build['disc_payloads_verified']['PROGRAM.BIN'] == PROGRAM_SHA, 'ROM v3 identity')
        require(build['iso_capacity_verified']['maximum_records'] <= build['fs_capacity'] == 64, 'ISO record capacity')
        require(all(x > 0 for x in build['memory_admission']['remaining_middle_auxiliary']), 'Linked WRAM margin')
        if args.live:
            for name, item in build['artifacts'].items():
                p = original('build_'+label).parent/name
                require((p.stat().st_size, sha(p)) == (item['bytes'], item['sha256']), 'Build artifact: '+label+'/'+name)
        build_results[label] = {
            'receipt_sha256': records['build_'+label]['sha256'],
            'artifacts': build['artifacts'], 'memory_admission': build['memory_admission'],
            'source_identity_count': len(identities), 'selected_sources_match': True,
            'resource_memory_iso_cdda_gates': True,
            'maximum_iso_records': build['iso_capacity_verified']['maximum_records'],
            'diagnostic_initialization': build['diagnostic_initialization'] is not None,
            'bench_payload_present': 'BENCH.BIN' in build['disc_payloads_verified'],
        }
    if args.live:
        for rel, wanted in shared_sources.items():
            require(sha(source/rel) == wanted, 'Compiled source currently changed: '+rel)
    require(builds['f7']['artifacts']['game.elf']['sha256'] == F7_ELF_SHA, 'Selected F7 ELF')
    require(builds['production']['diagnostic_initialization'] is None, 'Production diagnostic initialization')
    require('BENCH.BIN' not in builds['production']['disc_payloads_verified'], 'Production benchmark payload')

    spec = importlib.util.spec_from_file_location('closure_native_comparator', path('native_comparator'))
    comparator = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(comparator)
    semantic = ('checkpoint', 'measurement', 'completed_jobs', 'terminal_tick', 'terminal_displayed_tick',
                'phase', 'input_hash', 'cpu_state', 'board_state', 'cpu_cache_mode_active')
    comparisons = {}
    live_native_inputs = {}
    for label in ('f5', 'f6', 'f7'):
        comparison = data('comparison_'+label)
        candidate = data(label+'_candidate_benchmark_summary.json')
        control = data(label+'_control_benchmark_summary.json')
        require(all(candidate[k] == control[k] for k in semantic), 'Paired final CPU/Board/input fields: '+label)
        require(candidate['final_erb']['sha256'] == control['final_erb']['sha256'] == comparison['final_erb_sha256'], 'Paired ERB hash: '+label)
        for prefix, summary in [('candidate', candidate), ('control', control)]:
            require(summary['passed'] and summary['cpu_cache_mode_active'] == 'Full', 'Native summary gate')
            require(summary['completed_jobs'] == summary['timing']['presented_states'] == 600, '600 presented states')
            require(summary['measurement']['warmup_jobs'] == 40, '40 warmup states')
            for key in ('cache_drops', 'omitted_states', 'emulated_memory_writes', 'state_loads', 'controller_gameplay_presses'):
                require(not summary[key], 'Native invalid condition: '+key)
            require(summary['quit_acknowledged'] and not summary['timing']['logic_frt_invalid'], 'Native timing/quit')
            command = data(label+'_'+prefix+'_native/command.json')
            require(command['input_sha256'] == summary['input_sha256'], 'Native command input identity')
            controller = data(label+'_'+prefix+'_controller_result.json')
            require(controller['passed'] and controller['inputs_unchanged'] and controller['input_sha256'] == summary['input_sha256'], 'Native controller identity')
            live_native_inputs.update(summary['input_sha256'])
        for artifact in ('game.elf', 'game.bin', 'game.cue'):
            p = str(original('build_'+label).parent/artifact)
            require(candidate['input_sha256'][p] == builds[label]['artifacts'][artifact]['sha256'], 'Native input/build link')
        cdir = path(label+'_control_benchmark_summary.json').parent
        ndir = path(label+'_candidate_benchmark_summary.json').parent
        require(comparator.native_environment(control, cdir) == comparator.native_environment(candidate, ndir), 'Native runtime/BIOS/observer/options')
        cm = data(label+'_control_benchmark_manifest.json')
        nm = data(label+'_candidate_benchmark_manifest.json')
        require(all(cm[k] == nm[k] for k in ('bench_bin_sha256', 'main_diagnostic_sha256', 'diagnostic_renderer_sha256')), 'Diagnostic paired source identity')
        require(comparison['candidate_logic_ms'] == candidate['timing']['logic_mean_ms'], 'Candidate timing receipt')
        require(comparison['control_logic_ms'] == control['timing']['logic_mean_ms'], 'Control timing receipt')
        require(comparison['passed'] and comparison['exact_final_cpu_board_inputs_match'] and comparison['same_diagnostic_sources'] and comparison['same_runtime_and_bios'] and comparison['same_native_observer_and_configuration'], 'Native comparator result')
        if args.live:
            require(comparator.compare(comparison['control'], comparison['candidate']) == comparison, 'Recomputed native comparator: '+label)
        comparisons[label] = comparison

    cold = data('cold_controller_result.json')
    cold_plan = data('cold_plan.json')
    require(cold['passed'] and cold['inputs_unchanged'] and cold['backend_exit_code'] == 0 and cold['quit_acknowledged'], 'Cold controller gate')
    for key in ('diagnostic_initialization', 'emulated_memory_writes', 'state_bytes_modified', 'state_loads', 'physical_saturn_tested'):
        require(cold[key] is False, 'Cold scope: '+key)
    require(cold['input_sha256'] == cold_plan['input_sha256'] == data('cold_native/command.json')['input_sha256'], 'Cold input receipt linkage')
    require(cold['cpu_cache_mode_active'] == 'Full', 'Cold cache mode')
    terminal = cold['protocol']['bounded_terminal']
    require(terminal['application_state_valid'] and terminal['game_phase'] == 1 and terminal['board_ticks'] == 305, 'Cold terminal F1/tick305')
    require(terminal['screen_name'] == 'play' and terminal['code_loaded'], 'Cold terminal gameplay')
    require(cold['protocol']['observed_stages'] == [1], 'Cold limited stage coverage')
    for artifact in ('game.elf', 'game.bin', 'game.cue'):
        p = str(original('build_production').parent/artifact)
        require(cold['input_sha256'][p] == builds['production']['artifacts'][artifact]['sha256'], 'Cold ordinary artifact link')
    live_native_inputs.update(cold['input_sha256'])
    if args.live:
        for p, wanted in live_native_inputs.items():
            require(sha(p) == wanted, 'Native actual input identity: '+p)

    receipt = {
        'format': 'independent-review-selected-v3-closure-v1', 'passed': True,
        'mode': 'archived-evidence-plus-read-only-original-hashes' if args.live else 'archived-text-evidence-only',
        'selected_sources': EXPECTED, 'head_selector_absent': True,
        'historical_final_selected_sha256': FINAL_SELECTED_SHA,
        'historical_manifest_sha256': index['prior_manifest_sha256'],
        'historical_files_preserved': len(prior['files']), 'archived_input_files_verified': len(records),
        'static_composition': {k: static_result[k] for k in static_keys},
        'static_checker_historical_pending_list_superseded_only_by_this_closure': True,
        'host_gates': {'original_tests': 193, 'modules': 42, 'logs_verified': 42,
                       'source_freeze_entries': 308, 'contracts': contract_counts,
                       'object_admissions': admissions, 'disabled_replay_states': 1920,
                       'disabled_replay_differences': 0, 'disabled_native_groups': 0,
                       'profile_states': 1920, 'profile_counters_identical_to_v1': True},
        'builds': build_results, 'native_comparisons': comparisons,
        'cold_start': {'passed': True, 'ordinary_build_artifacts_match': True,
                       'game_phase': terminal['game_phase'], 'board_ticks': terminal['board_ticks'],
                       'displayed_tick': terminal['displayed_tick'], 'screen': terminal['screen_name'],
                       'ordinary_controller_events': len(cold['protocol']['events']),
                       'observed_stages': cold['protocol']['observed_stages'],
                       'state_loads': False, 'emulated_memory_writes': False,
                       'diagnostic_initialization': False, 'restart_verified': cold['protocol']['restart_verified']},
        'live_checks': {'performed': args.live, 'build_artifacts': 20 if args.live else 0,
                        'compiled_source_files': 112 if args.live else 0,
                        'frozen_test_source_files': 308 if args.live else 0,
                        'native_input_files': len(live_native_inputs) if args.live else 0,
                        'native_comparators_recomputed_with_real_erb_bytes': 3 if args.live else 0,
                        'contract_binary_hashes': 10 if args.live else 0,
                        'host_disabled_and_profile_binary_hashes': 2 if args.live else 0},
        'pending_from_final_selected_closed': ['selected F5/F6 and ordinary builds',
                                             'F5/F6 paired native gates',
                                             'final 193-test suite and 7+3 contract configurations'],
        'emulator_or_fuzz_run_by_closure': False, 'physical_saturn_tested': False,
        'limits': ['Native F5/F6/F7 measurements are separate bounded 600-state windows after 40 warmup states.',
                   'FRT/VBlank evidence is from emulated Saturn, not host timing or physical Saturn.',
                   'Diagnostic initialization does not establish ordinary full-game continuity.',
                   'Ordinary cold boot stops in F1 at board tick305; restart and later phases are not covered.',
                   'ERB final equality covers architectural CPU/Board/input export, not all SH2/SCSP/raster state.',
                   'No repeated-run confidence interval or whole-phase average is claimed.'],
    }
    if args.output:
        args.output.write_text(json.dumps(receipt, indent=2)+'\n')
    print(json.dumps({'passed': True, 'mode': receipt['mode'], 'historical_files_preserved': len(prior['files']),
                      'archived_inputs': len(records), 'live_checks': receipt['live_checks'],
                      'output': str(args.output) if args.output else None}, indent=2))


if __name__ == '__main__':
    main()
