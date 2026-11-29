#include <jo/jo.h>
#include "assets.h"
#include "render.h"
#include "logic/board.h"
#include "scene_audio.h"
#include "perf.h"
#include "presentation.h"
#include "er16_cadence_trace.h"
#include "../phase567/include/er567_trace_policy.h"
#include "scene.h"
#include "frt_clock.h"
#include "../phase34/include/er_stage34_runner.h"
#include "../phase34/audio/stage_audio.h"
#ifdef ER_PHASE567
#include "../phase567/audio/stage_audio.h"
#endif

typedef struct{const char *label;unsigned short mask;unsigned char count;const char *value[8];unsigned short bits[8];} Switch;
static const Switch options[]={
 {"MONEDA A",7,8,{"3M/1C","2M/1C","1M/1C","1M/2C","1M/3C","1M/4C","1M/5C","1M/6C"},{0,1,7,6,5,4,3,2}},
 {"MONEDA B",56,8,{"3M/1C","2M/1C","1M/1C","1M/2C","1M/3C","1M/4C","1M/5C","1M/6C"},{0,8,56,48,40,32,24,16}},
 {"GIRAR PANTALLA",64,2,{"NO","SI"},{0,64}},
 {"CREDITOS PARA EMPEZAR",128,2,{"1","2"},{128,0}},
 {"ENERGIA INICIAL",768,4,{"MUY BAJA","BAJA","MEDIA","ALTA"},{256,0,768,512}},
 {"DIFICULTAD",3072,4,{"FACIL","NORMAL","DIFICIL","MAXIMA"},{2048,3072,1024,0}},
 {"SW2-5 DESCONOCIDO",4096,2,{"OFF","ON"},{4096,0}},
 {"SW2-6 DESCONOCIDO",8192,2,{"OFF","ON"},{8192,0}},
 {"CONTINUACIONES",16384,2,{"NO","SI"},{0,16384}},
 {"SONIDO EN DEMO",32768,2,{"NO","SI"},{32768,0}}
};
enum Screen {TITLE,SELECT,OPTIONS,STARTING,PLAY,FINISHED,ERROR_SCREEN};
static enum Screen screen;
static unsigned short dip=0x7fbf;
static int cursor,age,setup_time,coins,extra_credits_a,extra_credits_b;
static bool demo,resources,paused,losing,confirmed_clear;
static unsigned int game_phase=1;
static unsigned int timing,last_vblank,entered_vblank;
static unsigned int audio_tick,logic_elapsed_frt,logic_completed_vblank;
static volatile unsigned int logic_field_span;
static unsigned int logic_microseconds;
static bool logic_clock_valid;
static unsigned short logic_pad,logic_system;
static volatile unsigned int logic_finished;
volatile unsigned int logic_timer_invalid;
volatile unsigned int logic_timer_wraps;
volatile unsigned char working_logic;
static void *cadence_memory;
static volatile unsigned diagnostic_boot_phase=6u;
static Er34Runner phase34_runner;
static unsigned phase34_io_retries;
extern unsigned int _bend,_jo_work_start,_jo_work_end;
static void logic_clock_reset(void)
{
 logic_clock_valid=false;
 logic_elapsed_frt=logic_completed_vblank=logic_field_span=0;
 logic_microseconds=0;logic_timer_invalid=logic_timer_wraps=0;
}
static bool logic_clock_sample(unsigned *field,unsigned *frt)
{
 for(unsigned attempt=0;attempt<3;attempt++){
  *field=*(volatile unsigned int *)JO_CACHE_THROUGH(&video_clock);
  *frt=(unsigned short)jo_time_get_frc();
  unsigned after=*(volatile unsigned int *)JO_CACHE_THROUGH(&video_clock);
  if(*field==after)return true;
  *field=after;
 }
 return false;
}
static void logic_on_slave(void)
{
 /* The SDK purges the worker cache before this callback. Inputs remain
    immutable until its join; board_step and ROM unpacking only use RAM. */
 unsigned start_field,start_frt,end_frt;
 bool start_valid=logic_clock_sample(&start_field,&start_frt);
 board_step(logic_pad,logic_system);
 bool end_valid=logic_clock_sample(&logic_completed_vblank,&end_frt);
 logic_elapsed_frt=(unsigned short)(end_frt-start_frt);
 logic_field_span=logic_completed_vblank-start_field;
 logic_clock_valid=start_valid && end_valid &&
  er_frt_extend(logic_elapsed_frt,logic_field_span,&logic_elapsed_frt);
 __asm__ volatile ("" ::: "memory");
 *(volatile unsigned int *)JO_CACHE_THROUGH(&logic_finished)=1;
}
static void wait_for_logic(void)
{
 /* Poll the completion word infrequently while the other SH-2 needs WRAM.
    The SDK in this build uses no SLAVE_SLEEP. Its actual join below remains
    the ownership/cache barrier, including the synchronous fallback path. */
 while(!*(volatile unsigned int *)JO_CACHE_THROUGH(&logic_finished))
  for(unsigned delay=0;delay<128u;delay++)__asm__ volatile ("nop");
 jo_core_wait_for_slave();
}
static bool down(unsigned short key){return jo_is_pad1_available() && jo_is_pad1_key_down(key);}
static bool held(unsigned short key){return jo_is_pad1_available() && jo_is_pad1_key_pressed(key);}
static int opt_index(const Switch *s){int n=0;while(n+1<s->count && (dip&s->mask)!=s->bits[n])++n;return n;}
static void enter(enum Screen next){screen=next;age=0;cursor=0;entered_vblank=video_clock;}
__attribute__((noinline,noclone,optimize("Os"))) static bool load_game(void)
{
 if(!resources){
  if(!assets_init())return false;
  resources=true;
 }
 assets_release_phase();
 if(!audio_load_file("FXBANK.BIN"))return false;
 if(!assets_boot(diagnostic_boot_phase?"BENCH.BIN":(demo?"DEMO.BIN":"BOOT.BIN"),dip))return false;
 game_phase=1;if(!video_phase(1))return false;
 /* S1RAM is allocated first. The trace uses a spare internal high-WRAM
    heap, leaving the principal heap contiguous for phase-two ROM pages. */
#ifdef ER567_OMIT_LEGACY_TRACE
 /* R03 leaves the old F1-only diagnostic optional. Its implementation and
    the engine timing remain unchanged; per-frame perf counters still run. */
 er16_cadence_trace=0;
#else
 if(!cadence_memory)cadence_memory=jo_malloc(ER16_TRACE_ALLOC_BYTES);
 if(!er16_trace_region_valid((uintptr_t)cadence_memory,
    (uintptr_t)&_bend,(uintptr_t)&_jo_work_start,
    (uintptr_t)&_jo_work_end,JO_WORK_RAM_STACK_BOTTOM)||
    !er16_trace_init(cadence_memory,ER16_TRACE_ALLOC_BYTES))return false;
#endif
 if(!video_init_state())return false;
 unsigned int need=(dip&128)?1:2,price=dip&7;
 coins=price==0?3*need:price==1?2*need:price>=2&&price<=6?1:need;
 setup_time=0;extra_credits_a=extra_credits_b=0;losing=confirmed_clear=paused=false;timing=0;
 audio_tick=0;logic_clock_reset();
 return true;
}
__attribute__((noinline,noclone,optimize("Os"))) static void title_again(enum Screen next)
{
 demo=false;video_diagnostics(false);audio_stop();video_menu();if(!load_title_art()){enter(ERROR_SCREEN);return;}enter(next);
}
__attribute__((noinline,noclone,optimize("Os"))) static void music_command(unsigned int v)
{
 unsigned next=er_scene_next(game_phase,confirmed_clear,v);
 bool silent=demo && (dip&0x8000);
 if(next==2){
  /* gameplay has joined the previous worker. Do every disc/bank mutation
     before the next launch and recapture the same scene exactly once. */
  audio_stop();video_menu();assets_release_phase();
  if(!audio_load_file("FX2.BIN") || !assets_enter_phase(2)){enter(ERROR_SCREEN);return;}
  if(!video_phase(2)){enter(ERROR_SCREEN);return;}
  game_phase=2;confirmed_clear=false;losing=false;video_train(false);
  er34_runner_init(&phase34_runner,2);
  phase34_io_retries=0;
  video_reset();video_capture_state();audio_tick=board.ticks;
  logic_clock_reset();
  timing=0;last_vblank=video_clock;
  if(!silent)audio_start(7);
  return;
 }
 if(v==10){confirmed_clear=true;if(!silent)audio_start(4);return;}
 if(v==13){losing=true;if(!silent)audio_start(5);return;}
 if(silent)return;
 if(v==15){audio_start(6);return;}
 if(v==1){audio_stop();if(losing && screen==PLAY){title_again(TITLE);}return;}
 if(v==8 || v==12){losing=false;video_train(v==12);audio_start(v==8?2:3);return;}
 if(game_phase==2 && v==9){losing=false;audio_start(7);return;}
 if(game_phase==2 && v==0x11){losing=false;audio_start(8);return;}
 if(v==0xcf)return;
 if(v>=0x10&&v<0x80)audio_effect(v);
}
/* Stage-owned resource decisions run only against the completed snapshot.
   These callbacks are the small JoEngine boundary; the stage modules do not
   own the CPUs, renderer cache, disc scheduler or sound hardware. */
