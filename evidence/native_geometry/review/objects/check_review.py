#!/usr/bin/env python3
"""Independent read-only audit of the frozen special-object evidence.

This does not compile, execute the oracle, replay a game or start an emulator.
The only optional write is --out, which must be in this review directory.
"""
import argparse
import csv
import difflib
import hashlib
import json
import re
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
CANDIDATE = '9423c3ac3e1090091da6002c9ae40b621c9f5ba102fca4d6257fac548e6e4b58'
BASE = '79b6f2e3c352906a31982d231413d5c5574b825a4dcd7f2a2d1e9d230889a852'
GATE = '28eb8d8972d288370e2e34a9a394a1696c2919dfeb618a58442f33cb68139ba4'
CONTEXT = 'ed72d0dc1e517475187f37cc187aa62d25ff6a39d637cb1eb98fa8596b1cec25'
ROM = '899cda0a02f78a2adca384162d868a86c0523e904f99f68b64bcdab308538ffe'
DECODER = '72c2c28092728e049f242e4afbcdf1065b048fa723cbb7eeaf9d1f42cf3b4ca1'


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def digest(blob):
    return hashlib.sha256(blob).hexdigest()


def read(path):
    return json.loads(path.read_text())


def function(text, signature):
    start = text.index(signature)
    return text[start:text.index('\n}\n', start) + 3]


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--objects', type=Path, default=ROOT / 'object_special')
    p.add_argument('--r07-source', type=Path, default=ROOT / 'r07_source')
    p.add_argument('--control-source', type=Path,
                   default=Path('/workspace/scratch/5ff592c17efa/performance_recovery/work'))
    p.add_argument('--out', type=Path)
    args = p.parse_args()
    obj, r07, control = args.objects, args.r07_source, args.control_source
    if args.out:
        assert args.out.resolve().parent == HERE, 'output must stay in independent_objects'

    inventory = read(obj / 'ARTIFACTS_SHA256.json')['files']
    for name, expected in inventory.items():
        assert sha(obj / name) == expected, name
    assert sha(obj / 'er_native_objects.inc') == CANDIDATE
    assert sha(obj / 'r07_kernel.inc') == BASE
    gate_path = obj / 'r07_gate_tree/phase567/cpu/er_local_fast.inc'
    context_path = obj / 'r07_gate_tree/phase567/cpu/er_scale_overlay_context.inc'
    assert sha(gate_path) == GATE == sha(r07 / 'phase567/cpu/er_local_fast.inc')
    assert sha(context_path) == CONTEXT == sha(r07 / 'phase567/cpu/er_scale_overlay_context.inc')
    assert sha(r07 / 'phase567/cpu/er_native_objects.inc') == BASE

    base = (obj / 'r07_kernel.inc').read_text()
    candidate = (obj / 'er_native_objects.inc').read_text()
    actual_diff = ''.join(difflib.unified_diff(base.splitlines(True), candidate.splitlines(True),
                                             fromfile='r07_kernel.inc', tofile='er_native_objects.inc'))
    assert actual_diff == (obj / 'candidate.diff').read_text()
    restored = candidate.replace(candidate.splitlines()[0], base.splitlines()[0], 1)
    added_rts = '  case 0x606ccu:case 0x606f8u:case 0x60700u:case 0x60722u:\n'
    assert restored.count(added_rts) == 1
    restored = restored.replace(added_rts, '', 1)
    start = restored.index('  /* Special actor body and its local 606fa subroutine.')
    end = restored.index('  case 0x6083cu:', start)
    restored = restored[:start] + restored[end:]
    assert restored == base, 'some existing R07 code changed'
    heads = lambda text: {int(s, 16) for s in re.findall(r'case 0x([0-9a-f]+)u:', text)}
    base_heads, new_heads = heads(base), heads(candidate)
    added = sorted(new_heads - base_heads)
    scope = read(obj / 'candidate_scope.json')
    assert len(base_heads) == 78 and len(new_heads) == 105
    assert not base_heads - new_heads
    assert added == [int(s, 16) for s in scope['added_heads']]
    assert not ({0x60668, 0x60712, 0x60716, 0x6071e} & new_heads)

    gate = gate_path.read_text()
    sig = 'static __attribute__((noinline,optimize("Os"))) int er09_run('
    r07_run = function(gate, sig)
    tested_run = (obj / 'green_smoke_v1/oracle_run.inc').read_text()
    assert tested_run == r07_run.replace('int er09_run(', 'int special_candidate_run(', 1)
    without_hook = re.sub(r'#ifdef ER_HAVE_NATIVE_OBJECTS\n.*?#endif\n', '', r07_run, flags=re.S)
    original_fast = (control / 'phase567/cpu/er_local_fast.inc').read_text()
    assert without_hook == function(original_fast, sig), 'original batch/fault tail changed'
    decoder = function(original_fast, 'static __attribute__((always_inline)) inline int er09_instruction(')
    assert digest(decoder.encode()) == DECODER
    assert 'if(result==ER11_PREFIX_REJECT)break;' in r07_run
    assert 'if(progressed)er09_sync_fault(cpu.ppc,cpu.ir);' in r07_run
    assert 'er09_sync_fault' not in candidate
    assert '#if (defined(ER_SATURN) || defined(ER13_OVERLAY_HOST_TEST)) && defined(ER_SCALE_RESIDENT_KERNELS) && !defined(ER567_DISABLE_CPU)' in gate
    assert 'if(!er09_ready(pc))return 0;' in r07_run
    assert 'er_scale_resident_enabled() &&\n     er_native_objects(pc)' in r07_run

    context = context_path.read_text()
    install = function(context, 'void board_overlay_install(')
    assert install.index('er_scale_trusted_executor=0;') < install.index('er13_overlay_executor=entry;')
    assert 'if(' not in install, 'public install must revoke even when callback is unchanged'
    uninstall = function(context, 'void board_overlay_uninstall(')
    assert 'er_scale_trusted_executor=0;' in uninstall and 'er13_overlay_executor=0;' in uninstall
    assert 'return er13_overlay_executor && er13_overlay_executor==er_scale_trusted_executor;' in context
    oracle = (obj / 'oracle.c').read_text()
    assert 'if(contract==1)board_overlay_install(dummy_overlay);' in oracle
    assert 'if(contract&&g)' in oracle
    assert 'memcmp(&actual,&reference,sizeof actual)' in oracle
    assert 'memcmp(events,expected_events,n*sizeof *events)' in oracle

    membership = (control / 'phase567/cpu/er_exact_legacy_membership.inc').read_text()
    table = membership.split('er_legacy_buckets_exact[26688]={', 1)[1].split('};', 1)[0]
    buckets = [int(s, 16) for s in re.findall(r'0x([0-9a-f]+)', table)]
    assert len(buckets) == 26688
    special_buckets = {f'{pc:06x}': buckets[pc >> 4] for pc in range(0x60640, 0x60730, 0x10)}
    assert all(v == 0 for v in special_buckets.values())
    assert buckets[0x110 >> 4] & (1 << ((0x110 >> 1) & 7))
    assert buckets[0x6121c >> 4] == 0

    rom_path = r07 / 'project/cd/PROGRAM.BIN'
    assert sha(rom_path) == ROM
    rom = rom_path.read_bytes()
    instructions = []
    for line in (obj / 'special.asm.txt').read_text().splitlines():
        match = re.match(r'^([0-9a-f]{6})\s+([0-9a-f]+)\s+', line)
        assert match, line
        pc = int(match[1], 16)
        blob = bytes.fromhex(match[2])
        assert rom[pc:pc + len(blob)] == blob, hex(pc)
        instructions.append(pc)
    assert len(instructions) == 58 and len(set(instructions)) == 58
    starts = oracle.split('static const unsigned starts[]={', 1)[1].split('};', 1)[0]
    assert instructions == [int(s, 16) for s in re.findall(r'0x([0-9a-f]+)', starts)]
    assert set(added) <= set(instructions)

    costs = list(csv.DictReader((obj / 'original_instruction_costs.csv').open()))
    device_rows = [row for row in costs if int(row['pc'], 16) in (0x60668, 0x60712, 0x60716, 0x6071e, 0x60722)]
    assert len(device_rows) == 10

    expected = {
        'red_r07_scope': (1, 'coverage missing pc=060640'),
        'red_stub': (1, 'coverage missing pc=060640'),
        'green_smoke_v1': (0, None), 'green_directed_v1': (0, None),
        'green_full_v1': (0, None), 'green_boundaries_v1': (0, None),
        'green_run_v1': (0, None),
        'negative_flags_v1': (1, 'sr=2704/2714'),
        'negative_debt_v1': (1, 'debt=3829/3822'),
        'negative_order_v1': (1, 'event3 got 1/2/19520e'),
        'negative_fault_v1': (1, 'mismatch start=06065c'),
        'negative_admission_v1': (1, 'budget overshoot pc=060640'),
    }
    receipt_rows = []
    for name, (code, needle) in expected.items():
        directory = obj / name
        receipt = read(directory / 'receipt.json')
        assert receipt['returncode'] == code and receipt.get('compile_returncode', 0) == 0, name
        assert receipt['source_unchanged'] and receipt['input_unchanged'], name
        assert receipt['stdout'] == (directory / 'stdout.log').read_text(), name
        assert receipt['stderr'] == (directory / 'stderr.log').read_text(), name
        if needle:
            assert needle in receipt['stderr'], name
        build = directory
        if 'build_receipt' in receipt:
            build = obj / Path(receipt['build_receipt']).parent.name
            assert sha(build / 'receipt.json') == receipt['build_receipt_sha256']
        if 'inputs_manifest_sha256' in receipt:
            assert sha(build / 'inputs.json') == receipt['inputs_manifest_sha256']
        for filename, expected_sha in receipt['inputs'].items():
            assert sha(build / filename) == expected_sha, (name, filename)
        receipt_rows.append({'name': name, 'returncode': code,
                             'receipt_sha256': sha(directory / 'receipt.json'),
                             'copied_input_count': len(receipt['inputs']),
                             'result': json.loads(receipt['stdout']) if code == 0 else receipt['stderr'].strip()})

    input_manifest = read(obj / 'green_smoke_v1/inputs.json')
    mapped_dependencies = []
    old_source = '/workspace/scratch/8193d2d3004a/source/'
    old_control = '/workspace/scratch/5ff592c17efa/performance_recovery/work/'
    for name, expected_sha in input_manifest['original_inputs'].items():
        if name.startswith(old_source):
            actual = r07 / name[len(old_source):]
        elif name.startswith(old_control):
            actual = control / name[len(old_control):]
        else:
            raise AssertionError(f'unmapped original input {name}')
        assert sha(actual) == expected_sha, str(actual)
        mapped_dependencies.append({'recorded_path': name, 'verified_path': str(actual), 'sha256': expected_sha})

    result = {
        'format': 'r08-independent-special-objects-review-v1',
        'passed': True,
        'scope': 'Fresh static/evidence identity verification; no oracle rerun, compilation, replay or emulator.',
        'checker_sha256': sha(Path(__file__)),
        'candidate_sha256': CANDIDATE, 'r07_base_sha256': BASE,
        'r07_gate_sha256': GATE, 'context_sha256': CONTEXT,
        'decoder_sha256': DECODER, 'rom_sha256': ROM,
        'inventory_files_verified': len(inventory),
        'inventory_sha256': sha(obj / 'ARTIFACTS_SHA256.json'),
        'candidate_diff_exact': True, 'existing_r07_code_unchanged': True,
        'base_heads': 78, 'candidate_heads': 105,
        'added_heads': [f'{pc:06x}' for pc in added],
        'rom_instruction_starts': 58, 'rom_non_mmio_instruction_starts': 54,
        'r07_run_rename_exact': True, 'without_hook_equals_control_run': True,
        'public_same_callback_revocation_unconditional': True,
        'special_legacy_buckets': special_buckets,
        'device_cost_probe_rows': device_rows,
        'receipts_verified': receipt_rows,
        'original_dependency_count': len(mapped_dependencies),
        'original_dependencies_verified_via_frozen_roots': mapped_dependencies,
        'limits': [
            'This review covers the special-object extension against the frozen R07 gate.',
            'It does not independently certify the composed geometry/objects executable.',
            'Archived test matrices overlap; their case counts must not be added as unique cases.',
            'Host semantic evidence establishes no Saturn speed, linked placement or cold-start result.'
        ]
    }
    if args.out:
        args.out.write_text(json.dumps(result, indent=2) + '\n')
    print(json.dumps({k: result[k] for k in ('passed', 'scope', 'candidate_sha256',
                     'inventory_files_verified', 'base_heads', 'candidate_heads',
                     'original_dependency_count')}, indent=2))
    print(f"Verified {len(receipt_rows)} archived result receipts and all 58 ROM instruction starts.")


if __name__ == '__main__':
    main()
