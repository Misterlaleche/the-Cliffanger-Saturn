#!/usr/bin/env python3
"""Check both native helpers through the real dispatcher on an isolated snapshot.

The installed-executor and R07 object probes remain pinned. Only the R07 main
identifier is renamed in a generated include; every existing assertion stays.
Only --output is written. This tool does not emulate or run the 193-test suite.
"""
import argparse
import hashlib
import json
from pathlib import Path
import resource
import shutil
import subprocess

HERE = Path(__file__).resolve().parent
ORIGINAL_SHA = 'c26b9f6c55ca591a6a9027c5cc456cc2bc0be48db76d376bb8fe70293774050f'
R07_OBJECT_SHA = '017dabcd71d42872e84b28b55f91524bc76828d08fa764aa6823b5b7226cbaf9'
ROM_SHA = '899cda0a02f78a2adca384162d868a86c0523e904f99f68b64bcdab308538ffe'
FIXTURES = {
    'object': (0x6090a, 0x6092c, 'db652127d91e74e93ecaee407c8e29f657d832b5e689647799889365d96ec820'),
    'geometry': (0x2a1c, 0x2a2c, '22c81a405270954a5d3fb8cf7305ac131f8e278bf3ae029a868bc77ed1e860ef'),
}


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def require(ok, message):
    if not ok:
        raise ValueError(message)


def inventory(source):
    paths = [source / 'project/cd/PROGRAM.BIN']
    for relative in ('phase567/cpu', 'project/logic'):
        paths.extend(p for p in (source / relative).rglob('*')
                     if p.is_file() and p.suffix in ('.c', '.h', '.inc'))
    return {str(p.relative_to(source)): sha(p) for p in sorted(set(paths))}


def prevent_core_dump():
    resource.setrlimit(resource.RLIMIT_CORE, (0, 0))


