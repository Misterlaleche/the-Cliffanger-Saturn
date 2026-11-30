/* Exact phase-specific continuation around the unchanged ten-triple map copy.
 * The caller has already established the normal ABI3/68000/stage guards.
 * Only MOVEA/ADDI use A6; their fixed Work RAM base is checked before access. */
#define ER567_MAP_RETIRE(opcode,target,charge,fault) do { \
 c->ppc=pc;c->ir=(opcode);c->pc=(target); \
 c->fault_pc_valid=(fault)!=0;if(fault)c->fault_pc=(fault); \
 c->cycles_remaining-=(charge);progress=1;pc=c->pc; \
 if(c->cycles_remaining<=0)return 1; \
} while(0)

static int er567_map_pairs(const Er13OverlayContext *ctx,unsigned pc);
static int rp_impl_er567_map_pairs(const Er13OverlayContext *ctx,unsigned pc)
{
 M68kCpu*c=ctx->cpu;
 unsigned base=pc>=0x5de8eu?0x5de8eu:0x5de40u;
 unsigned end=base==0x5de40u?0x5de8eu:0x5dedau;
 int progress=0;
 while(pc>=base&&pc<end){
  unsigned offset=pc-base;
  if(offset-4u<60u){
   if(!er567_frozen_map_pairs(ctx,pc))return progress;
   progress=1;pc=c->pc;
   /* A positive-budget exit inside the triples is their safe fallback.
    * Continue only after their final store reaches this row's metadata. */
   if(c->cycles_remaining<=0||pc!=base+0x40u)return 1;
   continue;
  }
  switch(offset){
  case 0:{
   if(c->a_regs[6].l!=0x194000u)return progress;
   unsigned value=er567_r4(ctx,0x195e5eu);
   c->a_regs[1].l=value;
   ER567_MAP_RETIRE(0x226e,pc+4,16,pc+2);break;
  }
  case 0x40:{
   if(c->a_regs[6].l!=0x194000u)return progress;
   unsigned value=er567_r4(ctx,0x195e5eu),result=value+0x40u;
   er567_w4(ctx,0x195e5eu,result);
   c->sr=fadd4(c->sr,value,0x40u,result);
   ER567_MAP_RETIRE(0x06ae,pc+8,32,pc+6);break;
  }
  case 0x48:{
   unsigned value=(u16)(c->d_regs[0].w-1u);
   c->d_regs[0].w=value;
   unsigned next=value==0xffffu?pc+4:base;
   ER567_MAP_RETIRE(0x51c8,next,value==0xffffu?14:10,0);break;
  }
  case 0x4c:
   /* This offset exists only in the forward loop. The reverse DBF falls
    * directly through to 5DEDA, outside this continuation's admitted span. */
   ER567_MAP_RETIRE(0x604c,0x5deda,10,0);break;
  default:return progress;
  }
 }
 return progress;
}
static int er567_map_pairs(const Er13OverlayContext *ctx,unsigned pc)
{
 unsigned token=rp_enter(RP_MAP,pc,ctx->cpu->cycles_remaining);
 int result=rp_impl_er567_map_pairs(ctx,pc);
 
 rp_leave(token,ctx->cpu->cycles_remaining,result,ctx->cpu->pc);return result;
}
#undef ER567_MAP_RETIRE
