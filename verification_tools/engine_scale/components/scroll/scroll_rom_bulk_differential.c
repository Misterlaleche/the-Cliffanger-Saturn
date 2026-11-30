/* ROM batch coverage plus both independent pre-change execution oracles.
 * Removing the bulk path must fail admission while CPU/bus equality remains. */
#define er567_selected er567_bulk_selected
#define main original_main
#include "differential.c"
#undef main

unsigned er567_test_fusion_count;
unsigned er567_test_bulk_batches,er567_test_bulk_groups;
extern int er567_scroll_long_r06(u32,const Er13OverlayContext *);
extern int er567_scroll_bulk(u32,const Er13OverlayContext *);


static const u8 *rom_test_pages[512];
static u16 rom_test_slot[1024];
static unsigned rom_test_page=~0u,rom_test_calls,rom_test_installs;
static void rom_test_clear(void)
{memset(rom_test_pages,0,sizeof rom_test_pages);memset(rom_test_slot,0xa5,sizeof rom_test_slot);rom_test_page=~0u;}
static void rom_test_install(unsigned page)
{
 if(rom_test_page<512)rom_test_pages[rom_test_page]=0;
 for(unsigned i=0;i<1024;i++)rom_test_slot[i]=((unsigned)rom_data[(page<<11)+2*i]<<8)|rom_data[(page<<11)+2*i+1];
 rom_test_pages[page]=(const u8 *)rom_test_slot;rom_test_page=page;rom_test_installs++;
}
static u32 rom_page_r4(u32 a)
{
 unsigned value=cr4(a);rom_test_calls++;
 if(a<0x100000u && (a&2047u)<=2044u)rom_test_install(a>>11);
 return value;
}

typedef struct {M68kCpu cpu;State board;unsigned count;Access bus[4096];} BulkState;
static BulkState candidate_bulk,original_bulk;
static unsigned bulk_cases,alias_cases,boundary_cases,admission_cases,guard_cases;

static void bulk_take(BulkState *s)
{
 s->cpu=cpu;take(&s->board);s->count=count;
 memcpy(s->bus,accesses,count*sizeof(Access));
}

static int bulk_check(unsigned pc,unsigned seed,int budget,unsigned a0,unsigned a1,
                      int admission,int want_batches,int want_groups)
{
 unsigned batches=er567_test_bulk_batches,groups=er567_test_bulk_groups;
 prepare(pc,seed,budget,a0,a1);
 Er13OverlayContext ctx=er13_overlay_context;
 ctx.r2=cr2;ctx.r4=rom_page_r4;ctx.w2=cw2;ctx.w4=cw4;ctx.pages=rom_test_pages;rom_test_clear();
 int hit=er567_selected(pc,&ctx);
 bulk_take(&candidate_bulk);
 batches=er567_test_bulk_batches-batches;groups=er567_test_bulk_groups-groups;
 prepare(pc,seed,budget,a0,a1);
 int r06_hit=er567_scroll_long_r06(pc,&ctx);
 bulk_take(&original_bulk);
 if(hit!=admission||r06_hit!=hit||
    memcmp(&candidate_bulk.cpu,&original_bulk.cpu,sizeof(M68kCpu))||
    memcmp(&candidate_bulk.board,&original_bulk.board,sizeof(State))||
    candidate_bulk.count!=original_bulk.count||
    memcmp(candidate_bulk.bus,original_bulk.bus,candidate_bulk.count*sizeof(Access))){
  fprintf(stderr,"R06 bulk mismatch pc=%x seed=%u budget=%d A0=%x A1=%x hit=%d/%d cpu=%d board=%d bus=%u/%u\n",
    pc,seed,budget,a0,a1,hit,r06_hit,
    memcmp(&candidate_bulk.cpu,&original_bulk.cpu,sizeof(M68kCpu)),
    memcmp(&candidate_bulk.board,&original_bulk.board,sizeof(State)),
    candidate_bulk.count,original_bulk.count);
  return 0;
 }
 if(!check(pc,seed,budget,a0,a1,admission))return 0;
 if((want_batches>=0&&batches!=(unsigned)want_batches)||
    (want_groups>=0&&groups!=(unsigned)want_groups)){
  fprintf(stderr,"bulk coverage missing/wrong pc=%x budget=%d batches=%u expected=%d groups=%u expected=%d\n",
    pc,budget,batches,want_batches,groups,want_groups);return 0;
 }
 bulk_cases++;return 1;
}


