#!/usr/bin/env python3
"""Run only the accepted six-form direct and original-oracle fixtures.

python3 prove_local_forms.py --source ORIGINAL_R06 --output NEW_DIRECTORY
No emulator, ROM, checkpoint, product mutation or integration variant is used.
"""
import argparse
import hashlib
import json
import re
import shutil
import subprocess
from pathlib import Path
from generate_local import generate

PACKAGE = Path(__file__).resolve().parent
PACKAGE_PINS = {
    'generate_local.py': '2e089e4d63ee90890c716730f1671a2c6dfb938154b9065b173cf5a62e1fe866',
    'local_forms.py': '0e66ea3dad78d1513c7e9dd85a24f4e23fd1b82dcc0fa1f21438e819a3c97319',
    'direct_fixture.c': 'd44663332120c526d10d96b654ec530d7eff7d548e2ec0710d34f9a8ac1c3dbe',
    'original_inputs_sha256.json': '7d1450c3a254c59b45921ba5cd42f7444b6de51e70020926c0967b8f46b255d6',
}
SELECTED = {
    'er_local_fast.inc': '475359572b3803d99eb4a5b032d48aa3c1d09dd414fecc6d6ed392bac7ef2c2b',
    'er_local_forms.inc': '9de87e8716123b96435d1d5fce4d4b1a2721d5ea50b1eff9530f16daa7e06eb0',
}


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def dump(path, value):
    Path(path).write_text(json.dumps(value, indent=2) + '\n')


def check_inputs(source):
    for name, expected in PACKAGE_PINS.items():
        if sha(PACKAGE / name) != expected:
            raise ValueError('Accepted proof-package pin mismatch: ' + name)
    pins = json.loads((PACKAGE / 'original_inputs_sha256.json').read_text())
    for relative, expected in pins.items():
        if sha(source / relative) != expected:
            raise ValueError('Original R06 input pin mismatch: ' + relative)
    return pins


def replace_once(text, old, new):
    if text.count(old) != 1:
        raise ValueError('Expected one original fixture anchor: ' + old)
    return text.replace(old, new, 1)


def include_paths(text, board, fast):
    pairs = (('../../project/logic/board.c', str(board), 1),
             ('../../project/logic/fast_cpu.inc', str(fast), 2))
    result = text
    for old, new, count in pairs:
        assert result.count(old) == count
        result = result.replace(old, new)
    inverse = result
    for old, new, count in reversed(pairs):
        assert inverse.count(new) == count
        inverse = inverse.replace(new, old)
    assert inverse == text
    return result


