"""Whole-actor public entry preserves every original boundary and bus effect."""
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


def build_and_run(cpu_directory, output):
    output = Path(output)
    output.mkdir(parents=True, exist_ok=True)
    common = ['cc', '-O2', '-std=gnu99', '-DER_TRANSLATE', '-DER13_OVERLAY_HOST_TEST',
              '-DER567_TEST_TRACE', '-I'+str(LOGIC), '-I'+str(LOGIC/'core/include'),
              '-I'+str(ROOT/'tools/phase567_perf')]
    frozen = output/'frozen.o'
    binary = output/'actor_full'
    commands = [
        [*common, '-c', str(LOGIC/'phase34_overlay.c'), '-o', str(frozen)],
        ['objcopy', '--redefine-sym', 'erov_entry=er567_frozen_overlay', str(frozen)],
        [*common, str(SUPPORT/'actor_full_differential.c'),
         str(Path(cpu_directory)/'er567_overlay.c'), str(frozen),
         *map(str, sorted((LOGIC/'core/src/m68k').glob('*.c'))), '-o', str(binary)],
        [str(binary)],
    ]
    (output/'commands.json').write_text(json.dumps(commands, indent=2)+'\n')
    for i, command in enumerate(commands):
        result = subprocess.run(command, cwd=ROOT, capture_output=True, text=True)
        (output/f'{i}.stdout.log').write_text(result.stdout)
        (output/f'{i}.stderr.log').write_text(result.stderr)
        if i < len(commands)-1:
            result.check_returncode()
    return result


class Stage567ActorFull(unittest.TestCase):
    def test_original_actor_rom_and_boundaries(self):
        fixture = json.loads((SUPPORT/'fixtures/actor_full_world_v3.json').read_text())
        rom = (ROOT/'project/cd/PROGRAM.BIN').read_bytes()
        self.assertEqual(hashlib.sha256(rom).hexdigest(), fixture['program_sha256'])
        body = rom[fixture['start']:fixture['end_exclusive']]
        self.assertEqual(body, bytes.fromhex(fixture['bytes']))
        self.assertEqual(hashlib.sha256(body).hexdigest(), fixture['sha256'])
        self.assertEqual((fixture['start'], fixture['end_exclusive'], len(body)), (0x62b56, 0x62c68, 274))
        heads = fixture['original_instruction_boundaries']
        self.assertEqual(len(heads), 77)
        self.assertEqual(heads, sorted(set(heads)))
        self.assertTrue({0x62c00, 0x62c04, 0x62c0a}.issubset(heads))

    def assert_differential(self, result):
        self.assertEqual(result.returncode, 0, result.stderr)
        report = json.loads(result.stdout.splitlines()[-1])
        self.assertGreater(report['cases'], 30000)
        self.assertGreater(report['matched'], 29000)
        self.assertGreater(report['safe_declines'], 300)
        self.assertEqual(report['heads'], 77)
        self.assertEqual(report['guards'], 25)
        self.assertGreater(report['original_steps'], 500000)
        self.assertGreater(report['complete_returns'], 1000)

    def test_public_entry_matches_original_core_bus_and_auxiliary_state(self):
        with tempfile.TemporaryDirectory() as output:
            result = build_and_run(CPU, output)
        self.assert_differential(result)


if __name__ == '__main__':
    unittest.main()
