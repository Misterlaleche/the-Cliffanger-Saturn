"""Bound native compiler graphs without changing the public execution prefix."""
from pathlib import Path
import importlib.util
import os
import subprocess
import tempfile
import unittest


HERE = Path(__file__).resolve().parents[2]
ROOT = Path(os.environ.get('ER_NATIVE_SOURCE_ROOT', HERE))


def load(path, name):
    spec = importlib.util.spec_from_file_location(name, path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


class NativeChunkContract(unittest.TestCase):
    def emitter(self):
        path = HERE / 'tools/native_cpu/native_chunks.py'
        if not path.is_file():
            self.fail('The bounded native chunk emitter is not implemented')
        return load(path, 'tested_native_chunks')

    def test_real_regions_are_bounded_and_preserve_every_entry(self):
        self.emitter()
        with tempfile.TemporaryDirectory() as temporary:
            for family, sizes in [('actor', [32, 30, 16]), ('geometry', [32, 25, 32, 32, 29])]:
                generator = load(HERE / f'tools/native_cpu/gen_{family}_aot.py', f'tested_{family}_chunks')
                manifest = generator.generate(ROOT, Path(temporary) / family)
                topology = manifest['chunking']
                self.assertEqual(topology['maximum_heads_per_chunk'], 32)
                self.assertEqual([c['head_count'] for c in topology['chunks']], sizes)
                heads = [pc for chunk in topology['chunks'] for pc in chunk['head_pcs']]
                self.assertEqual(heads, manifest['head_pcs'])
                self.assertEqual(len(set(heads)), manifest['head_count'])
                self.assertEqual(topology['private_transition_result'], 4)
                self.assertEqual(topology['public_results'], [0, 1, 3])
                self.assertTrue(topology['control_transfers_exit'])

    def test_real_generators_reproduce_without_writing(self):
        self.emitter()
        with tempfile.TemporaryDirectory() as temporary:
            for family in ('actor', 'geometry'):
                generator = load(HERE / f'tools/native_cpu/gen_{family}_aot.py', f'checked_{family}_chunks')
                output = Path(temporary) / family
                expected = generator.generate(ROOT, output)
                before = {p.relative_to(output): (p.read_bytes(), p.stat().st_mtime_ns)
                          for p in output.rglob('*') if p.is_file()}
                self.assertEqual(generator.generate(ROOT, output, check=True), expected)
                after = {p.relative_to(output): (p.read_bytes(), p.stat().st_mtime_ns)
                         for p in output.rglob('*') if p.is_file()}
                self.assertEqual(before, after)

    def test_compiled_dispatch_preserves_progress_budget_controls_and_declines(self):
        emitter = self.emitter()
        instructions = [
            {'pc': 0x1000, 'opcode': 0x4e71, 'successors': [0x1002], 'control_exit': False},
            {'pc': 0x1002, 'opcode': 0x4e71, 'successors': [0x1004], 'control_exit': False},
            {'pc': 0x1004, 'opcode': 0x4e71, 'successors': [0x1006], 'control_exit': False},
            {'pc': 0x1006, 'opcode': 0x4e75, 'successors': [0x1000], 'control_exit': True},
        ]
        body, topology = emitter.render_chunks('actor', instructions, [(0x1000, 0x1008)], max_heads=2)
        self.assertEqual([c['head_count'] for c in topology['chunks']], [2, 2])
        fixture = r'''
#include <stdio.h>
#define ER_NATIVE_SEMANTICS_INCLUDED 1
enum {ER11_PREFIX_REJECT=3};
static struct {unsigned pc;int cycles_remaining;} cpu;
static unsigned rejected,device,attempts,retired,preflight;
static inline int er_aot_instruction(unsigned pc,unsigned op,unsigned *pending)
{
 (void)pending;attempts++;
 if(pc==rejected){preflight++;return 0;}
 cpu.pc=op==0x4e75?0x1000:pc+2;cpu.cycles_remaining-=4;retired++;
 return pc==device?3:1;
}
'''
        fixture += body
        fixture += r'''
static int run(unsigned pc,int budget,unsigned reject,unsigned boundary,int want,
               unsigned wanted_pc,int remaining,unsigned count,unsigned tries,unsigned reads)
{
 cpu.pc=pc;cpu.cycles_remaining=budget;rejected=reject;device=boundary;
 attempts=retired=preflight=0;
 int result=er_native_actor_run(pc);
 if(result==4||result!=want||cpu.pc!=wanted_pc||cpu.cycles_remaining!=remaining||
    retired!=count||attempts!=tries||preflight!=reads){
  fprintf(stderr,"prefix mismatch pc=%x result=%d wanted=%d retired=%u attempts=%u preflight=%u\n",
          pc,result,want,retired,attempts,preflight);return 0;
 }
 return 1;
}
int main(void){
 /* Normal cross-chunk execution; the final RTS exits even into another chunk. */
 if(!run(0x1000,100,0,0,1,0x1000,84,4,4,0))return 1;
 /* Initial decline versus decline in a later chunk: no retry of its preflight. */
 if(!run(0x1004,100,0x1004,0,0,0x1004,100,0,1,1))return 1;
 if(!run(0x1000,100,0x1004,0,3,0x1004,92,2,3,1))return 1;
 /* Device boundaries remain completed-prefix exits. */
 if(!run(0x1000,100,0,0x1002,3,0x1004,92,2,2,0))return 1;
 /* Exhaustion at and before the boundary must not enter the next chunk. */
 if(!run(0x1000,8,0x1004,0,1,0x1004,0,2,2,0))return 1;
 if(!run(0x1000,1,0,0,1,0x1002,-3,1,1,0))return 1;
 /* Direct control entry exits normally rather than following its known target. */
 if(!run(0x1006,100,0,0,1,0x1000,96,1,1,0))return 1;
 /* A range hit on an extension/hole still declines without invoking semantics. */
 if(!run(0x1001,100,0,0,0,0x1001,100,0,0,0))return 1;
 if(!run(0xffff1000,100,0,0,0,0xffff1000,100,0,0,0))return 1;
 return 0;
}
'''
        with tempfile.TemporaryDirectory() as temporary:
            source, binary = Path(temporary) / 'chunk_contract.c', Path(temporary) / 'chunk_contract'
            source.write_text(fixture)
            compile_result = subprocess.run(['cc', '-std=gnu11', '-O2', str(source), '-o', str(binary)],
                                            text=True, capture_output=True)
            self.assertEqual(compile_result.returncode, 0, compile_result.stderr)
            result = subprocess.run([str(binary)], text=True, capture_output=True)
            self.assertEqual(result.returncode, 0, result.stderr)


if __name__ == '__main__':
    unittest.main()
