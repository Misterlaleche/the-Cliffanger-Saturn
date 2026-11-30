/* Exact resumable World-v3 actor routine. Only immutable original instruction
 * heads are admitted. Readiness is shared with the accepted overlay. A5/A6
 * may alias; every RAM read remains after all preceding original stores. */
#include "/workspace/scratch/5ff592c17efa/performance_recovery/work/phase567/cpu/er567_actor_full_data.inc"

static __attribute__((noinline,noclone,optimize("Os"))) int
er567_actor_full(unsigned pc,const Er13OverlayContext *ctx);
static __attribute__((noinline,noclone,optimize("Os"))) int
rp_impl_er567_actor_full(unsigned pc,const Er13OverlayContext *ctx)
{
 if(!er567_ready(pc,ctx))return 0;
 M68kCpu*c=ctx->cpu;unsigned actor=c->a_regs[5].l;
 if(c->operand_program_space||
    c->a_regs[6].l!=0x194000u||!er567_ram_span(actor,0x30u))return 0;
 unsigned sr=c->sr,fault=c->fault_pc,valid=0,last=0,opcode=0,progress=0;
 int budget=c->cycles_remaining;
#define ACT_D(r) c->d_regs[r].l
#define ACT_W(r) c->d_regs[r].w
/* Each fetch resolves the current page again: an indexed data ROM read may
 * evict a page, so no instruction-page pointer survives an operand access. */
#define ACT_EXT(n) er567_col_raw2(ctx,pc+2u*(n))
 for(;;){
  unsigned offset=pc-0x62b56u;
  if(offset>=0x112u||(offset&1u))break;
  unsigned index=offset>>1,handler=er567_actor_tags[index];
  if(!handler)break;
  unsigned op=ACT_EXT(0),next=pc+2,cost=4,fp=0,flags=0;
  unsigned reg=(op>>9)&1u,a,value,dest,source,result;
  switch(handler){
  case ER567_ACT_MOVE_W:
   a=c->a_regs[op&7u].l+ACT_EXT(1);value=er567_r2(ctx,a);ACT_W(reg)=value;
   next+=2;cost=12;fp=pc+2;goto word_flags;
  case ER567_ACT_MOVE_B:
   value=er567_col_r1(ctx,actor+0x24u);ACT_D(0)=(ACT_D(0)&0xffffff00u)|value;
   next+=2;cost=12;fp=pc+2;goto byte_flags;
  case ER567_ACT_STORE:
   if(op==0x1b7cu){er567_col_w1(ctx,actor+0x11u,1);sr=fnz1(sr,1);next+=4;cost=16;fp=pc+6;}
   else if(op==0x2a87u){value=ACT_D(7);er567_w4(ctx,actor,value);cost=12;fp=pc+4;}
   else{value=ACT_W(7);er567_w2(ctx,actor+ACT_EXT(1),value);next+=2;cost=12;fp=pc+4;}
   c->fault_bus_word_valid=0;
   if(op==0x1b7cu)break;
   if(op==0x2a87u)goto long_flags;
   goto word_flags;
  case ER567_ACT_IMM:
   value=ACT_EXT(1);next+=2;cost=8;
   if(reg){value=(value<<16)|ACT_EXT(2);ACT_D(1)=value;next+=2;cost=12;goto long_flags;}
   ACT_W(0)=value;goto word_flags;
  case ER567_ACT_EXT:
   reg=op&1u;value=(u32)(s32)(s16)ACT_W(reg);ACT_D(reg)=value;goto long_flags;
  case ER567_ACT_SHIFT:{
   reg=op&1u;value=ACT_D(reg);
   /* Both original counts are fixed; avoid SH2 variable-shift helpers. */
   if(reg){result=value<<7;source=(value>>25)&1u;cost=22;}
   else{result=value<<8;source=(value>>24)&1u;cost=24;}
   ACT_D(reg)=result;sr&=~16u;flags=source*17u;value=result;goto long_flags;
  }
  case ER567_ACT_ADD_L:
   a=actor+ACT_EXT(1);dest=er567_r4(ctx,a);source=ACT_D(reg);result=dest+source;
   er567_w4(ctx,a,result);sr&=~16u;
   flags=(result<dest)*17u|((~(dest^source)&(dest^result)&0x80000000u)?2u:0u);
   value=result;next+=2;cost=24;fp=pc+2;goto long_flags;
  case ER567_ACT_AND_W:
   source=ACT_EXT(1);next+=2;cost=8;
   if(op&0x38u){a=actor+ACT_EXT(2);value=er567_r2(ctx,a)&source;er567_w2(ctx,a,value);next+=2;cost=20;fp=pc+4;}
   else{reg=op&1u;value=ACT_W(reg)&source;ACT_W(reg)=value;}
   goto word_flags;
  case ER567_ACT_SUB_W:
   a=actor+ACT_EXT(1);dest=er567_r2(ctx,a);source=ACT_W(1);result=dest-source;
   er567_w2(ctx,a,result);sr&=~16u;
   flags=((u16)dest<(u16)source)*17u|(((dest^source)&(dest^result)&32768u)?2u:0u);
   value=result;next+=2;cost=16;fp=pc+2;goto word_flags;
  case ER567_ACT_SWAP:
   value=ACT_D(0);value=(value<<16)|(value>>16);ACT_D(0)=value;goto long_flags;
  case ER567_ACT_TST_REG:
   value=ACT_D(0);goto long_flags;
  case ER567_ACT_LEA:
   c->a_regs[0].l=pc+2+(u32)(s32)(s16)ACT_EXT(1);next+=2;cost=8;fp=pc+2;break;
  case ER567_ACT_INDEX:{
   unsigned is_long=(op>>12)==2u;
   a=c->a_regs[0].l+(u32)(s32)(s16)ACT_W(0)+(u32)(s32)(s8)ACT_EXT(1);
   if(!er567_read_span(a,is_long?4u:2u))goto finished;
   if(is_long){value=er567_col_r4(ctx,a);er567_w4(ctx,actor+0xcu,value);next+=4;cost=30;fp=pc+6;c->fault_bus_word_valid=0;goto long_flags;}
   value=er567_col_r2(ctx,a);ACT_W(reg)=value;next+=2;cost=14;fp=pc+2;goto word_flags;
  }
  case ER567_ACT_CMP:
   if(op==0x0c6du){dest=er567_r2(ctx,actor+ACT_EXT(2));source=ACT_EXT(1);next+=4;cost=16;fp=pc+4;}
   else{dest=ACT_W(0);source=er567_r2(ctx,actor+ACT_EXT(1));next+=2;cost=12;fp=pc+2;}
   value=dest-source;flags=((u16)dest<(u16)source)|(((dest^source)&(dest^value)&32768u)?2u:0u);
   goto word_flags;
  case ER567_ACT_BRANCH:{
   unsigned mask=(op&0x800u)?8u:(op&0x200u)?4u:1u;
   int take=!(op&0xf00u)||((op&0x100u)?!!(sr&mask):!(sr&mask));
   if(take){next+=(s32)(s8)op;cost=10;}else cost=8;break;
  }
  case ER567_ACT_NEG:
   value=ACT_D(1);result=0u-value;ACT_D(1)=result;sr&=~16u;
   flags=(value?17u:0u)|(value==0x80000000u?2u:0u);value=result;cost=6;goto long_flags;
  case ER567_ACT_TST_MEM:
   a=0x194000u+ACT_EXT(1);
   next+=2;fp=pc+2;
   if(op==0x4aaeu){value=er567_r4(ctx,a);cost=16;goto long_flags;}
   value=er567_col_r1(ctx,a);cost=12;goto byte_flags;
  case ER567_ACT_MOVEQ:
   ACT_D(0)=0;sr=fnz4(sr,0);break;
  case ER567_ACT_NOP:
   break;
  case ER567_ACT_ADD_W:
   if(op==0x066du){a=actor+0x24u;dest=er567_r2(ctx,a);source=0x80u;next+=4;cost=20;fp=pc+4;}
   else{dest=ACT_W(0);source=ACT_W(1);}
   result=dest+source;sr&=~16u;
   flags=((u16)result<(u16)dest)*17u|((~(dest^source)&(dest^result)&32768u)?2u:0u);
   if(op==0x066du)er567_w2(ctx,a,result);else ACT_W(0)=result;
   value=result;goto word_flags;
  case ER567_ACT_RTS:
   a=c->a_regs[7].l;if(!er567_ram_span(a,4))goto finished;
   /* A guard peek into ordinary RAM is not a guest bus read. The real pop
    * below preserves both reads exactly once and observes all prior stores. */
   value=(a-0x194000u)>>1;
   if(((u32)ctx->board->ram[value]<<16|ctx->board->ram[value+1])!=0xc4eeu)goto finished;
   next=er567_r4(ctx,a);c->a_regs[7].l=a+4;cost=16;break;
  }
  goto retired;
byte_flags:
  sr=fnz1(sr,value)|flags;goto retired;
word_flags:
  sr=fnz2(sr,value)|flags;goto retired;
long_flags:
  sr=fnz4(sr,value)|flags;
retired:
  last=pc;opcode=op;pc=next;budget-=cost;progress=1;
  valid=fp!=0;if(fp)fault=fp;
  if(budget<=0||handler==ER567_ACT_RTS)break;
 }
finished:
 if(progress){c->pc=pc;c->ppc=last;c->ir=opcode;c->sr=sr;c->cycles_remaining=budget;c->fault_pc=fault;c->fault_pc_valid=valid;}
 return progress;
#undef ACT_D
#undef ACT_W
#undef ACT_EXT
}
static __attribute__((noinline,noclone,optimize("Os"))) int
er567_actor_full(unsigned pc,const Er13OverlayContext *ctx)
{
 unsigned token=rp_enter(RP_OVERLAY_ACTOR,pc,ctx->cpu->cycles_remaining);
 int result=rp_impl_er567_actor_full(pc,ctx);
 
 rp_leave(token,ctx->cpu->cycles_remaining,result,ctx->cpu->pc);return result;
}
