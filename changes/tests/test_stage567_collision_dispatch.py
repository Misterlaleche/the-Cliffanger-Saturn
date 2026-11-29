"""The generated collision dispatch must retain the independent ROM boundaries."""
import importlib.util
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[1]
GENERATOR = ROOT / 'tools/phase567_perf/gen_collision_dispatch.py'
ROM = ROOT / 'project/cd/PROGRAM.BIN'
PCS = ROOT / 'tools/phase567_perf/collision_original_pcs.inc'
GENERATED = ROOT / 'phase567/cpu/er567_collision_dispatch.inc'


class Stage567CollisionDispatch(unittest.TestCase):
    def load_generator(self):
        self.assertTrue(GENERATOR.is_file(), 'The ROM-pinned collision dispatch generator is missing')
        spec = importlib.util.spec_from_file_location('collision_dispatch_generator_test', GENERATOR)
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        return module

    def test_table_admits_all_original_boundaries_and_no_extension_words(self):
        """A missing head or any extension-word admission must fail."""
        generator = self.load_generator()
        # This fixture comes from the original Ghidra boundaries, not the decoder.
        pcs = [int(value, 16) for value in re.findall(r'0x[0-9a-f]+', PCS.read_text())]
        table = generator.build_dispatch(ROM.read_bytes(), pcs)
        self.assertEqual(len(table), 1107)
        self.assertEqual(len(pcs), 693)
        self.assertEqual([0x518 + 2 * i for i, handler in enumerate(table) if handler], pcs)
        self.assertTrue(all(0 <= handler <= 37 for handler in table))

    def test_known_instruction_heads_select_their_original_operation(self):
        """Misrouting a supported opcode to another body must fail."""
        generator = self.load_generator()
        table = generator.build_dispatch(ROM.read_bytes(), generator.read_boundaries(PCS))
        expected = {
            0x518: 'MOVE_IMM_W', 0x51c: 'MOVE_REG_W', 0x51e: 'SUB_DISP_A6_W',
            0x54a: 'LEA_ABS_L', 0x562: 'MOVEQ', 0x582: 'BRANCH_Z',
            0x5a6: 'BCLR_IMM', 0x98a: 'MOVE_IMM_W', 0xa02: 'STORE_POSTINC_A4_W',
            0xa0a: 'MOVE_IMM_W', 0xdba: 'MOVEQ',
        }
        for pc, name in expected.items():
            with self.subTest(pc=hex(pc)):
                self.assertEqual(generator.HANDLER_NAMES[table[(pc - 0x518) // 2]], name)
        for pc in (0x51a, 0x56a, 0x776, 0xdbc):
            with self.subTest(rejected_pc=hex(pc)):
                self.assertEqual(table[(pc - 0x518) // 2], 0)

    def test_unknown_opcodes_are_rejected(self):
        """MOVEM, RTS, unrelated branches and illegal words must decline."""
        generator = self.load_generator()
        for opcode in (0x0000, 0x4cdf, 0x4e75, 0x6100, 0x6802, 0xffff):
            with self.subTest(opcode=hex(opcode)):
                self.assertEqual(generator.handler_for_opcode(opcode), 0)
        for opcode, expected in ((0x6602, 'BRANCH_Z'), (0x67fa, 'BRANCH_Z'),
                                 (0x6000, 'BRA'), (0x60fa, 'BRA'),
                                 (0x7000, 'MOVEQ'), (0x7eff, 'MOVEQ')):
            with self.subTest(opcode=hex(opcode)):
                self.assertEqual(generator.HANDLER_NAMES[generator.handler_for_opcode(opcode)], expected)

    def test_corrupt_rom_is_rejected_before_output_is_replaced(self):
        """A changed ROM, including changes outside this routine, cannot emit a table."""
        self.load_generator()
        with tempfile.TemporaryDirectory() as temp:
            changed = Path(temp) / 'PROGRAM.BIN'
            output = Path(temp) / 'dispatch.inc'
            for address in (0x518, 0xf0000):
                rom = bytearray(ROM.read_bytes())
                rom[address] ^= 1
                changed.write_bytes(rom)
                output.write_text('existing output\n')
                result = subprocess.run([sys.executable, str(GENERATOR), '--rom', str(changed),
                                         '--output', str(output)], capture_output=True, text=True)
                self.assertNotEqual(result.returncode, 0)
                self.assertIn('SHA256', result.stderr)
                self.assertEqual(output.read_text(), 'existing output\n')

    def test_changed_boundary_fixture_is_rejected(self):
        """An extension substituted for a real head cannot silently be authorized."""
        generator = self.load_generator()
        pcs = generator.read_boundaries(PCS)
        changed = list(pcs)
        changed[0] = 0x51a
        with self.assertRaisesRegex(ValueError, 'boundar'):
            generator.build_dispatch(ROM.read_bytes(), changed)
        with self.assertRaisesRegex(ValueError, 'boundar'):
            generator.build_dispatch(ROM.read_bytes(), pcs[:-1])

    def test_generation_is_reproducible_and_matches_the_consumed_header(self):
        """A stale checked-in table or output depending on its destination must fail."""
        self.load_generator()
        with tempfile.TemporaryDirectory() as temp:
            first = Path(temp) / 'first.inc'
            second = Path(temp) / 'second.inc'
            for output in (first, second):
                subprocess.run([sys.executable, str(GENERATOR), '--output', str(output)], check=True)
            self.assertEqual(first.read_bytes(), second.read_bytes())
            self.assertEqual(first.read_bytes(), GENERATED.read_bytes())


if __name__ == '__main__':
    unittest.main()
