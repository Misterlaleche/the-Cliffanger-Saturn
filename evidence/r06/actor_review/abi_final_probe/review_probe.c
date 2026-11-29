/* Real production entry versus unchanged original m68k_step. A missing actor
 * handler, wrong budget boundary, CCR/auxiliary latch, or bus operation fails. */
#define main original_main
#include "differential.c"
#undef main

static const unsigned actor_heads[]={
#include "actor_full_original_pcs.inc"
};
static unsigned cases,hits,misses,guard_cases,original_steps,returns,head_seen[77];
static u8 actor_read1(M68kCpu*c,u32 a)
{u8 v=read8(c,a);if(!program_access)er567_data_trace(0,1,a,v);return v;}
static void actor_write1(M68kCpu*c,u32 a,u8 v)
{er567_data_trace(1,1,a,v);write8(c,a,v);}
static int ram(unsigned a,unsigned n){return !(a&1u)&&a-0x194000u<=0x4000u-n;}
static void put2(unsigned a,unsigned v){if(ram(a,2))board.ram[(a-0x194000u)/2]=(u16)v;}
static void put4(unsigned a,unsigned v){if(ram(a,4)){put2(a,v>>16);put2(a+2,v);}}
static void put1(unsigned a,unsigned v)
{if(a>=0x194000&&a<0x198000){unsigned i=(a-0x194000)/2,w=board.ram[i];board.ram[i]=(a&1)?(w&0xff00)|(v&255):(w&255)|((v&255)<<8);}}

typedef struct {
 unsigned pc,variant,ccr,a5,a6,a0,a7,d0,d1,d7,position[2],velocity[2],decay[2];
 unsigned animation,style,world,gate,boost,return_pc,fault_bus_valid,operand_program;
 int budget;
} ActorCase;

static ActorCase standard(unsigned pc,unsigned variant,unsigned ccr,int budget)
{
 static const unsigned word[]={0,1,0xffff,0x8000,0x7fff,0x80,0xff80,0x180};
 static const unsigned position[]={1,0x01ffff00,0x7fffffff,0x80000000,0xffffffff,0x01800000,0x00800001,0x00010000};
 ActorCase x={0};x.pc=pc;x.variant=variant;x.ccr=ccr;x.budget=budget;
 x.a5=0x195200;x.a6=0x194000;x.a0=0x628ee;x.a7=0x197ff0;
 x.d0=0x5a5a0004;x.d1=(variant&1)?0x80000000:0x24688000;x.d7=(variant&2)?0:0x11223344;
 x.position[0]=position[variant%8];x.position[1]=position[(variant+3)%8];
 x.velocity[0]=word[variant%8];x.velocity[1]=word[(variant+1)%8];
 x.decay[0]=word[(variant+2)%8];x.decay[1]=word[(variant+3)%8];
 x.animation=word[(variant+4)%8];x.style=(variant&1)?0x60:0x1234;
 x.world=variant%3==0?0:variant%3==1?1:0x80000000;
 x.gate=(variant&2)?0x80:0;x.boost=variant&1;x.return_pc=0xc4ee;x.fault_bus_valid=variant&1;
 return x;
}

static unsigned review_sr_base=0x2700,review_stage=4,review_order=20,review_irq=0;
static int review_index=-1;
static void setup(const ActorCase*x)
{
 prepare(x->pc,x->variant+1,x->budget,x->a0,0x195fb0);
 cpu.a_regs[5].l=x->a5;cpu.a_regs[6].l=x->a6;cpu.a_regs[7].l=x->a7;
 cpu.d_regs[0].l=x->d0;cpu.d_regs[1].l=x->d1;cpu.d_regs[7].l=x->d7;cpu.sr=review_sr_base|(x->ccr&31);cpu.irq_level=review_irq;
 cpu.read8_cb=actor_read1;cpu.write8_cb=actor_write1;
 cpu.fault_pc=0xabcdef02;cpu.fault_pc_valid=1;cpu.fault_address=0x123456;
 cpu.fault_ir=0xcafe;cpu.fault_ssw=0xa55a;cpu.fault_bus_word=0xbeef;
 cpu.fault_bus_word_valid=x->fault_bus_valid;cpu.operand_program_space=x->operand_program;
 cpu.usp=0xabcde0;cpu.ssp=0x197e00;
 cpu.exception_depth=3; /* Successful instructions preserve this raw auxiliary. */
 put2(x->a6+0x1ac,0);put4(x->a6+0x1e2e,x->world);put1(x->a6+0x1e55,x->gate);put1(x->a6+0x1e70,x->boost);
 if(ram(x->a5,0x30)){
  put4(x->a5+4,x->position[0]);put4(x->a5+8,x->position[1]);
  put2(x->a5+0x20,x->velocity[0]);put2(x->a5+0x22,x->velocity[1]);
  put2(x->a5+0x2c,x->decay[0]);put2(x->a5+0x2e,x->decay[1]);
  put2(x->a5+0x24,x->animation);put2(x->a5+0x26,x->style);
 }
 put4(x->a7,x->return_pc);
 board.ram[0x106/2]=review_stage;board.ram[0x11c/2]=review_order;
 if(review_index>=0)put2(0x1941ac,(unsigned)review_index);
 count=0;program_access=0;
}

