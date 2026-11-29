"""The inline adapter must be mechanically reversible to the accepted core."""
from pathlib import Path
import importlib.util
import os
import tempfile
import unittest


HERE = Path(__file__).resolve().parents[2]
ROOT = Path(os.environ.get('ER_NATIVE_SOURCE_ROOT', HERE))
SOURCE = 'project/logic/fast_cpu.inc'
OUTPUT = 'phase567/cpu/er_native_semantics.inc'


class SemanticAdapterContract(unittest.TestCase):
    def generator(self):
        path = HERE / 'tools/native_cpu/gen_aot_semantics.py'
        if not path.is_file():
            self.fail('The reversible semantic adapter generator does not exist')
        spec = importlib.util.spec_from_file_location('semantic_aot_generator', path)
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        return module

    def test_exact_inverse_proof_and_nonwriting_reproduction(self):
        module = self.generator()
        with tempfile.TemporaryDirectory() as temporary:
            output = Path(temporary) / 'out'
            manifest = module.generate(ROOT, output)
            self.assertEqual(manifest['function_count'], 15)
            source = (ROOT / SOURCE).read_text()
            adapter = (output / OUTPUT).read_text()
            proof = module.prove_adapter(source, adapter)
            self.assertEqual(len(proof), 15)
            self.assertTrue(all(p['inverse_exact'] for p in proof))
            self.assertEqual(proof, manifest['inverse_proof'])
            before = {p.relative_to(output): (p.read_bytes(), p.stat().st_mtime_ns)
                      for p in output.rglob('*') if p.is_file()}
            self.assertEqual(module.generate(ROOT, output, check=True), manifest)
            after = {p.relative_to(output): (p.read_bytes(), p.stat().st_mtime_ns)
                     for p in output.rglob('*') if p.is_file()}
            self.assertEqual(before, after)

    def test_cycle_and_memory_guard_mutations_fail_structural_proof(self):
        module = self.generator()
        with tempfile.TemporaryDirectory() as temporary:
            output = Path(temporary)
            module.generate(ROOT, output)
            source, adapter = (ROOT / SOURCE).read_text(), (output / OUTPUT).read_text()
            for old, new in [('cpu.cycles_remaining-=cost;', 'cpu.cycles_remaining-=cost+1;'),
                             ('address<=0x198000u-size', 'address<=0x198000u')]:
                self.assertIn(old, adapter)
                with self.assertRaisesRegex(ValueError, 'inverse|body|semantic'):
                    module.prove_adapter(source, adapter.replace(old, new, 1))

    def test_original_helper_binding_cannot_hide_behind_inverse_renaming(self):
        module = self.generator()
        with tempfile.TemporaryDirectory() as temporary:
            output = Path(temporary)
            module.generate(ROOT, output)
            source, adapter = (ROOT / SOURCE).read_text(), (output / OUTPUT).read_text()
            old = 'if(!er_aot_operand(&ea,code,size,&next,1))return 0;'
            self.assertIn(old, adapter)
            mutated = adapter.replace(old, old.replace('er_aot_operand', 'er10_operand'), 1)
            with self.assertRaisesRegex(ValueError, 'binding|original|helper'):
                module.prove_adapter(source, mutated)

    def test_inline_attribute_mutation_fails_proof(self):
        module = self.generator()
        with tempfile.TemporaryDirectory() as temporary:
            output = Path(temporary)
            module.generate(ROOT, output)
            source, adapter = (ROOT / SOURCE).read_text(), (output / OUTPUT).read_text()
            with self.assertRaisesRegex(ValueError, 'inline|declaration|attribute'):
                module.prove_adapter(source, adapter.replace('always_inline', 'noinline', 1))

    def test_pinned_source_drift_is_rejected_before_publication(self):
        module = self.generator()
        with tempfile.TemporaryDirectory() as temporary:
            root, output = Path(temporary) / 'root', Path(temporary) / 'out'
            path = root / SOURCE
            path.parent.mkdir(parents=True)
            path.write_bytes((ROOT / SOURCE).read_bytes().replace(b'cost=16;', b'cost=17;', 1))
            with self.assertRaisesRegex(ValueError, 'SHA256|pin'):
                module.generate(root, output)
            self.assertFalse(output.exists())

    def test_check_detects_tampered_output_without_overwriting_it(self):
        module = self.generator()
        with tempfile.TemporaryDirectory() as temporary:
            output = Path(temporary)
            module.generate(ROOT, output)
            path = output / OUTPUT
            damaged = path.read_text().replace('cpu.cycles_remaining-=cost;',
                                               'cpu.cycles_remaining-=cost+1;', 1)
            path.write_text(damaged)
            with self.assertRaisesRegex(ValueError, 'differs|mismatch'):
                module.generate(ROOT, output, check=True)
            self.assertEqual(path.read_text(), damaged)


if __name__ == '__main__':
    unittest.main()
