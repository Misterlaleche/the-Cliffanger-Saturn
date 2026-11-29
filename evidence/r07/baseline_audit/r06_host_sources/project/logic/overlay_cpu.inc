/* Stream supplement. Earlier translators retain their unchanged first refusal.
 * CPU/Board and bus entry points come from the linked executable's own ABI;
 * the supplementary image contains no absolute imports of those symbols. */
#include "overlay_api.h"
#ifdef ER_SATURN
/* The SDK's uint32_t is unsigned long, while er_rom16 takes unsigned int.
 * Both are32 bits on SH2; retain exact function pointer types in the ABI. */
static u16 er13_rom16(u32 address){return er_rom16((unsigned)address);}
#endif
static const Er13OverlayContext er13_overlay_context={
 ER13_OVERLAY_ABI_VERSION,ER13_OVERLAY_CONTEXT_BYTES,&cpu,&board,
#ifdef ER_SATURN
 er_pages,er13_rom16,
#else
 0,fr2,
#endif
 fr1,fr2,fr4,fw1,fw2,fw4
};
Er13OverlayEntry er13_overlay_executor=
#ifdef ER13_OVERLAY_HOST_TEST
 erov_entry;
#else
 0;
#endif
void board_overlay_install(Er13OverlayEntry entry)
{
 __asm__ volatile("" ::: "memory");
 er13_overlay_executor=entry;
}
void board_overlay_uninstall(void)
{
 er13_overlay_executor=0;
 __asm__ volatile("" ::: "memory");
}
/* Only two proven generic heads call this after the original opcode read.
 * The resident run already established ready/priority and owns fault sync.
 * Return0/1/2/3 is exactly the original er11_stream/pending protocol. */
#define ER13_HAVE_STREAM 1
static inline int er13_stream_enter(unsigned pc,unsigned opcode,unsigned *pending)
{
 return er13_overlay_executor(pc,&er13_overlay_context,opcode,pending);
}
