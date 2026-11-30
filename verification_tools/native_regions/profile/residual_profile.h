#ifndef CLIFFANGER_RESIDUAL_PROFILE_H
#define CLIFFANGER_RESIDUAL_PROFILE_H
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
enum {
 RP_OUTER, RP_LEGACY, RP_PHASE2, RP_GENERIC_RUN, RP_GENERIC_INSTRUCTION,
 RP_GENERIC_STREAM, RP_ACTOR, RP_SCROLL, RP_OVERLAY, RP_OVERLAY_ACTOR,
 RP_COLLISION, RP_SCROLL_WORD, RP_SCROLL_LONG, RP_MAP, RP_CORE, RP_RASTER,
 RP_ROUTES
};
enum { RP_FETCH, RP_DATA_READ, RP_DATA_WRITE, RP_ACCESS_KINDS };
enum { RP_ROM, RP_WORK_RAM, RP_SPRITE, RP_BOARD_RAM, RP_DEVICE, RP_OTHER, RP_REGIONS };
enum { RP_H_FR1, RP_H_FR2, RP_H_FR4, RP_H_FW1, RP_H_FW2, RP_H_FW4,
 RP_H_READ16, RP_H_PUT, RP_H_DIRECT, RP_HELPERS };
enum { RP_X_LOCAL0,RP_X_LOCAL1,RP_X_LOCAL2,RP_X_LOCAL3,RP_X_LOCAL4,RP_X_LOCAL5,
 RP_X_ACTOR0,RP_X_ACTOR1,RP_X_ACTOR2,RP_X_ACTOR3,RP_X_ACTOR4,RP_X_ACTOR5,
 RP_X_ACTOR6,RP_X_ACTOR7,RP_X_ACTOR8,
 RP_X_GENERIC_SINGLE,RP_X_GENERIC_DELEGATED,RP_X_GENERIC_DECLINED,
 RP_X_GENERIC_DEVICE,RP_X_RUN_BUDGET,RP_X_RUN_LEGACY,RP_X_RUN_PHASE2,
 RP_X_RUN_RASTER,RP_X_RUN_POLL,RP_X_RUN_PREFIX,RP_X_RUN_DECLINE,
 RP_X_RUN_OTHER,RP_X_EXECUTE,RP_X_EXECUTE_REQUESTED,RP_X_CORE_POLL,
 RP_X_CORE_POLL_CHARGE,RP_X_SKIPPED_SCANLINES,RP_X_SCROLL_GROUPS,
 RP_X_SCOPE_RESETS,RP_EXTRAS };
extern int rp_active;
extern unsigned rp_intent,rp_access_depth,rp_owner;
extern unsigned rp_first_tick,rp_end_tick,rp_jobs,rp_last_generic_result;
extern unsigned rp_region_pc;
unsigned rp_enter(unsigned route,unsigned pc,int budget);
void rp_leave(unsigned token,int budget,int result,unsigned next);
void rp_extra(unsigned id,unsigned long long amount);
void rp_access_begin(unsigned helper,unsigned write,unsigned width,unsigned address);
void rp_access_end(void);
void rp_direct(unsigned write,unsigned width,unsigned address);
void rp_fetch(unsigned origin,unsigned opcode);
void rp_decode(unsigned code,unsigned size,unsigned access,int result);
void rp_instruction(unsigned pc,unsigned op,int result,int delegated,int charge);
void rp_dump(const char *prefix);
void rp_end_job(void);
#define ER_LOCAL_HIT(id) rp_extra(RP_X_LOCAL0+(id),1)
#define ER_SCALE_ACTOR_GROUP(id) rp_extra(RP_X_ACTOR0+(id),1)
#define ER_RAM_ACCESS(w,n,a,v) rp_direct((w),(n),(a))
#endif
