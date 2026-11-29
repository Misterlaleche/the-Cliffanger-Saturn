#!/usr/bin/env python3
"""Generate a separate, fixed-job native diagnostic with oracle-linked inputs.

The unchanged R03 generator restores a pinned original ERB through the game's
normal asset loader. The generated diagnostic main receives input/join hooks;
a diagnostic renderer wrapper reads the original committed tick and holds the
terminal frame. No emulator RAM or production source is modified.
"""
from pathlib import Path
import argparse
import hashlib
import importlib.util
import json
import re

ROOT = Path(__file__).resolve().parents[2]
PINS = {
    '54382_active': '0fc280d24e35de47e7a5c59203ff6a54c771269e8cd194a413c8c8ce4d8d3bec',
    '68400_sample': '23fc0ff35469ad005a8f1ef577049928b3aa3774a834fec8a7d3deef1f60e09b',
    '76201_active': '431000eafe0cbf683c3d12e61394f65b2d01c4ec0ee0d4200cc506667f59bdd6',
    '79200_sample': '69476dd0da87c3172b12602f04722e1a8c4092711a62435b7b7b0dd0ff17ee1b',
}
RULES = ROOT / 'phase567/reference/generic_lockstep.c'
RULES_SHA256 = '5c2ccb056dcfbb0a15fb5665cad2f9ecfc91909977fbcc610ccb8f6d359f8913'
BOOT = ROOT / 'tools/phase567_benchmark/prepare.py'
BOOT_SHA256 = 'fd54b8669cd5556744e69140561d8de1f07a7edf3539d8981c1b18757531164d'
RENDER = ROOT / 'project/render.c'
RENDER_SHA256 = 'a5545375e932a5421bfceed424d220690008e46297f12f3a7499ca0c471094ab'
QUEUE = ' if(timing>=38634u){'
INPUT = '  logic_pad=demo?0xffff:p;logic_system=demo?0xfff7:s;'
HOLD = ' if(demo && down(JO_KEY_START)){title_again(SELECT);return;}'
JOIN = '  if(phase_rows_saved)video_capture_phase567_rows(phase_rows,phase_previous_mode,phase_previous_scene);\n#endif\n }\n}'
MENU = '__attribute__((noinline,noclone,optimize("Os"))) static void menu_frame(void)'
FIELDS = ('status', 'first_tick', 'last_tick', 'first_vblank', 'logic_vblank',
          'present_vblank', 'first_presented', 'last_presented', 'input_hash', 'flags')


def sha(data):
    return hashlib.sha256(data).hexdigest()


def input_words(tick, ending_seen=False):
    """Exact active-low words from generic_lockstep.c for the next board tick."""
    pad, system = 0xffff, 0xfff7
    if not ending_seen:
        if tick % 12 < 6:
            pad &= ~16
        if tick % 105 < 5:
            pad &= ~32
        if tick % 154 == 0:
            system &= ~1
        if tick % 146 == 0:
            pad &= ~128
    return pad, system


def once(source, before, after):
    if source.count(before) != 1:
        raise ValueError('Ambiguous diagnostic anchor: ' + before[:100])
    return source.replace(before, after, 1)


def gameplay(text):
    return text.split('static void gameplay(void)\n{', 1)[1].split(
        '__attribute__((noinline,noclone,optimize("Os"))) static void menu_frame(void)', 1)[0]


def omit_interactive_menu(source):
    """Keep the error renderer; checkpoint startup is in the separate frame()."""
    anchor=MENU+'\n{\n'
    if source.count(anchor)!=1:
        raise ValueError('Ambiguous diagnostic menu anchor')
    start=source.index(anchor)
    end=source.index('\n}\n',start)+3
    original=source[start:end]
    if original.count('{')!=original.count('}'):
        raise ValueError('Diagnostic menu boundary is not a complete body')
    replacement=MENU+'''\n{
 /* Diagnostic-only: no title, options, interactive selection or restart.
    The original frame() still installs the checkpoint and handles failures. */
 if(screen==ERROR_SCREEN)draw_ui_centered(110,"ERROR AL CARGAR RECURSOS",1);
}
'''
    result=once(source,original,replacement)
    if result.split('static void frame(void)\n{',1)[1]!=source.split('static void frame(void)\n{',1)[1]:
        raise ValueError('Diagnostic menu omission changed checkpoint startup')
    return result,sha(original.encode()),sha(replacement.encode())


