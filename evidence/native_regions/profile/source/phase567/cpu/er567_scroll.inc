/* Exact World-v3 map/scroll sequences. A complete long-scroll group may retire
 * together when the original budget admits all three instructions. Ordered
 * data accesses and the partial-instruction path remain unchanged. */
#include "/workspace/scratch/5ff592c17efa/performance_recovery/work/project/logic/overlay_src/flags12.inc"
#ifdef ER567_TEST_FUSION
extern unsigned er567_test_fusion_count;
#endif
#ifdef ER567_TEST_TRACE
extern void er567_data_trace(unsigned,unsigned,unsigned,unsigned);
#define ER567_DATA(w,n,a,v) er567_data_trace(w,n,a,v)
#else
#define ER567_DATA(w,n,a,v) ((void)0)
#endif

static int er567_ram_span(unsigned a,unsigned bytes)
{return !(a&1u) && a-0x194000u<=0x4000u-bytes;}
static int er567_read_span(unsigned a,unsigned bytes)
{return !(a&1u) && (a<=0x100000u-bytes || er567_ram_span(a,bytes));}
static unsigned er567_r2(const Er13OverlayContext *ctx,unsigned a)
{
 if(a<0x100000u)return ctx->r2(a);
 unsigned v=ctx->board->ram[(a-0x194000u)>>1];ER567_DATA(0,2,a,v);return v;
}
static unsigned er567_r4(const Er13OverlayContext *ctx,unsigned a)
{
 if(a<0x100000u)return ctx->r4(a);
 unsigned hi=er567_r2(ctx,a);return (hi<<16)|er567_r2(ctx,a+2);
}
static void er567_w2(const Er13OverlayContext *ctx,unsigned a,unsigned v)
{ctx->board->ram[(a-0x194000u)>>1]=(u16)v;ER567_DATA(1,2,a,(u16)v);}
static void er567_w4(const Er13OverlayContext *ctx,unsigned a,unsigned v)
{er567_w2(ctx,a,v>>16);er567_w2(ctx,a+2,v);}

/* A zero fault argument means the instruction did not resolve a memory EA;
 * the invalid raw fault-PC latch intentionally retains its preceding value. */
#define ER567_RETIRE(opcode,length,cost,fault) do { \
 c->ppc=pc;c->ir=(opcode);c->sr=sr;c->pc=pc+(length); \
 c->fault_pc_valid=(fault)!=0;if(fault)c->fault_pc=(fault); \
 c->cycles_remaining-=(cost);progress=1;pc=c->pc; \
 if(c->cycles_remaining<=0)return 1; \
} while(0)

static int er567_scroll_word(const Er13OverlayContext *ctx,unsigned pc);
static int rp_impl_er567_scroll_word(const Er13OverlayContext *ctx,unsigned pc)
{
 M68kCpu*c=ctx->cpu;unsigned sr=c->sr,part=(pc-0x5d1e0u)%12u;
 unsigned a,v,x;int progress=0;
 if(part!=0&&part!=2&&part!=4&&part!=6&&part!=10)return 0;
 while(pc<0x5d360u){
  switch(part){
  case 0:{
   int reverse=pc>=0x5d2a0u;a=c->a_regs[0].l-(reverse?2u:0u);
   if(!er567_read_span(a,2))return progress;
   c->a_regs[0].l=reverse?a:a+2;v=er567_r2(ctx,a);c->d_regs[1].w=v;sr=fnz2(sr,v);
   unsigned op=reverse?0x3220u:0x3218u,fault=pc+(reverse?4u:2u);
   ER567_RETIRE(op,2,reverse?10:8,fault);part=2;break;
  }
  case 2:
   v=c->d_regs[1].w;x=c->d_regs[2].w;c->d_regs[1].w=v+x;sr=fadd2(sr,v,x,v+x);
   ER567_RETIRE(0xd242,2,4,0);part=4;break;
  case 4:
   a=c->a_regs[1].l;if(!er567_ram_span(a,2))return progress;
   v=er567_r2(ctx,a);x=c->d_regs[1].w;er567_w2(ctx,a,v-x);sr=fsub2(sr,v,x,v-x);
   ER567_RETIRE(0x9351,2,12,pc+2);part=6;break;
  case 6:
   a=c->a_regs[1].l;if(!er567_ram_span(a,2))return progress;
   v=er567_r2(ctx,a)&0x3fu;er567_w2(ctx,a,v);sr=fnz2(sr,v);
   ER567_RETIRE(0x0251,4,16,pc+4);part=10;break;
  case 10:
   c->a_regs[1].l+=4;
   ER567_RETIRE(0x5889,2,8,0);part=0;break;
  }
 }
 return progress;
}
static int er567_scroll_word(const Er13OverlayContext *ctx,unsigned pc)
{
 unsigned token=rp_enter(RP_SCROLL_WORD,pc,ctx->cpu->cycles_remaining);
 int result=rp_impl_er567_scroll_word(ctx,pc);
 
 rp_leave(token,ctx->cpu->cycles_remaining,result,ctx->cpu->pc);return result;
}

