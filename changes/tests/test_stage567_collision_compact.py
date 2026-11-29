"""Collision metadata must decode the pinned corpus within its smaller budget."""
import hashlib
import importlib.util
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[1]
CPU = ROOT / 'phase567/cpu'
TOOLS = ROOT / 'tools/phase567_perf'
GENERATOR = TOOLS / 'gen_collision_compact.py'
GENERATED = CPU / 'er567_collision_compact.inc'
ROM = ROOT / 'project/cd/PROGRAM.BIN'
PCS = TOOLS / 'collision_original_pcs.inc'
PROGRAM_SHA256 = '899cda0a02f78a2adca384162d868a86c0523e904f99f68b64bcdab308538ffe'


def original_arrays():
    """Read unchanged pre-compaction fixtures, never the new generator."""
    words_source = (CPU / 'er567_collision_words.inc').read_text()
    dispatch_source = (CPU / 'er567_collision_dispatch.inc').read_text()
    words_body = re.search(r'er567_col_words\[\]\s*=\s*\{(.*?)\}',
                           words_source, re.S).group(1)
    dispatch_body = re.search(r'er567_col_dispatch\[1107\]\s*=\s*\{(.*?)\}',
                              dispatch_source, re.S).group(1)
    words = [int(value, 16) for value in re.findall(r'0x[0-9a-fA-F]+', words_body)]
    handlers = [int(value) for value in re.findall(r'\d+', dispatch_body)]
    return handlers, words


PROBE = r'''
#include <stdio.h>
#ifdef ER567_COMPACT_BASELINE
#include "er567_collision_words.inc"
#include "er567_collision_dispatch.inc"
#else
#include "er567_collision_compact.inc"
#endif
int main(void)
{
#ifdef ER567_COMPACT_BASELINE
 unsigned count=sizeof(er567_col_dispatch)/sizeof(er567_col_dispatch[0]);
 printf("%u %u\n",count,(unsigned)(sizeof(er567_col_dispatch)+sizeof(er567_col_words)));
 for(unsigned i=0;i<count;i++)
  printf("%u %u %u %u\n",i,(unsigned)er567_col_dispatch[i],
   (unsigned)er567_col_words[i],(unsigned)er567_col_words[i]);
#else
 unsigned count=sizeof(er567_col_tokens)/sizeof(er567_col_tokens[0]);
 printf("%u %u\n",count,(unsigned)(sizeof(er567_col_tokens)+
  sizeof(er567_col_handlers)+sizeof(er567_col_values)));
 for(unsigned i=0;i<count;i++){
  unsigned token=er567_col_tokens[i];
  if(token>=sizeof(er567_col_handlers)/sizeof(er567_col_handlers[0]) ||
     token>=sizeof(er567_col_values)/sizeof(er567_col_values[0]))return 9;
  printf("%u %u %u %u\n",i,(unsigned)er567_col_handlers[token],
   (unsigned)er567_col_values[token],er567_col_word(i));
 }
#endif
 return 0;
}
'''