def expected_records(name):
    private = name != 'default'
    active = name == 'trusted'
    cases, admissions = (8 if private else 5), (2 if active else 0)
    pending = 16 if private else 10
    return [
        {'cases': 23 if private else 12, 'custom_callback_contract': True},
        {'object_cases': cases, 'object_admissions': admissions,
         'object_group_id': 0x6090a if active else 0, 'object_fallbacks': cases - admissions,
         'callback_priority_cases': 21, 'pending_cases': pending,
         'raw_cpu_board_reference': True, 'original_contract_expectations_unchanged': True},
        {'native_regions_contract': True, 'object_front_cases': cases,
         'geometry_front_cases': cases, 'object_front_admissions': admissions,
         'geometry_front_admissions': admissions, 'object_front_fallbacks': cases - admissions,
         'geometry_front_fallbacks': cases - admissions, 'readiness_priority_cases': 28,
         'actual_core_hook_cases': 2, 'callback_priority_cases': 21,
         'pending_priority_cases': pending, 'raw_cpu_board_reference': True,
         'unauthorized_admissions': 0, 'original_and_r07_expectations_unchanged': True},
    ]


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--source', type=Path, required=True)
    p.add_argument('--output', type=Path, required=True)
    p.add_argument('--original-probe', type=Path, required=True)
    p.add_argument('--r07-object-probe', type=Path, required=True)
    p.add_argument('--expect-red-geometry', action='store_true',
                   help='Require only trusted geometry activation to fail for an explicit non-admitting source stub')
    a = p.parse_args()
    source, output, original, r07 = (getattr(a, k).resolve() for k in
                                    ('source', 'output', 'original_probe', 'r07_object_probe'))
    require(not output.is_relative_to(source), 'Output must remain outside source')
    require(sha(original) == ORIGINAL_SHA, 'Original probe expectations changed')
    require(sha(r07) == R07_OBJECT_SHA, 'R07 object probe expectations changed')
    for name, token in [('er_native_objects.inc', 'ER_NATIVE_OBJECT_GROUP'),
                        ('er_native_geometry.inc', 'ER_NATIVE_GEOMETRY_GROUP')]:
        header = source / 'phase567/cpu' / name
        require(header.is_file() and token in header.read_text(), 'Integrated helper/hook missing: ' + name)
    rom = source / 'project/cd/PROGRAM.BIN'
    data = rom.read_bytes()
    require(sha(rom) == ROM_SHA, 'Original PROGRAM.BIN differs')
    for name, (start, end, expected) in FIXTURES.items():
        require(hashlib.sha256(data[start:end]).hexdigest() == expected, name + ' fixture bytes differ')
    before = inventory(source)
    external_inputs = {str(path): sha(path) for path in
                       (original, r07, HERE / 'native_regions_contract_probe.c', Path(__file__).resolve())}
    output.mkdir(parents=True, exist_ok=False)
    snapshot = output / 'source'
    (snapshot / 'phase567').mkdir(parents=True)
    shutil.copytree(source / 'phase567/cpu', snapshot / 'phase567/cpu',
                    ignore=shutil.ignore_patterns('__pycache__'))
    (snapshot / 'project').symlink_to(source / 'project', target_is_directory=True)
    original_copy = output / 'original_contract_probe.c'
    r07_copy = output / 'r07_object_contract_probe.c'
    entry = output / 'r07_object_contract_entry.inc'
    probe = output / 'native_regions_contract_probe.c'
    shutil.copy2(original, original_copy)
    shutil.copy2(r07, r07_copy)
    shutil.copy2(HERE / 'native_regions_contract_probe.c', probe)
    r07_text = r07_copy.read_text()
    old, new = 'int main(void)\n{', 'int er_r07_object_contract_main(void)\n{'
    require(r07_text.count(old) == 1, 'R07 entry rename anchor differs')
    renamed = r07_text.replace(old, new)
    require(renamed.replace(new, old) == r07_text, 'Only the main identifier may change')
    entry.write_text(renamed)
    for path in (snapshot / 'phase567/cpu').rglob('*'):
        if path.is_file() and path.suffix in ('.c', '.h', '.inc'):
            require(sha(path) == before[str(path.relative_to(snapshot))], 'Source changed during snapshot')
    logic = source / 'project/logic'
    core = sorted((logic / 'core/src/m68k').glob('*.c'))
    common = ['cc', '-O1', '-DER_TRANSLATE', '-DER13_OVERLAY_HOST_TEST',
              '-I' + str(logic), '-I' + str(logic / 'core/include'),
              '-I' + str(snapshot / 'phase567/cpu'),
              '-DER_OBJECT_ORIGINAL_PROBE="' + str(original_copy) + '"',
              '-DER_R07_OBJECT_PROBE_ENTRY="' + str(entry) + '"']
    configurations = [
        ('default', []),
        ('trusted', ['-DER_SCALE_RESIDENT_KERNELS', '-DER_TEST_TRUSTED_API']),
        ('disabled', ['-DER_SCALE_RESIDENT_KERNELS', '-DER_TEST_TRUSTED_API', '-DER567_DISABLE_CPU']),
    ]
    records = []
    for name, flags in configurations:
        binary = output / name
        command = [*common, *flags, str(probe), *map(str, core), '-o', str(binary)]
        compiled = subprocess.run(command, text=True, capture_output=True, cwd=output)
        (output / (name + '.compile.log')).write_text(compiled.stdout + compiled.stderr)
        record = {'name': name, 'compile_command': command, 'compile_exit': compiled.returncode,
                  'expected_stdout_records': expected_records(name)}
        if compiled.returncode == 0:
            result = subprocess.run([str(binary)], text=True, capture_output=True,
                                    cwd=output, preexec_fn=prevent_core_dump)
            (output / (name + '.run.log')).write_text(result.stdout + result.stderr)
            try:
                observed = [json.loads(line) for line in result.stdout.splitlines() if line.strip()]
            except json.JSONDecodeError:
                observed = None
            record.update(run_command=[str(binary)], run_exit=result.returncode,
                          stdout=result.stdout, stderr=result.stderr,
                          observed_stdout_records=observed,
                          pinned_stdout_records_match=observed == expected_records(name),
                          binary_sha256=sha(binary))
        records.append(record)
        print(json.dumps({k: record.get(k) for k in
                          ('name', 'compile_exit', 'run_exit', 'pinned_stdout_records_match')}), flush=True)
    unchanged = before == inventory(source) and all(sha(Path(path)) == h for path, h in external_inputs.items())
    passed = unchanged and all(r.get('run_exit') == 0 and r.get('pinned_stdout_records_match') for r in records)
    by_name = {r['name']: r for r in records}
    expected_red = (unchanged and a.expect_red_geometry and
                    all(by_name[n].get('run_exit') == 0 and by_name[n].get('pinned_stdout_records_match') for n in ('default', 'disabled')) and
                    by_name['trusted'].get('compile_exit') == 0 and by_name['trusted'].get('run_exit', 0) != 0 and
                    'geometry admission contract: publication=1 groups=0 expected=1' in by_name['trusted'].get('stderr', ''))
    receipt = {
        'format': 'cliffanger-r08-native-regions-contract-v1', 'passed': passed,
        'source': str(source), 'snapshot': str(snapshot), 'source_inputs_sha256': before,
        'external_input_sha256': external_inputs, 'source_inputs_unchanged': unchanged,
        'original_probe_sha256': sha(original_copy), 'r07_object_probe_sha256': sha(r07_copy),
        'original_and_r07_expectations_unchanged': sha(original_copy) == ORIGINAL_SHA and sha(r07_copy) == R07_OBJECT_SHA,
        'generated_entry_sha256': sha(entry), 'generated_entry_only_main_identifier_renamed': entry.read_text().replace(new, old) == r07_copy.read_text(),
        'new_probe_sha256': sha(probe), 'fixture_pins': FIXTURES,
        'expected_red_geometry_requested': a.expect_red_geometry,
        'expected_red_only_trusted_geometry_activation_verified': bool(expected_red),
        'records': records,
        'scope': 'Both real helpers through er_fast/er567_frozen_fast/er34_overlay_run/er09_run. Private/public publication, callback and stream priority, readiness IRQ/hooks, actual core instruction hook, and raw CPU/Board reference. No native timing or final adoption claim.',
    }
    (output / 'receipt.json').write_text(json.dumps(receipt, indent=2) + '\n')
    print(json.dumps({'passed': passed, 'expected_red_geometry_verified': bool(expected_red)}), flush=True)
    raise SystemExit(0 if (expected_red if a.expect_red_geometry else passed) else 1)


if __name__ == '__main__':
    main()
