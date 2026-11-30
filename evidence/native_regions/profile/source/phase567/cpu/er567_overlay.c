#include "/workspace/scratch/8193d2d3004a/profile_tools/residual_profile.h"
/* Additive phase-specific overlay. The frozen ABI3 image is linked unchanged
 * except for its public entry symbol, renamed by the isolated build tool. */
#include "/workspace/scratch/5ff592c17efa/performance_recovery/work/project/logic/overlay_api.h"
extern int er567_frozen_overlay(u32,const Er13OverlayContext *,u32,unsigned *);
#define er567_map_pairs er567_frozen_map_pairs
#include "/tmp/cliffanger_profile_8193_final/source/phase567/cpu/er567_scroll.inc"
#undef er567_map_pairs
#include "/tmp/cliffanger_profile_8193_final/source/phase567/cpu/er567_map_continuation.inc"
#include "/tmp/cliffanger_profile_8193_final/source/phase567/cpu/er567_collision.inc"
#include "/workspace/scratch/5ff592c17efa/performance_recovery/work/phase567/cpu/er567_actor_prefix.inc"

static int er567_ready(u32 pc,const Er13OverlayContext *ctx)
{
 if(ctx->abi_version!=ER13_OVERLAY_ABI_VERSION||ctx->context_bytes!=ER13_OVERLAY_CONTEXT_BYTES)return 0;
 unsigned stage=ctx->board->ram[0x106/2],order=ctx->board->ram[0x11c/2];
 if(!((stage==0u&&order==16u)||(stage==4u&&order==20u)||
      (stage==24u&&(order==24u||order==28u))))return 0;
 const M68kCpu*c=ctx->cpu;
 if((pc&1u)||pc>0xffff6u||c->pc!=pc||c->cycles_remaining<=0||c->model!=M68K_MODEL_68000||
    c->stopped||c->nmi_pending||c->trace_pending||(c->sr&0x8000u)||
    c->irq_level>(int)((c->sr>>8)&7u)||c->wait_bus||c->fc_cb||
    c->instr_hook_cb||c->pc_changed_cb||c->exception_thrown||c->in_address_error||
    c->in_bus_error||c->fault_program_access||c->fault_valid||c->group0_fault||
    c->fault_trap_active||c->memory_callback_state)return 0;
 return 1;
}

#include "/tmp/cliffanger_profile_8193_final/source/phase567/cpu/er567_actor_full.inc"

int er567_selected(u32 pc,const Er13OverlayContext *ctx)
{
 /* Most screened PCs still belong to the frozen generic path. Reject their
  * ranges before touching CPU/phase state, including old phase-3/4 entries. */
 if(!((pc>=0x518u&&pc<0xdbeu)||(pc>=0x5d1e0u&&pc<0x5d360u)||
      (pc>=0x5d38eu&&pc<0x5dd8eu)||(pc>=0x5de40u&&pc<0x5dedau)||
      pc==0x62b56u||pc==0x62b5cu||pc==0x62b7cu))return 0;
 if(!er567_ready(pc,ctx))return 0;
 if(pc>=0x518u&&pc<0xdbeu)return er567_collision(ctx,pc);
 if(pc>=0x5d1e0u&&pc<0x5d360u)return er567_scroll_word(ctx,pc);
 if(pc>=0x5d38eu&&pc<0x5dd8eu)return er567_scroll_long(ctx,pc);
 if(pc>=0x5de40u&&pc<0x5dedau)return er567_map_pairs(ctx,pc);
 return er567_actor_prefix(ctx,pc);
}

__attribute__((used,section(".text.erov_entry")))
int erov_entry(u32 pc,const Er13OverlayContext *ctx,u32 opcode,unsigned *pending);
int rp_impl_erov_entry(u32 pc,const Er13OverlayContext *ctx,u32 opcode,unsigned *pending)
{
#ifndef ER567_DISABLE_CPU
 /* The complete actor owns its public range, including safe declines. Keep
  * the accepted short-prefix direct interface independent of this route. */
 if(!pending && pc-0x62b56u<=0x110u){
  /* The frozen fallback assumes a valid context before its PC switch. */
  if(ctx->abi_version!=ER13_OVERLAY_ABI_VERSION||ctx->context_bytes!=ER13_OVERLAY_CONTEXT_BYTES)return 0;
  if(er567_actor_full(pc,ctx))return 1;
  return er567_frozen_overlay(pc,ctx,opcode,pending);
 }
 if(!pending && er567_selected(pc,ctx))return 1;
#endif
 return er567_frozen_overlay(pc,ctx,opcode,pending);
}
int erov_entry(u32 pc,const Er13OverlayContext *ctx,u32 opcode,unsigned *pending)
{
 unsigned token=rp_enter(RP_OVERLAY,pc,ctx->cpu->cycles_remaining);
 int result=rp_impl_erov_entry(pc,ctx,opcode,pending);
 
 rp_leave(token,ctx->cpu->cycles_remaining,result,ctx->cpu->pc);return result;
}
