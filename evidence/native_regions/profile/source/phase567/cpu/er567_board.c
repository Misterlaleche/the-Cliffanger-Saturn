#include "/workspace/scratch/8193d2d3004a/profile_tools/residual_profile.h"
/* Add one routing boundary while compiling every frozen Board/core helper
 * from its original source. Nothing in project/logic is replaced or edited. */
#define er_fast er567_frozen_fast
#include "/tmp/cliffanger_profile_8193_final/source/phase567/cpu/er_native_board.inc"
#undef er_fast
#if defined(ER_SATURN) || defined(ER13_OVERLAY_HOST_TEST)
#include "/tmp/cliffanger_profile_8193_final/source/phase567/cpu/er_scale_actor.inc"
#include "/tmp/cliffanger_profile_8193_final/source/phase567/cpu/er567_scroll_bulk.c"
#endif

/* These ranges contain no legacy, phase-2 or raster translator entry; the
 * gateway test checks every even PC against the original selectors. The new
 * image owns exact-PC, F5/F6/F7, CPU, address and budget admission. A decline
 * therefore resumes the unchanged dispatcher with no guest state retired.
 * Keep this call present in ER567_DISABLE_CPU builds to measure its overhead. */
__attribute__((optimize("Os")))
int er_fast(unsigned pc);
int rp_impl_er_fast(unsigned pc)
{
#if defined(ER_SATURN) || defined(ER13_OVERLAY_HOST_TEST)
#if defined(ER_SCALE_RESIDENT_KERNELS) && !defined(ER567_DISABLE_CPU)
 if(pc-0x5d38eu<0xa00u && er_scale_resident_enabled() && er567_scroll_bulk(pc,&er13_overlay_context))return 1;
 if(pc-0x62b56u<=0x110u && er_scale_resident_enabled() && er_scale_actor(pc,&er13_overlay_context)){
  if(cpu.cycles_remaining>0)er13_overlay_executor(cpu.pc,&er13_overlay_context,0,0);
  return 1;
 }
#endif
 if((pc-0x518u<=0x8a4u || pc-0x5d1e0u<=0xd3cu || pc-0x62b56u<=0x110u) &&
    er13_overlay_executor &&
    er13_overlay_executor(pc,&er13_overlay_context,0,0))return 1;
#endif
 return er567_frozen_fast(pc);
}
int er_fast(unsigned pc)
{
 unsigned token=rp_enter(RP_OUTER,pc,cpu.cycles_remaining);
 int result=rp_impl_er_fast(pc);
 
 rp_leave(token,cpu.cycles_remaining,result,cpu.pc);return result;
}
