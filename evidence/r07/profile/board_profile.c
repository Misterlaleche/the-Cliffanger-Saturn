/* Add one routing boundary while compiling every frozen Board/core helper
 * from its original source. Nothing in project/logic is replaced or edited. */
#define er_fast er567_frozen_fast
#include "/tmp/cliffhanger-r05/work/Edward_Randy_R04_7_Fases_Fuentes/project/logic/board.c"
#undef er_fast

/* These ranges contain no legacy, phase-2 or raster translator entry; the
 * gateway test checks every even PC against the original selectors. The new
 * image owns exact-PC, F5/F6/F7, CPU, address and budget admission. A decline
 * therefore resumes the unchanged dispatcher with no guest state retired.
 * Keep this call present in ER567_DISABLE_CPU builds to measure its overhead. */
__attribute__((optimize("Os")))
int er567_profile_inner(unsigned pc)
{
#if defined(ER_SATURN) || defined(ER13_OVERLAY_HOST_TEST)
 if((pc-0x518u<=0x8a4u || pc-0x5d1e0u<=0xd3cu || pc-0x62b56u<=0x110u) &&
    er13_overlay_executor &&
    er13_overlay_executor(pc,&er13_overlay_context,0,0))return 1;
#endif
 return er567_frozen_fast(pc);
}

/* R07 PROFILE SCHEMA 3: 28 entry-PC buckets, accepted R06 source.
 * DIAGNOSTIC ONLY: original entry body above, unchanged except its name.
 * FRT read ordering/masking is copied from sdk/jo_engine/jo/time.h.
 * The worker timer is configured to /32 by sdk/jo_engine/slave.c.
 * No Board/68000/overlay callback is replaced by this observer.
 */
typedef struct {
 unsigned calls,declines,frt_ticks,max_frt_ticks,legacy_candidate_calls;
} Er567NativeProfileBucket;
typedef struct {
 unsigned magic,version,first_board_tick,end_board_tick;
 Er567NativeProfileBucket category[28];
} Er567NativeProfile;
_Static_assert(sizeof(Er567NativeProfile)==576,"Diagnostic observation layout");
__attribute__((used,externally_visible,aligned(4)))
volatile Er567NativeProfile er567_native_profile={0x45525037u,3u,76241u,76841u,{{0}}};

static const unsigned char er567_profile_pc_pages[256]={
 [0x00]=8u,
 [0x01]=8u,
 [0x02]=7u,
 [0x03]=8u,
 [0x04]=8u,
 [0x05]=8u,
 [0x06]=8u,
 [0x07]=8u,
 [0x08]=8u,
 [0x09]=9u,
 [0x0a]=10u,
 [0x0b]=11u,
 [0x0c]=12u,
 [0x0d]=13u,
 [0x0e]=14u,
 [0x1b]=15u,
 [0x1c]=15u,
 [0x57]=16u,
 [0x58]=16u,
 [0x5c]=17u,
 [0x5d]=18u,
 [0x5e]=18u,
 [0x5f]=18u,
 [0x60]=19u,
 [0x61]=21u,
 [0x62]=22u,
 [0x73]=24u,
 [0x74]=25u,
};

static __attribute__((always_inline)) inline unsigned er567_profile_frc(void)
{
 unsigned sr,high,low;
 __asm__ volatile("stc sr, %0" : "=r"(sr) : : "memory");
 __asm__ volatile("ldc %0, sr" : : "r"(sr|0xf0u) : "memory");
 high=*(volatile unsigned char *)0xfffffe12u;
 low=*(volatile unsigned char *)0xfffffe13u;
 __asm__ volatile("ldc %0, sr" : : "r"(sr) : "memory");
 return (high<<8)|low;
}

__attribute__((noinline,noclone,optimize("Os")))
int er_fast(unsigned pc)
{
 if(board.ticks<76241u||board.ticks>=76841u)return er567_profile_inner(pc);
 unsigned legacy=er_legacy_candidate(pc)!=0;
 unsigned page=pc>>12;
 unsigned mapped=page<256u?er567_profile_pc_pages[page]:0u;
 unsigned category=mapped?mapped-1u:(legacy?25u:26u);
 if(pc>=0x518u&&pc<0xdbeu)category=0u;
 else if(page==0x5du){
  if(pc>=0x5d1e0u&&pc<0x5d360u)category=1u;
  else if(pc>=0x5d38eu&&pc<0x5dd8eu)category=2u;
  else if(pc>=0x5de40u&&pc<0x5dedau)category=3u;
 }
 else if(pc==0x9b40u||pc==0x9b42u||pc==0x9b44u)category=4u;
 else if(pc==0xb0dcu||pc==0xb0deu)category=5u;
 else if(page==0x60u&&pc>=0x60510u)category=19u;
 else if(page==0x62u&&pc>=0x62b56u)category=pc<0x62c68u?22u:27u;
 unsigned start=er567_profile_frc();
 int result=er567_profile_inner(pc);
 unsigned elapsed=(er567_profile_frc()-start)&0xffffu;
 volatile Er567NativeProfile *profile=(volatile Er567NativeProfile *)
     ((unsigned long)&er567_native_profile|0x20000000u);
 volatile Er567NativeProfileBucket *bucket=&profile->category[category];
 bucket->calls++;
 bucket->declines+=result==0;
 bucket->legacy_candidate_calls+=legacy;
 bucket->frt_ticks+=elapsed;
 if(elapsed>bucket->max_frt_ticks)bucket->max_frt_ticks=elapsed;
 return result;
}