__attribute__((noinline,noclone,optimize("Os"))) static int phase34_install(void *context,unsigned phase,unsigned bank,unsigned changed)
{
 (void)context;(void)changed;
 bool entering=game_phase!=phase;
 if(entering)audio_stop();
 video_bank_begin();
 bool resume=audio_before_read();
 bool loaded=assets_enter_phase34(phase,bank);
 audio_after_read(resume);
 if(!loaded || (entering && !audio_enter_phase34(phase)))return 0;
 if(!video_phase(phase))return -1;
 game_phase=phase;
 if(entering){confirmed_clear=losing=false;video_train(false);logic_clock_reset();}
 timing=0;last_vblank=video_clock;
 return 1;
}
__attribute__((noinline,noclone,optimize("Os"))) static int phase34_prepare_sound(void *context,unsigned phase,unsigned raw)
{
 (void)context;
 int ready=phase>=3 ? audio_prepare_phase34_sound(phase,raw) : 1;
 return ready<0 ? -2 : ready;
}
__attribute__((noinline,noclone,optimize("Os"))) static int phase34_play_sound(void *context,unsigned phase,unsigned raw)
{
 (void)context;
 if(phase==2){music_command(raw);return screen==PLAY;}
#ifdef ER_PHASE567
 Er34AudioCommand command=phase>=5 ? er567_audio_command(raw) : er34_audio_command(raw);
#else
 Er34AudioCommand command=er34_audio_command(raw);
#endif
 if(raw==0x0a)confirmed_clear=true;
 if(raw==0x0d)losing=true;
 if(raw==0x07 || raw==0x08 || raw==0x09 || raw==0x0b || raw==0x0c || raw==0x11)losing=false;
#ifdef ER_PHASE567
 if(raw==0x04 || raw==0x06 || raw==0x0e)losing=false;
#endif
 if(demo && (dip&0x8000))return screen==PLAY;
 if(command.kind==ER34_AUDIO_STOP){
  audio_stop();if(losing && screen==PLAY)title_again(TITLE);
 }else if(command.kind==ER34_AUDIO_TRACK)audio_start(command.value);
 else if(command.kind==ER34_AUDIO_EFFECT)audio_effect(command.value);
#ifdef ER_PHASE567
 else if(command.kind==ER34_AUDIO_CONTROL)audio_control(command.value);
#endif
 return screen==PLAY;
}
__attribute__((noinline,noclone,optimize("Os"))) static int phase34_completed_frame(const ErRenderSnapshot *state)
{
 static const Er34Backend backend={phase34_install,phase34_prepare_sound,phase34_play_sound,0};
 Er34Snapshot snapshot;
 snapshot.tick=state->ticks;snapshot.mode=state->mode;snapshot.selector=state->selector;
 snapshot.ordinal4=state->ordinal4;snapshot.script=state->script;
#ifdef ER_PHASE567
 if(state->selector==0 || state->selector==4 || state->selector==24)snapshot.script=state->phase_key;
#endif
 snapshot.sound_count=state->sound_count;
 if(snapshot.sound_count>ER34_SOUND_CAPACITY)return ER34_RUN_ERROR;
 for(unsigned i=0;i<snapshot.sound_count;i++)snapshot.sounds[i]=state->sounds[i];
 return er34_runner_tick(&phase34_runner,&snapshot,&backend);
}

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
 return board.ticks<69040u && !er567_benchmark.flags;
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
 if(board.ticks==68440u && !er567_benchmark.status){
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
 if(game_phase!=6u || board.ram[0x106/2]!=4u ||
    board.ram[0x11c/2]!=20u || board.ram[0x100/2]!=8u)
  er567_benchmark.flags|=2u;
 if(er567_benchmark.status==1u){
  if(board.ticks!=68440u+er_perf.stage[ER_PERF_LOGIC].count)er567_benchmark.flags|=1u;
  if(logic_timer_invalid)er567_benchmark.flags|=4u;
 }
 if(board.ticks==69040u || er567_benchmark.flags){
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
 if(!er567_benchmark.status && board.ticks==68440u && displayed!=board.ticks){
  video_world((dip&64)!=0);return true;
 }
 if(board.ticks<69040u && !er567_benchmark.flags)return false;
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

static void gameplay(void)
{
 unsigned int now=video_clock,elapsed=now-last_vblank;last_vblank=now;
 /* Sound and scene transitions belong to the state about to be rendered.
    A transition must finish before a new worker can touch the live Board. */
 const ErRenderSnapshot *state=video_state();
 if(audio_tick!=state->ticks){
  unsigned previous_phase=game_phase;
  unsigned started=jo_get_ticks();
  int result=ER34_RUN_READY;
  if(game_phase>=2)result=phase34_completed_frame(state);
  else for(unsigned i=0;i<state->sound_count && screen==PLAY;i++)music_command(state->sounds[i]);
  er_perf_add(ER_PERF_SOUND,jo_get_ticks()-started);
  if(result==ER34_RUN_RETRY){
   /* The original pending tick and its cursor survive a short read. Keep
      any partially installed graphics hidden; three attempts then report. */
   if(++phase34_io_retries<3u)return;
   result=ER34_RUN_ERROR;
  }
  if(result==ER34_RUN_ERROR){video_menu();enter(ERROR_SCREEN);return;}
  if(result==ER34_RUN_FINISHED){title_again(FINISHED);return;}
  if(result==ER34_RUN_WAIT){
   /* Live SCSP voices retain their bytes until the tail is no longer read.
      The pending plan owns its sound cursor; no worker or second ack here. */
   video_world((dip&64)!=0);return;
  }
  audio_tick=state->ticks;
  phase34_io_retries=0;
  if(screen!=PLAY)return;
  if(previous_phase!=game_phase){now=video_clock;last_vblank=now;elapsed=0;}
 }
 /* ER567_BENCH_HOLD_BEGIN */
 if(er567_bench_hold())return;
 /* ER567_BENCH_HOLD_END */
 if(demo && down(JO_KEY_START)){title_again(SELECT);return;}
 if(demo && board.ticks>810){title_again(TITLE);return;}
 if(!demo && down(JO_KEY_X)){
  /* Preserve the last active frame's gap, including a stall during which
     the user pressed X. Paused audio commands belong to the pause itself. */
  if(!diagnostic_panel && !paused)
   er_perf_frame(now,board.ticks,presented_states,jo_get_ticks());
  video_diagnostics(!diagnostic_panel);
  audio_pause(diagnostic_panel || paused);
  now=video_clock;last_vblank=now;
  er_perf_rebase(now,board.ticks,presented_states,jo_get_ticks());
  elapsed=0;
 }
 if(diagnostic_panel){
  if(down(JO_KEY_Y)){
   er_perf_reset(now,board.ticks,presented_states,jo_get_ticks());
   logic_clock_reset();
  }
  draw_diagnostics();return;
 }
 if(!demo && down(JO_KEY_Z)){paused=!paused;audio_pause(paused);}
 if(down(JO_KEY_C))extra_credits_a=5;
 if(down(JO_KEY_Y))extra_credits_b=5;
 if(paused){er_perf_rebase(now,board.ticks,presented_states,jo_get_ticks());video_world((dip&64)!=0);return;}
 er_perf_frame(now,board.ticks,presented_states,jo_get_ticks());
 /* At most one new state can follow each rendered state. Debt is retained
    without skipping a displayable state to recover a late frame. */
 /* 6 MHz/(376*274) arcade, with the Saturn NTSC oscillator and
    divisor65,427 dots,263 lines: exact nominal ratio 37609/38634. */
 timing+=elapsed*37609u;
 /* Keep the time owed over short optical reads. Input to each simulated tick
    still passes through the original board. Pauses reset last_vblank above. */
 bool launched=false;
#ifdef ER_PHASE567
 /* Plane1 is prepared during VBlank. Preserve the display words before
    launching the worker; they stay on the master stack while rendering the
    completed frame. This adds no callback or state to the execution core. */
 unsigned short phase_rows[66];unsigned phase_previous_mode=0,phase_previous_scene=0;
 bool phase_rows_saved=false;
#endif
 if(timing>=38634u && er567_bench_can_launch()){
  timing-=38634u;unsigned short p=0xffff,s=0xfff7;
  if(held(JO_KEY_UP))p&=~1;if(held(JO_KEY_DOWN))p&=~2;
  if(held(JO_KEY_LEFT))p&=~4;if(held(JO_KEY_RIGHT))p&=~8;
  if(held(JO_KEY_A))p&=~16;if(held(JO_KEY_B))p&=~32;
  if(held(JO_KEY_START))p&=~128;
  if(extra_credits_a){--extra_credits_a;s&=~1;}if(extra_credits_b){--extra_credits_b;s&=~2;}
  logic_pad=demo?0xffff:p;logic_system=demo?0xfff7:s;
 /* ER567_BENCH_INPUT_BEGIN */
  er567_bench_input();
 /* ER567_BENCH_INPUT_END */
#ifdef ER_PHASE567
  if(game_phase>=5){
   jo_memcpy(phase_rows,board.row[1],2*sizeof(unsigned short));
   jo_memcpy(phase_rows+2,board.row[1]+512,64*sizeof(unsigned short));
   phase_previous_mode=board.ram[0x100/2];phase_previous_scene=board.ram[0x140/2];
   phase_rows_saved=true;
  }
#endif
  *(volatile unsigned int *)JO_CACHE_THROUGH(&logic_finished)=0;
  working_logic=1;jo_core_exec_on_slave(logic_on_slave);launched=true;
 }
 video_world((dip&64)!=0);
 jo_core_finalize_frame_on_master();
 if(launched){
  wait_for_logic();working_logic=0;
  /* FRT/32 belongs to the worker. Use the same NTSC/26MHz conversion as
     the SDK, preserving fractional milliseconds across jobs. No shared
     jo_get_ticks accumulator is ever touched by the worker. */
  if(logic_clock_valid){
   logic_timer_wraps+=logic_elapsed_frt>>16;
   unsigned long long us=logic_microseconds+(((unsigned long long)logic_elapsed_frt*39018u)>>15);
   er_perf_add(ER_PERF_LOGIC,(unsigned)(us/1000u));logic_microseconds=(unsigned)(us%1000u);
  }else{
   /* The trace counts every completed job. An invalid clock contributes no
      duration; valid timing samples=count-logic_timer_invalid, never a fake0. */
   ++logic_timer_invalid;++er_perf.stage[ER_PERF_LOGIC].count;
  }
  er16_trace_logic_completed(board.ticks,logic_completed_vblank,er_perf.stage[ER_PERF_LOGIC].count,
   board.pad,board.system,board.dip,(unsigned)screen|((unsigned)demo<<8)|
   ((unsigned)paused<<9)|((unsigned)diagnostic_panel<<10)|((unsigned)working_logic<<11)|
   ((unsigned)losing<<12)|((unsigned)confirmed_clear<<13)|
   ((unsigned)extra_credits_a<<16)|((unsigned)extra_credits_b<<24));
  video_capture_state();
#ifdef ER_PHASE567
  if(phase_rows_saved)video_capture_phase567_rows(phase_rows,phase_previous_mode,phase_previous_scene);
#endif
 /* ER567_BENCH_JOIN_BEGIN */
  er567_bench_joined();
 /* ER567_BENCH_JOIN_END */
 }
}
__attribute__((noinline,noclone,optimize("Os"))) static void menu_frame(void)
{
 /* Diagnostic-only: no title, options, interactive selection or restart.
    The original frame() still installs the checkpoint and handles failures. */
 if(screen==ERROR_SCREEN)draw_ui_centered(110,"ERROR AL CARGAR RECURSOS",1);
}

/* Diagnostic-only fresh resources. Original ERB bytes are never patched.
   Existing SCSP voices, CD pickup position and raster history are unavailable. */
__attribute__((noinline,noclone,optimize("Os")))
static int diagnostic_install(void *context,unsigned phase,unsigned bank,unsigned changed)
{
 int installed=phase34_install(context,phase,bank,changed);
 if(installed!=1)return installed;
 if(audio_prepare_phase34_sound(phase,7u)!=1)return -1;
 audio_control(207u);
 if(9u)audio_start(9u);
 confirmed_clear=0;losing=false;
 return 1;
}
__attribute__((noinline,noclone,optimize("Os")))
static bool diagnostic_begin(void)
{
 static const Er34Backend backend={diagnostic_install,phase34_prepare_sound,phase34_play_sound,0};
 diagnostic_boot_phase=0;
 board.ticks=68400u;
 video_reset();video_capture_state();
 const ErRenderSnapshot *view=video_state();
 if(!view || !view->valid || view->mode!=8u || view->selector!=4u ||
    view->ordinal4!=20u || view->phase_key!=57754u || view->sound_count ||
    er34_runner_init(&phase34_runner,6u)!=ER34_OK)return false;
 Er34Snapshot first={0};
 first.tick=view->ticks;first.mode=view->mode;first.selector=view->selector;
 first.ordinal4=view->ordinal4;first.script=view->phase_key;
 first.sound_count=0u;

 enter(PLAY);
 if(er34_runner_tick(&phase34_runner,&first,&backend)!=ER34_RUN_READY)return false;
 audio_tick=first.tick;timing=0;last_vblank=video_clock;
 video_world((dip&64)!=0);return true;
}

static void frame(void)
{
 ++age;
 if(screen==PLAY){gameplay();return;}
 if(screen==STARTING){
  draw_ui_centered(112,diagnostic_boot_phase?"PRUEBA DE FASE 6":"CARGANDO...",0);
  if(age==1)return;
  if(age==2 && !load_game()){enter(ERROR_SCREEN);return;}
  if(age==2 && diagnostic_boot_phase){
   if(!diagnostic_begin()){video_menu();enter(ERROR_SCREEN);}
   return;
  }
  if(demo){video_reset();video_capture_state();audio_tick=board.ticks;video_train(false);enter(PLAY);last_vblank=video_clock-1;music_command(8);video_world((dip&64)!=0);return;}
  for(int i=0;i<3 && screen==STARTING;i++){
   int button_start=setup_time>=65 && setup_time<73;
   int coin=setup_time>=5 && ((setup_time-5)/9)<coins && ((setup_time-5)%9)<4;
   board_step(button_start?0xff7f:0xffff,coin?0xfff6:0xfff7);++setup_time;
   for(unsigned j=0;j<board.sound_count;j++)if(board.sounds[j]==8){
     video_reset();video_capture_state();audio_tick=board.ticks;enter(PLAY);last_vblank=video_clock-1;music_command(8);video_world((dip&64)!=0);break;
   }
   if(setup_time>200){enter(ERROR_SCREEN);return;}
  }
  return;
 }
 menu_frame();
}
void jo_main(void)
{
 jo_core_init(JO_COLOR_Black);video_menu();
 if(!load_title_art())enter(ERROR_SCREEN);else enter(diagnostic_boot_phase?STARTING:TITLE);
 jo_core_add_vblank_callback(video_blank);jo_core_add_callback(frame);jo_core_run();
}