def compile_and_run(source, output, c_path, arguments, compiler, pins):
    logic = source / 'project/logic'
    core = [source / relative for relative in sorted(pins)
            if relative.startswith('project/logic/core/src/m68k/') and relative.endswith('.c')]
    command = [compiler, '-O2', '-std=gnu99', '-DER_TRANSLATE', '-I' + str(output),
               '-I' + str(logic), '-I' + str(logic / 'core/include'), str(c_path),
               *(str(path) for path in core), '-o', str(output / 'test')]
    with (output / 'compile.log').open('wb') as log:
        build = subprocess.run(command, stdout=log, stderr=subprocess.STDOUT)
    receipt = {'compile_command': command, 'compile_returncode': build.returncode}
    dump(output / 'receipt.json', receipt)
    if build.returncode:
        raise RuntimeError('Compilation failed: ' + str(output / 'compile.log'))
    run_command = [str(output / 'test'), *arguments]
    result = subprocess.run(run_command, capture_output=True)
    (output / 'stdout.log').write_bytes(result.stdout)
    (output / 'stderr.log').write_bytes(result.stderr)
    receipt.update(command=run_command, returncode=result.returncode,
                   binary_sha256=sha(output / 'test'), result=json.loads(result.stdout))
    dump(output / 'receipt.json', receipt)
    if result.returncode or not receipt['result']['passed']:
        raise RuntimeError('Fixture failed: ' + str(output / 'receipt.json'))
    return receipt


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--source', type=Path, required=True)
    parser.add_argument('--output', type=Path, required=True)
    parser.add_argument('--cc', default='cc')
    args = parser.parse_args()
    source, output = args.source.resolve(), args.output.resolve()
    pins = check_inputs(source)
    expected = json.loads((PACKAGE / 'expected_results.json').read_text())
    output.mkdir(parents=True, exist_ok=False)
    generated = output / 'generated'
    manifest = generate(source, generated, layout='inline', address_layout='physical')
    assert manifest['original_inverse_exact']
    for name, value in SELECTED.items():
        assert sha(generated / name) == value
    fixture = (source / 'tests/cpu/fast_cpu_differential.c').read_text()
    original_fast = (source / 'project/logic/fast_cpu.inc').read_text()
    direct_dir = output / 'direct'
    direct_dir.mkdir()
    start = original_fast.index('static __attribute__((always_inline)) inline int er09_instruction(')
    end = original_fast.index('/* Exposed inside this translation unit for the independent single-step', start)
    body = original_fast[start:end]
    oracle = replace_once(body, 'int er09_instruction(', 'int er_local_original_instruction(')
    assert replace_once(oracle, 'int er_local_original_instruction(', 'int er09_instruction(') == body
    (direct_dir / 'original_primitive.inc').write_text(oracle)
    board = replace_once((source / 'project/logic/board.c').read_text(),
                         '#include "fast_cpu.inc"', '#include "' + str(generated / 'er_local_fast.inc') + '"')
    (direct_dir / 'board.c').write_text(board)
    direct_fixture = include_paths(fixture, direct_dir / 'board.c', generated / 'er_local_fast.inc')
    direct_fixture = replace_once(direct_fixture, ' address&=0xffffffu;',
                                  ' unsigned raw_address=address;address&=0xffffffu;')
    direct_fixture = replace_once(direct_fixture, '(Access){write,width,address,value}',
                                  '(Access){write,width,raw_address,value}')
    (direct_dir / 'original_fixture.inc').write_text(direct_fixture)
    shutil.copyfile(PACKAGE / 'direct_fixture.c', direct_dir / 'direct.c')
    assert sha(direct_dir / 'direct.c') == PACKAGE_PINS['direct_fixture.c']
    direct = compile_and_run(source, direct_dir, direct_dir / 'direct.c', [], args.cc, pins)
    assert direct['result'] == expected['direct']
    hit_match = re.search(r'local_hit_counts ([\d ]+)', (direct_dir / 'stderr.log').read_text())
    assert hit_match
    hits = [int(value) for value in hit_match[1].split()]
    assert hits == expected['local_route_hit_counts']

    broad_dir = output / 'original_oracle'
    broad_dir.mkdir()
    broad_fixture = include_paths(fixture, generated / 'er_local_board.inc', generated / 'er_local_fast.inc')
    (broad_dir / 'original_differential.c').write_text(broad_fixture)
    broad = compile_and_run(source, broad_dir, broad_dir / 'original_differential.c', ['--full'], args.cc, pins)
    assert broad['result'] == expected['original_oracle']
    assert check_inputs(source) == pins
    artifact_hashes = {str(path.relative_to(output)): {'bytes': path.stat().st_size, 'sha256': sha(path)}
                       for path in sorted(output.rglob('*')) if path.is_file()}
    receipt = {
        'format': 'r06-portable-local-form-proof-v1', 'passed': True,
        'base_commit': '9d0293255f759e2ef538429827c405714d16f093',
        'source': str(source), 'output': str(output), 'source_pins': pins,
        'selected_sources_sha256': SELECTED,
        'direct': direct['result'], 'local_route_hit_counts': hits,
        'original_oracle': broad['result'],
        'direct_fixture_byte_identical': True,
        'oracle_fixture_body_unchanged': True,
        'original_primitive_inverse_exact': True,
        'original_sources_changed': False, 'native_or_emulator_execution': False,
        'additional_cases_or_implementation_variants': False,
        'package_sources_sha256': {path.name: sha(path) for path in sorted(PACKAGE.iterdir()) if path.is_file()},
        'artifacts': artifact_hashes,
        'scope': 'Accepted inline/physical six-form primitive only. Final integrated replay and exact-membership proofs are separate.',
    }
    dump(output / 'verification.json', receipt)
    print(json.dumps({'passed': True, 'direct_cases': direct['result']['cases'],
                      'oracle_cases': broad['result']['cases'], 'local_route_hit_counts': hits,
                      'selected_sources_sha256': SELECTED,
                      'verification_sha256': sha(output / 'verification.json')}), flush=True)


if __name__ == '__main__':
    main()
