"""Pin instruction data while preserving live operand reads and actor effects."""
import hashlib
import json
from pathlib import Path
import subprocess
import tempfile
import unittest

from tools.phase567_perf.host_build import ROOT

LOCAL = Path(__file__).resolve().parents[1]
SUPPORT = LOCAL / 'tools/phase567_perf'
CPU = LOCAL / 'phase567/cpu'
LOGIC = ROOT / 'project/logic'


def build_probe(cpu_directory, output):
    output = Path(output)
    output.mkdir(parents=True, exist_ok=True)
    common = ['cc','-O2','-std=gnu99','-DER_TRANSLATE','-DER13_OVERLAY_HOST_TEST',
              '-DER567_TEST_TRACE','-I'+str(LOGIC),'-I'+str(LOGIC/'core/include'),
              '-I'+str(ROOT/'tools/phase567_perf')]
    frozen = output/'frozen.o'
    binary = output/'actor_words_probe'
    commands = [
        [*common,'-c',str(LOGIC/'phase34_overlay.c'),'-o',str(frozen)],
        ['objcopy','--redefine-sym','erov_entry=er567_frozen_overlay',str(frozen)],
        [*common,str(SUPPORT/'actor_words_probe.c'),str(Path(cpu_directory)/'er567_overlay.c'),str(frozen),
         *map(str,sorted((LOGIC/'core/src/m68k').glob('*.c'))),'-o',str(binary)],
        [str(binary)],
    ]
    (output/'commands.json').write_text(json.dumps(commands,indent=2)+'\n')
    for i,command in enumerate(commands):
        result = subprocess.run(command,cwd=ROOT,capture_output=True,text=True)
        (output/f'{i}.stdout.log').write_text(result.stdout)
        (output/f'{i}.stderr.log').write_text(result.stderr)
        result.check_returncode()
    return json.loads(result.stdout)


class Stage567ActorWords(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.temporary = tempfile.TemporaryDirectory()
        cls.report = build_probe(CPU,Path(cls.temporary.name)/'probe')

    @classmethod
    def tearDownClass(cls):
        cls.temporary.cleanup()

    def test_instruction_words_do_not_resolve_rom_repeatedly(self):
        case = self.report['cases'][0]
        self.assertTrue(case['state_ok'])
        self.assertEqual(case['rom_resolutions'], [], 'Immutable MOVE.W opcode/extensions must not resolve ROM on every execution')

    def test_live_indexed_data_is_read_even_inside_the_instruction_interval(self):
        for index,addresses in [(1,[0x62b56]),(2,[0x62b56,0x62b58])]:
            with self.subTest(index=index):
                case = self.report['cases'][index]
                self.assertTrue(case['state_ok'])
                self.assertEqual(case['rom_resolutions'],addresses)

    def test_compiled_words_match_the_independent_original_rom_fixture(self):
        fixture = json.loads((ROOT/'tools/phase567_perf/fixtures/actor_full_world_v3.json').read_text())
        rom = (ROOT/'project/cd/PROGRAM.BIN').read_bytes()
        expected = bytes.fromhex(fixture['bytes'])
        self.assertEqual(hashlib.sha256(rom).hexdigest(),fixture['program_sha256'])
        self.assertEqual(rom[0x62b56:0x62c68],expected)
        with tempfile.TemporaryDirectory() as directory:
            d=Path(directory);generated=d/'generated.inc'
            command=['python3',str(SUPPORT/'gen_actor_words.py'),'--rom',str(ROOT/'project/cd/PROGRAM.BIN'),'--output',str(generated)]
            subprocess.run(command,check=True,capture_output=True)
            first=generated.read_bytes();subprocess.run(command,check=True,capture_output=True)
            self.assertEqual(generated.read_bytes(),first)
            self.assertEqual(first,(CPU/'er567_actor_words.inc').read_bytes())
            source=d/'dump.c';binary=d/'dump'
            source.write_text('#include <stdio.h>\n#include "'+str(CPU/'er567_actor_words.inc')+'"\nint main(void){for(unsigned i=0;i<sizeof er567_actor_words/sizeof *er567_actor_words;i++){putchar(er567_actor_words[i]>>8);putchar(er567_actor_words[i]&255);}return 0;}\n')
            subprocess.run(['cc','-std=c99',str(source),'-o',str(binary)],check=True,capture_output=True)
            emitted=subprocess.check_output([str(binary)])
            self.assertEqual(len(emitted),274)
            self.assertEqual(emitted,expected)

    def test_a_different_or_truncated_rom_does_not_overwrite_output(self):
        rom=(ROOT/'project/cd/PROGRAM.BIN').read_bytes()
        changed=bytearray(rom);changed[0]^=1
        with tempfile.TemporaryDirectory() as directory:
            d=Path(directory);source=d/'rom.bin';output=d/'keep.inc'
            for value in (bytes(changed),rom[:-1]):
                with self.subTest(length=len(value)):
                    source.write_bytes(value);output.write_bytes(b'keep existing output\n')
                    result=subprocess.run(['python3',str(SUPPORT/'gen_actor_words.py'),'--rom',str(source),'--output',str(output)],capture_output=True)
                    self.assertNotEqual(result.returncode,0)
                    self.assertIn(b'World-v3',result.stderr)
                    self.assertEqual(output.read_bytes(),b'keep existing output\n')


if __name__=='__main__':
    unittest.main()
