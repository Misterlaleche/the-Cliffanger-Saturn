/* Reuse the unchanged interpreter, CPU/Board snapshots and bus observer. */
#define main original_main
#include "differential.c"
#undef main

static unsigned actor_cases,actor_hits,actor_declines,actor_guards;
static u8 actor_r1(M68kCpu*c,u32 a)
{u8 value=read8(c,a);if(!program_access)er567_data_trace(0,1,a,value);return value;}
static void actor_w1(M68kCpu*c,u32 a,u8 value)
{er567_data_trace(1,1,a,value);write8(c,a,value);}
static int actor_span(unsigned base)
{return !(base&1u)&&base-0x194000u<=0x4000u-0x24u;}
static void actor_put_long(unsigned a,unsigned value)
{board.ram[(a-0x194000u)/2]=value>>16;board.ram[(a-0x194000u)/2+1]=(u16)value;}
static unsigned actor_get_long(unsigned a)
{return ((unsigned)board.ram[(a-0x194000u)/2]<<16)|board.ram[(a-0x194000u)/2+1];}
static void actor_prepare(unsigned pc,unsigned ccr,int budget,unsigned a5,unsigned velocity,unsigned position)
{
 prepare(pc,ccr,budget,0x90000,0x195fb0);
 cpu.a_regs[5].l=a5;cpu.sr=0x2700u|(ccr&31u);
 cpu.read8_cb=actor_r1;cpu.write8_cb=actor_w1;
 if(actor_span(a5)){
  unsigned y=pc==0x62b7cu;
  board.ram[(a5+0x20u+2*y-0x194000u)/2]=(u16)velocity;
  actor_put_long(a5+4+4*y,position);
 }
}
static Er13OverlayContext actor_context(void)
{Er13OverlayContext ctx=er13_overlay_context;ctx.r2=cr2;ctx.r4=cr4;ctx.w2=cw2;ctx.w4=cw4;return ctx;}

static int actor_check(unsigned pc,unsigned ccr,int budget,unsigned a5,unsigned velocity,
                       unsigned position,int expected,unsigned masked,unsigned flags)
{
 static State actual,reference;
 actor_prepare(pc,ccr,budget,a5,velocity,position);
 M68kCpu initial=cpu;Er13OverlayContext ctx=actor_context();
 int hit=er567_selected(pc,&ctx);
 if(hit!=expected){
  fprintf(stderr,"actor admission pc=%x budget=%d a5=%x got=%d expected=%d\n",pc,budget,a5,hit,expected);return 0;
 }
 M68kCpu candidate=cpu;unsigned char fast[256],slow[256];
 size_t n=m68k_serialize(&cpu,fast,sizeof fast);
 unsigned naccess=count;memcpy(wanted,accesses,count*sizeof(Access));take(&actual);
 if(!hit&&(memcmp(&initial,&cpu,sizeof cpu)||count)){
  fprintf(stderr,"actor decline mutated CPU or bus pc=%x budget=%d a5=%x\n",pc,budget,a5);return 0;
 }
 if(hit){
  unsigned next=pc==0x62b7c?0x62b8eu:0x62b6eu;
  int cost=pc==0x62b56?100:84;
  if(cpu.pc!=next||cpu.ppc!=next-6||cpu.ir!=0x026d||cpu.fault_pc!=next-2||
     !cpu.fault_pc_valid||cpu.cycles_remaining!=budget-cost||cpu.sr!=(0x2700u|flags)||
     actor_get_long(a5+(pc==0x62b7c?8:4))!=masked||cpu.target_cycles!=12345||
     count!=(pc==0x62b56?8u:7u)){
   fprintf(stderr,"actor literal state mismatch pc=%x next=%x fault=%x sr=%x masked=%x debt=%d bus=%u\n",
    pc,cpu.pc,cpu.fault_pc,cpu.sr,actor_get_long(a5+(pc==0x62b7c?8:4)),cpu.cycles_remaining,count);return 0;
  }
 }
 actor_prepare(pc,ccr,budget,a5,velocity,position);
 if(hit){cpu.fc_cb=observe_fc;for(unsigned i=0;i<(pc==0x62b56?6u:5u);i++)m68k_step(&cpu);}
 m68k_serialize(&cpu,slow,sizeof slow);take(&reference);
 if(memcmp(fast,slow,n)||memcmp(&actual,&reference,sizeof actual)||count!=naccess||
    memcmp(accesses,wanted,count*sizeof(Access))||candidate.fault_pc!=cpu.fault_pc||
    candidate.fault_pc_valid!=cpu.fault_pc_valid||candidate.exception_thrown!=cpu.exception_thrown){
  fprintf(stderr,"actor differential mismatch pc=%x ccr=%u budget=%d a5=%x debt=%d/%d bus=%u/%u fault=%x:%u/%x:%u\n",
   pc,ccr,budget,a5,candidate.cycles_remaining,cpu.cycles_remaining,naccess,count,
   candidate.fault_pc,candidate.fault_pc_valid,cpu.fault_pc,cpu.fault_pc_valid);
  for(unsigned i=0;i<n;i++)if(fast[i]!=slow[i])fprintf(stderr,"CPU byte %u %02x/%02x\n",i,fast[i],slow[i]);
  return 0;
 }
 actor_cases++;if(hit)actor_hits++;else actor_declines++;return 1;
}

