#!/usr/bin/env python3
"""Read-only final R08 documentation/receipt review. No builds or replays."""
import hashlib
import json
import math
from pathlib import Path
import re

HERE = Path(__file__).resolve().parent
ROOT = Path('/workspace/scratch/8193d2d3004a/repository')
EVIDENCE = ROOT / 'evidence/native_geometry'
DOCS = ['README_NATIVE_GEOMETRY.md', 'README.md',
        'verification_tools/native_geometry/README.md',
        'evidence/native_geometry/COST_ATTRIBUTION.md',
        'evidence/native_geometry/native_windows.json',
        'evidence/native_geometry/experiments.json']
observed = {}


def blob(p):
    b = p.read_bytes()
    observed[str(p)] = hashlib.sha256(b).hexdigest()
    return b


def read(p):
    return json.loads(blob(p))


def same(a, b):
    assert math.isclose(a, b, rel_tol=1e-12, abs_tol=1e-10), (a, b)


def main():
    docs = {name: blob(ROOT / name).decode() for name in DOCS}
    links = []
    for name, text in docs.items():
        if not name.endswith('.md'):
            continue
        for href in re.findall(r'(?<!!)\[[^\]]*\]\(([^)]+)\)', text):
            target = href.split()[0].split('#', 1)[0]
            if not target or '://' in target or target.startswith(('mailto:', 'sandbox:')):
                continue
            pending = target.endswith('adoption.json')
            exists = (ROOT / name).parent.joinpath(target).exists()
            assert exists or pending, (name, href)
            links.append({'document': name, 'href': href, 'exists': exists,
                          'excluded_as_in_progress': pending})

    windows = read(EVIDENCE / 'native_windows.json')
    assert windows['passed'] and windows['selected_variant'] == 'geometry_v1_only'
    numbers = []
    for row in windows['phases']:
        summaries = {}
        for control, field in [('control_r07', 'r07_comparison'), ('control_808d', 'global_comparison')]:
            c = read(EVIDENCE / row[field])
            assert c['passed'] and c['completed_jobs'] == 600 and c['warmup_jobs'] == 40
            for key in ('exact_final_cpu_board_inputs_match', 'same_diagnostic_sources',
                        'same_runtime_and_bios', 'same_native_observer_and_configuration'):
                assert c[key]
            same(row['logic_mean_ms'][control], c['control_logic_ms'])
            same(row['logic_mean_ms']['selected_r08'], c['candidate_logic_ms'])
            same(row['new_presented_states_per_second'][control], c['control_presented_per_second'])
            same(row['new_presented_states_per_second']['selected_r08'], c['candidate_presented_per_second'])
            suffix = 'r07' if control.endswith('r07') else '808d'
            same(row['logic_reduction_percent_vs_' + suffix], c['logic_reduction_percent'])
            same(row['cadence_increase_percent_vs_' + suffix], c['presentation_increase_percent'])
            same(c['logic_reduction_percent'], 100 * (1 - c['candidate_logic_ms'] / c['control_logic_ms']))
            assert c['final_erb_sha256'] == row['final_erb_sha256']
        native = read(EVIDENCE / row['native_receipt'])
        assert native['passed'] and native['completed_jobs'] == 600
        same(native['timing']['logic_mean_ms'], row['logic_mean_ms']['selected_r08'])
        same(native['timing']['presented_states_per_emulated_second'], row['new_presented_states_per_second']['selected_r08'])
        assert native['final_erb']['sha256'] == row['final_erb_sha256']
        numbers.append({'phase': row['phase'], 'logic_ms': row['logic_mean_ms'],
                        'states_per_second': row['new_presented_states_per_second']})
    experiments = read(EVIDENCE / 'experiments.json')
    variants = {}
    for experiment in experiments['experiments']:
        variants[experiment['variant']] = experiment
        for row in experiment['measurements']:
            c = read(EVIDENCE / row['comparison'])
            for key in ('candidate_logic_ms', 'candidate_presented_per_second', 'logic_reduction_percent', 'presentation_increase_percent'):
                same(row[key], c[key])
            assert row['passed'] and c['passed'] and row['final_erb_sha256'] == c['final_erb_sha256']
    assert [x['phase'] for x in variants['special_objects_v1']['measurements']] == [7]
    assert variants['combined_v1']['decision'] == 'not_selected'
    selected = {r['phase']: r['candidate_logic_ms'] for r in variants['geometry_v1_only']['measurements']}
    combined_delta = {r['phase']: r['candidate_logic_ms'] - selected[r['phase']] for r in variants['combined_v1']['measurements']}
    same(combined_delta[5], 0.5066666666666677)
    same(combined_delta[6], 0.34)
    same(combined_delta[7], -0.19166666666667)
    for key in ('f6_retry',):
        assert (EVIDENCE / windows[key]).is_file()
    retry_f6 = read(EVIDENCE / windows['f6_retry'])
    assert retry_f6['passed'] and not retry_f6['failed_attempt_used_for_performance']
    assert all(retry_f6['unchanged_fields'].values())
    for attempt in experiments['invalid_attempts']:
        assert (EVIDENCE / attempt['path']).is_dir() and (EVIDENCE / attempt['replacement']).is_dir()
    assert (EVIDENCE / experiments['r07_repeat']).is_file()

    f5 = {}
    for variant in ('r07', 'geometry_only_v1', 'special_objects_v1', 'combined_v1'):
        f5[variant] = read(EVIDENCE / 'post_profile' / variant / 'results/f5/profile.post_counts.json')
    assert all(value == f5['r07'] for value in f5.values())
    assert f5['geometry_only_v1']['native_geometry_kernel_calls'] == f5['geometry_only_v1']['native_geometry_groups'] == 0
    work = {}
    for phase in (6, 7):
        base = read(EVIDENCE / f'post_profile/r07/results/f{phase}/profile.post_counts.json')
        selected_counts = read(EVIDENCE / f'post_profile/geometry_only_v1/results/f{phase}/profile.post_counts.json')
        for key in ('outer_dispatch_calls', 'generic_run_calls'):
            assert base[key] == selected_counts[key]
        work[phase] = {key: base[key] - selected_counts[key] for key in ('generic_instruction_calls', 'generic_extension_fetch_words', 'ea_resolution_calls')}
    assert list(work[6].values()) == [73881, 41725, 34108]
    assert list(work[7].values()) == [82997, 47736, 38581]

    initial_dir = EVIDENCE / 'original_tests/final/initial_suite'
    retry_dir = EVIDENCE / 'original_tests/final/retry_map'
    initial = read(initial_dir / 'summary.json')
    retry = read(retry_dir / 'receipt.json')
    reconciled = read(EVIDENCE / 'final_validation/RECONCILED_ORIGINAL_TESTS.json')
    assert not initial['passed'] and initial['executed_test_count'] == 193
    assert len(initial['modules']) == 42
    failed = [m for m in initial['modules'] if not m['passed']]
    assert len(failed) == 1 and failed[0]['module'] == 'tests/test_stage567_map_cpu.py'
    for module in initial['modules']:
        assert hashlib.sha256(blob(initial_dir / module['log'])).hexdigest() == module['log_sha256']
    failure_log = blob(initial_dir / failed[0]['log']).decode()
    assert 'Killed signal terminated program cc1' in failure_log and 'FAILED (errors=1)' in failure_log
    assert retry['passed'] and retry['tests'] == 2 and retry['source_identity_equal_to_original_suite']
    assert hashlib.sha256(blob(retry_dir / retry['log'])).hexdigest() == retry['log_sha256']
    assert reconciled['passed'] and reconciled['verified_unique_tests'] == 193
    assert reconciled['initial_suite_successful_tests'] == 192
    assert reconciled['total_reported_test_executions'] == 195
    assert reconciled['originals_and_expectations_unchanged'] and reconciled['source_unchanged']
    assert reconciled['retry_receipt_sha256'] == observed[str(retry_dir / 'receipt.json')]
    assert reconciled['initial_summary_sha256'] == observed[str(initial_dir / 'summary.json')]

    late = read(EVIDENCE / 'host/geometry_v1_only_windows/summary.json')
    early = read(EVIDENCE / 'host/geometry_v1_only_early/summary.json')
    intro = read(EVIDENCE / 'host/boot/geometry_v1_only/validation/validation.json')
    assert late['passed'] and late['states_compared'] == 1920 and late['different_states'] == 0
    assert early['passed'] and early['joined_frames_compared'] == 9160 and early['different_frames'] == 0
    assert intro['passed'] and intro['joined_frames_compared'] == 640 and intro['different_frames'] == 0
    final_validation = read(EVIDENCE / 'final_validation/FINAL_VALIDATION.json')
    assert final_validation['passed'] and [x['configurations'] for x in final_validation['contracts'].values()] == [7, 3, 3]
    assert final_validation['disabled_replay']['passed'] and final_validation['disabled_replay']['states'] == 1920
    assert final_validation['disabled_replay']['object_groups'] == final_validation['disabled_replay']['geometry_groups'] == 0

    cold = read(EVIDENCE / 'cold_start/controller_result.json')
    native_audit = read(EVIDENCE / 'review/native/NATIVE_AUDIT.json')
    failure_analysis = native_audit['excluded_failed_f6']['analysis']
    assert not failure_analysis['original_run_passed'] and not failure_analysis['performance_claim']
    assert sum(row['gzip_passed'] for row in failure_analysis['checks']) == 8
    assert [(row['name'], row['bytes']) for row in failure_analysis['checks'] if not row['gzip_passed']] == [('capture.pending', 155648)]
    last = native_audit['cold_start']['retained_decoded'][-1]
    assert cold['passed'] and cold['inputs_unchanged']
    assert not any(cold[k] for k in ('diagnostic_initialization', 'state_loads', 'state_bytes_modified', 'emulated_memory_writes'))
    assert (last['board_ticks'], last['displayed_tick'], last['working_logic']) == (359, 356, 1)
    assert last['snapshot_pointer'] == '0x60ef9b8' and last['snapshot']['valid'] == 1
    assert last['snapshot']['block_bytes'] == 27300 and last['snapshot']['auxiliary_bytes_after_payload'] == 22444
    memory = read(EVIDENCE / 'review/native/MEMORY_COMPARISON.json')['rows']
    assert memory['geometry_v1_only_ordinary']['physical_middle_bytes'] == 1728
    assert memory['geometry_v1_only_ordinary']['program_end'] == '0x60df940'
    assert memory['combined_v1_ordinary']['jo_work_shift_vs_r07'] == 16384
    build = read(EVIDENCE / 'review/native/geometry_readback/geometry_v1_only_ordinary/BUILD_AUDIT.json')
    assert build['passed'] and len(build['disc_resources']) == 60 and len(build['virtual_members']) == 39
    assert build['cdda_readback']['audio_tracks_verified'] == 12
    assert build['s2cpu']['bytes'] == 24496 and build['s2cpu']['identical_to_all_baselines_and_disc']

    assert all(hashlib.sha256(Path(p).read_bytes()).hexdigest() == h for p, h in observed.items()), 'input changed during review'
    result = {'format': 'r08-independent-documentation-review-v1', 'passed': True,
              'scope': 'Read-only review of the six requested documents, linked receipts and relative links. No compilation, replay or emulator.',
              'documents': {name: observed[str(ROOT / name)] for name in DOCS},
              'script_sha256': hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
              'inputs_sha256': observed, 'inputs_unchanged': True, 'links': links,
              'markdown_link_count': len(links), 'pending_adoption_links_excluded': sum(x['excluded_as_in_progress'] for x in links),
              'broken_finalized_links': [], 'windows_verified': numbers, 'combined_minus_selected_ms': combined_delta,
              'first_suite_without_error': 192, 'retry_tests': 2, 'reported_test_executions': 195, 'verified_unique_tests': 193,
              'r06_replay_states': 11720, 'f5_geometry_attempts': 0, 'f5_geometry_groups': 0,
              'cold_last_retained_tick': 359, 'cold_last_displayed_tick': 356,
              'cold_capture_is_asynchronous': True, 'adoption_and_final_package_not_reviewed': True,
              'findings': []}
    (HERE / 'receipt.json').write_text(json.dumps(result, indent=2) + '\n')
    print(json.dumps({k: result[k] for k in ('passed', 'markdown_link_count', 'pending_adoption_links_excluded',
                     'broken_finalized_links', 'verified_unique_tests', 'cold_last_retained_tick', 'cold_last_displayed_tick', 'findings')}, indent=2))


if __name__ == '__main__':
    main()
