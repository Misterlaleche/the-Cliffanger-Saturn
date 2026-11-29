"""Full long-scroll groups must preserve original CPU, bus and source callbacks."""
import hashlib
import json
from pathlib import Path
import subprocess
import tempfile
import unittest

from tools.phase567_perf.host_build import ROOT


SUPPORT = Path(__file__).resolve().parents[1] / 'tools/phase567_perf'
LOGIC = ROOT / 'project/logic'
OVERLAY_SOURCE = ROOT / 'phase567/cpu/er567_overlay.c'
ORIGINAL_SHA256 = '68f8688338b47d2eaa4f1868ddc4646b7743b92ac3e3e197e126096cadbc0d19'


def build_and_run(overlay_source, output):
    """Use the normal host recipe and one small pinned original-kernel wrapper."""
    output = Path(output)
    output.mkdir(parents=True, exist_ok=True)
    frozen = output / 'frozen.o'
    binary = output / 'scroll_fusion'
    common = ['cc', '-O2', '-std=gnu99', '-DER_TRANSLATE', '-DER13_OVERLAY_HOST_TEST',
              '-DER567_TEST_TRACE', '-DER567_TEST_FUSION', '-I' + str(LOGIC),
              '-I' + str(LOGIC / 'core/include'), '-I' + str(ROOT / 'tools/phase567_perf')]
    commands = [
        [*common, '-c', str(LOGIC / 'phase34_overlay.c'), '-o', str(frozen)],
        ['objcopy', '--redefine-sym', 'erov_entry=er567_frozen_overlay', str(frozen)],
        [*common, str(SUPPORT / 'scroll_fusion_differential.c'),
         str(SUPPORT / 'scroll_fusion_r04.c'), str(overlay_source), str(frozen),
         *map(str, sorted((LOGIC / 'core/src/m68k').glob('*.c'))), '-o', str(binary)],
        [str(binary)],
    ]
    (output / 'commands.json').write_text(json.dumps(commands, indent=2) + '\n')
    for number, command in enumerate(commands):
        result = subprocess.run(command, cwd=ROOT, capture_output=True, text=True)
        (output / (str(number) + '.stdout.log')).write_text(result.stdout)
        (output / (str(number) + '.stderr.log')).write_text(result.stderr)
        if number < len(commands) - 1:
            result.check_returncode()
    return result


class Stage567ScrollFusion(unittest.TestCase):
    def test_original_scroll_fixture_is_pinned(self):
        fixture = SUPPORT / 'fixtures/er567_scroll_r04.inc'
        self.assertEqual(hashlib.sha256(fixture.read_bytes()).hexdigest(), ORIGINAL_SHA256)

    def assert_differential_result(self, process):
        self.assertEqual(process.returncode, 0, process.stderr)
        original, directed = [json.loads(line) for line in process.stdout.splitlines()]
        self.assertGreaterEqual(original['matched'], 40000)
        self.assertGreaterEqual(original['safe_declines'], 15)
        self.assertEqual(original['guards'], 25)
        self.assertEqual(original['positive_phase_pairs'], 4)
        self.assertEqual(directed['directed_cases'], 243)
        self.assertEqual(directed['controlled_value_cases'], 512)
        self.assertEqual(directed['callback_cases'], 28)
        self.assertGreater(directed['fused_groups'], 0)

    def test_fused_scroll_preserves_cpu_bus_and_source_callback_boundaries(self):
        with tempfile.TemporaryDirectory() as temporary:
            process = build_and_run(OVERLAY_SOURCE, Path(temporary))
        self.assert_differential_result(process)


if __name__ == '__main__':
    unittest.main()