static int same_aux(const M68kCpu*a,const M68kCpu*b)
{
#define SAME(f) if(a->f!=b->f){fprintf(stderr,"auxiliary mismatch %s %x/%x\n",#f,(unsigned)a->f,(unsigned)b->f);return 0;}
 SAME(fault_pc);SAME(fault_pc_valid);SAME(fault_address);SAME(fault_ir);SAME(fault_ssw);
 SAME(fault_program_access);SAME(fault_valid);SAME(fault_bus_word);SAME(fault_bus_word_valid);
 SAME(operand_program_space);SAME(group0_fault);SAME(fault_trap_active);SAME(memory_callback_state);
 SAME(exception_thrown);SAME(exception_depth);SAME(in_address_error);SAME(in_bus_error);
#undef SAME
 return 1;
}

static int check_actor(const ActorCase*x,int expected)
{
 static State actual,reference,initial_board;
 setup(x);M68kCpu initial=cpu;take(&initial_board);
 Er13OverlayContext ctx=er13_overlay_context;ctx.r2=cr2;ctx.r4=cr4;ctx.w2=cw2;ctx.w4=cw4;
 int hit=erov_entry(x->pc,&ctx,0,0);
 if(hit!=expected){fprintf(stderr,"public actor admission pc=%x variant=%u budget=%d got=%d expected=%d\n",x->pc,x->variant,x->budget,hit,expected);return 0;}
 M68kCpu candidate=cpu;unsigned char fast[256],slow[256];size_t n=m68k_serialize(&cpu,fast,sizeof fast);
 unsigned naccess=count;memcpy(wanted,accesses,count*sizeof(Access));take(&actual);
 if(!hit&&(memcmp(&initial,&cpu,sizeof cpu)||memcmp(&initial_board,&actual,sizeof actual)||count)){
  fprintf(stderr,"public actor decline mutated state pc=%x budget=%d\n",x->pc,x->budget);return 0;
 }
 if(hit&&candidate.cycles_remaining>=x->budget){fprintf(stderr,"actor reported progress without retirement\n");return 0;}
 setup(x);
 if(hit){
  cpu.fc_cb=observe_fc;unsigned steps=0;
  do{m68k_step(&cpu);if(++steps>77){fprintf(stderr,"oracle exceeded bounded actor routine\n");return 0;}}while(cpu.cycles_remaining>candidate.cycles_remaining&&cpu.cycles_remaining>0);
  original_steps+=steps;
 }
 m68k_serialize(&cpu,slow,sizeof slow);take(&reference);
 if(memcmp(fast,slow,n)||memcmp(&actual,&reference,sizeof actual)||count!=naccess||
    memcmp(accesses,wanted,count*sizeof(Access))||!same_aux(&candidate,&cpu)){
  fprintf(stderr,"actor mismatch pc=%x variant=%u ccr=%u budget=%d end=%x/%x debt=%d/%d bus=%u/%u state=%d\n",x->pc,x->variant,x->ccr,x->budget,candidate.pc,cpu.pc,candidate.cycles_remaining,cpu.cycles_remaining,naccess,count,memcmp(&actual,&reference,sizeof actual));
  for(unsigned i=0;i<n;i++)if(fast[i]!=slow[i])fprintf(stderr,"CPU byte %u %02x/%02x\n",i,fast[i],slow[i]);
  for(unsigned i=0;i<count&&i<naccess;i++)if(memcmp(accesses+i,wanted+i,sizeof(Access))){fprintf(stderr,"bus %u candidate %u/%u/%x/%x A0=%x original %u/%u/%x/%x A0=%x\n",i,wanted[i].w,wanted[i].n,wanted[i].a,wanted[i].v,wanted[i].a0,accesses[i].w,accesses[i].n,accesses[i].a,accesses[i].v,accesses[i].a0);break;}
  return 0;
 }
 cases++;if(hit){hits++;if(candidate.pc==0xc4ee)returns++;}else misses++;
 for(unsigned i=0;i<77;i++)if(x->pc==actor_heads[i])head_seen[i]++;
 return 1;
}

