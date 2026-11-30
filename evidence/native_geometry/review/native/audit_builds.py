#!/usr/bin/env python3
"""Read-only BIN/ELF/build audit. Writes only below --out; never runs an emulator.

Reuses byte-identical original ISO/CDDA validators and the original memory_gate
body from selected_sources. Reconstructs the pruned ISO into its own scratch
directory, authenticates it, then deletes only that reconstruction.
"""
import argparse
import ast
import copy
import hashlib
import importlib.util
import json
from pathlib import Path
import re
import struct
import subprocess
import sys
import types
import zlib

sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent


def digest(path):
    with Path(path).open('rb') as f:
        return hashlib.file_digest(f, 'sha256').hexdigest()


def save(path, value):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, indent=2) + '\n')


def require(value, message):
    if not value:
        raise ValueError(message)


def module(name, path):
    spec = importlib.util.spec_from_file_location(name, path)
    result = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(result)
    return result


def compare_identity(current, baseline):
    return {
        'same_count': sum(current[k] == baseline[k] for k in current.keys() & baseline.keys()),
        'changed': {k: {'baseline': baseline[k], 'candidate': current[k]}
                    for k in sorted(current.keys() & baseline.keys()) if current[k] != baseline[k]},
        'added': {k: current[k] for k in sorted(current.keys() - baseline.keys())},
        'removed': {k: baseline[k] for k in sorted(baseline.keys() - current.keys())},
    }


def normalized_commands(receipt, build):
    source = receipt['source_root']
    return [[s.replace(str(build), '$BUILD').replace(source, '$SOURCE') for s in command]
            for command in receipt['executed_commands']]


def elf_symbols(path):
    data = path.read_bytes()
    require(data[:5] == b'\x7fELF\x01', 'Expected ELF32')
    endian = {1: '<', 2: '>'}[data[5]]
    h = struct.unpack_from(endian + '16sHHIIIIIHHHHHH', data)
    require(h[2] == 42, 'Expected SH machine in ELF')
    sections = [struct.unpack_from(endian + '10I', data, h[6] + i * h[11]) for i in range(h[12])]
    result = {}
    for section in sections:
        if section[1] != 2:
            continue
        strings = sections[section[6]]
        names = data[strings[4]:strings[4] + strings[5]]
        for offset in range(section[4], section[4] + section[5], section[9]):
            name, value, size, info, other, index = struct.unpack_from(endian + 'IIIBBH', data, offset)
            name = names[name:names.find(b'\0', name)].decode('ascii')
            if name in ('__bend', '__jo_work_start', '__jo_work_end', '_er_native_objects',
                        '_er_native_geometry', '_er09_run', '_er13_overlay_executor') or name.startswith('_er_scale_trusted_executor'):
                result[name] = {'address': hex(value), 'bytes': size, 'section': index}
    return result