static int er567_scroll_long(const Er13OverlayContext *ctx,unsigned pc);
static int rp_impl_er567_scroll_long(const Er13OverlayContext *ctx,unsigned pc)
{
 M68kCpu*c=ctx->cpu;unsigned sr=c->sr,part=(pc-0x5d38eu)%10u;
 unsigned a,v,x;int progress=0;
 if(part!=0&&part!=2&&part!=4)return 0;
 while(pc<0x5dd8eu){
  switch(part){
  case 0:{
   int reverse=pc>=0x5d88eu;a=c->a_regs[0].l-(reverse?4u:0u);
   if(!er567_read_span(a,4))return progress;
   if(reverse)c->a_regs[0].l=a;
   v=er567_r4(ctx,a);if(!reverse)c->a_regs[0].l=a+4;c->d_regs[1].l=v;
   a=c->a_regs[1].l;
   if(c->cycles_remaining>(reverse?34:32)&&er567_ram_span(a,4)){
    v=er567_r4(ctx,a);x=c->d_regs[1].l;
    unsigned sum=v+x,carry=sum<v;
    er567_w4(ctx,a,sum);
    v=er567_r4(ctx,a)&0x3fffffu;c->a_regs[1].l=a+4;er567_w4(ctx,a,v);
    sr=(sr&~31u)|(carry<<4)|(v?0u:4u);
    c->ppc=pc+4;c->ir=0x0299;c->sr=sr;c->pc=pc+10;
    c->fault_pc_valid=1;c->fault_pc=pc+10;
    c->cycles_remaining-=reverse?62:60;progress=1;pc=c->pc;part=0;
#ifdef ER567_TEST_FUSION
    er567_test_fusion_count++;
#endif
    if(c->cycles_remaining<=0)return 1;
    break;
   }
   sr=fnz4(sr,v);
   unsigned op=reverse?0x2220u:0x2218u;
   ER567_RETIRE(op,2,reverse?14:12,pc+2);part=2;break;
  }
  case 2:
   a=c->a_regs[1].l;if(!er567_ram_span(a,4))return progress;
   v=er567_r4(ctx,a);x=c->d_regs[1].l;er567_w4(ctx,a,v+x);sr=fadd4(sr,v,x,v+x);
   ER567_RETIRE(0xd391,2,20,pc+2);part=4;break;
  case 4:
   a=c->a_regs[1].l;if(!er567_ram_span(a,4))return progress;
   v=er567_r4(ctx,a)&0x3fffffu;c->a_regs[1].l=a+4;er567_w4(ctx,a,v);sr=fnz4(sr,v);
   ER567_RETIRE(0x0299,6,28,pc+6);part=0;break;
  }
 }
 return progress;
}
static int er567_scroll_long(const Er13OverlayContext *ctx,unsigned pc)
{
 unsigned token=rp_enter(RP_SCROLL_LONG,pc,ctx->cpu->cycles_remaining);
 int result=rp_impl_er567_scroll_long(ctx,pc);
 
 rp_leave(token,ctx->cpu->cycles_remaining,result,ctx->cpu->pc);return result;
}

static int er567_map_pairs(const Er13OverlayContext *ctx,unsigned pc)
{
 M68kCpu*c=ctx->cpu;unsigned sr=c->sr;
 int reverse=pc>=0x5de92u,progress=0;
 unsigned start=reverse?0x5de92u:0x5de44u,end=reverse?0x5deceu:0x5de80u;
 unsigned part=(pc-start)%6u,a,v,x;
 if(part!=0&&part!=2&&part!=4)return 0;
 while(pc<end){
  switch(part){
  case 0:
   a=c->a_regs[0].l-(reverse?4u:0u);if(!er567_read_span(a,4))return progress;
   if(reverse)c->a_regs[0].l=a;
   v=er567_r4(ctx,a);if(!reverse)c->a_regs[0].l=a+4;c->d_regs[2].l=v;sr=fnz4(sr,v);
   ER567_RETIRE(reverse?0x2420:0x2418,2,reverse?14:12,pc+2);part=2;break;
  case 2:
   v=c->d_regs[2].l;x=c->d_regs[3].l;c->d_regs[2].l=v+x;sr=fadd4(sr,v,x,v+x);
   ER567_RETIRE(0xd483,2,8,0);part=4;break;
  case 4:
   a=c->a_regs[1].l;
   /* This original routine targets map plane 2 only. Keep the real bus for
    * dirty tracking; all other destinations decline before the store. */
   if((a&1u)||a-0x154000u>0xffcu)return progress;
   v=c->d_regs[2].l;ctx->w4(a,v);c->a_regs[1].l=a+4;sr=fnz4(sr,v);
   ER567_RETIRE(0x22c2,2,12,pc+4);part=0;break;
  }
 }
 return progress;
}
#undef ER567_RETIRE
