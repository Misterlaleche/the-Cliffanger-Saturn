/* Whole semantic groups from immutable World-v3 62B56..62C67.
 * Guard budgets admit every instruction through the last start (overshoot
 * remains exact). Small budgets and interior entries use the frozen core.
 * Every data access stays in original order, including live RAM aliases. */
#ifndef ER_SCALE_ACTOR_INCLUDED
#define ER_SCALE_ACTOR_INCLUDED
#ifdef ER567_TEST_TRACE
extern void er567_data_trace(unsigned,unsigned,unsigned,unsigned);
#define SCALE_DATA(w,n,a,v) er567_data_trace(w,n,a,v)
#else
#define SCALE_DATA(w,n,a,v) rp_direct((w),(n),(a))
#endif
static __attribute__((always_inline)) inline unsigned scale_r2(const Er13OverlayContext *ctx,unsigned a)
{unsigned v=*(const u16 *)((const u8 *)ctx->board->ram+(a-0x194000u));SCALE_DATA(0,2,a,v);return v;}
static __attribute__((always_inline)) inline unsigned scale_r4(const Er13OverlayContext *ctx,unsigned a)
{unsigned hi=scale_r2(ctx,a);return (hi<<16)|scale_r2(ctx,a+2);}
static __attribute__((always_inline)) inline unsigned scale_r1(const Er13OverlayContext *ctx,unsigned a)
{unsigned v=ctx->board->ram[(a-0x194000u)>>1];v=(a&1u)?v&255u:v>>8;SCALE_DATA(0,1,a,v);return v;}
static __attribute__((always_inline)) inline void scale_w2(const Er13OverlayContext *ctx,unsigned a,unsigned v)
{*(u16 *)((u8 *)ctx->board->ram+(a-0x194000u))=(u16)v;SCALE_DATA(1,2,a,(u16)v);}
static __attribute__((always_inline)) inline void scale_w4(const Er13OverlayContext *ctx,unsigned a,unsigned v)
{scale_w2(ctx,a,v>>16);scale_w2(ctx,a+2,v);}
static __attribute__((always_inline)) inline void scale_w1(const Er13OverlayContext *ctx,unsigned a,unsigned v)
{unsigned i=(a-0x194000u)>>1,w=ctx->board->ram[i];ctx->board->ram[i]=(a&1u)?(w&0xff00u)|(v&255u):(w&255u)|((v&255u)<<8);SCALE_DATA(1,1,a,v&255u);}
static int scale_actor_ready(unsigned pc,const Er13OverlayContext *ctx)
{
 if(ctx->abi_version!=ER13_OVERLAY_ABI_VERSION||ctx->context_bytes!=ER13_OVERLAY_CONTEXT_BYTES)return 0;
 const M68kCpu*c=ctx->cpu;
 unsigned stage=ctx->board->ram[0x106/2],order=ctx->board->ram[0x11c/2];
 if(!((stage==0u&&order==16u)||(stage==4u&&order==20u)||(stage==24u&&(order==24u||order==28u))))return 0;
 if(c->pc!=pc||c->cycles_remaining<=0||c->model!=M68K_MODEL_68000||
    c->stopped||c->nmi_pending||c->trace_pending||(c->sr&0x8000u)||
    c->irq_level>(int)((c->sr>>8)&7u)||c->wait_bus||c->fc_cb||
    c->instr_hook_cb||c->pc_changed_cb||c->exception_thrown||c->in_address_error||
    c->in_bus_error||c->fault_program_access||c->fault_valid||c->group0_fault||
    c->fault_trap_active||c->memory_callback_state||c->operand_program_space)return 0;
 return c->a_regs[6].l==0x194000u && !(c->a_regs[5].l&1u) && c->a_regs[5].l-0x194000u<=0x3fd0u;
}
#ifndef ER_SCALE_ACTOR_GROUP
#define ER_SCALE_ACTOR_GROUP(id) ((void)0)
#endif
static __attribute__((noinline,noclone,optimize("Os"))) int
er_scale_actor_run(unsigned pc,const Er13OverlayContext *ctx)
{
 if(!scale_actor_ready(pc,ctx))return 0;
 M68kCpu*c=ctx->cpu;unsigned actor=c->a_regs[5].l,sr=c->sr;
 unsigned value,source,dest,result,a,index,last=0,op=0,fault=c->fault_pc,valid=0;
 int budget=c->cycles_remaining,progress=0,cost;
#define SD(r) c->d_regs[r].l
#define SW(r) c->d_regs[r].w
#define SCALE_COMMIT(target,cycles,ppc,opcode,fp,isvalid) do {pc=(target);budget-=(cycles);last=(ppc);op=(opcode);if(fp)fault=(fp);valid=(isvalid);progress=1;} while(0)
 for(;;){
  switch(pc){
  case 0x62b56u:
   ER_SCALE_ACTOR_GROUP(0);
   scale_w1(ctx,actor+0x11u,1);sr=fnz1(sr,1);c->fault_bus_word_valid=0;
   SCALE_COMMIT(0x62b5cu,16,0x62b56u,0x1b7cu,0x62b5cu,1);break;
  case 0x62b5cu:case 0x62b7cu:{
   if(budget<=120)goto done;
   ER_SCALE_ACTOR_GROUP(pc==0x62b5cu?1:2);
   unsigned base=pc,axis=(pc==0x62b7cu)?2u:0u,pos=axis?8u:4u;
   value=scale_r2(ctx,actor+0x20u+axis);SD(0)=(u32)(s32)(s16)value<<8;
   dest=scale_r4(ctx,actor+pos);result=dest+SD(0);scale_w4(ctx,actor+pos,result);
   value=scale_r2(ctx,actor+pos)&0x1ffu;scale_w2(ctx,actor+pos,value);
   source=scale_r2(ctx,actor+0x2cu+axis);SW(1)=source;
   dest=scale_r2(ctx,actor+0x20u+axis);result=dest-source;scale_w2(ctx,actor+0x20u+axis,result);
   sr=fsub2(sr,dest,source,result);
   if((u16)result){SCALE_COMMIT(base+0x20u,122,base+0x1au,0x6604u,base+0x18u,0);}
   else{value=SW(7);scale_w2(ctx,actor+0x2cu+axis,value);sr=fnz2(sr,value);c->fault_bus_word_valid=0;SCALE_COMMIT(base+0x20u,132,base+0x1cu,0x3b47u,base+0x20u,1);}
   break;}
  case 0x62b9cu:
   if(budget<=40)goto done;
   ER_SCALE_ACTOR_GROUP(3);
   value=scale_r2(ctx,actor+0x20u);SW(0)=value;SD(0)=(SD(0)<<16)|(SD(0)>>16);
   value=scale_r2(ctx,actor+0x22u);SW(0)=value;sr=fnz4(sr,SD(0));
   if(SD(0)){SCALE_COMMIT(0x62bacu,42,0x62ba8u,0x6602u,0x62ba4u,0);}
   else{value=SD(7);scale_w4(ctx,actor,value);sr=fnz4(sr,value);c->fault_bus_word_valid=0;SCALE_COMMIT(0x62bacu,52,0x62baau,0x2a87u,0x62baeu,1);}
   break;
  case 0x62bacu:
   if(budget<=162)goto done;
   ER_SCALE_ACTOR_GROUP(4);
   /* A guard peek cannot change before the original index load: this
    * prefix writes only registers, and its two indexed spans are in ROM. */
   index=ctx->board->ram[0x1acu/2];a=0x628eeu+(u32)(s32)(s16)index;if(a&1u)goto done;
   c->a_regs[0].l=0x628eeu;SW(0)=scale_r2(ctx,0x1941acu);
   value=ctx->r2(a+2);SD(1)=(u32)(s32)(s16)value;source=SD(1);SD(1)=source<<7;
   sr=(sr&~16u)|(((source>>25)&1u)<<4);value=ctx->r2(a);SW(0)=value;
   dest=scale_r2(ctx,actor+4);sr=fcmp2(sr,SW(0),dest,SW(0)-dest);
   if(SW(0)==dest){SCALE_COMMIT(0x62bdeu,96,0x62bc4u,0x6718u,0x62bc2u,0);break;}
   cost=94;if(SW(0)<dest){SD(1)=0u-SD(1);cost+=14;}else cost+=10;
   value=scale_r2(ctx,actor+4);if(value>=0x180u){SD(1)=0u-SD(1);cost+=14;}else cost+=10;cost+=16;
   dest=scale_r4(ctx,actor+4);source=SD(1);result=dest+source;scale_w4(ctx,actor+4,result);
   value=scale_r2(ctx,actor+4)&0x1ffu;scale_w2(ctx,actor+4,value);
   sr=(sr&~31u)|((result<dest)<<4)|(value?0u:4u);
   SCALE_COMMIT(0x62bdeu,cost+44,0x62bd8u,0x026du,0x62bdcu,1);break;
  case 0x62bdeu:
   if(budget<=112)goto done;
   ER_SCALE_ACTOR_GROUP(5);
   SW(0)=0x80;SD(1)=0x8000;value=scale_r4(ctx,0x195e2eu);sr=fnz4(sr,value);
   if(!value){SCALE_COMMIT(0x62c16u,46,0x62becu,0x6728u,0x62beau,0);}
   else if(value&0x80000000u){SW(0)=0xe0;SD(1)=0x8000;sr=fnz4(sr,SD(1));SCALE_COMMIT(0x62c16u,74,0x62c10u,0x223cu,0x62beau,0);}
   else{SW(0)=0x20;SD(1)=0x10000;value=scale_r1(ctx,0x195e55u);sr=fnz1(sr,value);
    if(!value){SCALE_COMMIT(0x62c16u,94,0x62bfeu,0x6716u,0x62bfcu,0);}
    else{SW(0)=0;SD(1)=0x40000;sr=fnz4(sr,SD(1));SCALE_COMMIT(0x62c16u,122,0x62c0au,0x600au,0x62bfcu,0);}}
   break;
  case 0x62c16u:
   if(budget<=88)goto done;
   ER_SCALE_ACTOR_GROUP(6);
   dest=scale_r2(ctx,actor+8);source=SW(0);sr=fcmp2(sr,source,dest,source-dest);
   if(source==dest){SCALE_COMMIT(0x62c34u,22,0x62c1au,0x6718u,0x62c18u,0);break;}
   cost=20;if(source<dest){SD(1)=0u-SD(1);cost+=14;}else cost+=10;
   value=scale_r2(ctx,actor+8);if(value>=0x180u){SD(1)=0u-SD(1);cost+=14;}else cost+=10;cost+=16;
   dest=scale_r4(ctx,actor+8);source=SD(1);result=dest+source;scale_w4(ctx,actor+8,result);
   value=scale_r2(ctx,actor+8)&0x1ffu;scale_w2(ctx,actor+8,value);sr=(sr&~31u)|((result<dest)<<4)|(value?0u:4u);
   SCALE_COMMIT(0x62c34u,cost+44,0x62c2eu,0x026du,0x62c32u,1);break;
  case 0x62c34u:
   if(budget<=60)goto done;
   ER_SCALE_ACTOR_GROUP(7);
   SD(0)=0;c->a_regs[0].l=0x62c68u;value=scale_r1(ctx,actor+0x24u);SD(0)=value&0x1cu;
   value=scale_r2(ctx,actor+0x26u);SW(1)=value&0x60u;SW(0)=SW(0)+SW(1);
   value=ctx->r4(0x62c68u+SW(0));scale_w4(ctx,actor+0xcu,value);sr=fnz4(sr&~16u,value);c->fault_bus_word_valid=0;
   SCALE_COMMIT(0x62c54u,90,0x62c4eu,0x2b70u,0x62c54u,1);break;
  case 0x62c54u:
   if(budget<=40)goto done;
   ER_SCALE_ACTOR_GROUP(8);
   dest=scale_r2(ctx,actor+0x24u);result=dest+0x80u;scale_w2(ctx,actor+0x24u,result);sr=fadd2(sr,dest,0x80u,result);
   value=scale_r1(ctx,0x195e70u);sr=fnz1(sr,value);
   if(!value){SCALE_COMMIT(0x62c66u,42,0x62c5eu,0x6706u,0x62c5cu,0);}
   else{dest=scale_r2(ctx,actor+0x24u);result=dest+0x80u;scale_w2(ctx,actor+0x24u,result);sr=fadd2(sr,dest,0x80u,result);SCALE_COMMIT(0x62c66u,60,0x62c60u,0x066du,0x62c64u,1);}
   break;
  default:goto done;
  }
  if(budget<=0)break;
 }
done:
 if(progress){c->pc=pc;c->ppc=last;c->ir=op;c->sr=sr;c->cycles_remaining=budget;c->fault_pc=fault;c->fault_pc_valid=valid;}
 return progress;
#undef SCALE_COMMIT
#undef SD
#undef SW
}
/* Reject interior PCs before the executor creates its large register frame. */
static __attribute__((always_inline)) inline int
er_scale_actor(unsigned pc,const Er13OverlayContext *ctx);
static __attribute__((always_inline)) inline int
rp_impl_er_scale_actor(unsigned pc,const Er13OverlayContext *ctx)
{
 if(pc!=0x62b56u&&pc!=0x62b5cu&&pc!=0x62b7cu&&pc!=0x62b9cu&&pc!=0x62bacu&&pc!=0x62bdeu&&pc!=0x62c16u&&pc!=0x62c34u&&pc!=0x62c54u)return 0;
 return er_scale_actor_run(pc,ctx);
}
static __attribute__((always_inline)) inline int
er_scale_actor(unsigned pc,const Er13OverlayContext *ctx)
{
 unsigned token=rp_enter(RP_ACTOR,pc,ctx->cpu->cycles_remaining);
 int result=rp_impl_er_scale_actor(pc,ctx);
 
 rp_leave(token,ctx->cpu->cycles_remaining,result,ctx->cpu->pc);return result;
}
#undef SCALE_DATA
#endif
