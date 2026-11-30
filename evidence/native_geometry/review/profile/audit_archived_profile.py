#!/usr/bin/env python3
"""Read-only independent audit of the repository R08 work-profile package."""
import csv
import hashlib
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = Path('/workspace/scratch/8193d2d3004a/repository')
TOOLS = REPO / 'verification_tools/native_geometry/post_profile'
EVIDENCE = REPO / 'evidence/native_geometry/post_profile'


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def read(p):
    return json.loads(p.read_text())


def main():
    index = read(EVIDENCE / 'DELIVERY_INDEX.json')
    for row in index['entries']:
        p = REPO / row['repository_relative']
        assert p.stat().st_size == row['bytes'] and sha(p) == row['sha256'], str(p)
    assert len(index['entries']) == index['text_entries_count'] == 147
    for row in index['binary_artifacts']:
        # Binaries are excluded from the text tree. Verify their recorded
        # originals here; do not claim they reside in the git repository.
        p = Path(row['source'])
        assert p.stat().st_size == row['bytes'] and sha(p) == row['sha256'], str(p)
    for name, expected in read(EVIDENCE / 'FILES_SHA256.json').items():
        choices = [p for p in (TOOLS / name, EVIDENCE / name) if p.is_file()]
        assert len(choices) == 1 and sha(choices[0]) == expected, name

    pins_path = REPO / 'verification_tools/native_regions/profile/pins.json'
    pins = read(pins_path)
    assert sha(pins_path) == 'ef2f4be0d8ef6d15adfc6db5b81e828e0ac2c57ae887f3b76f34409da9ed8c2d'
    baseline_receipt_path = REPO / 'evidence/native_regions/post_profile/oracle/portable_control_receipt.json'
    baseline = read(baseline_receipt_path)
    binary = Path('/tmp/cliffanger_portable_profile_8193/baseline')
    assert sha(binary) == baseline['binary_sha256'] == index['portable_oracle_sha256']
    assert baseline['passed'] and baseline['originals_unchanged'] and baseline['trusted_install'] and not baseline['disabled']

    names = {'r07': 'variant_r07_calibration.json', 'geometry_only_v1': 'variant_geometry_only_v1.json',
             'special_objects_v1': 'variant_special_objects_v1.json', 'combined_v1': 'variant_combined_v1.json'}
    expected_objects = {'r07': '79b6', 'geometry_only_v1': '79b6', 'special_objects_v1': '9423', 'combined_v1': '9423'}
    expected_gate = {'r07': '28eb', 'geometry_only_v1': '6942', 'special_objects_v1': '28eb', 'combined_v1': '6942'}
    reports, variants = {}, {}
    for variant, name in names.items():
        manifest = read(TOOLS / name)
        bpath = EVIDENCE / variant / 'build/build_receipt.json'
        build = read(bpath)
        summary = read(EVIDENCE / variant / 'results/summary.json')
        assert build['variant'] == manifest and build['variant_manifest_sha256'] == sha(TOOLS / name)
        assert build['baseline_pins_sha256'] == manifest['baseline_pins_sha256'] == sha(pins_path)
        assert manifest['baseline_checkpoint_commit'] == pins['checkpoint_commit']
        assert build['passed'] and build['originals_unchanged']
        assert [r['returncode'] for r in build['completed_commands']] == [0, 0, 0]
        assert summary['passed'] and summary['inputs_unchanged']
        assert summary['build_receipt_sha256'] == sha(bpath)
        assert summary['runner_sha256'] == sha(TOOLS / 'run_post_profile.py')
        changes = manifest['source_changes']
        for rel, entry in changes.items():
            actual = TOOLS / 'variant_sources' / variant / rel
            assert sha(actual) == entry['sha256'], str(actual)
            assert build['variant_snapshot_sha256'][rel] == entry['sha256']
        assert changes['phase567/cpu/er_native_objects.inc']['sha256'].startswith(expected_objects[variant])
        assert changes['phase567/cpu/er_local_fast.inc']['sha256'].startswith(expected_gate[variant])
        geometry = 'phase567/cpu/er_native_geometry.inc' in changes
        assert geometry == (variant in ('geometry_only_v1', 'combined_v1'))
        if geometry:
            assert changes['phase567/cpu/er_native_geometry.inc']['sha256'] == '24924bfc390a50deb86096340d386028573e8e389af2c1b94110ff88489b406e'
            assert len(manifest['geometry_implemented_heads']) == len(set(manifest['geometry_implemented_heads'])) == 84
        else:
            assert not manifest['geometry_implemented_heads']
        # Every captured CPU file that was already a pinned baseline input
        # remains identical unless it is one of the explicit variant deltas.
        for rel, expected in build['variant_snapshot_sha256'].items():
            if rel not in changes and rel in pins['source_files']:
                assert expected == pins['source_files'][rel], (variant, rel)
        variants[variant] = {'manifest_sha256': sha(TOOLS / name), 'build_receipt_sha256': sha(bpath),
                             'profile_binary_sha256': build['binary_sha256'],
                             'source_sha256': {k: v['sha256'] for k, v in changes.items()}}
        states = 0
        for phase in (5, 6, 7):
            d = EVIDENCE / variant / 'results' / f'f{phase}'
            v = read(d / 'validation.json')
            c = read(d / 'profile.post_counts.json')
            expected = pins['phases'][str(phase)]
            assert v['passed'] and all(v['checks'].values()) and v['different_frames'] == 0
            assert v['joined_states'] == expected['end'] - expected['start'] == 640
            assert v['warmup_jobs'] == 40 and v['measured_jobs'] == 600
            assert v['schema'] == pins['schema'] and v['frame_bytes'] == 56744
            assert v['build_receipt_sha256'] == sha(bpath)
            assert v['baseline_receipt_sha256'] == sha(baseline_receipt_path)
            assert v['baseline_binary_sha256'] == sha(binary)
            assert v['profile_binary_sha256'] == build['binary_sha256']
            assert v['variant_manifest_sha256'] == sha(TOOLS / name)
            assert v['baseline_pins_sha256'] == sha(pins_path)
            for field in ('stream_sha256', 'measured_stream_sha256', 'final_erb_sha256', 'final_state_sha256'):
                assert v[field] == {'oracle': expected[field], 'profile': expected[field]}, (variant, phase, field)
            assert v['exit_codes'] == {'oracle': 0, 'profile': 0}
            assert v['counts'] == c
            assert c['measured_jobs'] == 600 and c['first_pre_step_tick'] == expected['start'] + 40
            assert c['end_pre_step_tick_exclusive'] == expected['end']
            for name_, digest in v['count_files_sha256'].items():
                assert sha(d / name_) == digest
            assert c['generic_instruction_calls'] == sum(c[f'generic_instruction_return_{n}'] for n in range(4))
            assert c['ea_resolution_calls'] == c['ea_resolution_success'] + c['ea_resolution_decline']
            assert c['native_kernel_calls'] == c['native_kernel_accepts'] + c['native_kernel_declines']
            assert c['native_geometry_kernel_calls'] == c['native_geometry_kernel_accepts'] + c['native_geometry_kernel_declines']
            assert c['native_geometry_data_events'] == c['native_geometry_data_read_requests'] + c['native_geometry_data_write_requests']
            assert c['native_geometry_data_invalid_kinds'] == 0
            for table_name, fields in [
                ('profile.native_pcs.tsv', {'calls': 'native_kernel_calls', 'declines': 'native_kernel_declines', 'accepts': 'native_kernel_accepts', 'groups': 'native_object_groups'}),
                ('profile.geometry_pcs.tsv', {'outer_calls': 'geometry_region_outer_dispatch_calls', 'generic_run_calls': 'geometry_region_generic_run_calls', 'generic_instructions': 'generic_instruction_geometry_region_calls', 'opcode_fetch_words': 'geometry_region_opcode_fetch_words', 'extension_fetch_words': 'geometry_region_extension_fetch_words', 'native_calls': 'native_geometry_kernel_calls', 'native_declines': 'native_geometry_kernel_declines', 'native_accepts': 'native_geometry_kernel_accepts', 'native_groups': 'native_geometry_groups'})]:
                with (d / table_name).open() as f:
                    rows = list(csv.DictReader(f, delimiter='\t'))
                for field, key in fields.items():
                    assert sum(int(row[field]) for row in rows) == c[key]
            assert bool(c['native_geometry_groups']) == (geometry and phase in (6, 7))
            reports[variant, phase] = v
            states += v['joined_states']
        assert states == 1920
        variants[variant]['archived_states_verified'] = states

    calibration = read(TOOLS / 'variant_r07_calibration.json')
    for path, expected in calibration['calibration_reference_files'].items():
        assert sha(Path(path)) == expected
    for phase in (5, 6, 7):
        old = read(REPO / f'evidence/native_regions/post_profile/final/results/f{phase}/profile.post_counts.json')
        new = reports['r07', phase]['counts']
        assert all(new[k] == value for k, value in old.items() if k != 'format')
        assert sha(EVIDENCE / f'r07/results/f{phase}/profile.native_pcs.tsv') == calibration['expected_object_pc_table_sha256'][str(phase)]
    for filename, variant in [('GEOMETRY_ONLY_V1_COMPARISON.json', 'geometry_only_v1'),
                              ('SPECIAL_OBJECTS_V1_COMPARISON.json', 'special_objects_v1')]:
        comparison = read(EVIDENCE / filename)
        assert comparison['passed']
        for row in comparison['phases']:
            phase = row['phase']
            assert row['validation_sha256']['candidate'] == sha(EVIDENCE / variant / f'results/f{phase}/validation.json')
            assert row['validation_sha256']['r07'] == sha(EVIDENCE / f'r07/results/f{phase}/validation.json')
            for key, delta in row['count_changes'].items():
                assert delta == {'r07': reports['r07', phase]['counts'][key],
                                 'candidate': reports[variant, phase]['counts'][key],
                                 'delta': reports[variant, phase]['counts'][key] - reports['r07', phase]['counts'][key]}
    for row in read(EVIDENCE / 'COMBINED_V1_COMPARISON.json')['phases']:
        phase = row['phase']
        assert row['passed'] and all(row['checks'].values())
        for key, variant in [('r07', 'r07'), ('geometry', 'geometry_only_v1'), ('special', 'special_objects_v1'), ('combined', 'combined_v1')]:
            assert row['validation_sha256'][key] == sha(EVIDENCE / variant / f'results/f{phase}/validation.json')
        for key, value in reports['r07', phase]['counts'].items():
            if type(value) is int:
                assert reports['combined_v1', phase]['counts'][key] == reports['geometry_only_v1', phase]['counts'][key] + reports['special_objects_v1', phase]['counts'][key] - value
        assert sha(EVIDENCE / f'combined_v1/results/f{phase}/profile.geometry_pcs.tsv') == sha(EVIDENCE / f'geometry_only_v1/results/f{phase}/profile.geometry_pcs.tsv')
        assert sha(EVIDENCE / f'combined_v1/results/f{phase}/profile.native_pcs.tsv') == sha(EVIDENCE / f'special_objects_v1/results/f{phase}/profile.native_pcs.tsv')
        assert reports['combined_v1', phase]['counts']['native_geometry_data_order_fnv1a64'] == reports['geometry_only_v1', phase]['counts']['native_geometry_data_order_fnv1a64']

    selected = {}
    for phase in (5, 6, 7):
        r, g = reports['r07', phase]['counts'], reports['geometry_only_v1', phase]['counts']
        selected[str(phase)] = {key: {'r07': value, 'geometry_only': g[key], 'delta': g[key] - value}
                               for key, value in r.items() if type(value) is int}
    result = {'format': 'r08-independent-archived-profile-review-v1', 'passed': True,
              'script_sha256': sha(Path(__file__)), 'delivery_index_sha256': sha(EVIDENCE / 'DELIVERY_INDEX.json'),
              'text_entries_verified': len(index['entries']), 'original_binary_artifacts_verified': len(index['binary_artifacts']),
              'baseline_pins_sha256': sha(pins_path), 'baseline_binary_sha256': sha(binary),
              'baseline_receipt_sha256': sha(baseline_receipt_path), 'variants': variants,
              'selected_geometry_work_deltas': selected,
              'scope': 'Archived identity, state-pin and counter arithmetic verification. Does not infer SH-2 time.'}
    (HERE / 'archived_receipt.json').write_text(json.dumps(result, indent=2) + '\n')
    print(json.dumps({'passed': True, 'variants': len(variants), 'archived_states_per_variant': 1920,
                      'text_entries': len(index['entries']), 'original_binary_artifacts': len(index['binary_artifacts']),
                      'calibration_matches_r07': True, 'composed_structural_deltas_verified': True}, indent=2))


if __name__ == '__main__':
    main()
