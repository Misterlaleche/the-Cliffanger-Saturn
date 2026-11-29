"""Pinned actor prefixes preserve the original CPU/bus and gateway fallback."""
import hashlib
import json
from pathlib import Path
import subprocess
import tempfile
import unittest

from tools.phase567_perf.host_build import ROOT


SUPPORT = Path(__file__).resolve().parents[1] / 'tools/phase567_perf'
LOGIC = ROOT / 'project/logic'
CPU = ROOT / 'phase567/cpu'
PROGRAM_SHA256 = '899cda0a02f78a2adca384162d868a86c0523e904f99f68b64bcdab308538ffe'


def run_commands(commands, output):
    output = Path(output)
    output.mkdir(parents=True, exist_ok=True)
    (output / 'commands.json').write_text(json.dumps(commands, indent=2) + '\n')
    for number, command in enumerate(commands):
        result = subprocess.run(command, cwd=ROOT, capture_output=True, text=True)
        (output / (str(number) + '.stdout.log')).write_text(result.stdout)
        (output / (str(number) + '.stderr.log')).write_text(result.stderr)
        if number < len(commands) - 1:
            result.check_returncode()
    return result


def build_differential(cpu_directory, output):
    output = Path(output)
    output.mkdir(parents=True, exist_ok=True)
    common = ['cc', '-O2', '-std=gnu99', '-DER_TRANSLATE', '-DER13_OVERLAY_HOST_TEST',
              '-DER567_TEST_TRACE', '-I' + str(LOGIC), '-I' + str(LOGIC / 'core/include'),
              '-I' + str(ROOT / 'tools/phase567_perf')]
    frozen = output / 'frozen.o'
    binary = output / 'actor_prefix'
    return run_commands([
        [*common, '-c', str(LOGIC / 'phase34_overlay.c'), '-o', str(frozen)],
        ['objcopy', '--redefine-sym', 'erov_entry=er567_frozen_overlay', str(frozen)],
        [*common, str(SUPPORT / 'actor_prefix_differential.c'),
         str(Path(cpu_directory) / 'er567_overlay.c'), str(frozen),
         *map(str, sorted((LOGIC / 'core/src/m68k').glob('*.c'))), '-o', str(binary)],
        [str(binary)],
    ], output)


def build_gateway(cpu_directory, output):
    output = Path(output)
    output.mkdir(parents=True, exist_ok=True)
    binary = output / 'actor_gateway'
    return run_commands([
        ['cc', '-O1', '-DER_TRANSLATE', '-DER13_OVERLAY_HOST_TEST',
         '-I' + str(LOGIC), '-I' + str(LOGIC / 'core/include'), '-I' + str(cpu_directory),
         str(SUPPORT / 'actor_prefix_gateway.c'),
         *map(str, sorted((LOGIC / 'core/src/m68k').glob('*.c'))), '-o', str(binary)],
        [str(binary)],
    ], output)


class Stage567ActorPrefix(unittest.TestCase):
    def test_original_rom_and_boundary_fixture(self):
        fixture = json.loads((SUPPORT / 'fixtures/actor_prefix_world_v3.json').read_text())
        rom = (ROOT / 'project/cd/PROGRAM.BIN').read_bytes()
        self.assertEqual(hashlib.sha256(rom).hexdigest(), PROGRAM_SHA256)
        self.assertEqual(fixture['program_sha256'], PROGRAM_SHA256)
        for sequence in fixture['sequences']:
            expected = bytes.fromhex(sequence['bytes'])
            self.assertEqual(rom[sequence['start']:sequence['start'] + len(expected)], expected)
        # These are the independent Ghidra boundaries within the two prefixes;
        # the runtime may admit only three of them as complete groups.
        self.assertEqual(fixture['original_instruction_boundaries'],
                         [0x62b56, 0x62b5c, 0x62b60, 0x62b62, 0x62b64, 0x62b68,
                          0x62b7c, 0x62b80, 0x62b82, 0x62b84, 0x62b88])
        self.assertEqual(fixture['admitted_heads'], [0x62b56, 0x62b5c, 0x62b7c])

    def assert_differential(self, result):
        self.assertEqual(result.returncode, 0, result.stderr)
        report = json.loads(result.stdout.splitlines()[-1])
        self.assertGreaterEqual(report['cases'], 1364)
        self.assertGreaterEqual(report['matched'], 1071)
        self.assertGreaterEqual(report['safe_declines'], 293)
        self.assertEqual(report['guards'], 25)
        self.assertEqual(report['core_pins'], 3)

    def assert_gateway(self, result):
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn('actor range precedence', result.stdout)
        self.assertIn('frozen precedence and pending routes preserved', result.stdout)

    def test_actor_matches_original_cpu_bus_flags_and_budget(self):
        with tempfile.TemporaryDirectory() as temporary:
            result = build_differential(CPU, Path(temporary))
        self.assert_differential(result)

    def test_actor_gateway_preserves_precedence_and_fallback(self):
        with tempfile.TemporaryDirectory() as temporary:
            result = build_gateway(CPU, Path(temporary))
        self.assert_gateway(result)


if __name__ == '__main__':
    unittest.main()