static int core_pins(void)
{
 const unsigned pcs[]={0x62b56,0x62b5c,0x62b7c};
 for(unsigned p=0;p<3;p++){
  unsigned pc=pcs[p],next=p==2?0x62b8e:0x62b6e;
  actor_prepare(pc,31,p==0?81:65,0x195200,0xffff,0x101);
  cpu.fc_cb=observe_fc;
  for(unsigned i=0;i<(p==0?6u:5u);i++)m68k_step(&cpu);
  printf("core_pin pc=%x next=%x ppc=%x ir=%x fault=%x valid=%u sr=%x debt=%d bus=%u\n",
         pc,cpu.pc,cpu.ppc,cpu.ir,cpu.fault_pc,cpu.fault_pc_valid,cpu.sr,cpu.cycles_remaining,count);
  if(cpu.pc!=next||cpu.ppc!=next-6||cpu.ir!=0x026d||cpu.fault_pc!=next-2||
     !cpu.fault_pc_valid||cpu.sr!=0x2714||cpu.cycles_remaining!=-19)return 0;
 }
 return 1;
}

static int prefix_guards(void)
{
 for(unsigned i=0;i<25;i++){
  actor_prepare(0x62b56,0,100,0x195200,1,1);
  Er13OverlayContext ctx=actor_context();unsigned pc=cpu.pc;
  switch(i){
   case 0:cpu.sr|=0x8000;break;case 1:cpu.nmi_pending=1;break;
   case 2:cpu.trace_pending=1;break;case 3:cpu.irq_level=8;break;
   case 4:cpu.stopped=1;break;case 5:cpu.cycles_remaining=0;break;
   case 6:cpu.model=M68K_MODEL_68010;break;case 7:cpu.exception_thrown=1;break;
   case 8:cpu.in_address_error=1;break;case 9:cpu.in_bus_error=1;break;
   case 10:cpu.fault_valid=1;break;case 11:cpu.group0_fault=1;break;
   case 12:cpu.fault_program_access=1;break;case 13:cpu.fault_trap_active=1;break;
   case 14:cpu.memory_callback_state=1;break;case 15:cpu.wait_bus=wait_bus_test;break;
   case 16:board.ram[0x106/2]=16;break;case 17:board.ram[0x11c/2]=0;break;
   case 18:cpu.pc++;pc++;break;case 19:cpu.fc_cb=observe_fc;break;
   case 20:cpu.instr_hook_cb=pc_callback_test;break;case 21:cpu.pc_changed_cb=pc_callback_test;break;
   case 22:ctx.abi_version++;break;case 23:ctx.context_bytes-=4;break;case 24:cpu.pc+=2;break;
  }
  M68kCpu before=cpu;Board old=board;
  if(er567_selected(pc,&ctx)||memcmp(&before,&cpu,sizeof cpu)||memcmp(&old,&board,sizeof board)||count){
   fprintf(stderr,"actor guard failed %u\n",i);return 0;
  }
  actor_guards++;
 }
 return 1;
}

int main(void)
{
 FILE*f=fopen("project/cd/PROGRAM.BIN","rb");
 if(!f||fread(rom_data,1,sizeof rom_data,f)!=sizeof rom_data)return 2;fclose(f);
 if(!core_pins())return 3;
 /* Meaningful RED: the original selected executor declines this exact prefix. */
 if(!actor_check(0x62b56,31,81,0x195200,0xffff,0x101,1,1,20))return 10;
 const unsigned pcs[]={0x62b56,0x62b5c,0x62b7c};
 const struct {unsigned velocity,old,masked,flags;} pairs[]={
  {0xffff,0x100,0,20},{1,0x01ffff00,0,4},{1,0x7fffff00,0,4},
  {0x8000,0x00800000,0,20},{0,0xffffffff,0x01ffffff,0},
  {0xffff,0,0x01ffff00,0},{0xffff,0xffffffff,0x01fffeff,16},
  {1,1,0x101,4},{0xffff,0x101,1,20},{0x7fff,0,0x007fff00,0},
 };
 for(unsigned p=0;p<3;p++){
  unsigned pc=pcs[p];int threshold=p==0?80:64;
  for(int budget=-1;budget<=102;budget++)
   if(!actor_check(pc,7,budget,0x195200,0xffff,0x101,budget>threshold,1,20))return 11;
  for(unsigned ccr=0;ccr<32;ccr++)for(unsigned v=0;v<sizeof pairs/sizeof *pairs;v++)
   if(!actor_check(pc,ccr,threshold+1,0x195202,pairs[v].velocity,pairs[v].old,1,
                   pairs[v].masked,pairs[v].flags))return 12;
  const unsigned bases[]={0x193ffe,0x194000,0x194002,0x197fda,0x197fdc,0x197fde,
                          0x197ffe,0x198000,0x195201,0x1195200,0xffffffff};
  for(unsigned b=0;b<sizeof bases/sizeof *bases;b++)
   if(!actor_check(pc,16,752,bases[b],1,1,actor_span(bases[b]),0x101,4))return 13;
 }
 for(unsigned pc=0x62b54;pc<=0x62b90;pc++){
  if(pc==0x62b56||pc==0x62b5c||pc==0x62b7c)continue;
  if(!actor_check(pc,0,752,0x195200,1,1,0,0x101,4))return 14;
 }
 if(!prefix_guards())return 15;
 printf("{\"cases\":%u,\"matched\":%u,\"safe_declines\":%u,\"guards\":%u,\"core_pins\":3}\n",
        actor_cases,actor_hits,actor_declines,actor_guards);
 return 0;
}
