/* Immutable R06 comparison kernel; only the external test entry is new. */
#include "overlay_api.h"
#include "fixtures/er567_scroll_r06.inc"

int er567_scroll_long_r06(u32 pc,const Er13OverlayContext *ctx)
{
 return er567_scroll_long(ctx,pc);
}