static int budget_boundaries(void)
{
 /* Boundaries are derived only from the unchanged interpreter's own path. */
 for(unsigned h=0;h<77;h++)for(unsigned v=0;v<8;v++){
  ActorCase x=standard(actor_heads[h],v,31,10000);unsigned costs[77],steps=0;
  setup(&x);cpu.fc_cb=observe_fc;
  do{m68k_step(&cpu);costs[steps++]=10000-cpu.cycles_remaining;
     if(steps>77||cpu.exception_thrown){fprintf(stderr,"bad original boundary path\n");return 0;}
  }while(cpu.pc>=0x62b56&&cpu.pc<=0x62c66);
  for(unsigned i=0;i<steps;i++)for(int delta=-1;delta<=1;delta++){
   x.budget=(int)costs[i]+delta;if(!check_actor(&x,1))return 0;
  }
 }
 return 1;
}

static int actor_guards(void)
{
 for(unsigned g=0;g<25;g++){
  ActorCase x=standard(0x62b6e,0,0,1000);setup(&x);
  Er13OverlayContext ctx=er13_overlay_context;unsigned pc=cpu.pc;
  switch(g){
   case 0:cpu.sr|=0x8000;break;case 1:cpu.nmi_pending=1;break;case 2:cpu.trace_pending=1;break;
   case 3:cpu.irq_level=8;break;case 4:cpu.stopped=1;break;case 5:cpu.cycles_remaining=0;break;
   case 6:cpu.model=M68K_MODEL_68010;break;case 7:cpu.exception_thrown=1;break;
   case 8:cpu.in_address_error=1;break;case 9:cpu.in_bus_error=1;break;
   case 10:cpu.fault_valid=1;break;case 11:cpu.group0_fault=1;break;case 12:cpu.fault_program_access=1;break;
   case 13:cpu.fault_trap_active=1;break;case 14:cpu.memory_callback_state=1;break;
   case 15:cpu.wait_bus=wait_bus_test;break;case 16:board.ram[0x106/2]=16;break;
   case 17:board.ram[0x11c/2]=0;break;case 18:cpu.pc++;pc++;break;case 19:cpu.fc_cb=observe_fc;break;
   case 20:cpu.instr_hook_cb=pc_callback_test;break;case 21:cpu.pc_changed_cb=pc_callback_test;break;
   case 22:ctx.abi_version++;break;case 23:ctx.context_bytes-=4;break;case 24:cpu.pc+=2;break;
  }
  M68kCpu before=cpu;Board old=board;
  if(erov_entry(pc,&ctx,0,0)||memcmp(&before,&cpu,sizeof cpu)||memcmp(&old,&board,sizeof board)||count){fprintf(stderr,"actor guard failed %u\n",g);return 0;}
  guard_cases++;
 }
 for(unsigned h=0;h<77;h++){
  ActorCase x=standard(actor_heads[h],0,0,1000);setup(&x);unsigned pending=0xcafe;
  M68kCpu before=cpu;Board old=board;
  if(erov_entry(x.pc,&er13_overlay_context,0x4e71,&pending)||pending!=0xcafe||memcmp(&before,&cpu,sizeof cpu)||memcmp(&old,&board,sizeof board)||count)return 0;
  x.operand_program=1;if(!check_actor(&x,0))return 0;
 }
 return 1;
}

