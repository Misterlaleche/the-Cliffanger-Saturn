import gzip
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import tempfile
import unittest

HERE = Path(__file__).resolve().parent
BASE = Path(os.environ.get('ER_CONTINUITY_BASE_TOOLS', '/workspace/scratch/5ff592c17efa/native_recovery/continuity_tools'))
SAMPLE = Path(os.environ.get('ER_CAPTURE_SAMPLE', '/workspace/scratch/5ff592c17efa/native_recovery/continuous_r06/run01_live/native/checkpoints/latest_verified.mc0'))


class FastCaptureTests(unittest.TestCase):
    def test_single_mednafen_setting_is_the_only_effective_runtime_difference(self):
        old = (BASE / 'runtime/run_route.py').read_bytes()
        anchor = b"'-filesys.state_comp_level','6'"
        self.assertEqual(old.count(anchor), 1)
        self.assertEqual((HERE / 'runtime/run_route.py').read_bytes(), old.replace(anchor, b"'-filesys.state_comp_level','0'", 1))
        for name in ('run_continuity.py', 'continuity.py', 'runtime/controller.py', 'runtime/native_reader.py',
                     'runtime/transport.py', 'runtime/originals/host_keys.c', 'runtime/originals/inspect_edrandy_state.py'):
            self.assertEqual((HERE / name).read_bytes(), (BASE / name).read_bytes(), name)

    def test_checked_in_runtime_and_derivation_match_the_generator(self):
        from infrastructure import derive
        source = Path(os.environ.get('ER_CONTINUITY_SOURCE_ROOT', str(HERE.parent / 'continuous_r06/work')))
        products, proof = derive(source)
        self.assertEqual(proof, json.loads((HERE / 'runtime/derivation.json').read_text()))
        for name, expected in products.items():
            self.assertEqual((HERE / 'runtime' / name).read_bytes(), expected, name)

    def test_original_state_reader_accepts_raw_and_gzip_0_1_6_with_identical_bytes_and_fields(self):
        original = HERE / 'runtime/originals/inspect_edrandy_state.py'
        spec = importlib.util.spec_from_file_location('original_capture_inspector', original)
        reader = importlib.util.module_from_spec(spec); spec.loader.exec_module(reader)
        original_bytes = SAMPLE.read_bytes()
        raw = gzip.decompress(original_bytes) if original_bytes.startswith(b'\x1f\x8b') else original_bytes
        self.assertEqual(raw[:8], b'MDFNSVST')
        original_sections = reader.state_fields(SAMPLE)
        original_memory = reader.memory(SAMPLE)
        with tempfile.TemporaryDirectory(prefix='capture_levels_') as directory:
            for name, level in (('raw', None), ('gzip0', 0), ('gzip1', 1), ('gzip6', 6)):
                with self.subTest(format=name):
                    path = Path(directory) / (name + '.mc0')
                    encoded = raw if level is None else gzip.compress(raw, compresslevel=level, mtime=0)
                    path.write_bytes(encoded)
                    decoded = encoded if level is None else gzip.decompress(encoded)
                    self.assertEqual(decoded, raw)
                    self.assertEqual(hashlib.sha256(decoded).digest(), hashlib.sha256(raw).digest())
                    self.assertEqual(reader.state_fields(path), original_sections)
                    self.assertEqual(reader.memory(path), original_memory)


if __name__ == '__main__':
    unittest.main()
