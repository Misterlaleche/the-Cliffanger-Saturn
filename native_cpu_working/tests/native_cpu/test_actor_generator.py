"""Generator contract: source drift must never publish a partial CPU module."""
from pathlib import Path
import importlib.util
import json
import os
import tempfile
import unittest


CANDIDATE = Path(__file__).resolve().parents[2]
REFERENCE = Path(os.environ.get('ER_NATIVE_SOURCE_ROOT', CANDIDATE))
INPUTS = (
    'project/cd/PROGRAM.BIN',
    'project/logic/fast_cpu.inc',
    'project/logic/fast_fault.inc',
    'project/logic/legacy_membership.inc',
)


class ActorGenerator(unittest.TestCase):
    def generator(self):
        source = CANDIDATE/'tools/native_cpu/gen_actor_aot.py'
        if not source.is_file():
            self.fail('The actor generator is not implemented; no reproducible native module can be produced')
        spec = importlib.util.spec_from_file_location('actor_aot_generator', source)
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        return module

    def source_copy(self, destination):
        for relative in INPUTS:
            target = destination/relative
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes((REFERENCE/relative).read_bytes())

    def test_pinned_regions_reproduce_and_check_without_writing(self):
        generator = self.generator()
        with tempfile.TemporaryDirectory() as temporary:
            output = Path(temporary)/'out'
            manifest = generator.generate(REFERENCE, output)
            self.assertEqual(manifest['head_count'], 78)
            self.assertEqual(manifest['regions'], [
                {'start': 0x60510, 'end_exclusive': 0x60608, 'head_count': 62},
                {'start': 0x6090a, 'end_exclusive': 0x60940, 'head_count': 16},
            ])
            self.assertEqual(manifest['head_pcs'][0], 0x60510)
            self.assertEqual(manifest['head_pcs'][61], 0x60606)
            self.assertEqual(manifest['head_pcs'][62], 0x6090a)
            self.assertEqual(manifest['head_pcs'][-1], 0x6093e)
            before = {p.relative_to(output): (p.read_bytes(), p.stat().st_mtime_ns)
                      for p in output.rglob('*') if p.is_file()}
            self.assertEqual(generator.generate(REFERENCE, output, check=True), manifest)
            after = {p.relative_to(output): (p.read_bytes(), p.stat().st_mtime_ns)
                     for p in output.rglob('*') if p.is_file()}
            self.assertEqual(before, after)

    def test_rom_or_semantic_primitive_drift_rejected_before_publication(self):
        generator = self.generator()
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)/'root'
            output = Path(temporary)/'out'
            output.mkdir()
            marker = output/'keep.txt'
            marker.write_text('preexisting output')
            self.source_copy(root)
            for relative in INPUTS:
                path = root/relative
                original = path.read_bytes()
                mutated = bytearray(original)
                offset = 0x60510 if relative.endswith('PROGRAM.BIN') else len(mutated)//2
                mutated[offset] ^= 1
                path.write_bytes(mutated)
                with self.assertRaisesRegex(ValueError, 'SHA256|pin|identity'):
                    generator.generate(root, output)
                self.assertEqual(list(output.iterdir()), [marker])
                self.assertEqual(marker.read_text(), 'preexisting output')
                path.write_bytes(original)

    def test_truncated_rom_rejected_before_publication(self):
        generator = self.generator()
        with tempfile.TemporaryDirectory() as temporary:
            root, output = Path(temporary)/'root', Path(temporary)/'out'
            self.source_copy(root)
            path = root/'project/cd/PROGRAM.BIN'
            path.write_bytes(path.read_bytes()[:-1])
            with self.assertRaisesRegex(ValueError, 'size|SHA256|pin|identity'):
                generator.generate(root, output)
            self.assertFalse(output.exists())

    def test_check_rejects_tampered_native_output_without_overwriting(self):
        generator = self.generator()
        with tempfile.TemporaryDirectory() as temporary:
            output = Path(temporary)/'out'
            generator.generate(REFERENCE, output)
            path = output/'phase567/cpu/er_native_actor_aot.inc'
            damaged = path.read_bytes()+b'\n/* damaged */\n'
            path.write_bytes(damaged)
            with self.assertRaisesRegex(ValueError, 'differs|mismatch'):
                generator.generate(REFERENCE, output, check=True)
            self.assertEqual(path.read_bytes(), damaged)


if __name__ == '__main__':
    unittest.main()