class Stage567CollisionCompact(unittest.TestCase):
    def load_generator(self):
        self.assertTrue(GENERATOR.is_file(), 'Pinned compact collision generator missing')
        spec = importlib.util.spec_from_file_location('collision_compact_test', GENERATOR)
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        return module

    def test_compiled_metadata_preserves_every_word_and_fits_actor_budget(self):
        """Wrong handler/extension data or excess storage blocks the larger actor image."""
        rom = ROM.read_bytes()
        self.assertEqual(hashlib.sha256(rom).hexdigest(), PROGRAM_SHA256)
        expected_handlers, expected_words = original_arrays()
        self.assertEqual(len(expected_words), 1107)
        self.assertEqual(len(expected_handlers), 1107)
        self.assertEqual(b''.join(word.to_bytes(2, 'big') for word in expected_words),
                         rom[0x518:0xdbe])
        with tempfile.TemporaryDirectory() as temporary:
            source = Path(temporary) / 'decode.c'
            binary = Path(temporary) / 'decode'
            source.write_text(PROBE)
            command = ['cc', '-O2', '-std=c99', '-Wall', '-Wextra', '-Werror',
                       '-I' + str(CPU), str(source), '-o', str(binary)]
            if os.environ.get('ER567_COMPACT_BASELINE') == '1':
                command.append('-DER567_COMPACT_BASELINE')
            subprocess.run(command, check=True)
            result = subprocess.run([str(binary)], capture_output=True, text=True)
            self.assertEqual(result.returncode, 0, result.stderr)
        lines = result.stdout.splitlines()
        count, storage = map(int, lines[0].split())
        self.assertEqual(count, 1107)
        self.assertEqual(len(lines), 1108)
        actual_heads = []
        for index, line in enumerate(lines[1:]):
            actual_index, handler, word, accessor_word = map(int, line.split())
            self.assertEqual(actual_index, index)
            self.assertEqual((handler, word), (expected_handlers[index], expected_words[index]),
                             'Decoded pair differs at PC %06x' % (0x518 + index * 2))
            self.assertEqual(accessor_word, expected_words[index],
                             'Extension-word accessor differs at slot %d' % index)
            if handler:
                actual_heads.append(0x518 + index * 2)
        expected_heads = [int(value, 16) for value in re.findall(r'0x[0-9a-f]+', PCS.read_text())]
        self.assertEqual(actual_heads, expected_heads)
        self.assertEqual(len(actual_heads), 693)
        self.assertEqual(count - len(actual_heads), 414)
        # Exact decoded data is established first. R05's real 3321-byte arrays
        # fail here; the new actor budget needs this prerequisite independently.
        self.assertLessEqual(storage, 1600,
                             'Collision metadata leaves insufficient room for the actor extension')

    def test_pair_key_preserves_declined_duplicate_words(self):
        """A word-only dictionary must not admit an opcode appearing as extension data."""
        generator = self.load_generator()
        pairs = ((4, 0x343c), (0, 0x343c), (4, 0x343c), (0, 0x180))
        tokens, handlers, words = generator.pack_pairs(pairs)
        self.assertEqual([(handlers[token], words[token]) for token in tokens], list(pairs))
        self.assertNotEqual(tokens[0], tokens[1])
        self.assertEqual(tokens[0], tokens[2])

    def test_full_pinned_corpus_uses_144_pairs_and_deterministic_tokens(self):
        """Missing extension slots or destination-dependent output must fail."""
        generator = self.load_generator()
        tables = generator.build_compact(ROM.read_bytes(), generator.read_boundaries(PCS))
        tokens, handlers, words = tables
        self.assertEqual((len(tokens), len(handlers), len(words)), (1107, 144, 144))
        old_handlers, old_words = original_arrays()
        self.assertEqual([(handlers[token], words[token]) for token in tokens],
                         list(zip(old_handlers, old_words)))
        with tempfile.TemporaryDirectory() as temporary:
            outputs = [Path(temporary) / 'first.inc', Path(temporary) / 'second.inc']
            for output in outputs:
                subprocess.run([sys.executable, str(GENERATOR), '--output', str(output)],
                               check=True, capture_output=True, text=True)
            self.assertEqual(outputs[0].read_bytes(), outputs[1].read_bytes())
            self.assertEqual(outputs[0].read_bytes(), GENERATED.read_bytes())

    def test_changed_rom_is_rejected_before_existing_output_is_replaced(self):
        """ROM changes inside or outside collision code cannot publish new tables."""
        self.load_generator()
        with tempfile.TemporaryDirectory() as temporary:
            changed = Path(temporary) / 'PROGRAM.BIN'
            output = Path(temporary) / 'compact.inc'
            for address in (0x518, 0xf0000):
                rom = bytearray(ROM.read_bytes())
                rom[address] ^= 1
                changed.write_bytes(rom)
                output.write_bytes(b'existing output\n')
                result = subprocess.run([sys.executable, str(GENERATOR), '--rom', str(changed),
                                         '--output', str(output)], capture_output=True, text=True)
                self.assertNotEqual(result.returncode, 0)
                self.assertIn('SHA256', result.stderr)
                self.assertEqual(output.read_bytes(), b'existing output\n')

    def test_changed_boundaries_are_rejected_before_existing_output_is_replaced(self):
        """A substituted extension, missing head or reordered fixture cannot publish data."""
        generator = self.load_generator()
        pcs = generator.read_boundaries(PCS)
        changed = list(pcs)
        changed[0] = 0x51a
        for invalid in (changed, pcs[:-1], tuple(reversed(pcs))):
            with self.assertRaisesRegex(ValueError, 'boundar'):
                generator.build_compact(ROM.read_bytes(), invalid)
        with tempfile.TemporaryDirectory() as temporary:
            fixture = Path(temporary) / 'boundaries.inc'
            fixture.write_text('static const unsigned collision_original_pcs[]={\n' +
                               ','.join(hex(pc) for pc in changed) + '\n};\n')
            output = Path(temporary) / 'compact.inc'
            output.write_bytes(b'existing output\n')
            result = subprocess.run([sys.executable, str(GENERATOR), '--boundaries', str(fixture),
                                     '--output', str(output)], capture_output=True, text=True)
            self.assertNotEqual(result.returncode, 0)
            self.assertIn('boundar', result.stderr)
            self.assertEqual(output.read_bytes(), b'existing output\n')


if __name__ == '__main__':
    unittest.main()
