/* Test-only original kernel: callbacks are compared at admitted long-scroll
 * entries. Production readiness guards are covered by differential.c. */
#include "overlay_api.h"
#include "fixtures/er567_scroll_r04.inc"

int er567_scroll_long_r04(u32 pc,const Er13OverlayContext *ctx)
{
 return er567_scroll_long(ctx,pc);
}
