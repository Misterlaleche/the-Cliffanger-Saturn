/* Test integration: replay resident batches, then the unchanged R06 overlay.
 * The ordinary CPU dispatch loop performs the equivalent re-entry natively. */
#include "overlay_api.h"
extern int er567_selected(u32,const Er13OverlayContext *);
extern int er567_scroll_bulk(u32,const Er13OverlayContext *);
extern int er567_scroll_long_r06(u32,const Er13OverlayContext *);

int er567_bulk_selected(u32 pc,const Er13OverlayContext *ctx)
{
 int progress=0;
 while(er567_scroll_bulk(pc,ctx)){
  progress=1;pc=ctx->cpu->pc;
  if(ctx->cpu->cycles_remaining<=0)return 1;
 }
 /* This fixture compares one already admitted R06 invocation. Its original
  * scalar continuation must not re-screen phase metadata that an aliased
  * destination can have changed mid-invocation. The real dispatcher can
  * instead resume via its ordinary interpreter when a fresh guard declines. */
 int fallback=progress&&pc-0x5d38eu<0xa00u?
              er567_scroll_long_r06(pc,ctx):er567_selected(pc,ctx);
 return progress||fallback;
}
