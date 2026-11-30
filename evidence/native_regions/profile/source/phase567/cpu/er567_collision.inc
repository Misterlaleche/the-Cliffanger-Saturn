/* Exact specialization of World-v3 collision code 000518..000dbc.
 * Entry readiness and phase selection belong to er567_selected. This executor
 * accepts only pinned instruction starts, A6=194000 and an even Work RAM actor.
 * Every memory access is validated before the current instruction mutates any
 * state. MOVEM/RTS, exceptional addresses and all other PCs safely return to the
 * preserved dispatcher. No collision result or game condition is approximated.
 */
#ifndef ER567_COLLISION_INCLUDED
#define ER567_COLLISION_INCLUDED
#include "/workspace/scratch/5ff592c17efa/performance_recovery/work/phase567/cpu/er567_collision_compact.inc"
#ifdef ER567_TEST_TRACE
extern void er567_data_trace(unsigned,unsigned,unsigned,unsigned);
#define ER567_COL_TRACE(w,s,a,v) er567_data_trace(w,s,a,v)
#else
#define ER567_COL_TRACE(w,s,a,v) ((void)0)
#endif
static unsigned er567_col_nz(unsigned sr,unsigned value,unsigned mask,unsigned sign)
{return (sr&~15u)|((value&mask)?0:4u)|((value&sign)?8u:0);}
static unsigned er567_col_add(unsigned sr,unsigned dst,unsigned src,unsigned result)
{
 unsigned carry=(u16)result<(u16)dst;
 return (er567_col_nz(sr,result,65535u,32768u)&~16u)|(carry*17u)|((~(dst^src)&(dst^result)&32768u)?2u:0);
}
static unsigned er567_col_sub(unsigned sr,unsigned dst,unsigned src,unsigned result,unsigned mask,unsigned sign)
{
 unsigned carry=(dst&mask)<(src&mask);
 return (er567_col_nz(sr,result,mask,sign)&~16u)|(carry*17u)|(((dst^src)&(dst^result)&sign)?2u:0);
}
static int er567_col_span(unsigned address,unsigned width)
{
 unsigned a=address&0xffffffu;
 if(width>1&&(a&1u))return 0;
 return a<=0x100000u-width||(a>=0x194000u&&a<=0x198000u-width);
}
static unsigned er567_col_raw2(const Er13OverlayContext*ctx,unsigned a)
{
 a&=0xffffffu;
 if(a>=0x194000u)return ctx->board->ram[(a-0x194000u)>>1];
#ifdef ER_SATURN
 const u8 *p=ctx->pages[a>>11];
 if(p)return *(const u16*)(p+(a&2047u));
#endif
 return ctx->rom16(a);
}
static unsigned er567_col_r1(const Er13OverlayContext*ctx,unsigned a)
{
 unsigned word=er567_col_raw2(ctx,a&~1u),value=(a&1u)?word&255u:word>>8;
 ER567_COL_TRACE(0,1,a,value);return value;
}
static unsigned er567_col_r2(const Er13OverlayContext*ctx,unsigned a)
{
 unsigned value=er567_col_raw2(ctx,a);ER567_COL_TRACE(0,2,a,value);return value;
}
static unsigned er567_col_r4(const Er13OverlayContext*ctx,unsigned a)
{
 unsigned high=er567_col_r2(ctx,a);return (high<<16)|er567_col_r2(ctx,a+2);
}
static void er567_col_w1(const Er13OverlayContext*ctx,unsigned a,unsigned value)
{
 unsigned offset=(a&0xffffffu)-0x194000u;u16 *p=ctx->board->ram+(offset>>1);
 ER567_COL_TRACE(1,1,a,(u8)value);
 *p=(offset&1u)?(*p&0xff00u)|(u8)value:(*p&255u)|((u16)(u8)value<<8);
}
static void er567_col_w2(const Er13OverlayContext*ctx,unsigned a,unsigned value)
{
 ER567_COL_TRACE(1,2,a,(u16)value);ctx->board->ram[((a&0xffffffu)-0x194000u)>>1]=(u16)value;
}
static int er567_collision(const Er13OverlayContext*ctx,unsigned pc);
static int rp_impl_er567_collision(const Er13OverlayContext*ctx,unsigned pc)
{
 M68kCpu*c=ctx->cpu;unsigned actor=c->a_regs[5].l&0xffffffu;
 if(c->cycles_remaining<=0||c->a_regs[6].l!=0x194000u||actor<0x194000u||actor>0x197fdeu||(actor&1u))return 0;
 unsigned sr=c->sr,progressed=0,last=0,opcode=0,fault=c->fault_pc,valid=0;
 int budget=c->cycles_remaining;
#define COL_D(r) c->d_regs[r].l
#define COL_W(r) c->d_regs[r].w
#define COL_A(r) c->a_regs[r].l
#define COL_BYTE(r,v) (COL_D(r)=(COL_D(r)&0xffffff00u)|(u8)(v))
 for(;;){
  unsigned offset=pc-0x518u;
  if(offset>=0x8a6u||(pc&1u))break;
  unsigned index=offset>>1;
  unsigned token=er567_col_tokens[index];
  unsigned handler=er567_col_handlers[token];
  if(!handler)break;
  unsigned op=er567_col_values[token],next=pc+2,cost=0,fp=0,fv=0;
  unsigned reg=(op>>9)&7u,src=op&7u,address,value,dest,result;
  switch(handler){
  case ER567_COL_BRANCH_Z:{
   if((op&0x100u)?(sr&4u):!(sr&4u)){next=pc+2+(s8)op;cost=10;}else cost=8;
   goto retired;
  }
  case ER567_COL_BRA:{
   next=pc+2+((op&255u)?(s32)(s8)op:(s32)(s16)er567_col_word(index+1));cost=10;goto retired;
  }
  case ER567_COL_MOVEQ:{
   value=(u32)(s32)(s8)op;COL_D(reg)=value;sr=er567_col_nz(sr,value,~0u,0x80000000u);cost=4;goto retired;
  }
  case ER567_COL_MOVE_IMM_W:
   value=er567_col_word(index+1);COL_W(reg)=value;sr=er567_col_nz(sr,value,65535u,32768u);cost=8;next+=2;break;
  case ER567_COL_MOVE_REG_W:
   value=COL_W(src);COL_W(reg)=value;sr=er567_col_nz(sr,value,65535u,32768u);cost=4;break;
  case ER567_COL_SUB_DISP_A6_W:
   value=er567_col_r2(ctx,0x194000u+er567_col_word(index+1));dest=COL_W(reg);result=dest-value;COL_W(reg)=result;
   sr=er567_col_sub(sr,dest,value,result,65535u,32768u);cost=12;next+=2;fp=pc+2;fv=1;break;
  case ER567_COL_STORE_DISP_A6_W:
   value=COL_W(src);er567_col_w2(ctx,0x194000u+er567_col_word(index+1),value);sr=er567_col_nz(sr,value,65535u,32768u);
   cost=12;next+=2;fp=pc+4;fv=1;break;
  case ER567_COL_LOAD_DISP_A6_W:
   value=er567_col_r2(ctx,0x194000u+er567_col_word(index+1));COL_W(reg)=value;sr=er567_col_nz(sr,value,65535u,32768u);
   cost=12;next+=2;fp=pc+2;fv=1;break;
  case ER567_COL_LEA_ABS_L:
   COL_A(reg)=((u32)er567_col_word(index+1)<<16)|er567_col_word(index+2);cost=12;next+=4;fp=pc+6;fv=1;break;
  case ER567_COL_LEA_ABS_W:
   COL_A(reg)=(s32)(s16)er567_col_word(index+1);cost=8;next+=2;fp=pc+4;fv=1;break;
  case ER567_COL_MOVEA_INDEXED_L:
   address=COL_A(src)+(s32)(s16)COL_W(er567_col_word(index+1)>>12)+(s32)(s8)er567_col_word(index+1);
   if(!er567_col_span(address,4))goto finish;
   COL_A(reg)=er567_col_r4(ctx,address);cost=18;next+=2;fp=pc+2;fv=1;break;
  case ER567_COL_MOVEA_DISP_A5_L:
   COL_A(4)=er567_col_r4(ctx,COL_A(5)+(s32)(s16)er567_col_word(index+1));cost=16;next+=2;fp=pc+2;fv=1;break;
  case ER567_COL_SUBA_IMM_L:
   COL_A(4)-=((u32)er567_col_word(index+1)<<16)|er567_col_word(index+2);cost=16;next+=4;break;
  case ER567_COL_LOAD_POSTINC_A4_W:
   address=COL_A(4);if(!er567_col_span(address,2))goto finish;
   COL_A(4)=address+2;value=er567_col_r2(ctx,address);COL_W(reg)=value;sr=er567_col_nz(sr,value,65535u,32768u);cost=8;fp=pc+2;fv=1;break;
  case ER567_COL_STORE_POSTINC_A4_W:
   address=COL_A(4);if(!er567_col_span(address,2))goto finish;
   COL_A(4)=address+2;value=er567_col_r2(ctx,address);
   er567_col_w2(ctx,0x194000u+er567_col_word(index+1),value);sr=er567_col_nz(sr,value,65535u,32768u);
   cost=16;next+=2;fp=pc+4;fv=1;break;
  case ER567_COL_SUBQ_DISP_A6_W:
   address=0x194000u+er567_col_word(index+1);dest=er567_col_r2(ctx,address);result=dest-1;
   er567_col_w2(ctx,address,result);sr=er567_col_sub(sr,dest,1,result,65535u,32768u);
   cost=16;next+=2;fp=pc+2;fv=1;break;
  case ER567_COL_EOR_REG_W:
   value=COL_W(reg)^COL_W(src);COL_W(src)=value;sr=er567_col_nz(sr,value,65535u,32768u);cost=4;break;
  case ER567_COL_BTST_DISP_A5_B:
   value=er567_col_r1(ctx,COL_A(5)+(s32)(s16)er567_col_word(index+2));sr=(sr&~4u)|((value&(1u<<er567_col_word(index+1)))?0:4u);
   cost=16;next+=4;fp=pc+4;fv=1;break;
  case ER567_COL_NEG_D4_W:
   value=COL_W(4);result=0u-value;COL_W(4)=result;sr=er567_col_sub(sr,0,value,result,65535u,32768u);cost=4;break;
  case ER567_COL_ADD_DISP_W:
   value=er567_col_r2(ctx,COL_A(src)+(s32)(s16)er567_col_word(index+1));dest=COL_W(reg);result=dest+value;COL_W(reg)=result;
   sr=er567_col_add(sr,dest,value,result);cost=12;next+=2;fp=pc+2;fv=1;break;
  case ER567_COL_MOVE_REG_L:
   value=COL_D(src);COL_D(reg)=value;sr=er567_col_nz(sr,value,~0u,0x80000000u);cost=4;break;
  case ER567_COL_STORE_DISP_A6_B:
   value=(u8)COL_D(src);er567_col_w1(ctx,0x194000u+er567_col_word(index+1),value);sr=er567_col_nz(sr,value,255u,128u);cost=12;next+=2;fp=pc+4;fv=1;break;
  case ER567_COL_AND_IMM_W:
   value=COL_W(src)&er567_col_word(index+1);COL_W(src)=value;sr=er567_col_nz(sr,value,65535u,32768u);cost=8;next+=2;break;
  case ER567_COL_BCLR_IMM:
   value=COL_D(src);dest=1u<<er567_col_word(index+1);sr=(sr&~4u)|((value&dest)?0:4u);COL_D(src)=value&~dest;cost=12;next+=2;break;
  case ER567_COL_LSR_2_W:
   value=COL_W(src);result=value>>2;COL_W(src)=result;sr=(er567_col_nz(sr,result,65535u,32768u)&~16u)|(((value>>1)&1u)*17u);cost=10;break;
  case ER567_COL_LSL_3_D3_W:
   value=COL_W(3);result=(u16)(value<<3);COL_W(3)=result;sr=(er567_col_nz(sr,result,65535u,32768u)&~16u)|(((value>>13)&1u)*17u);cost=12;break;
  case ER567_COL_ADD_REG_W:
   value=COL_W(src);dest=COL_W(reg);result=dest+value;COL_W(reg)=result;sr=er567_col_add(sr,dest,value,result);cost=4;break;
  case ER567_COL_LOAD_INDEXED_W:
   address=COL_A(src)+(s32)(s16)COL_W(er567_col_word(index+1)>>12)+(s32)(s8)er567_col_word(index+1);
   if(!er567_col_span(address,2))goto finish;
   value=er567_col_r2(ctx,address);COL_W(reg)=value;sr=er567_col_nz(sr,value,65535u,32768u);cost=14;next+=2;fp=pc+2;fv=1;break;
  case ER567_COL_LOAD_DISP_A6_B:
   value=er567_col_r1(ctx,0x194000u+er567_col_word(index+1));COL_BYTE(reg,value);sr=er567_col_nz(sr,value,255u,128u);cost=12;next+=2;fp=pc+2;fv=1;break;
  case ER567_COL_STORE_IMM_DISP_A5_B:
   value=(u8)er567_col_word(index+1);er567_col_w1(ctx,COL_A(5)+(s32)(s16)er567_col_word(index+2),value);sr=er567_col_nz(sr,value,255u,128u);cost=16;next+=4;fp=pc+6;fv=1;break;
  case ER567_COL_MOVE_REG_B:
   value=(u8)COL_D(src);COL_BYTE(reg,value);sr=er567_col_nz(sr,value,255u,128u);cost=4;break;
  case ER567_COL_LSL_3_D2_B:
   value=(u8)COL_D(2);result=(u8)(value<<3);COL_BYTE(2,result);sr=(er567_col_nz(sr,result,255u,128u)&~16u)|(((value>>5)&1u)*17u);cost=12;break;
  case ER567_COL_LOAD_INDEXED_B:
   address=COL_A(src)+(s32)(s16)COL_W(4)+(s32)(s8)er567_col_word(index+1);if(!er567_col_span(address,1))goto finish;
   value=er567_col_r1(ctx,address);COL_BYTE(4,value);sr=er567_col_nz(sr,value,255u,128u);cost=14;next+=2;fp=pc+2;fv=1;break;
  case ER567_COL_SUB_D4_B:
   value=(u8)COL_D(src);dest=(u8)COL_D(4);result=dest-value;COL_BYTE(4,result);sr=er567_col_sub(sr,dest,value,result,255u,128u);cost=4;break;
  case ER567_COL_STORE_D7_DISP_A5_B:
   value=(u8)COL_D(7);er567_col_w1(ctx,COL_A(5)+(s32)(s16)er567_col_word(index+1),value);sr=er567_col_nz(sr,value,255u,128u);cost=12;next+=2;fp=pc+4;fv=1;break;
  case ER567_COL_DBF_D6:
   result=(u16)(COL_W(6)-1);COL_W(6)=result;
   if(result!=65535u){next=pc+2+(s32)(s16)er567_col_word(index+1);cost=10;}else{next=pc+4;cost=14;}break;
  case ER567_COL_SWAP:
   value=COL_D(src);result=(value<<16)|(value>>16);COL_D(src)=result;sr=er567_col_nz(sr,result,~0u,0x80000000u);cost=4;break;
  default:goto finish;
  }
retired:
  /* Invalidating the latch never erases the raw PC left by an earlier
   * successful EA access, even when that access occurred inside this batch. */
  last=pc;opcode=op;if(fv)fault=fp;valid=fv;pc=next;budget-=cost;progressed=1;
  if(budget<=0)break;
 }
finish:
 if(progressed){c->pc=pc;c->ppc=last;c->ir=opcode;c->sr=sr;c->cycles_remaining=budget;c->fault_pc_valid=valid;c->fault_pc=fault;}
#undef COL_BYTE
#undef COL_D
#undef COL_W
#undef COL_A
 return progressed;
}
static int er567_collision(const Er13OverlayContext*ctx,unsigned pc)
{
 unsigned token=rp_enter(RP_COLLISION,pc,ctx->cpu->cycles_remaining);
 int result=rp_impl_er567_collision(ctx,pc);
 
 rp_leave(token,ctx->cpu->cycles_remaining,result,ctx->cpu->pc);return result;
}
#undef ER567_COL_TRACE
#endif
