#!/usr/bin/env python3
"""Build an explicitly identified post-optimization work counter in isolation.

The fixed portable baseline pins are read unchanged. Candidate deltas come only
from a separate manifest; no old count-table or state-oracle gate is rewritten.
"""
import argparse
import difflib
import hashlib
import importlib.util
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys

sys.dont_write_bytecode = True

HERE = Path(__file__).resolve().parent


def sha(p):
    return hashlib.sha256(Path(p).read_bytes()).hexdigest()


def module(name, path):
    spec = importlib.util.spec_from_file_location(name, path)
    result = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(result)
    return result


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--baseline-source', type=Path, required=True)
    p.add_argument('--portable-tools', type=Path, required=True)
    p.add_argument('--variant', type=Path, required=True)
    p.add_argument('--variant-source-root', type=Path,
                   help='Resolve source_changes by their relative keys under this root; keep manifest hashes unchanged')
    p.add_argument('--output', type=Path, required=True)
    a = p.parse_args()
    root, portable, variant_path, out = (getattr(a, n).resolve() for n in
                                         ('baseline_source', 'portable_tools', 'variant', 'output'))
    if out.is_relative_to(root):
        raise ValueError('Diagnostic output must remain outside baseline source')
    pins_path = portable / 'pins.json'
    pins = json.loads(pins_path.read_text())
    variant = json.loads(variant_path.read_text())
    assert variant['format'] == 'cliffanger-explicit-postoptimization-profile-variant-v2'
    assert variant['baseline_pins_sha256'] == sha(pins_path)
    inputs = {str(root / n): h for n, h in pins['source_files'].items()}
    for phase in pins['phases'].values():
        inputs[str(root / phase['checkpoint_path'])] = phase['checkpoint_sha256']
    variant_root = a.variant_source_root.resolve() if a.variant_source_root else None
    resolved_changes = {}
    for name, change in variant['source_changes'].items():
        relative = Path(name)
        if not name.startswith('phase567/cpu/') or relative.is_absolute() or '..' in relative.parts:
            raise ValueError('Variant may only replace its explicit CPU snapshot inputs')
        path = (variant_root / relative if variant_root else Path(change['path'])).resolve()
        if str(path) in inputs and inputs[str(path)] != change['sha256']:
            raise ValueError('Variant path conflicts with a pinned baseline input: ' + str(path))
        resolved_changes[name] = str(path)
        inputs[str(path)] = change['sha256']
    inputs[str(variant_path)] = sha(variant_path)
    for path in [pins_path, portable / 'build_profile.py', portable / 'run_profile.py',
                 portable / 'replay.template.c', HERE / 'post_counters.h', Path(__file__).resolve()]:
        inputs[str(path)] = sha(path)
    for path, expected in inputs.items():
        if not Path(path).is_file() or sha(path) != expected:
            raise ValueError('Pinned input differs: ' + path)
    assert sha(portable / 'replay.template.c') == pins['replay_template_sha256']
    helpers = module('unchanged_portable_profile_builder', portable / 'build_profile.py')
    out.mkdir(parents=True, exist_ok=False)
    snapshot = out / 'source'
    (snapshot / 'phase567').mkdir(parents=True)
    shutil.copytree(root / 'phase567/cpu', snapshot / 'phase567/cpu',
                    ignore=shutil.ignore_patterns('__pycache__'))
    (snapshot / 'project').symlink_to(root / 'project', target_is_directory=True)
    for name, path in resolved_changes.items():
        shutil.copy2(path, snapshot / name)
    snapshot_before = {str(p.relative_to(snapshot)): sha(p) for p in
                       sorted((snapshot / 'phase567/cpu').rglob('*')) if p.is_file()}
    changed = {}
    def edit(relative, transform):
        path = snapshot / relative
        old = path.read_text(); new = transform(old)
        # copy2 preserves read-only source mode; this is our independent snapshot.
        path.chmod(path.stat().st_mode | 0o200)
        path.write_text(new)
        changed[relative] = ''.join(difflib.unified_diff(old.splitlines(True), new.splitlines(True),
                                                      fromfile='variant/' + relative,
                                                      tofile='diagnostic/' + relative))
    adapter = 'phase567/cpu/er567_board.c'
    fast = 'phase567/cpu/er_local_fast.inc'
    edit(adapter, lambda s: '#include "' + str(HERE / 'post_counters.h') + '"\n' +
         helpers.wrap(s, 'er_fast', ' pp_outer_enter(pc);return rp_impl_er_fast(pc);'))
    def instrument_fast(s):
        s = helpers.once(s, '#define ER09_FETCH16(a) ER09_R2(a)',
                         'static inline unsigned pp_generic_fetch(unsigned a)\n'
                         '{pp_fetch(cpu.pc,a);return ER09_R2(a);}\n'
                         '#define ER09_FETCH16(a) pp_generic_fetch(a)')
        s = helpers.wrap(s, 'er09_instruction',
                         ' pp_generic_instruction_enter(pc);int result=rp_impl_er09_instruction(pc,op,pending);'
                         'pp_generic_instruction_leave(result);return result;')
        s = helpers.wrap(s, 'er09_run', ' pp_generic_run_enter(pc);return rp_impl_er09_run(pc);')
        return helpers.wrap(s, 'er10_resolve',
                            ' int result=rp_impl_er10_resolve(e,code,size,next,changed,changed_value,access);'
                            'pp_resolve(result);return result;')
    edit(fast, instrument_fast)
    native = 'phase567/cpu/er_native_objects.inc'
    heads = []
    if native in variant['source_changes']:
        text = (snapshot / native).read_text()
        heads = sorted({int(x, 16) for x in re.findall(r'case\s+0x([0-9a-fA-F]+)u?\s*:', text)})
        edit(native, lambda s: helpers.wrap(s, 'er_native_objects',
             ' pp_native_before(pc);int result=rp_impl_er_native_objects(pc);'
             'pp_native_after(pc,result);return result;'))
    geometry = 'phase567/cpu/er_native_geometry.inc'
    geometry_heads = variant['geometry_implemented_heads']
    if not isinstance(geometry_heads, list) or geometry_heads != sorted(set(geometry_heads)):
        raise ValueError('Geometry entry heads must be an explicit sorted unique integer list')
    if any(not isinstance(pc, int) or pc & 1 or not 0x2902 <= pc < 0x2f1a for pc in geometry_heads):
        raise ValueError('Geometry head outside the declared region or not aligned')
    if geometry in variant['source_changes']:
        if not geometry_heads:
            raise ValueError('Geometry candidate must declare its implemented entry heads')
        text = (snapshot / geometry).read_text()
        if 'ER_NATIVE_GEOMETRY_GROUP' not in text or 'ER_NATIVE_GEOMETRY_DATA' not in text:
            raise ValueError('Geometry candidate is missing the agreed diagnostic hooks')
        edit(geometry, lambda s: helpers.wrap(s, 'er_native_geometry',
             ' pp_geometry_before(pc);int result=rp_impl_er_native_geometry(pc);'
             'pp_geometry_after(pc,result);return result;'))
    elif geometry_heads:
        raise ValueError('Geometry heads declared without the geometry source delta')
    replay = (portable / 'replay.template.c').read_text()
    replay = helpers.once(replay, '@BOARD_SOURCE@', str(snapshot / adapter))
    replay = helpers.once(replay, 'board.ticks=start;',
                          'board.ticks=start;pp_first_tick=start+40;pp_end_tick=end;')
    replay = helpers.once(replay, '  board_step(p,s);',
                          '  pp_active=(t>start+40u);board_step(p,s);if(pp_active)++pp_jobs;')
    replay = helpers.once(replay, ' return ferror(stdout)?8:0;',
                          ' pp_dump(argv[4]);\n return ferror(stdout)?8:0;')
    (out / 'replay.c').write_text(replay)
    (out / 'instrumentation.patch').write_text(''.join(changed.values()))
    logic = root / 'project/logic'; frozen = out / 'frozen.o'
    common = ['cc', '-O2', '-std=gnu99', '-DER_TRANSLATE', '-DER13_OVERLAY_HOST_TEST',
              '-DER_EXPORT', '-DER_SCALE_RESIDENT_KERNELS', '-I' + str(logic),
              '-I' + str(logic / 'core/include')]
    commands = [
        [*common, '-c', str(logic / 'phase34_overlay.c'), '-o', str(frozen)],
        ['objcopy', '--redefine-sym', 'erov_entry=er567_frozen_overlay', str(frozen)],
        [*common, str(out / 'replay.c'), str(snapshot / 'phase567/cpu/er567_overlay.c'),
         str(frozen), *[str(root / n) for n in pins['core_c_sources']], '-o', str(out / 'profile')],
    ]
    receipt = {'format': 'cliffanger-explicit-post-profile-build-v2', 'variant': variant,
               'variant_manifest_sha256': sha(variant_path), 'source': str(root),
               'variant_source_root': str(variant_root) if variant_root else None,
               'resolved_source_changes': resolved_changes,
               'portable_tools': str(portable), 'baseline_pins_sha256': sha(pins_path),
               'input_sha256': inputs, 'commands': commands, 'completed_commands': [],
               'variant_snapshot_sha256': snapshot_before, 'native_implemented_heads': heads,
               'native_geometry_implemented_heads': geometry_heads,
               'region_ranges_exclusive': {'objects': [0x60510, 0x60d92], 'geometry': [0x2902, 0x2f1a]},
               'counter_scopes': {'legacy_native_kernel_and_data_keys': 'objects only',
                                  'native_geometry_keys': 'geometry only',
                                  'generic_geometry_region': 'guest instruction PC in [0x2902,0x2f1a)'},
               'geometry_data_event_contract': {'1': 'byte read', '2': 'word read',
                   '257': 'byte write', '258': 'word write',
                   'long': 'two word events, high then low',
                   'excluded': 'fetch and pure admission probes',
                   'digest': 'FNV1a64 of kind,address,value; each unsigned32 little endian in event order'},
               'trusted_install': True, 'disabled': False, 'native_timing_claim': False}
    try:
        for index, command in enumerate(commands):
            with (out / f'compile_{index}.log').open('w') as log:
                result = subprocess.run(command, cwd=root, stdout=log, stderr=subprocess.STDOUT)
            receipt['completed_commands'].append({'index': index, 'returncode': result.returncode})
            if result.returncode:
                raise RuntimeError(f'Compile failed: compile_{index}.log')
        receipt.update(passed=True, binary_sha256=sha(out / 'profile'),
                       frozen_object_sha256=sha(frozen), replay_sha256=sha(out / 'replay.c'))
    except Exception as error:
        receipt.update(passed=False, error=str(error)); raise
    finally:
        receipt['originals_unchanged'] = all(Path(p).is_file() and sha(p) == h for p, h in inputs.items())
        receipt['diagnostic_sha256'] = {str(p.relative_to(out)): sha(p) for p in sorted(out.rglob('*'))
                                        if p.is_file() and p.name != 'build_receipt.json'}
        (out / 'build_receipt.json').write_text(json.dumps(receipt, indent=2) + '\n')
    if not receipt['originals_unchanged']:
        raise ValueError('Inputs changed while compiling diagnostic')
    print(json.dumps({'passed': True, 'label': variant['label'], 'profile': str(out / 'profile')}))


if __name__ == '__main__':
    main()