def helper_source(info, start, end):
    source = r'''
/* ER567_BENCH_HELPERS_BEGIN */
/* Forty bytes of public observation state plus a four-byte ending latch.
   status:0 warmup/prime,1 measured jobs,2 joined/awaiting display,3 frozen.
   flags:1 job order,2 original phase/mode/ordinal changed,4 invalid FRT.
   A result is admissible only at status3,flags0,working_logic0, with the
   exact requested tick/count/input hash and final displayed source tick. */
typedef struct {
 unsigned status,first_tick,last_tick,first_vblank,logic_vblank,present_vblank;
 unsigned first_presented,last_presented,input_hash,flags;
} Er567Benchmark;
volatile Er567Benchmark er567_benchmark;
static unsigned er567_bench_ending_seen;
extern unsigned er567_bench_displayed_tick(void);
extern void er567_bench_freeze(void) __attribute__((noreturn));

__attribute__((noinline,noclone,optimize("Os")))
static bool er567_bench_can_launch(void)
{
 return board.ticks<@END@u && !er567_benchmark.flags;
}

__attribute__((noinline,noclone,optimize("Os")))
static void er567_bench_input(void)
{
 /* Inputs are selected once, on the master, before the worker is launched.
    They describe the upcoming completed absolute tick, not a host poll. */
 unsigned t=board.ticks+1u;
 logic_pad=0xffff;logic_system=0xfff7;
 if(!er567_bench_ending_seen){
  if(t%12u<6u)logic_pad&=~16u;
  if(t%105u<5u)logic_pad&=~32u;
  if(t%154u==0u)logic_system&=~1u;
  if(t%146u==0u)logic_pad&=~128u;
 }
 if(board.ticks==@START@u && !er567_benchmark.status){
  er_perf_reset(video_clock,board.ticks,presented_states,jo_get_ticks());
  logic_clock_reset();
  er567_benchmark.first_tick=board.ticks;
  er567_benchmark.first_vblank=video_clock;
  er567_benchmark.first_presented=presented_states;
  er567_benchmark.input_hash=2166136261u;
  er567_benchmark.status=1;
 }
 if(er567_benchmark.status==1u){
  unsigned h=er567_benchmark.input_hash;
  h=(h^(logic_pad>>8))*16777619u;h=(h^(logic_pad&255u))*16777619u;
  h=(h^(logic_system>>8))*16777619u;h=(h^(logic_system&255u))*16777619u;
  er567_benchmark.input_hash=h;
 }
}

__attribute__((noinline,noclone,optimize("Os")))
static void er567_bench_joined(void)
{
 /* Called after worker join, perf accounting, and render-snapshot capture. */
 er567_benchmark.last_tick=board.ticks;
 if(board.ram[0x106/2]==24u && board.ram[0x11c/2]==28u && board.ram[0x100/2]==0x14u)
  er567_bench_ending_seen=1;
 if(game_phase!=@PHASE@u || board.ram[0x106/2]!=@SELECTOR@u ||
    board.ram[0x11c/2]!=@ORDINAL@u || board.ram[0x100/2]!=@MODE@u)
  er567_benchmark.flags|=2u;
 if(er567_benchmark.status==1u){
  if(board.ticks!=@START@u+er_perf.stage[ER_PERF_LOGIC].count)er567_benchmark.flags|=1u;
  if(logic_timer_invalid)er567_benchmark.flags|=4u;
 }
 if(board.ticks==@END@u || er567_benchmark.flags){
  er567_benchmark.logic_vblank=logic_completed_vblank;
  er567_benchmark.status=2;
 }
}

__attribute__((noinline,noclone,optimize("Os")))
static bool er567_bench_hold(void)
{
 if(er567_benchmark.status==3u)er567_bench_freeze();
 /* Counts cannot identify the current View: submitting empty SDK frames
    after a hold would let stale ring tags increment presented_states again.
    Read the original committed tick through the diagnostic renderer TU. */
 unsigned displayed=er567_bench_displayed_tick();
 if(!er567_benchmark.status && board.ticks==@START@u && displayed!=board.ticks){
  video_world((dip&64)!=0);return true;
 }
 if(board.ticks<@END@u && !er567_benchmark.flags)return false;
 if(displayed==board.ticks){
  er567_benchmark.present_vblank=video_clock;
  er567_benchmark.last_presented=presented_states;
  er567_benchmark.status=3;
  /* Every queued final hold contains this same snapshot. Stay here with
     interrupts enabled; returning would submit an empty, untagged frame. */
  er567_bench_freeze();
 }else video_world((dip&64)!=0);
 return true;
}
/* ER567_BENCH_HELPERS_END */
'''
    for token, value in {'START':start, 'END':end, 'CHECKPOINT':info['tick'], 'PHASE':info['phase'],
                         'SELECTOR':info['selector'], 'ORDINAL':info['ordinal4'], 'MODE':info['mode']}.items():
        source = source.replace('@'+token+'@', str(value))
    return source


