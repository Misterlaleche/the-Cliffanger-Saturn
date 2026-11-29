#!/usr/bin/env python3
"""Build a separate native dispatcher diagnostic without editing the project."""
from pathlib import Path
import argparse
import hashlib
import json
import sys
import traceback

ROOT = Path('/tmp/cliffhanger-r05/native_profile/profile02/source_snapshot')
HERE = Path(__file__).resolve().parent
CATEGORIES = [{'name': 'collision', 'pc_rule': '0x518 <= pc < 0xdbe'},
 {'name': 'scroll_word', 'pc_rule': '0x5d1e0 <= pc < 0x5d360'},
 {'name': 'scroll_long', 'pc_rule': '0x5d38e <= pc < 0x5dd8e'},
 {'name': 'map_pairs', 'pc_rule': '0x5de40 <= pc < 0x5deda'},
 {'name': 'loop_9b40', 'pc_rule': 'pc in {0x9b40,0x9b42,0x9b44}'},
 {'name': 'loop_b0dc', 'pc_rule': 'pc in {0xb0dc,0xb0de}'},
 {'name': 'geometry_2000_2fff', 'pc_rule': '0x2000 <= pc < 0x3000'},
 {'name': 'low_misc_below_9000', 'pc_rule': 'pc < 0x9000 excluding selected collision/geometry'},
 {'name': 'graphics_9000_9fff', 'pc_rule': '0x9000 <= pc < 0xa000 excluding loop9b40'},
 {'name': 'graphics_a000_afff', 'pc_rule': '0xa000 <= pc < 0xb000'},
 {'name': 'graphics_b000_bfff', 'pc_rule': '0xb000 <= pc < 0xc000 excluding loopb0dc'},
 {'name': 'sprite_c000_cfff', 'pc_rule': '0xc000 <= pc < 0xd000'},
 {'name': 'sprite_d000_dfff', 'pc_rule': '0xd000 <= pc < 0xe000'},
 {'name': 'sprite_e000_efff', 'pc_rule': '0xe000 <= pc < 0xf000'},
 {'name': 'actors_1b000_1cfff', 'pc_rule': '0x1b000 <= pc < 0x1d000'},
 {'name': 'actors_57000_58fff', 'pc_rule': '0x57000 <= pc < 0x59000'},
 {'name': 'scroll_setup_5c000_5cfff', 'pc_rule': '0x5c000 <= pc < 0x5d000'},
 {'name': 'scroll_map_other_5d000_5ffff',
  'pc_rule': '0x5d000 <= pc < 0x60000 excluding selected scroll/map bodies'},
 {'name': 'actors_60000_6050f', 'pc_rule': '0x60000 <= pc < 0x60510'},
 {'name': 'actor_60510_60fff', 'pc_rule': '0x60510 <= pc < 0x61000'},
 {'name': 'actors_61000_61fff', 'pc_rule': '0x61000 <= pc < 0x62000'},
 {'name': 'actors_62000_62b55', 'pc_rule': '0x62000 <= pc < 0x62b56'},
 {'name': 'actor_62b56_62fff', 'pc_rule': '0x62b56 <= pc < 0x63000'},
 {'name': 'actors_73000_73fff', 'pc_rule': '0x73000 <= pc < 0x74000'},
 {'name': 'actors_74000_74fff', 'pc_rule': '0x74000 <= pc < 0x75000'},
 {'name': 'other_legacy_candidate',
  'pc_rule': 'remaining PCs for which the preserved conservative legacy bitmap is nonzero'},
 {'name': 'other_generic_candidate',
  'pc_rule': 'remaining PCs for which the preserved conservative legacy bitmap is zero'}]

