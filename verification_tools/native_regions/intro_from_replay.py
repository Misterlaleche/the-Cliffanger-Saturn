#!/usr/bin/env python3
"""Derive original intro inputs from a native-regions host build, then compare.

The original input recipe and complete-state comparator are imported unchanged.
Only their output location is set explicitly; no expected state is replaced.
"""
import argparse
import hashlib
import importlib.util
import json
from pathlib import Path
import shutil
import subprocess
import sys


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for key in ('build-receipt', 'baseline-intro', 'original', 'output'):
        parser.add_argument('--' + key, type=Path, required=True)
    args = parser.parse_args()
    receipt_path = args.build_receipt.resolve()
    receipt = json.loads(receipt_path.read_text())
    build = receipt_path.parent
    assert receipt['passed'] and receipt['trusted_install'] and not receipt['disabled']
    assert sha(build / 'replay') == receipt['binary_sha256']
    assert sha(build / 'replay.c') == receipt['replay_source_sha256']
    assert all(sha(path) == value for path, value in receipt['input_sha256'].items())
    assert all(sha(build / path) == value for path, value in receipt['snapshot_sha256'].items())
    reference_tools = Path(__file__).resolve().parents[1] / 'engine_scale/early_regression'
    sys.path.insert(0, str(reference_tools))
    import build_boot
    import run_boot
    tool_pins = {str(reference_tools / name): sha(reference_tools / name)
                 for name in ('build_boot.py', 'run_boot.py', 'run_windows.py')}
    before = (build / 'replay.c').read_text()
    assert before.count(build_boot.OLD) == 1
    assert before.count('er_scale_install_trusted(erov_entry);') == 1
    after = before.replace(build_boot.OLD, build_boot.NEW, 1)
    assert after.replace(build_boot.NEW, build_boot.OLD, 1) == before
    root = args.output.resolve()
    root.mkdir(parents=True, exist_ok=False)
    candidate = root / 'candidate'
    candidate.mkdir()
    source, binary = candidate / 'replay.c', candidate / 'replay'
    source.write_text(after)
    command = list(receipt['commands'][-1])
    assert '-DER_SCALE_RESIDENT_KERNELS' in command
    assert command.count(str(build / 'replay.c')) == 1
    command[command.index(str(build / 'replay.c'))] = str(source)
    assert command.count('-o') == 1 and command[command.index('-o') + 1] == str(build / 'replay')
    command[command.index('-o') + 1] = str(binary)
    with (candidate / 'compile.log').open('wb') as log:
        subprocess.run(command, cwd=receipt['source'], stdout=log,
                       stderr=subprocess.STDOUT, check=True)
    result = dict(passed=True, command=command, binary_sha256=sha(binary),
                  original_build_receipt_sha256=sha(receipt_path),
                  original_replay_sha256=sha(build / 'replay.c'),
                  input_replacement_inverse_exact=True, trusted_install_preserved=True,
                  tool_sha256=tool_pins)
    (candidate / 'build_receipt.json').write_text(json.dumps(result, indent=2) + '\n')
    previous = args.baseline_intro.resolve()
    baseline_receipt = json.loads((previous / 'build_receipt.json').read_text())
    assert sha(previous / 'replay') == baseline_receipt['binary_sha256'] == \
        'b92f1b9b9aafa1fa2925cad10fa65e29fdc454a063e549442542aa5a8535edfc'
    baseline = root / 'baseline'
    baseline.mkdir()
    shutil.copy2(previous / 'replay', baseline / 'replay')
    shutil.copy2(previous / 'build_receipt.json', baseline / 'build_receipt.json')
    # Preserve the original runner and all its checks, relocating output only.
    run_boot.HERE = root.parent.parent
    sys.argv = [str(reference_tools / 'run_boot.py'), '--label', root.name,
                '--base', str(args.original.resolve())]
    assert run_boot.HERE / 'boot' / root.name == root, 'Output must be inside a boot/ directory'
    status = run_boot.main()
    assert all(sha(path) == value for path, value in tool_pins.items())
    raise SystemExit(status)


if __name__ == '__main__':
    main()
