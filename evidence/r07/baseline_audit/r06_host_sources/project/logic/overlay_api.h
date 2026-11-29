#ifndef ER13_OVERLAY_CPU_API_H
#define ER13_OVERLAY_CPU_API_H
#include "board.h"

/* ABI3 reuses an already fetched opcode and the original ER11 pending path. */
#define ER13_OVERLAY_ABI_VERSION 3u
#define ER13_OVERLAY_CONTEXT_BYTES 48u

typedef u8 (*Er13Read8)(u32 address);
typedef u16 (*Er13Read16)(u32 address);
typedef u32 (*Er13Read32)(u32 address);
typedef void (*Er13Write8)(u32 address,u8 value);
typedef void (*Er13Write16)(u32 address,u16 value);
typedef void (*Er13Write32)(u32 address,u32 value);

typedef struct {
    u32 abi_version;
    u32 context_bytes;
    M68kCpu *cpu;
    Board *board;
    const u8 *const *pages;
    Er13Read16 rom16;
    Er13Read8 r1;
    Er13Read16 r2;
    Er13Read32 r4;
    Er13Write8 w1;
    Er13Write16 w2;
    Er13Write32 w4;
} Er13OverlayContext;

/* Caller established er09_ready and fetched initial_opcode exactly once.
 * pending is a valid unsigned pointer whenever a selected PC is attempted.
 * 0: unselected or initial rejection/mismatch, no retirement, pending unchanged.
 * 1: a nonempty prefix ends normally or exhausts the cycle budget.
 * 2: a nonempty prefix fetched a mismatching successor; *pending holds that
 *    opcode and the original er09_run execute label consumes it without fetch.
 * 3: a nonempty prefix rejected a later instruction, or internal DECO result3.
 * No fault synchronization is performed here; the original caller owns it.
 */
typedef int (*Er13OverlayEntry)(u32 pc,const Er13OverlayContext *ctx,u32 initial_opcode,unsigned *pending);
int erov_entry(u32 pc,const Er13OverlayContext *ctx,u32 initial_opcode,unsigned *pending);
void board_overlay_install(Er13OverlayEntry entry);
void board_overlay_uninstall(void);

#ifndef ER13_OVERLAY_HOST_TEST
_Static_assert(sizeof(void *)==4,"SH2 overlay pointers are 32-bit");
_Static_assert(sizeof(Er13OverlayContext)==ER13_OVERLAY_CONTEXT_BYTES,"overlay ABI3 size");
_Static_assert(offsetof(Er13OverlayContext,cpu)==8,"overlay CPU slot");
_Static_assert(offsetof(Er13OverlayContext,board)==12,"overlay Board slot");
_Static_assert(offsetof(Er13OverlayContext,pages)==16,"overlay pages slot");
_Static_assert(offsetof(Er13OverlayContext,rom16)==20,"overlay fetch slow slot");
_Static_assert(offsetof(Er13OverlayContext,r1)==24,"overlay byte read slot");
_Static_assert(offsetof(Er13OverlayContext,r2)==28,"overlay word read slot");
_Static_assert(offsetof(Er13OverlayContext,r4)==32,"overlay long read slot");
_Static_assert(offsetof(Er13OverlayContext,w1)==36,"overlay byte write slot");
_Static_assert(offsetof(Er13OverlayContext,w2)==40,"overlay word write slot");
_Static_assert(offsetof(Er13OverlayContext,w4)==44,"overlay long write slot");
#endif
#endif