def original_memory_gate(frozen):
    tree = ast.parse((frozen / 'build_late_perf.py').read_text())
    fn = next(n for n in tree.body if isinstance(n, ast.FunctionDef) and n.name == 'memory_gate')
    code = ast.Module(body=[fn], type_ignores=[])
    environment = {'re': re, 'base': types.SimpleNamespace(save=save)}
    exec(compile(code, str(frozen / 'build_late_perf.py'), 'exec'), environment)
    return environment['memory_gate']


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--source', type=Path, required=True, help='Unchanged WAV/toolchain input root; CPU headers are never read from here')
    parser.add_argument('--build', type=Path, action='append', required=True)
    parser.add_argument('--baseline', action='append', default=[], help='role=/absolute/build/path')
    parser.add_argument('--frozen', type=Path, default=HERE / 'selected_sources')
    parser.add_argument('--pins', type=Path, help='Optional JSON map relative CPU path -> required SHA-256')
    parser.add_argument('--out', type=Path, required=True)
    args = parser.parse_args()
    source, frozen, out = args.source.resolve(), args.frozen.resolve(), args.out.resolve()
    require(not out.exists(), 'Use a fresh output directory')
    out.mkdir(parents=True)
    iso_tool = module('audit_iso_original', frozen / 'tools/check_iso_capacity17.py')
    disc_tool = module('audit_disc_original', frozen / 'tools/disc_resources.py')
    cdda_tool = module('audit_cdda_original', frozen / 'tools/verify_cdda_all_stages.py')
    memory_gate = original_memory_gate(frozen)
    pins = json.loads(args.pins.read_text()) if args.pins else {}
    tool_pins = json.loads((frozen.parent / 'AUDIT_TOOL_IDENTITY.json').read_text())
    for name, item in tool_pins.items():
        require(digest(frozen / name) == item['copy_sha256'], 'Frozen audit input changed: ' + name)
    report = {'format': 'cliffanger-native-build-audit-v1', 'scope': 'Provenance/readback only; no new emulation or physical Saturn validation',
              'audit_script_sha256': digest(Path(__file__)), 'frozen_tools': tool_pins, 'required_cpu_pins': pins,
              'source_cpu_headers_read': False, 'baselines': {}, 'builds': {}, 'passed': False}
    baseline_receipts = {}
    for spec in args.baseline:
        role, path = spec.split('=', 1)
        path = Path(path).resolve()
        receipt = json.loads((path / 'rebuild_receipt.json').read_text())
        artifacts = {}
        for name, expected in receipt['artifacts'].items():
            actual = {'bytes': (path / name).stat().st_size, 'sha256': digest(path / name)}
            require(actual == expected, role + ' baseline artifact changed: ' + name)
            artifacts[name] = actual
        overlay = path / 'resources/S2CPU.BIN'
        require(digest(overlay) == receipt['supplementary_resources']['S2CPU.BIN']['sha256'], role + ' S2CPU changed')
        report['baselines'][role] = {'build': str(path), 'receipt_sha256': digest(path / 'rebuild_receipt.json'),
                                     'artifacts': artifacts, 's2cpu_sha256': digest(overlay),
                                     'memory_admission': receipt['memory_admission']}
        baseline_receipts[role] = (path, receipt)
    for build_arg in args.build:
        build = build_arg.resolve()
        target = out / build.name
        target.mkdir()
        receipt_path = build / 'rebuild_receipt.json'
        receipt_hash = digest(receipt_path)
        receipt = json.loads(receipt_path.read_text())
        result = {'build': str(build), 'receipt_sha256': receipt_hash, 'artifacts': {}, 'passed': False}
        report['builds'][build.name] = result
        for name, expected in receipt['artifacts'].items():
            actual = {'bytes': (build / name).stat().st_size, 'sha256': digest(build / name)}
            require(actual == expected, 'Artifact identity: ' + name)
            result['artifacts'][name] = actual
        require(set(result['artifacts']) == {'game.elf', 'game.raw', 'game.map', 'game.bin', 'game.cue'}, 'Five artifacts required')
        identity = receipt['compiled_source_identity']
        require(all(identity.get(k) == v for k, v in pins.items()), 'Compiled CPU pin mismatch')
        result['compiled_input_count'] = len(identity)
        result['compiled_cpu_pins'] = {k: v for k, v in identity.items() if k in pins or k.endswith(('er_local_fast.inc', 'er_native_objects.inc', 'er_native_geometry.inc'))}
        dependency = build / 'app_objects/logic/board.d'
        dependency_text = dependency.read_text()
        cpu_dependencies = {k: k in dependency_text for k in result['compiled_cpu_pins']}
        require(all(cpu_dependencies.values()), 'Missing board.d CPU dependency')
        result['board_dependencies'] = {'sha256': digest(dependency), 'headers': cpu_dependencies}
        result['elf_symbols'] = elf_symbols(build / 'game.elf')
        board_command = next(c for c in receipt['executed_commands'] if any(v.endswith('/er567_board.c') for v in c))
        assets_command = next(c for c in receipt['executed_commands'] if any(v.endswith('/project/assets.c') for v in c))
        private = '-Dboard_overlay_install=er_scale_install_trusted'
        require('-DER_SCALE_RESIDENT_KERNELS' in board_command and '-DER567_DISABLE_CPU' not in board_command, 'Resident build flags')
        require(private in assets_command and sum(private in c for c in receipt['executed_commands']) == 1, 'Private publisher only in assets unit')
        require('-DJO_FS_MAX_FILES=64' in board_command and receipt['fs_capacity'] == 64, 'Original FS capacity')
        require(not any('JO_STACK_GUARD_SIZE' in s for c in receipt['executed_commands'] for s in c), 'Unexpected stack guard policy')
        result['compile_contract'] = {'resident_enabled': True, 'disable_cpu_absent': True, 'private_install_macro_only_assets': True,
                                      'fs_capacity': 64, 'stack_guard_define_absent': True, 'board_command': board_command, 'assets_command': assets_command}
        result['baseline_comparisons'] = {}
        for role, (path, old) in baseline_receipts.items():
            a, b = receipt['disc_payloads_verified'], old['disc_payloads_verified']
            common = a.keys() & b.keys()
            changed = {k: {'baseline': b[k], 'candidate': a[k]} for k in sorted(common) if a[k] != b[k]}
            result['baseline_comparisons'][role] = {'compiled_identity': compare_identity(identity, old['compiled_source_identity']),
                'disc_common_resources': len(common), 'disc_changed_common': changed,
                'disc_added': sorted(a.keys() - b.keys()), 'disc_removed': sorted(b.keys() - a.keys()),
                'normalized_commands_identical': normalized_commands(receipt, build) == normalized_commands(old, path),
                'virtual_member_hashes_identical': receipt['virtual_members_verified'] == old['virtual_members_verified'],
                'cdda_pcm_hashes_identical': [t['source_pcm_sha256'] for t in receipt['cdda_payloads_verified']['tracks']] == [t['source_pcm_sha256'] for t in old['cdda_payloads_verified']['tracks']]}
        linked = next(c for c in receipt['executed_commands'] if '-flto' in c and 'game.elf' in c)
        external_inputs = {}
        external_paths = [Path(board_command[0]), source / 'linker/jo.linker']
        external_paths += [Path(v) for v in linked if v.startswith(str(source / 'bootstrap')) and v.endswith('.o')]
        for path in external_paths:
            external_inputs[str(path.relative_to(source))] = {'bytes': path.stat().st_size, 'sha256': digest(path)}
        result['external_link_inputs'] = external_inputs
        objcopy_command = next(c for c in receipt['executed_commands'] if c[-1:] == ['game.raw'])
        temporary_raw = target / 'reconstructed.raw'
        command = [objcopy_command[0], '-O', 'binary', str(build / 'game.elf'), str(temporary_raw)]
        completed = subprocess.run(command, capture_output=True, text=True)
        require(completed.returncode == 0, 'Original objcopy failed: ' + completed.stderr)
        require(digest(temporary_raw) == result['artifacts']['game.raw']['sha256'], 'ELF -> raw mismatch')
        result['elf_to_raw'] = {'passed': True, 'objcopy_sha256': digest(command[0]), 'command': command,
                                'stdout': completed.stdout, 'stderr': completed.stderr}
        temporary_raw.unlink()
        (target / 'game.map').symlink_to(build / 'game.map')
        memory_receipt = copy.deepcopy(receipt)
        memory_gate(target, memory_receipt)
        require(memory_receipt['memory_admission'] == receipt['memory_admission'], 'Original memory gate changed result')
        result['memory_admission'] = memory_receipt['memory_admission']
        iso_record = receipt['iso_capacity_verified']
        iso = target / 'reconstructed.iso'
        require(iso_record['iso_bytes'] % 2048 == 0, 'Nonsector ISO')
        with (build / 'game.bin').open('rb') as src, iso.open('wb') as dst:
            for sector in range(iso_record['iso_bytes'] // 2048):
                raw = src.read(2352)
                require(len(raw) == 2352 and raw[:12] == b'\0' + b'\xff' * 10 + b'\0' and raw[15] == 1, 'Invalid MODE1 sector')
                dst.write(raw[16:2064])
        require(digest(iso) == iso_record['iso_sha256'], 'Reconstructed ISO differs from original gate input')
        iso_check = iso_tool.audit_iso(iso, 64)
        require(iso_check['passed'] and iso_check['directories'] == iso_record['directories'], 'Original ISO gate readback mismatch')
        result['iso_readback'] = dict(iso_check, iso_sha256=digest(iso), iso_bytes=iso.stat().st_size,
                                       original_checker_sha256=digest(frozen / 'tools/check_iso_capacity17.py'))
        resource_sizes = {e['name'].split(';')[0].upper(): e['bytes'] for d in iso_check['directories'] for e in d['entries'] if not e['directory']}
        resources = {}
        pack_data = None
        for name, expected in receipt['disc_payloads_verified'].items():
            data, extent = disc_tool.read_resource(build / 'game.bin', name, resource_sizes[name.upper()])
            actual = hashlib.sha256(data).hexdigest()
            require(actual == expected, 'Disc resource mismatch: ' + name)
            resources[name] = dict(extent, sha256=actual)
            if name.upper() == 'S567DATA.BIN':
                pack_data = data
        require(len(resources) == len(resource_sizes), 'Some ISO resources not authenticated')
        result['disc_resources'] = resources
        overlay = build / 'resources/S2CPU.BIN'
        overlay_hash = digest(overlay)
        require(resources['S2CPU.BIN']['sha256'] == overlay_hash == receipt['supplementary_resources']['S2CPU.BIN']['sha256'], 'S2CPU identity/readback')
        require(all(overlay_hash == v['s2cpu_sha256'] for v in report['baselines'].values()), 'S2CPU differs from control')
        result['s2cpu'] = {'bytes': overlay.stat().st_size, 'sha256': overlay_hash, 'identical_to_all_baselines_and_disc': True}
        require(pack_data is not None, 'No virtual pack')
        count = struct.unpack_from('>I', pack_data, 8)[0]
        require(count == len(receipt['stage567_pack']['members']) == len(receipt['virtual_members_verified']), 'Virtual pack count')
        members = {}
        for i in range(count):
            raw_name, offset, size, crc, reserved = struct.unpack_from('>16s4I', pack_data, 32 + i * 32)
            name = raw_name.split(b'\0', 1)[0].decode('ascii')
            require(name not in members and reserved == 0 and offset % 2048 == 0 and offset + size <= len(pack_data), 'Virtual entry extent')
            data = pack_data[offset:offset + size]
            actual = hashlib.sha256(data).hexdigest()
            expected = receipt['stage567_pack']['members'][name]
            require((offset, size, crc, actual) == (expected['offset'], expected['bytes'], expected['crc32'], expected['sha256']), 'Virtual member identity: ' + name)
            require(zlib.crc32(data) == crc and actual == receipt['virtual_members_verified'][name], 'Virtual member checksum: ' + name)
            members[name] = {'offset': offset, 'bytes': size, 'crc32': crc, 'sha256': actual}
        result['virtual_members'] = members
        tracks = target / 'tracks'
        tracks.mkdir()
        wavs = {name: source / 'project/tracks' / name for name in cdda_tool.SOURCE_NAMES}
        for entry in receipt['resource_inputs']['active']:
            if entry['folder'] == 'tracks':
                wavs[entry['name']] = source / Path(entry['source']).relative_to(receipt['source_root'])
        for entry in receipt['stage567_resource_inputs']['music']:
            wavs[entry['name']] = source / Path(entry['source']).relative_to(receipt['source_root'])
        for item in receipt['cdda_payloads_verified']['tracks']:
            name = item['source_name']
            require(digest(wavs[name]) == item['source_wav_sha256'], 'WAV source pin: ' + name)
            (tracks / name).symlink_to(wavs[name])
        cdda = cdda_tool.verify(build / 'game.cue', tracks, iso)
        require(cdda['data_sectors'] == receipt['cdda_payloads_verified']['data_sectors'], 'CDDA data anchor')
        result['cdda_readback'] = cdda
        save(target / 'CDDA_READBACK.json', cdda)
        save(target / 'ISO_READBACK.json', result['iso_readback'])
        iso.unlink()
        result['reconstructed_temporary_files_removed'] = ['reconstructed.raw', 'reconstructed.iso']
        require(digest(receipt_path) == receipt_hash, 'Build receipt changed during audit')
        result['passed'] = True
        save(target / 'BUILD_AUDIT.json', result)
        print(json.dumps({'build': build.name, 'passed': True, 'resources': len(resources), 'virtual_members': count,
                          'cdda_tracks': cdda['audio_tracks_verified'], 'iso_records': iso_check['maximum_records'],
                          'remaining_middle_auxiliary': result['memory_admission']['remaining_middle_auxiliary']}), flush=True)
    report['passed'] = all(v['passed'] for v in report['builds'].values())
    save(out / 'AUDIT.json', report)
    print(json.dumps({'passed': report['passed'], 'report': str(out / 'AUDIT.json')}))


if __name__ == '__main__':
    main()
