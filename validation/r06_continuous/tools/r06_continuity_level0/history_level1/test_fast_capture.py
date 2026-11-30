import gzip
import importlib.util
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
        self.assertEqual((HERE / 'runtime/run_route.py').read_bytes(), old.replace(anchor, b"'-filesys.state_comp_level','1'", 1))
        for name in ('run_continuity.py', 'continuity.py', 'runtime/controller.py', 'runtime/native_reader.py',
                     'runtime/transport.py', 'runtime/originals/host_keys.c', 'runtime/originals/inspect_edrandy_state.py'):
            self.assertEqual((HERE / name).read_bytes(), (BASE / name).read_bytes(), name)

    def test_original_state_reader_accepts_both_levels_with_identical_memory_and_fields(self):
        original = HERE / 'runtime/originals/inspect_edrandy_state.py'
        spec = importlib.util.spec_from_file_location('original_capture_inspector', original)
        reader = importlib.util.module_from_spec(spec); spec.loader.exec_module(reader)
        raw = gzip.decompress(SAMPLE.read_bytes())
        with tempfile.TemporaryDirectory(prefix='capture_levels_') as directory:
            paths = [Path(directory) / ('level%d.mc0' % level) for level in (1, 6)]
            for path, level in zip(paths, (1, 6)):
                path.write_bytes(gzip.compress(raw, compresslevel=level, mtime=0))
            self.assertEqual(reader.state_fields(paths[0]), reader.state_fields(paths[1]))
            self.assertEqual(reader.memory(paths[0]), reader.memory(paths[1]))


if __name__ == '__main__':
    unittest.main()
