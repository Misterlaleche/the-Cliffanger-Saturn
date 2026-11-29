/* Compile the frozen phase-2 streams unchanged in the combined ABI3 image. */
#define erov_entry er34_frozen_entry
#include "overlay_src/overlay_cpu.c"
#undef erov_entry
#include "phase34_cpu.inc"

/* A NULL pending pointer identifies the resident's new, fully handled
 * stage-3/4 entry. The frozen two stream heads always supply a pointer. */
__attribute__((used,section(".text.erov_entry")))
int erov_entry(u32 pc,const Er13OverlayContext *ctx,u32 initial_opcode,unsigned *pending)
{
 if(pending)return er34_frozen_entry(pc,ctx,initial_opcode,pending);
 return er34_selected(pc,ctx);
}
