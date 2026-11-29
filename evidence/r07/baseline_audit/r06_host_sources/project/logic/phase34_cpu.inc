/* World-v3 stage 3/4 overlay. The resident gateway establishes er09_ready.
 * Immutable instruction words and all eligible entries are pinned by the
 * ROM verification test. All data accesses retain their guest bus order.
 */
#ifdef ER34_TEST_TRACE
extern void er34_data_trace(unsigned,unsigned,unsigned,unsigned);
#define ER34_DATA er34_data_trace
#endif
#ifndef ER34_DATA
#define ER34_DATA(write, width, address, value) ((void)0)
#endif

static unsigned er34_read_work(const Er13OverlayContext *c, unsigned a)
{
 unsigned value=c->board->ram[(a-0x194000u)>>1];
 ER34_DATA(0,2,a,value);
 return value;
}
static void er34_write_work(const Er13OverlayContext *c,unsigned a,unsigned value)
{
 c->board->ram[(a-0x194000u)>>1]=(u16)value;
 ER34_DATA(1,2,a,(u16)value);
}
static unsigned er34_nz(unsigned sr,unsigned value)
{
 return (sr&~15u)|((value&0x8000u)?8u:0u)|((u16)value?0u:4u);
}
static void er34_boundary(M68kCpu *cpu,unsigned pc,unsigned prev,unsigned op,
                          unsigned fault,unsigned sr,int charge)
{
 cpu->pc=pc;cpu->ppc=prev;cpu->ir=op;cpu->sr=sr;
 cpu->fault_pc=fault;cpu->fault_pc_valid=true;
 cpu->cycles_remaining-=charge;
}

/* Ten identical MOVE/SUB/MOVE triples followed by two final results sharing
 * D2/D3. Only retire the triple if the store may start before the timeslice
 * expires. The decoder resumes at its exact next instruction on short budgets.
 * The last store retains the preceding SUB's X but replaces N/Z/V/C. */
static int er34_geometry(const Er13OverlayContext *ctx)
{
 M68kCpu *c=ctx->cpu;
 if(c->a_regs[6].l!=0x194000u || c->cycles_remaining<25)return 0;
 unsigned source=0x1941a0u,dest=0x194170u,next=0x201au;
 unsigned result=0,word=0;
 int charge=8;
 c->d_regs[2].w=0x180;
 for(unsigned i=0;i<10;i++){
  if(c->cycles_remaining-charge<=16)break;
  word=er34_read_work(ctx,source);
  result=(u16)(0x180u-word);
  er34_write_work(ctx,dest,result);
  source+=(i&1u)?14u:2u;dest+=2;next+=10;charge+=28;
 }
 if(next==0x207eu && c->cycles_remaining-charge>40){
  word=er34_read_work(ctx,0x1941f0u);
  unsigned x=(u16)(0x180u-word);
  er34_write_work(ctx,0x194184u,x);
  c->d_regs[2].w=x;
  word=er34_read_work(ctx,0x1941f2u);
  result=(u16)(0x180u-word);
  er34_write_work(ctx,0x194186u,result);
  charge+=52;next=0x2090u;
 }
 c->d_regs[3].w=result;
 unsigned sr=er34_nz((c->sr&~16u)|(word>0x180u?16u:0u),result);
 er34_boundary(c,next,next-4,0x3d43,next,sr,charge);
 return 1;
}

/* Seven device writes in each controller. Only A6=194000 is admitted. The
 * low-byte command goes through the real board bus, including its byte mask.
 * Device registers in this sequence cannot assert an interrupt. */
static int er34_controller(const Er13OverlayContext *ctx,unsigned pc)
{
 M68kCpu *c=ctx->cpu;
 if(c->a_regs[6].l!=0x194000u)return 0;
 for(unsigned i=0;i<6;i++,pc+=6){
  unsigned value=er34_read_work(ctx,0x195e10u+4*i);
  ctx->w2(0x198080u+4*i,value);
  er34_boundary(c,pc+6,pc,0x3d6e,pc+6,er34_nz(c->sr,value),20);
  if(c->cycles_remaining<=0)return 1;
 }
 ctx->w1(0x198057u,2);
 er34_boundary(c,pc+6,pc,0x1d7c,pc+6,er34_nz(c->sr,2),16);
 return 1;
}

/* Only the first MOVEM and MOVEQ. RTS remains in the ordinary dispatcher
 * for all stack types, target faults and PC-change callbacks. */
static int er34_restore_d6(const Er13OverlayContext *ctx,unsigned pc)
{
 M68kCpu *c=ctx->cpu;
 unsigned sp=c->a_regs[7].l;
 if((sp&1u)||sp<0x194000u||sp>0x197ffcu)return 0;
 unsigned hi=er34_read_work(ctx,sp),lo=er34_read_work(ctx,sp+2);
 c->d_regs[6].l=(hi<<16)|lo;c->a_regs[7].l=sp+4;
 er34_boundary(c,pc+4,pc,0x4cdf,pc+6,c->sr,20);
 if(c->cycles_remaining>0){
  c->d_regs[7].l=0;
  c->pc=pc+6;c->ppc=pc+4;c->ir=0x7e00;c->sr=er34_nz(c->sr,0);
  c->fault_pc_valid=false;c->cycles_remaining-=4;
 }
 return 1;
}

/* The raster handler ends on RTE. Admit only a 68000 supervisor frame wholly
 * in Work RAM with an even destination. Odd-target and privilege faults are
 * left to the core. Probe the low target bit directly in side-effect-free RAM
 * before issuing any observable guest data access. Always return after RTE
 * so the normal dispatch observes any IRQ newly unmasked by the restored SR.
 */
static int er34_rte(const Er13OverlayContext *ctx)
{
 M68kCpu *c=ctx->cpu;
 unsigned sp=c->a_regs[7].l;
 if(!(c->sr&M68K_SR_S) || (sp&1u) || sp<0x194000u || sp>0x197ffau)return 0;
 if(ctx->board->ram[((sp-0x194000u)>>1)+2]&1u)return 0;
 unsigned sr=er34_read_work(ctx,sp)&0xa71fu;
 unsigned hi=er34_read_work(ctx,sp+2);
 unsigned target=(hi<<16)|er34_read_work(ctx,sp+4);
 if(sr&M68K_SR_S)c->a_regs[7].l=sp+6;
 else{c->ssp=sp+6;c->a_regs[7].l=c->usp;}
 /* The preceding IRQ may leave its vector latched through the frozen
  * raster block. m68k_step_ex clears this marker before executing RTE. */
 c->exception_thrown=0;
 c->sr=sr;c->pc=target;c->ppc=0xb94eu;c->ir=0x4e73u;
 c->fault_pc_valid=false;c->cycles_remaining-=20;
 return 1;
}

static int er34_selected(u32 pc,const Er13OverlayContext *ctx)
{
 const M68kCpu *c=ctx->cpu;
 if((c->exception_thrown && pc!=0xb94eu) || c->in_address_error || c->in_bus_error ||
    c->fault_program_access || c->fault_valid || c->group0_fault ||
    c->fault_trap_active || c->memory_callback_state)return 0;
 switch(pc){
 case 0xb94e:return er34_rte(ctx);
 case 0x2016:return er34_geometry(ctx);
 case 0x21b0:case 0x22c2:return er34_restore_d6(ctx,pc);
 case 0x6fb66:case 0x6fbbc:case 0x6fbf8:case 0x6fc4c:
 case 0x7172c:case 0x71bd0:return er34_controller(ctx,pc);
 default:return 0;
 }
}
