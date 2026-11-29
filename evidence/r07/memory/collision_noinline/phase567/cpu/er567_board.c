/* Add one routing boundary while compiling every frozen Board/core helper
 * from its original source. Nothing in project/logic is replaced or edited. */
#define er_fast er567_frozen_fast
#include "../../project/logic/board.c"
#undef er_fast

/* These ranges contain no legacy, phase-2 or raster translator entry; the
 * gateway test checks every even PC against the original selectors. The new
 * image owns exact-PC, F5/F6/F7, CPU, address and budget admission. A decline
 * therefore resumes the unchanged dispatcher with no guest state retired.
 * Keep this call present in ER567_DISABLE_CPU builds to measure its overhead. */
__attribute__((optimize("Os")))
int er_fast(unsigned pc)
{
#if defined(ER_SATURN) || defined(ER13_OVERLAY_HOST_TEST)
 if((pc-0x518u<=0x8a4u || pc-0x5d1e0u<=0xd3cu || pc-0x62b56u<=0x110u) &&
    er13_overlay_executor &&
    er13_overlay_executor(pc,&er13_overlay_context,0,0))return 1;
#endif
 return er567_frozen_fast(pc);
}
