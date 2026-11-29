#!/usr/bin/env python3
"""Compile and statically link the diagnostic adapter; never create/run a disc.

Accepted R06 application/SDK objects are read-only link inputs. This is a
resident-footprint check, not a substitute for the later original full build.
"""
from pathlib import Path
import argparse
import copy
import json
import struct
import sys
import traceback

sys.dont_write_bytecode = True
from build_profile import (ROOT, HERE, ACCEPTED_BUILD, SYMBOL, SYMBOL_BYTES, JOBS, WARMUP,
                           sha, load, save, import_driver, verify_production_identity)
from decode_profile import decode_words


def elf_profile(path):
    data = path.read_bytes()
    if data[:7] != b'\x7fELF\x01\x02\x01':
        raise ValueError('Expected ELF32 big-endian SH-2 image')
    if struct.unpack_from('>H', data, 18)[0] != 42:
        raise ValueError('Expected SH ELF machine type')
    section_at = struct.unpack_from('>I', data, 32)[0]
    section_stride, section_count = struct.unpack_from('>HH', data, 46)
    sections = [struct.unpack_from('>10I', data, section_at+index*section_stride)
                for index in range(section_count)]
    found = []
    for section in sections:
        if section[1] != 2:
            continue
        strings = sections[section[6]]
        names = data[strings[4]:strings[4]+strings[5]]
        for at in range(section[4], section[4]+section[5], section[9]):
            name, address, size, info, other, index = struct.unpack_from('>IIIBBH', data, at)
            # The accepted SH ELF ABI prefixes C symbols with one underscore;
            # the original NativeReader normalizes that same ABI decoration.
            if names[name:].split(b'\0', 1)[0] == ('_'+SYMBOL).encode():
                found.append((address, size, info, index))
    if len(found) != 1:
        raise ValueError('Expected exactly one typed native-profile symbol')
    address, size, info, index = found[0]
    if size != SYMBOL_BYTES or address % 4 or info & 15 != 1:
        raise ValueError('Profile symbol layout/type differs')
    section = sections[index]
    at = section[4]+address-section[3]
    payload = data[at:at+size]
    categories = load(HERE/'categories.json')
    decoded = decode_words(payload, categories)
    if any(row['calls'] or row['frt_ticks'] for row in decoded):
        raise ValueError('Linked profile counters are not zero-initialized')
    # Exercise real binary ABI rejection, not source-text assertions.
    bad_version = bytearray(payload)
    struct.pack_into('>I', bad_version, 4, 2)
    contradictory_count = bytearray(payload)
    struct.pack_into('>I', contradictory_count, 20, 1)  # decline with zero calls
    for corrupt in (bytes(bad_version), bytes(contradictory_count), payload[:-4]):
        try:
            decode_words(corrupt, categories)
        except ValueError:
            pass
        else:
            raise ValueError('Decoder accepted an invalid binary payload')
    return {'symbol': SYMBOL, 'address': hex(address), 'bytes': size,
            'category_count': len(decoded), 'typed_zero_initializer_passed': True,
            'invalid_binary_payloads_rejected': 3}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output', type=Path, default=HERE/'static01')
    args = parser.parse_args()
    output = args.output.resolve()
    if output.exists() or output == ROOT or ROOT in output.parents:
        raise ValueError('A fresh static output directory outside ROOT is required')
    inputs = load(HERE/'profile_inputs.json')
    identity = load(HERE/'source_identity.json')
    for path, expected in inputs['source_sha256'].items():
        if sha(path) != expected:
            raise ValueError('Prepared diagnostic input changed: '+path)
    driver = import_driver()
    verify_production_identity(identity['production_files'])
    if driver.source_identity() != identity['compiled_source_identity']:
        raise ValueError('Current R06 compiled source identity changed')
    original_gate = driver.check_inputs()
    accepted = load(ACCEPTED_BUILD/'rebuild_receipt.json')
    compiles = [command for command in accepted['executed_commands']
                if len(command)>1 and command[1] == str(ROOT/'phase567/cpu/er567_board.c')]
    links = [command for command in accepted['executed_commands'] if 'game.map' in command]
    if len(compiles) != 1 or len(links) != 1:
        raise ValueError('Accepted R06 command receipt is ambiguous')
    compile_command, link_command = list(compiles[0]), list(links[0])
    original_board_object = str(ACCEPTED_BUILD/'app_objects/logic/board.o')
    if link_command.count(original_board_object) != 1:
        raise ValueError('Expected one accepted Board object in original link')
    object_inputs = {str(Path(argument)): sha(Path(argument)) for argument in link_command
                     if argument.endswith('.o') and Path(argument).is_file()}
    output.mkdir(parents=True)
    (output/'tmp').mkdir()
    compile_command[1] = str(HERE/'board_profile.c')
    compile_command[compile_command.index('-o')+1] = str(output/'board_profile.o')
    compile_command[compile_command.index('-MF')+1] = str(output/'board_profile.d')
    link_command[link_command.index(original_board_object)] = str(output/'board_profile.o')
    receipt = {'format': 'r07-r06-profile-static-verification-1', 'status': 'VERIFYING',
               'source_root': str(ROOT), 'production_tree_identity_sha256': sha(HERE/'source_identity.json'),
               'accepted_object_sha256': object_inputs,
               'accepted_build_receipt_sha256': sha(ACCEPTED_BUILD/'rebuild_receipt.json'),
               'original_check_inputs_passed': True, 'accepted_baseline_changes': original_gate,
               'executed_commands': [],
               'diagnostic_initialization': copy.deepcopy(accepted['diagnostic_initialization']),
               'omit_legacy_phase1_trace': True, 'emulator_run': False, 'disc_built': False,
               'physical_saturn_tested': False,
               'scope': 'Static diagnostic-adapter compile and resident link with pinned accepted R06 objects; full original rebuild and exact native equality remain required.'}
    env = driver.base.tool_environment(output)
    env['PYTHONDONTWRITEBYTECODE'] = '1'
    try:
        driver.base.run(compile_command, output, 'compile_diagnostic_adapter.log', env, receipt)
        driver.base.run(link_command, output, 'link_diagnostic.log', env, receipt)
        driver.memory_gate(output, receipt)
        receipt['profile_abi'] = elf_profile(output/'game.elf')
        prior = load(ACCEPTED_BUILD/'memory_admission.json')
        current = receipt['memory_admission']
        receipt['resident_delta_bytes'] = int(current['program_end'], 16)-int(prior['program_end'], 16)
        receipt['accepted_r06_middle_bytes'] = prior['middle_bytes']
        receipt['diagnostic_middle_bytes'] = current['middle_bytes']
        receipt['elf_sha256'] = sha(output/'game.elf')
        receipt['diagnostic_object_sha256'] = sha(output/'board_profile.o')
        receipt['accepted_link_objects_unchanged'] = all(sha(path) == expected for path, expected in object_inputs.items())
        if not receipt['accepted_link_objects_unchanged']:
            raise ValueError('An accepted R06 link object changed')
        receipt['status'] = 'STATIC_PASS_NATIVE_NOT_RUN'
    except BaseException as error:
        receipt.update(status='FAILED_OUTPUTS_PRESERVED', error=str(error), traceback=traceback.format_exc())
        raise
    finally:
        try:
            receipt['all_production_files_unchanged'] = verify_production_identity(identity['production_files'])
        except Exception as error:
            receipt.update(status='FAILED_SOURCE_IDENTITY', all_production_files_unchanged=False,
                           source_identity_error=str(error))
            raise
        finally:
            save(output/'static_receipt.json', receipt)
    print(json.dumps({key: receipt[key] for key in ('status', 'resident_delta_bytes',
                     'accepted_r06_middle_bytes', 'diagnostic_middle_bytes', 'profile_abi',
                     'all_production_files_unchanged', 'accepted_link_objects_unchanged')}, indent=2))


if __name__ == '__main__':
    main()
