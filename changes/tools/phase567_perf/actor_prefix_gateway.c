
#include "er567_board.c"
#include <assert.h>
#include <stdio.h>

static unsigned calls, pending_calls, accept;
static unsigned char test_rom[1048576];

/* A deliberately tiny installed image isolates resident routing. Real kernel
 * readiness, phase, budget and bus fidelity have their own differential test. */
int erov_entry(u32 pc,const Er13OverlayContext *ctx,u32 opcode,unsigned *pending)
{
 assert(ctx==&er13_overlay_context);
 ++calls;
 if(pending){++pending_calls;return 0;}
 assert(opcode==0);
 if(!accept)return 0;
 ctx->cpu->pc=pc+2;ctx->cpu->ppc=pc;ctx->cpu->ir=0x4e71;
 ctx->cpu->d_regs[0].l=0x567567u;
 ctx->cpu->cycles_remaining-=4;
 return 1;
}

static void prepare(unsigned pc)
{
 board_reset(test_rom,0x7fbf);
 cpu.pc=pc;cpu.ppc=0x1234;cpu.ir=0x4e71;
 cpu.sr=0x2700;cpu.cycles_remaining=4;
 board.ram[0x106/2]=4;
 calls=pending_calls=accept=0;
 board_overlay_install(erov_entry);
}

static void fallback(unsigned pc,unsigned expected_calls)
{
 prepare(pc);
 M68kCpu before=cpu;
 int actual=er_fast(pc);
 M68kCpu after=cpu;
 assert(calls==expected_calls);
 cpu=before;calls=0;
 int reference=er567_frozen_fast(pc);
 assert(actual==reference);
 assert(!memcmp(&after,&cpu,sizeof cpu));
}

int main(void)
{
 for(unsigned i=0;i<sizeof test_rom;i+=2){test_rom[i]=0x4e;test_rom[i+1]=0x71;}
 const unsigned selected[]={0x518,0x98a,0xa0a,0xdbc,0x5d1e0,0x5de48,0x5de96,0x5df1c,0x62b56,0x62b5c,0x62b7c,0x62b6e,0x62b7e,0x62bb4,0x62c00,0x62c4e,0x62c66};
 for(unsigned i=0;i<sizeof selected/sizeof *selected;i++){
  unsigned pc=selected[i];prepare(pc);accept=1;
  assert(er_fast(pc)==1 && calls==1 && !pending_calls);
  assert(cpu.pc==pc+2 && cpu.d_regs[0].l==0x567567u && cpu.cycles_remaining==0);
  fallback(pc,1);
  prepare(pc);board_overlay_uninstall();
  assert(er_fast(pc)==1 && !calls && cpu.pc==pc+2);
 }
 const unsigned outside[]={0x516,0xdc0,0x5d1de,0x5df1e,0x62b54,0x62c68};
 for(unsigned i=0;i<sizeof outside/sizeof *outside;i++)fallback(outside[i],0);
 /* Every screened instruction lies outside all earlier accelerator entries. */
 for(unsigned pc=0x518;pc<=0xdbc;pc+=2){
  /* The conservative bitmap includes the bucket ending in real head DBE.
   * DB0..DBC themselves are rejected by the unchanged actual translator. */
  if(er_legacy_candidate(pc)){
   assert(pc>=0xdb0 && pc<=0xdbc);
   M68kCpu before=cpu;Board old=board;
   assert(!translated(pc));assert(!memcmp(&before,&cpu,sizeof cpu));
   assert(!memcmp(&old,&board,sizeof board));
  }
  assert(!phase2_translated(pc));assert(!er09_raster(pc));
 }
 for(unsigned pc=0x5d1e0;pc<=0x5df1c;pc+=2){
  assert(!er_legacy_candidate(pc));
  assert(!phase2_translated(pc));assert(!er09_raster(pc));
 }
 for(unsigned pc=0x62b56;pc<=0x62c66;pc+=2){
  assert(!er_legacy_candidate(pc));
  assert(!phase2_translated(pc));assert(!er09_raster(pc));
 }
 /* The old stream protocol is still reached only through the frozen runner. */
 const unsigned heads[]={0x68716,0x6b82e},opcodes[]={0x0c52,0x536d};
 for(unsigned i=0;i<2;i++){
  unsigned pc=heads[i];test_rom[pc]=opcodes[i]>>8;test_rom[pc+1]=opcodes[i];
  prepare(pc);assert(er_fast(pc)==0);assert(calls==1 && pending_calls==1);
 }
 puts("gateway: seventeen admitted/declined/uninstalled entries; six outside boundaries; complete actor range precedence; frozen precedence and pending routes preserved");
 return 0;
}