APPEND = r'''
/* DIAGNOSTIC ONLY: original entry body above, unchanged except its name.
 * FRT read ordering/masking is copied from sdk/jo_engine/jo/time.h.
 * The worker timer is configured to /32 by sdk/jo_engine/slave.c.
 * No Board/68000/overlay callback is replaced by this observer.
 */
typedef struct {
 unsigned calls,declines,frt_ticks,max_frt_ticks,legacy_candidate_calls;
} Er567NativeProfileBucket;
typedef struct {
 unsigned magic,version,first_board_tick,end_board_tick;
 Er567NativeProfileBucket category[27];
} Er567NativeProfile;
_Static_assert(sizeof(Er567NativeProfile)==556,"Diagnostic observation layout");
__attribute__((used,externally_visible,aligned(4)))
volatile Er567NativeProfile er567_native_profile={0x45525036u,2u,76241u,76841u,{{0}}};

static const unsigned char er567_profile_pc_pages[256]={
 [0x00]=8u,
 [0x01]=8u,
 [0x02]=7u,
 [0x03]=8u,
 [0x04]=8u,
 [0x05]=8u,
 [0x06]=8u,
 [0x07]=8u,
 [0x08]=8u,
 [0x09]=9u,
 [0x0a]=10u,
 [0x0b]=11u,
 [0x0c]=12u,
 [0x0d]=13u,
 [0x0e]=14u,
 [0x1b]=15u,
 [0x1c]=15u,
 [0x57]=16u,
 [0x58]=16u,
 [0x5c]=17u,
 [0x5d]=18u,
 [0x5e]=18u,
 [0x5f]=18u,
 [0x60]=19u,
 [0x61]=21u,
 [0x62]=22u,
 [0x73]=24u,
 [0x74]=25u,
};

static __attribute__((always_inline)) inline unsigned er567_profile_frc(void)
{
 unsigned sr,high,low;
 __asm__ volatile("stc sr, %0" : "=r"(sr) : : "memory");
 __asm__ volatile("ldc %0, sr" : : "r"(sr|0xf0u) : "memory");
 high=*(volatile unsigned char *)0xfffffe12u;
 low=*(volatile unsigned char *)0xfffffe13u;
 __asm__ volatile("ldc %0, sr" : : "r"(sr) : "memory");
 return (high<<8)|low;
}

__attribute__((noinline,noclone,optimize("Os")))
int er_fast(unsigned pc)
{
 if(board.ticks<76241u||board.ticks>=76841u)return er567_profile_inner(pc);
 unsigned legacy=er_legacy_candidate(pc)!=0;
 unsigned page=pc>>12;
 unsigned mapped=page<256u?er567_profile_pc_pages[page]:0u;
 unsigned category=mapped?mapped-1u:(legacy?25u:26u);
 if(pc>=0x518u&&pc<0xdbeu)category=0u;
 else if(page==0x5du){
  if(pc>=0x5d1e0u&&pc<0x5d360u)category=1u;
  else if(pc>=0x5d38eu&&pc<0x5dd8eu)category=2u;
  else if(pc>=0x5de40u&&pc<0x5dedau)category=3u;
 }
 else if(pc==0x9b40u||pc==0x9b42u||pc==0x9b44u)category=4u;
 else if(pc==0xb0dcu||pc==0xb0deu)category=5u;
 else if(page==0x60u&&pc>=0x60510u)category=19u;
 else if(page==0x62u&&pc>=0x62b56u)category=22u;
 unsigned start=er567_profile_frc();
 int result=er567_profile_inner(pc);
 unsigned elapsed=(er567_profile_frc()-start)&0xffffu;
 volatile Er567NativeProfile *profile=(volatile Er567NativeProfile *)
     ((unsigned long)&er567_native_profile|0x20000000u);
 volatile Er567NativeProfileBucket *bucket=&profile->category[category];
 bucket->calls++;
 bucket->declines+=result==0;
 bucket->legacy_candidate_calls+=legacy;
 bucket->frt_ticks+=elapsed;
 if(elapsed>bucket->max_frt_ticks)bucket->max_frt_ticks=elapsed;
 return result;
}
'''


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def save(path, value):
    Path(path).write_text(json.dumps(value, indent=2, sort_keys=True) + '\n')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output', type=Path, default=HERE/'build01')
    args = parser.parse_args()
    output = args.output.resolve()
    HERE.mkdir(parents=True, exist_ok=True)
    source = HERE/'board_profile.c'
    adapter = ROOT/'phase567/cpu/er567_board.c'
    text = adapter.read_text()
    old_include = '#include "../../project/logic/board.c"'
    old_entry = 'int er_fast(unsigned pc)'
    assert text.count(old_include) == text.count(old_entry) == 1
    text = text.replace(old_include, '#include "'+str(ROOT/'project/logic/board.c')+'"')
    text = text.replace(old_entry, 'int er567_profile_inner(unsigned pc)')
    source.write_text(text+APPEND)
    sys.path.insert(0, str(ROOT))
    import build_late_perf as driver
    before = driver.source_identity()
    pins = {str(p): sha(p) for p in (source, adapter, Path(__file__),
            ROOT/'build_late_perf.py', ROOT/'project/logic/board.c',
            ROOT/'sdk/jo_engine/jo/time.h', ROOT/'sdk/jo_engine/slave.c')}
    profile = {
        'format': 'r05-diagnostic-native-dispatch-frt-2',
        'scope': 'Diagnostic only; category timings include instrumentation effects and are not production performance.',
        'source_root': str(ROOT), 'output': str(output),
        'source_sha256': pins, 'compiled_project_source_identity': before,
        'symbol': 'er567_native_profile', 'symbol_bytes': 556,
        'uncached_write_alias_or': '0x20000000',
        'profile_board_ticks': {'inclusive_start': 76241, 'exclusive_end': 76841},
        'checkpoint': '76201_active', 'measured_jobs': 600, 'warmup_jobs': 40,
        'categories': CATEGORIES,
        'fields_per_category': ['calls', 'declines', 'frt_ticks', 'max_frt_ticks', 'legacy_candidate_calls'],
        'frt': {'divider': 32, 'high_address': '0xfffffe12', 'low_address': '0xfffffe13',
                'microseconds_per_tick': '39018/32768',
                'delta': '(end-start)&0xffff',
                'limitation': 'Each individual er_fast call must complete in less than one 65536-tick period (~78 ms). Whole-frame wrap extension is unchanged.'},
        'attribution': 'Inclusive fast-dispatch batch time classified by entry PC. A declined call excludes the subsequent original m68k_step time. Category classification and counter updates are outside each timed interval.',
        'original_gates_preserved': True, 'adapter_compile_replacements': 0,
        'snapshot_receipt': str(HERE/'source_snapshot.json'),
        'snapshot_receipt_sha256': sha(HERE/'source_snapshot.json'),
        'legacy_candidate_count_scope': 'Conservative bitmap membership only; it does not prove that a legacy translator handled the batch.',
    }
    save(HERE/'profile_inputs.json', profile)
    original_compile = driver.compile_unit

    def compile_unit(original_source, target, cc, output_dir, env, receipt):
        if str(original_source) == 'phase567/cpu/er567_board.c':
            if sha(source) != pins[str(source)]:
                raise ValueError('Diagnostic source changed before compilation')
            profile['adapter_compile_replacements'] += 1
            receipt['diagnostic_native_profile'] = {
                'source': str(source), 'source_sha256': sha(source),
                'original_adapter': str(adapter), 'original_adapter_sha256': sha(adapter),
                'profile_inputs': str(HERE/'profile_inputs.json'),
                'source_identity_and_memory_gates_unmodified': True,
            }
            result = original_compile(source, target, cc, output_dir, env, receipt)
            if sha(source) != pins[str(source)]:
                raise ValueError('Diagnostic source changed during compilation')
            return result
        return original_compile(original_source, target, cc, output_dir, env, receipt)

    driver.compile_unit = compile_unit
    sys.argv = [str(ROOT/'build_late_perf.py'), '--output', str(output),
                '--diagnostic-checkpoint', '76201_active', '--benchmark-jobs', '600',
                '--benchmark-warmup-jobs', '40', '--disc']
    profile['driver_argv'] = sys.argv
    try:
        driver.main()
        assert profile['adapter_compile_replacements'] == 1
        assert driver.source_identity() == before, 'Project sources changed during diagnostic build'
        assert all(sha(path) == value for path,value in pins.items()), 'A diagnostic input changed'
        profile['status'] = 'BUILT_REQUIRES_NATIVE_VALIDATION'
        profile['project_sources_unchanged'] = True
        profile['temporary_sources_unchanged'] = True
        profile['elf_sha256'] = sha(output/'game.elf')
        profile['overlay_sha256'] = sha(output/'resources/S2CPU.BIN')
        profile['build_receipt'] = str(output/'rebuild_receipt.json')
        profile['memory_admission'] = json.loads((output/'memory_admission.json').read_text())
    except Exception as error:
        profile['status'] = 'FAILED_OUTPUTS_PRESERVED'
        profile['error'] = str(error)
        profile['traceback'] = traceback.format_exc()
        raise
    finally:
        save(HERE/'profile_inputs.json', profile)


if __name__ == '__main__':
    main()
