#include <assert.h>
#include <stdio.h>
static unsigned actor_groups;
#define ER_SCALE_ACTOR_GROUP(id) (++actor_groups)
#define ER567_TEST_BULK 1
unsigned er567_test_bulk_batches,er567_test_bulk_groups;
#include "er567_board.c"

static unsigned char test_rom[1048576];
static unsigned calls,seen_pc,pending_calls;
static unsigned cases;

static int custom(u32 pc,const Er13OverlayContext *ctx,u32 opcode,unsigned *pending)
{
 assert(ctx==&er13_overlay_context);
 ++calls;seen_pc=pc;
 if(pending){++pending_calls;return 0;}
 assert(opcode==0);
 ctx->cpu->pc=pc+2;ctx->cpu->ppc=pc;ctx->cpu->ir=0x4e71;
 ctx->cpu->d_regs[0].l=0x567567u;ctx->cpu->cycles_remaining-=4;
 return 1;
}
int erov_entry(u32 pc,const Er13OverlayContext *ctx,u32 opcode,unsigned *pending)
{return custom(pc,ctx,opcode,pending);}

static void prepare(unsigned pc)
{
 board_reset(test_rom,0x7fbf);
 cpu.pc=pc;cpu.ppc=0x1234;cpu.ir=0x4e71;cpu.sr=0x2700;
 cpu.cycles_remaining=1000;
 cpu.a_regs[0].l=pc>=0x5d88e&&pc<0x5dd8e?0x60200:0x60000;
 cpu.a_regs[1].l=0x196000;
 cpu.a_regs[5].l=0x194200;cpu.a_regs[6].l=0x194000;
 board.ram[0x106/2]=24;board.ram[0x11c/2]=24;
 calls=seen_pc=pending_calls=actor_groups=0;
 er567_test_bulk_batches=er567_test_bulk_groups=0;
}

static void public_callback(unsigned pc,unsigned transition)
{
 prepare(pc);
#ifdef ER_TEST_TRUSTED_API
 if(transition)er_scale_install_trusted(erov_entry);
#else
 (void)transition;
#endif
 board_overlay_install(transition==1?custom:erov_entry);
#ifdef ER_TEST_TRUSTED_API
 assert(!er_scale_resident_enabled());
#endif
 M68kCpu before=cpu;Board old=board;
 int handled=er_fast(pc);
 if(!(handled==1&&calls==1&&seen_pc==pc&&!pending_calls&&
      cpu.pc==pc+2&&cpu.cycles_remaining==before.cycles_remaining-4&&
      cpu.d_regs[0].l==0x567567u&&!actor_groups&&!er567_test_bulk_batches&&
      !memcmp(&board,&old,sizeof board))){
  fprintf(stderr,"custom callback bypass: pc=%x seen=%x calls=%u actor=%u scroll=%u\n",
          pc,seen_pc,calls,actor_groups,er567_test_bulk_batches);
  assert(0);
 }
 ++cases;
}

int main(void)
{
 for(unsigned i=0;i<sizeof test_rom;i+=2){test_rom[i]=0x4e;test_rom[i+1]=0x71;}
 const unsigned pcs[]={0x62b56,0x62b5c,0x5d38e,0x5d88e};
 for(unsigned i=0;i<sizeof pcs/sizeof *pcs;i++)
  for(unsigned transition=0;transition<3;transition++)public_callback(pcs[i],transition);
#ifdef ER_TEST_TRUSTED_API
 for(unsigned i=0;i<sizeof pcs/sizeof *pcs;i++){
  unsigned pc=pcs[i];prepare(pc);er_scale_install_trusted(erov_entry);
  assert(er_scale_resident_enabled());
  assert(er_fast(pc)==1);
#ifndef ER567_DISABLE_CPU
  assert(pc>=0x62b56?actor_groups>0:er567_test_bulk_batches==1);
#else
  assert(!actor_groups&&!er567_test_bulk_batches&&calls==1&&seen_pc==pc);
#endif
  ++cases;
  prepare(pc);er_scale_install_trusted(erov_entry);board_overlay_uninstall();
  assert(!er_scale_resident_enabled()&&!er13_overlay_executor);
  cpu.cycles_remaining=4;
  assert(er_fast(pc)==1&&!calls&&!actor_groups&&!er567_test_bulk_batches);
  ++cases;
 }
 /* Every publication transition retains the original stream pending route. */
 const unsigned heads[]={0x68716,0x6b82e},opcodes[]={0x0c52,0x536d};
 for(unsigned i=0;i<2;i++){
  prepare(heads[i]);test_rom[heads[i]]=opcodes[i]>>8;test_rom[heads[i]+1]=opcodes[i];
  er_scale_install_trusted(erov_entry);board_overlay_install(custom);
  cpu.cycles_remaining=4;
  assert(er_fast(heads[i])==0&&calls==1&&pending_calls==1&&seen_pc==heads[i]);
  ++cases;
 }
 er_scale_install_trusted(0);assert(!er_scale_resident_enabled()&&!er13_overlay_executor);
 ++cases;
#endif
 printf("{\"cases\":%u,\"custom_callback_contract\":true}\n",cases);
 return 0;
}