static int directed(void)
{
 {ActorCase x=standard(0x62c3c,1,31,1);x.d0=0x1234abcd;if(!check_actor(&x,1))return 0;}
 for(unsigned value=0;value<3;value++){
  ActorCase x=standard(0x62b56,value,31,1000);x.d7=0xa5a58001;
  x.velocity[0]=x.decay[0]=(unsigned[]){1,0x8000,0xffff}[value];
  x.velocity[1]=x.decay[1]=x.velocity[0];
  if(!check_actor(&x,1))return 0;
 }
 const unsigned a5s[]={0x194000,0x194002,0x197fce,0x197fd0,0x19418c,0x1941a8,0x195e2a,0x195e44,0x195e4c};
 for(unsigned a=0;a<sizeof a5s/sizeof *a5s;a++)for(unsigned v=0;v<8;v++)for(unsigned b=1;b<=1000;b+=31){
  ActorCase x=standard(0x62b56,v,31,b);x.a5=a5s[a];if(!check_actor(&x,1))return 0;
 }
 const unsigned bad[]={0x193ffe,0x197fd2,0x198000,0x195201,0x1195200,0xffffffff};
 for(unsigned a=0;a<sizeof bad/sizeof *bad;a++){
  ActorCase x=standard(0x62b6e,0,0,1000);x.a5=bad[a];if(!check_actor(&x,0))return 0;
 }
 for(unsigned a=0;a<3;a++){
  ActorCase x=standard(0x62b6e,0,0,1000);x.a6=(unsigned[]){0x194002,0x193ffe,0x1194000}[a];if(!check_actor(&x,0))return 0;
 }
 const unsigned indices[]={0,2,0x7ffe,0x8000,0xfffe,1,0x7fff,0xffff};
 const unsigned bases[]={0,2,0x628ee,0x62c68,0xffffc,0xffffe,0x100000,0x194000,0x19520c,0x197ffc,0x197ffe,0x198000,0x1194000};
 const unsigned indexed[]={0x62bb4,0x62bbc,0x62c4e};
 for(unsigned p=0;p<3;p++)for(unsigned a=0;a<sizeof bases/sizeof *bases;a++)for(unsigned k=0;k<sizeof indices/sizeof *indices;k++){
  ActorCase x=standard(indexed[p],1,31,1);x.a0=bases[a];x.d0=0x12340000|indices[k];
  unsigned address=x.a0+(u32)(s32)(s16)x.d0+(p==0?2:0),width=p==2?4:2;
  int safe=!(address&1)&&((address<=0x100000-width)||ram(address,width));
  if(!check_actor(&x,safe))return 0;
 }
 for(unsigned v=0;v<8;v++){
  ActorCase x=standard(0x62c34,v,31,1000);x.a7=x.a5+0x0c;if(!check_actor(&x,1))return 0;
  for(unsigned offset=0x0a;offset<=0x0e;offset+=2){x=standard(0x62c4e,v,31,1000);x.a0=x.a5+offset;x.d0=0;if(!check_actor(&x,1))return 0;}
  x=standard(0x62c34,v,31,1000);x.a7=x.a5+0x24;if(!check_actor(&x,1))return 0;
  x=standard(0x62b56,v,31,1000);x.a7=x.a5+4;if(!check_actor(&x,1))return 0;
 }
 {ActorCase x=standard(0x62c54,0,31,1000);x.a5=0x195e4c;x.animation=0x0080;if(!check_actor(&x,1))return 0;}
 const unsigned stacks[]={0x194000,0x194002,0x197ffc,0x197ffe,0x197fff,0x198000,0x1197ff0};
 const unsigned targets[]={0xc4ee,0xc4ef,0,0x100000,0x62b56};
 for(unsigned a=0;a<sizeof stacks/sizeof *stacks;a++)for(unsigned t=0;t<sizeof targets/sizeof *targets;t++){
  ActorCase x=standard(0x62c66,1,31,1);x.a7=stacks[a];x.return_pc=targets[t];
  if(!check_actor(&x,ram(x.a7,4)&&x.return_pc==0xc4ee))return 0;
 }
 return 1;
}

int supplied_full_suite_main(void)
{
 FILE*f=fopen("project/cd/PROGRAM.BIN","rb");if(!f||fread(rom_data,1,sizeof rom_data,f)!=sizeof rom_data)return 2;fclose(f);
 /* RED against R05: this real public entry must retire MOVE.W, not decline. */
 ActorCase first=standard(0x62b6e,0,31,1);if(!check_actor(&first,1))return 10;
 /* Literal complete-route assertion prevents a candidate that always stops at
  * one instruction from passing the variable-debt equivalence checks. */
 first=standard(0x62b56,4,31,1000);setup(&first);
 if(erov_entry(first.pc,&er13_overlay_context,0,0)!=1||cpu.pc!=0xc4ee||cpu.ppc!=0x62c66||cpu.ir!=0x4e75||cpu.fault_pc_valid){fprintf(stderr,"actor failed full bounded route\n");return 11;}
 for(unsigned h=0;h<77;h++)for(unsigned ccr=0;ccr<32;ccr++)for(unsigned v=0;v<2;v++){
  ActorCase x=standard(actor_heads[h],v,ccr,1);if(!check_actor(&x,1))return 12;
 }
 for(unsigned pc=0x62b54;pc<=0x62c68;pc++){
  unsigned is_head=0;for(unsigned h=0;h<77;h++)is_head|=pc==actor_heads[h];
  if(!is_head){ActorCase x=standard(pc,0,0,1000);if(!check_actor(&x,0))return 13;}
 }
 if(!budget_boundaries())return 14;
 if(!directed())return 15;
 if(!actor_guards())return 16;
 for(unsigned h=0;h<77;h++)if(!head_seen[h])return 17;
 printf("{\"cases\":%u,\"matched\":%u,\"safe_declines\":%u,\"guards\":%u,\"heads\":77,\"original_steps\":%u,\"complete_returns\":%u}\n",cases,hits,misses,guard_cases,original_steps,returns);
 return 0;
}