static unsigned rom_matrix_cases,page_cache_cases;
static int rom_required(void)
{
 const struct {unsigned pc,a0;int budget,batches,groups;} cases[]={
  {0x5d38e,0x90000,93,1,2},{0x5d88e,0x90008,97,1,2},
  {0x5d38e,0x907fc,240,2,4},{0x5d88e,0x90804,248,2,4},
  {0x5d38e,0x907fe,240,0,0},{0x5d88e,0x90802,248,0,0},
  {0x5d38e,0x90000,7680,1,128},{0x5d88e,0x90800,7936,1,128},
  {0x5d38e,0x90000,15616,2,256},
  {0x5d38e,0xffffc,120,1,1},{0x5d88e,4,124,1,1},
  {0x5d390,0x90000,300,0,0},{0x5d392,0x90000,300,0,0},
  {0x5d890,0x90000,300,0,0},{0x5d892,0x90000,300,0,0},
 };
 for(unsigned i=0;i<sizeof cases/sizeof *cases;i++){
  if(!bulk_check(cases[i].pc,31,cases[i].budget,cases[i].a0,0x196000,1,cases[i].batches,cases[i].groups))return 0;
  admission_cases++;
 }
 return 1;
}
static int rom_matrix(void)
{
 const unsigned sources[]={0,2,4,2042,2044,2046,2048,2050,2052,4090,4092,4094,4096,0xffff4,0xffff8,0xffffa,0xffffc,0xffffe};
 const int budgets[]={1,12,13,14,15,32,33,34,35,59,60,61,62,63,92,93,96,97,120,121,124,125,180,186,244,752};
 for(unsigned reverse=0;reverse<2;reverse++)for(unsigned part=0;part<=4;part+=2)
  for(unsigned a=0;a<sizeof sources/sizeof *sources;a++)for(unsigned b=0;b<sizeof budgets/sizeof *budgets;b++){
   unsigned pc=(reverse?0x5d88eu:0x5d38eu)+part,a0=sources[a]+(reverse?4u:0u);
   unsigned valid=part||sources[a]<=0xffffcu;
   if(!bulk_check(pc,a&31u,budgets[b],a0,0x196000,valid,-1,-1))return 0;
   rom_matrix_cases++;
  }
 /* Complete destination spans and a ROM end never authorize writes beyond RAM. */
 const unsigned dest[]={0x194000,0x197ff8,0x197ffc,0x197ffe,0x198000,0x196001};
 for(unsigned reverse=0;reverse<2;reverse++)for(unsigned d=0;d<sizeof dest/sizeof *dest;d++)
  for(unsigned b=0;b<sizeof budgets/sizeof *budgets;b++){
   if(!bulk_check(reverse?0x5d88eu:0x5d38eu,7,budgets[b],reverse?0x90804u:0x907fcu,dest[d],1,-1,-1))return 0;
   rom_matrix_cases++;
  }
 return 1;
}
static int page_lifetime(void)
{
 for(unsigned warm=0;warm<2;warm++){
  prepare(0x5d38e,1,120,0x907f8,0x196000);
  Er13OverlayContext ctx=er13_overlay_context;ctx.r4=rom_page_r4;ctx.pages=rom_test_pages;
  rom_test_clear();if(warm)rom_test_install(0x907f8>>11);
  unsigned before=rom_test_calls;
  if(!er567_scroll_bulk(cpu.pc,&ctx)||cpu.pc!=0x5d3a2||cpu.a_regs[0].l!=0x90800||cpu.cycles_remaining!=0)return 0;
#ifdef ER567_TEST_ROM_PAGES
  if(rom_test_calls-before!=(warm?0u:1u))return 0;
#else
  if(rom_test_calls-before!=2u)return 0;
#endif
  /* Model cache eviction between invocations, poisoning the old slot. */
  rom_test_clear();rom_test_install(0x9a000>>11);before=rom_test_calls;
  cpu.cycles_remaining=120;
  if(!er567_scroll_bulk(cpu.pc,&ctx)||cpu.pc!=0x5d3b6||cpu.a_regs[0].l!=0x90808||cpu.cycles_remaining!=0)return 0;
#ifdef ER567_TEST_ROM_PAGES
  if(rom_test_calls-before!=1u)return 0;
#else
  if(rom_test_calls-before!=2u)return 0;
#endif
  page_cache_cases++;
 }
 return 1;
}
int main(int argc,char **argv)
{
 FILE*f=fopen("project/cd/PROGRAM.BIN","rb");
 if(!f||fread(rom_data,1,sizeof rom_data,f)!=sizeof rom_data)return 2;fclose(f);
 if(!rom_required())return 20;
 if(argc>1&&!strcmp(argv[1],"admission"))return 0;
 if(!rom_matrix())return 21;
 if(!page_lifetime()){fputs("page lifetime/callback coverage failed\n",stderr);return 22;}
 printf("{\"rom_matrix_cases\":%u,\"admission_cases\":%u,\"bulk_cases\":%u,\"page_cache_cases\":%u,\"bulk_batches\":%u,\"bulk_groups\":%u,\"page_installs\":%u}\n",rom_matrix_cases,admission_cases,bulk_cases,page_cache_cases,er567_test_bulk_batches,er567_test_bulk_groups,rom_test_installs);
 return 0;
}
