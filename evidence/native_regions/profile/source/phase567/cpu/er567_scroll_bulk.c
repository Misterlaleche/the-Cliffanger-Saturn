/* Resident scroll batch entry; the unchanged overlay handles declines.
 * A successful call retires one whole batch. If cycles remain, the caller
 * resumes ordinary dispatch at cpu->pc; no opcode or guest memory is patched.
 * A ROM batch ends at its immutable 2048-byte page boundary. On SH2, at most
 * its first original long read resolves a cold page; the rest of the batch
 * reads that page and Work RAM only, so no ROM cache eviction can intervene.
 * No page pointer survives the call. The normal host path keeps ROM callbacks. */
#include "/workspace/scratch/5ff592c17efa/performance_recovery/work/project/logic/overlay_api.h"

#ifdef ER567_TEST_TRACE
extern void er567_data_trace(unsigned,unsigned,unsigned,unsigned);
#define ER567_BULK_DATA(w,n,a,v) er567_data_trace(w,n,a,v)
#else
#define ER567_BULK_DATA(w,n,a,v) rp_direct((w),(n),(a))
#endif
#ifdef ER567_TEST_BULK
extern unsigned er567_test_bulk_batches,er567_test_bulk_groups;
#endif
#ifdef ER567_TEST_FUSION
extern unsigned er567_test_fusion_count;
#endif

static int bulk_ram_span(unsigned a,unsigned bytes)
{return !(a&1u)&&a-0x194000u<=0x4000u-bytes;}

static __attribute__((always_inline)) inline unsigned bulk_read(const u16 *p,unsigned a)
{
 unsigned hi=p[0];ER567_BULK_DATA(0,2,a,hi);
 unsigned lo=p[1];ER567_BULK_DATA(0,2,a+2,lo);return (hi<<16)|lo;
}
static __attribute__((always_inline)) inline void bulk_write(u16 *p,unsigned a,unsigned v)
{
 p[0]=(u16)(v>>16);ER567_BULK_DATA(1,2,a,(u16)(v>>16));
 p[1]=(u16)v;ER567_BULK_DATA(1,2,a+2,(u16)v);
}

int er567_scroll_bulk(u32 pc,const Er13OverlayContext *ctx);
int rp_impl_er567_scroll_bulk(u32 pc,const Er13OverlayContext *ctx)
{
 /* Reject partial instructions before consulting any mutable guest state. */
 if(pc-0x5d38eu>=0xa00u||(pc-0x5d38eu)%10u||
    ctx->abi_version!=ER13_OVERLAY_ABI_VERSION||
    ctx->context_bytes!=ER13_OVERLAY_CONTEXT_BYTES)return 0;
 M68kCpu*c=ctx->cpu;unsigned reverse=pc>=0x5d88eu;
 if(c->pc!=pc||c->cycles_remaining<=(reverse?96:92)||c->model!=M68K_MODEL_68000||
    c->stopped||c->nmi_pending||c->trace_pending||(c->sr&0x8000u)||
    c->irq_level>(int)((c->sr>>8)&7u)||c->wait_bus||c->fc_cb||
    c->instr_hook_cb||c->pc_changed_cb||c->exception_thrown||c->in_address_error||
    c->in_bus_error||c->fault_program_access||c->fault_valid||c->group0_fault||
    c->fault_trap_active||c->memory_callback_state)return 0;
 unsigned stage=ctx->board->ram[0x106/2],order=ctx->board->ram[0x11c/2];
 if(!((stage==0u&&order==16u)||(stage==4u&&order==20u)||
      (stage==24u&&(order==24u||order==28u))))return 0;
 unsigned a0=c->a_regs[0].l,a1=c->a_regs[1].l;
 /* The last ANDI starts with any positive budget and can leave 27 cycles
  * of debt. Cap at the forward/predecrement transition before checking RAM. */
 unsigned groups=reverse?((unsigned)c->cycles_remaining+27u)/62u:
                         ((unsigned)c->cycles_remaining+27u)/60u;
 unsigned limit=((reverse?0x5dd8eu:0x5d88eu)-pc)/10u;
 if(groups>limit)groups=limit;
 unsigned first=a0-(reverse?4u:0u),rom=first<0x100000u;
 if(groups<2)return 0;
 if(rom){
  /* A single long crossing a page remains on the original ordered path.
   * A page cap may leave one complete group, which advances to the next page
   * and returns to the dispatcher with the exact remaining cycle budget. */
  unsigned offset=first&2047u;
  if((first&1u)||offset>2044u)return 0;
  unsigned page_groups=reverse?(offset/4u+1u):(2048u-offset)/4u;
  if(groups>page_groups)groups=page_groups;
 }
 unsigned bytes=groups*4u;
 if((!rom&&!bulk_ram_span(a0-(reverse?bytes:0u),bytes))||
    !bulk_ram_span(a1,bytes))return 0;
 const u16 *source=0;
 if(!rom)source=ctx->board->ram+((a0-0x194000u)>>1);
#if defined(ER_SATURN) || defined(ER567_TEST_ROM_PAGES)
 else if(ctx->pages && ctx->pages[first>>11])
  source=(const u16 *)(ctx->pages[first>>11]+(first&2047u)+(reverse?4u:0u));
#endif
 u16 *destination=ctx->board->ram+((a1-0x194000u)>>1);
 unsigned carry=0,masked=0,left=groups;
 do{
  if(reverse){if(source)source-=2;c->a_regs[0].l-=4;}
  unsigned value;
  if(source)value=bulk_read(source,c->a_regs[0].l);
  else{
   value=ctx->r4(c->a_regs[0].l);
#if defined(ER_SATURN) || defined(ER567_TEST_ROM_PAGES)
   if(ctx->pages && ctx->pages[first>>11])
    source=(const u16 *)(ctx->pages[first>>11]+(c->a_regs[0].l&2047u));
#endif
  }
  if(!reverse){if(source)source+=2;c->a_regs[0].l+=4;}
  c->d_regs[1].l=value;
  unsigned address=c->a_regs[1].l,old=bulk_read(destination,address);
  unsigned sum=old+value;carry=sum<old;
  bulk_write(destination,address,sum);
  masked=bulk_read(destination,address)&0x3fffffu;
  c->a_regs[1].l=address+4;bulk_write(destination,address,masked);
  destination+=2;
 }while(--left);
 c->pc=pc+10u*groups;c->ppc=c->pc-6;c->ir=0x0299;
 c->sr=(c->sr&~31u)|(carry<<4)|(masked?0u:4u);
 c->fault_pc=c->pc;c->fault_pc_valid=1;
 c->cycles_remaining-=(int)(groups*(reverse?62u:60u));
 rp_extra(RP_X_SCROLL_GROUPS,groups);
#ifdef ER567_TEST_BULK
 er567_test_bulk_batches++;er567_test_bulk_groups+=groups;
#endif
#ifdef ER567_TEST_FUSION
 er567_test_fusion_count+=groups;
#endif
 return 1;
}
int er567_scroll_bulk(u32 pc,const Er13OverlayContext *ctx)
{
 unsigned token=rp_enter(RP_SCROLL,pc,ctx->cpu->cycles_remaining);
 int result=rp_impl_er567_scroll_bulk(pc,ctx);
 
 rp_leave(token,ctx->cpu->cycles_remaining,result,ctx->cpu->pc);return result;
}
#undef ER567_BULK_DATA
