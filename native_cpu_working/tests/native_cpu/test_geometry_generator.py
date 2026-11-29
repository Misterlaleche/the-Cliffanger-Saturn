"""Reproducible geometry specialization rejects source drift before publishing."""
from pathlib import Path
import importlib.util
import os
import json
import subprocess
import sys
import tempfile
import unittest

CANDIDATE = Path(__file__).resolve().parents[2]
REFERENCE = Path(os.environ.get('ER_NATIVE_SOURCE_ROOT', str(CANDIDATE)))
INPUTS = ('project/cd/PROGRAM.BIN', 'project/logic/fast_cpu.inc',
          'project/logic/fast_fault.inc', 'project/logic/legacy_membership.inc')


class GeometryGeneratorTests(unittest.TestCase):
    def generator(self):
        path = CANDIDATE/'tools/native_cpu/gen_geometry_aot.py'
        self.assertTrue(path.is_file(), 'The geometry generator is missing')
        spec = importlib.util.spec_from_file_location('tested_geometry_generator', path)
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        return module

    def source_copy(self, root):
        for name in INPUTS:
            target = root/name
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes((REFERENCE/name).read_bytes())

    def test_reproduces_150_exact_observed_heads_without_mutating_check(self):
        module = self.generator()
        with tempfile.TemporaryDirectory() as temporary:
            output = Path(temporary)/'output'
            manifest = module.generate(REFERENCE, output)
            self.assertEqual(manifest['head_count'], 150)
            self.assertEqual(manifest['head_pcs'][0], 0x2376)
            self.assertIn(0x2a1c, manifest['head_pcs'])
            self.assertIn(0x2af8, manifest['head_pcs'])
            self.assertEqual(manifest['head_pcs'][-1], 0x2b66)
            before = {p.relative_to(output):(p.read_bytes(),p.stat().st_mtime_ns)
                      for p in output.rglob('*') if p.is_file()}
            self.assertEqual(module.generate(REFERENCE, output, check=True), manifest)
            self.assertEqual(before, {p.relative_to(output):(p.read_bytes(),p.stat().st_mtime_ns)
                                     for p in output.rglob('*') if p.is_file()})

    def test_refuses_each_changed_semantic_input_before_publishing(self):
        module = self.generator()
        with tempfile.TemporaryDirectory() as temporary:
            root, output = Path(temporary)/'root', Path(temporary)/'output'
            self.source_copy(root)
            for name in INPUTS:
                path = root/name
                original = path.read_bytes()
                changed = bytearray(original)
                changed[0x2902 if name.endswith('PROGRAM.BIN') else len(changed)//2] ^= 1
                path.write_bytes(changed)
                with self.assertRaisesRegex(ValueError, 'pin|SHA256|identity'):
                    module.generate(root, output)
                self.assertFalse(output.exists())
                path.write_bytes(original)

    def test_refuses_changed_output_without_overwriting(self):
        module = self.generator()
        with tempfile.TemporaryDirectory() as temporary:
            output = Path(temporary)/'output'
            module.generate(REFERENCE, output)
            path = output/'phase567/cpu/er_native_geometry_aot.inc'
            modified = path.read_text()+'\n/* unexpected */\n'
            path.write_text(modified)
            with self.assertRaisesRegex(ValueError, 'differs|mismatch'):
                module.generate(REFERENCE, output, check=True)
            self.assertEqual(path.read_text(), modified)

    def test_original_dynamic_primitive_and_core_match_real_native_execution(self):
        """Catch any changed CPU/bus/cycle/exception behavior at every new head."""
        runner = CANDIDATE/'tests/native_cpu/run_geometry_differential.py'
        completed = subprocess.run([sys.executable, '-B', str(runner),
                                    '--baseline', str(REFERENCE)],
                                   text=True, stdout=subprocess.PIPE,
                                   stderr=subprocess.STDOUT, timeout=180)
        self.assertEqual(completed.returncode, 0, completed.stdout)
        result = json.loads(completed.stdout)['result']
        self.assertEqual(result['heads'], 150)
        self.assertEqual(result['failures'], 0)
        self.assertEqual(result['primitive_exact_matches'], result['cases'])
        self.assertGreater(result['core_architecture_matches'], 100000)


if __name__ == '__main__':
    unittest.main()