int main(void)
{
 FILE*f=fopen("project/cd/PROGRAM.BIN","rb");
 if(!f||fread(rom_data,1,sizeof rom_data,f)!=sizeof rom_data)return 2;fclose(f);
 unsigned abi_cases=0;
 for(unsigned h=0;h<77;h++)for(unsigned bad=0;bad<3;bad++)for(unsigned nulls=1;nulls<=3;nulls++){
  ActorCase x=standard(actor_heads[h],0,31,1);setup(&x);
  M68kCpu before=cpu;Board old=board;Er13OverlayContext ctx=er13_overlay_context;
  if(!bad)ctx.abi_version^=0x80000000u;
  else if(bad==1)ctx.context_bytes=0;
  else ctx.context_bytes+=4;
  if(nulls&1)ctx.cpu=0;
  if(nulls&2)ctx.board=0;
  if(erov_entry(x.pc,&ctx,0,0)||memcmp(&before,&cpu,sizeof cpu)||memcmp(&old,&board,sizeof board)||count){fprintf(stderr,"malformed public ABI mutated or admitted %x/%u/%u\n",x.pc,bad,nulls);return 30;}
  abi_cases++;
 }
 const unsigned sr[]={0x0000,0x0700,0x2000,0x4700};
 const unsigned phase[][2]={{0,16},{4,20},{24,24},{24,28}};
 for(unsigned s=0;s<4;s++)for(unsigned p=0;p<4;p++)for(unsigned h=0;h<77;h++){
  review_sr_base=sr[s];review_stage=phase[p][0];review_order=phase[p][1];
  review_irq=(sr[s]>>8)&7u;
  ActorCase x=standard(actor_heads[h],(h+s+p)&1u,31,1);
  if(!check_actor(&x,1))return 20;
 }
 review_sr_base=0x2700;review_stage=4;review_order=20;review_irq=0;
 for(unsigned h=0;h<77;h++)for(unsigned b=0;b<3;b++){
  ActorCase x=standard(actor_heads[h],0,31,(int[]){0,-1,(-2147483647-1)}[b]);
  if(!check_actor(&x,0))return 21;
 }
 for(unsigned h=0;h<77;h++)for(unsigned flag=0;flag<2;flag++){
  ActorCase x=standard(actor_heads[h],0,31,1);x.fault_bus_valid=flag;
  if(!check_actor(&x,1))return 22;
 }
 for(unsigned k=0;k<3;k++){
  ActorCase x=standard((unsigned[]){0x62b56,0x62b5c,0x62b7c}[k],0,31,1000);
  x.a6=0x194002;if(!check_actor(&x,0))return 23;
  x.a6=0x194000;x.a5=0x197fdc;if(!check_actor(&x,0))return 24;
 }
 review_index=1;
 {ActorCase x=standard(0x62bb0,1,31,1000);if(!check_actor(&x,1))return 25;
  setup(&x);if(erov_entry(x.pc,&er13_overlay_context,0,0)!=1||cpu.pc!=0x62bb4||cpu.cycles_remaining!=988||cpu.ppc!=0x62bb0||cpu.fault_pc!=0x62bb2||!cpu.fault_pc_valid||count!=1)return 26;}
 review_index=-1;
 {ActorCase x=standard(0x62c48,1,31,1000);x.a0=0x198000;x.d0=0;x.d1=0x60;
  if(!check_actor(&x,1))return 27;
  setup(&x);if(erov_entry(x.pc,&er13_overlay_context,0,0)!=1||cpu.pc!=0x62c4e||cpu.cycles_remaining!=988||count!=0||cpu.fault_pc_valid)return 28;}
 {ActorCase x=standard(0x62c66,1,31,1);x.return_pc=0x0100c4ee;if(!check_actor(&x,0))return 29;}
 printf("{\"malformed_abi_cases\":%u,\"independent_cases\":%u,\"matched\":%u,\"safe_declines\":%u,\"original_steps\":%u,\"phase_orders\":4,\"upper_sr_patterns\":4,\"explicit_partial_declines\":2}\n",abi_cases,cases,hits,misses,original_steps);
 return 0;
}
