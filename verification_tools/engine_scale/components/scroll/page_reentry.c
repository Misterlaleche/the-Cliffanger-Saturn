/* Independent targeted review: full state after page eviction and re-entry. */
#define er567_selected er567_scroll_bulk
#define main original_main
#include "differential.c"
#undef main
#undef er567_selected

/* The test invokes the resident entry directly, never the Board host binding. */
int erov_entry(u32 pc,const Er13OverlayContext*ctx,u32 op,unsigned*pending)
{(void)pc;(void)ctx;(void)op;(void)pending;return 0;}

static const u8 *review_pages[512];
static u16 review_slots[3][1024];
static unsigned review_page=~0u,review_slot,review_calls,review_cases,review_hits,review_steps;
static unsigned review_single_groups,review_warm_reverse,review_eviction_calls;

static void review_cache_reset(void)
{
 memset(review_pages,0,sizeof review_pages);
 memset(review_slots,0xa5,sizeof review_slots);
 review_page=~0u;review_slot=0;
}
static void review_install(unsigned page)
{
 if(review_page<512){review_pages[review_page]=0;memset(review_slots[review_slot],0xa5,2048);}
 review_slot=(review_slot+1)%3;
 for(unsigned i=0;i<1024;i++)
  review_slots[review_slot][i]=((unsigned)rom_data[(page<<11)+2*i]<<8)|rom_data[(page<<11)+2*i+1];
 review_page=page;review_pages[page]=(const u8 *)review_slots[review_slot];
}
static u32 review_r4(u32 a)
{
 u32 value=cr4(a);review_calls++;
 if(a>=0x100000u||(a&1u)||(a&2047u)>2044u)abort();
 review_install(a>>11);
 return value;
}

/* Preserve the candidate continuation so the next call starts from the same
 * actual CPU and RAM state. The original interpreter ignores the cache model. */
static int review_call(Er13OverlayContext *ctx,int require_hit,int after_eviction)
{
 static State before,actual,expected;
 unsigned start_pc=cpu.pc,calls_before=review_calls;
 unsigned reverse=start_pc>=0x5d88e;
 unsigned first=cpu.a_regs[0].l-(reverse?4u:0u);
 unsigned warm=first<0x100000u && review_pages[first>>11]!=0;
 count=program_access=0;
 M68kCpu initial=cpu;take(&before);
 int hit=er567_scroll_bulk(start_pc,ctx);
 M68kCpu candidate=cpu;take(&actual);
 unsigned naccess=count;memcpy(wanted,accesses,count*sizeof(Access));
 if(require_hit&&!hit){fprintf(stderr,"expected admission pc=%x source=%x\n",start_pc,first);return 0;}
 if(!hit){
  if(memcmp(&initial,&candidate,sizeof candidate)||memcmp(&before,&actual,sizeof actual)||count||review_calls!=calls_before){
   fputs("decline had effects\n",stderr);return 0;
  }
 }else{
  if(review_calls-calls_before!=(warm?0u:1u)){
   fprintf(stderr,"callback count pc=%x source=%x warm=%u callbacks=%u\n",start_pc,first,warm,review_calls-calls_before);return 0;
  }
  unsigned groups=(candidate.pc-start_pc)/10u;
  if(groups==1)review_single_groups++;
  if(warm&&reverse)review_warm_reverse++;
  if(after_eviction)review_eviction_calls++;
  cpu=initial;board=before.b;cpu.fc_cb=observe_fc;count=program_access=0;
  unsigned steps=0;
  do{m68k_step(&cpu);if(++steps>384)abort();}
  while(cpu.cycles_remaining>candidate.cycles_remaining&&cpu.cycles_remaining>0);
  review_steps+=steps;take(&expected);
  M68kCpu reference=cpu,normalized=candidate;
  normalized.fc_cb=reference.fc_cb;
  memset(normalized.fault_trap,0,sizeof normalized.fault_trap);
  memset(reference.fault_trap,0,sizeof reference.fault_trap);
  if(memcmp(&normalized,&reference,sizeof normalized)||memcmp(&actual,&expected,sizeof actual)||
     naccess!=count||memcmp(wanted,accesses,count*sizeof(Access))){
   fprintf(stderr,"reentry mismatch pc=%x source=%x warm=%u eviction=%d end=%x/%x debt=%d/%d cpu=%d board=%d bus=%u/%u\n",
    start_pc,first,warm,after_eviction,candidate.pc,reference.pc,
    candidate.cycles_remaining,reference.cycles_remaining,
    memcmp(&normalized,&reference,sizeof normalized),memcmp(&actual,&expected,sizeof actual),naccess,count);
   return 0;
  }
  review_hits++;
 }
 cpu=candidate;board=actual.b;count=program_access=0;
 review_cases++;return 1;
}

int main(void)
{
 FILE*f=fopen("project/cd/PROGRAM.BIN","rb");
 if(!f||fread(rom_data,1,sizeof rom_data,f)!=sizeof rom_data)return 2;fclose(f);
 const unsigned pages[]={0,0x90000,0xff800};
 const unsigned offsets[]={0,2,4,2040,2042,2044};
 const int budgets[]={124,752};
 for(unsigned reverse=0;reverse<2;reverse++)for(unsigned warm=0;warm<2;warm++)
  for(unsigned p=0;p<3;p++)for(unsigned o=0;o<6;o++)for(unsigned b=0;b<2;b++){
   unsigned first=pages[p]+offsets[o],seed=reverse*17+warm*11+p*7+o+b;
   prepare(reverse?0x5d88e:0x5d38e,seed,budgets[b],first+(reverse?4u:0u),0x196000);
   review_cache_reset();review_install(warm?first>>11:0x9a000u>>11);
   Er13OverlayContext ctx=er13_overlay_context;
   ctx.r4=review_r4;ctx.pages=review_pages;
   if(!review_call(&ctx,1,0))return 3;
   /* Reuse the continuation, evict its source page and poison its old slot.
    * The newly loaded page occupies a different slot, not the stale address. */
   review_install(0x9a000u>>11);cpu.cycles_remaining=752;
   if(!review_call(&ctx,0,1))return 4;
  }
 /* A long crossing the page edge must decline before touching the cache. */
 for(unsigned reverse=0;reverse<2;reverse++)for(unsigned warm=0;warm<2;warm++){
  prepare(reverse?0x5d88e:0x5d38e,3,752,0x907feu+(reverse?4u:0u),0x196000);
  review_cache_reset();review_install(warm?0x907feu>>11:0x9a000u>>11);
  Er13OverlayContext ctx=er13_overlay_context;ctx.r4=review_r4;ctx.pages=review_pages;
  if(!review_call(&ctx,0,0))return 5;
 }
 if(!review_single_groups||!review_warm_reverse||!review_eviction_calls)return 6;
 printf("{\"cases\":%u,\"hits\":%u,\"single_group_caps\":%u,\"warm_reverse_hits\":%u,\"evicted_reentry_hits\":%u,\"original_steps\":%u,\"failures\":0}\n",
  review_cases,review_hits,review_single_groups,review_warm_reverse,review_eviction_calls,review_steps);
 return 0;
}
