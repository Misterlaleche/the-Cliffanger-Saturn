"""Link a host probe to the frozen interpreter and the additive R04 overlay."""
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[2]
LOGIC = ROOT / 'project/logic'


def compile_probe(source, destination, extra_flags=()):
    destination = Path(destination).resolve()
    destination.parent.mkdir(parents=True, exist_ok=True)
    common = ['cc', '-O2', '-std=gnu99', '-DER_TRANSLATE',
              '-DER13_OVERLAY_HOST_TEST', '-DER567_TEST_TRACE',
              '-I'+str(LOGIC), '-I'+str(LOGIC/'core/include'), *extra_flags]
    frozen = destination.with_suffix('.frozen.o')
    subprocess.run([*common, '-c', LOGIC/'phase34_overlay.c', '-o', frozen], check=True)
    subprocess.run(['objcopy', '--redefine-sym', 'erov_entry=er567_frozen_overlay', frozen], check=True)
    subprocess.run([*common, source, ROOT/'phase567/cpu/er567_overlay.c', frozen,
                    *sorted((LOGIC/'core/src/m68k').glob('*.c')), '-o', destination],
                   check=True, cwd=ROOT)
    return destination