def generate(name, output, main=None, *, jobs, input_mode='generic_lockstep', warmup_jobs=0):
    """Write diagnostic main/renderer, unchanged BENCH.BIN, inputs and manifest.

    `jobs` is the measured count; warmup_jobs precedes it using identical rules.
    An observed phase/mode/ordinal change stops early and invalidates the run.
    The final result must be read after status==3 and must pass all manifest
    admission checks. No native emulator is started by this generator.
    """
    if name not in PINS:
        raise ValueError('Use a pinned original 54382, 68400, 76201, or 79200 checkpoint')
    if type(jobs) is not int or not 1 <= jobs <= 65535:
        raise ValueError('jobs must be an integer in 1..65535')
    if type(warmup_jobs) is not int or not 0 <= warmup_jobs <= 65535:
        raise ValueError('warmup_jobs must be an integer in 0..65535')
    if input_mode != 'generic_lockstep':
        raise ValueError('Unsupported deterministic input mode')
    if sha(RULES.read_bytes()) != RULES_SHA256 or sha(BOOT.read_bytes()) != BOOT_SHA256:
        raise ValueError('The pinned original oracle or diagnostic generator changed')
    if sha(RENDER.read_bytes()) != RENDER_SHA256:
        raise ValueError('The pinned original renderer changed')
    main_path = Path(main or ROOT/'project/main.c')
    original = main_path.read_text()
    for anchor in (QUEUE, INPUT, HOLD, JOIN, 'static void gameplay(void)\n{'):
        if original.count(anchor) != 1:
            raise ValueError('Ambiguous diagnostic anchor: ' + anchor[:100])
    index = json.loads((ROOT/'evidence/r03/route/checkpoint_index.json').read_text())
    records = [r for r in index['checkpoints'] if r['name']==name]
    if len(records)!=1 or records[0]['erb_sha256'] != PINS[name]:
        raise ValueError('Original checkpoint identity changed')
    spec = importlib.util.spec_from_file_location('r03_pinned_diagnostic_boot', BOOT)
    boot = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(boot)
    output = Path(output)
    receipt = boot.generate(name, output, main_path)
    info = receipt['source']
    start = info['tick'] + warmup_jobs
    end = start + jobs
    rendered = (output/'main_diagnostic.c').read_text()
    rendered = once(rendered, 'static void gameplay(void)\n{', helper_source(info,start,end)+'\nstatic void gameplay(void)\n{')
    rendered = once(rendered, HOLD, ' /* ER567_BENCH_HOLD_BEGIN */\n if(er567_bench_hold())return;\n /* ER567_BENCH_HOLD_END */\n'+HOLD)
    rendered = once(rendered, QUEUE, ' if(timing>=38634u && er567_bench_can_launch()){')
    rendered = once(rendered, INPUT, INPUT+'\n /* ER567_BENCH_INPUT_BEGIN */\n  er567_bench_input();\n /* ER567_BENCH_INPUT_END */')
    rendered = once(rendered, JOIN, JOIN.replace('\n#endif\n }', '\n#endif\n /* ER567_BENCH_JOIN_BEGIN */\n  er567_bench_joined();\n /* ER567_BENCH_JOIN_END */\n }'))
    restored = re.sub(r' /\* ER567_BENCH_(HOLD|INPUT|JOIN)_BEGIN \*/.*? /\* ER567_BENCH_\1_END \*/\n', '', gameplay(rendered), flags=re.S)
    restored = restored.replace('if(timing>=38634u && er567_bench_can_launch()){', 'if(timing>=38634u){')
    if restored != gameplay(original):
        raise ValueError('Diagnostic surgery changed undeclared production gameplay')
    rendered,menu_before_sha,menu_after_sha=omit_interactive_menu(rendered)
    trace = ['tick\tpad\tsystem']
    measured = bytearray()
    fnv = 2166136261
    for tick in range(info['tick']+1, end+1):
        pad, system = input_words(tick)
        trace.append(f'{tick}\t{pad:04x}\t{system:04x}')
        if tick > start:
            wire = pad.to_bytes(2,'big')+system.to_bytes(2,'big')
            measured.extend(wire)
            for value in wire:
                fnv = ((fnv ^ value)*16777619)&0xffffffff
    trace_data = ('\n'.join(trace)+'\n').encode()
    render_wrapper = '''/* Diagnostic-only wrapper: include the unchanged production renderer.
   The getter observes its committed View; terminal hold never returns to the
   SDK frame loop. VBlank/SCSP/SMPC interrupts remain enabled while holding. */
#include '''+json.dumps(str(RENDER))+'''

unsigned er567_bench_displayed_tick(void)
{
 return *(volatile unsigned int *)&displayed_tick;
}

__attribute__((noreturn,noinline,noclone,optimize("Os")))
void er567_bench_freeze(void)
{
 for(;;)__asm__ volatile("nop");
}
'''
    receipt.update(format='edrandy-phase567-fixed-input-benchmark-1',
        diagnostic_menu_omitted=True,diagnostic_menu_original_sha256=menu_before_sha,
        diagnostic_menu_sha256=menu_after_sha,diagnostic_title_assets_retained=True,
        main_diagnostic_sha256=sha(rendered.encode()),
        diagnostic_renderer_file='render_diagnostic.c',
        diagnostic_renderer_sha256=sha(render_wrapper.encode()),
        diagnostic_renderer_source=str(RENDER.relative_to(ROOT)),
        diagnostic_renderer_source_sha256=RENDER_SHA256,
        benchmark_gameplay_body_sha256=sha(gameplay(rendered).encode()),
        benchmark=dict(checkpoint_tick=info['tick'],start_tick=start,end_tick=end,
            jobs=jobs,warmup_jobs=warmup_jobs,input_mode=input_mode,
            input_tick='absolute board.ticks+1 at queue submission',
            rules_source=str(RULES.relative_to(ROOT)),rules_source_sha256=RULES_SHA256,
            original_generator_sha256=BOOT_SHA256,input_trace_file='inputs.tsv',
            input_trace_sha256=sha(trace_data),measured_input_sha256=sha(measured),
            expected_measured_input_fnv1a32=fnv,gameplay_surgery_verified=True,
            diagnostic_menu_omitted=True,checkpoint_startup_unchanged=True,
            external_emulated_memory_writes=False,production_source_modified=False,
            observation_symbol='er567_benchmark',observation_words=list(FIELDS),
            additional_bss_bytes=44,stop='exact joined tick, then final displayed source tick',
            terminal_hold='exact renderer committed tick; interrupt-enabled spin without returning to SDK frame loop',
            admission=dict(status=3,flags=0,working_logic=0,board_ticks=end,
                displayed_tick=end,logic_count=jobs,logic_timer_invalid=0,
                first_tick=start,last_tick=end,input_hash=fnv),
            flags={'1':'job order','2':'phase/mode/ordinal changed','4':'invalid FRT'},
            measurement='perf reset immediately before first measured queue submission; freeze after final state display',
            input_trace_qualification='Expected active-phase oracle trace. A phase/mode/ordinal change invalidates the run and stops early.',
            no_cross_phase_average=True,native_run_performed=False))
    (output/'main_diagnostic.c').write_text(rendered)
    (output/'render_diagnostic.c').write_text(render_wrapper)
    (output/'inputs.tsv').write_bytes(trace_data)
    (output/'manifest.json').write_text(json.dumps(receipt,indent=2)+'\n')
    return receipt


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--checkpoint',required=True,choices=tuple(PINS))
    parser.add_argument('--output',required=True,type=Path)
    parser.add_argument('--main',type=Path)
    parser.add_argument('--jobs',required=True,type=int)
    parser.add_argument('--warmup-jobs',default=0,type=int)
    args = parser.parse_args()
    print(json.dumps(generate(args.checkpoint,args.output,args.main,jobs=args.jobs,
                              warmup_jobs=args.warmup_jobs),indent=2))


if __name__ == '__main__':
    main()
