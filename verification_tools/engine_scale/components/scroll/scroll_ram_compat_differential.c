/* RAM bulk coverage plus both independent pre-change execution oracles.
 * Removing the bulk path must fail admission while CPU/bus equality remains. */
#define er567_selected er567_bulk_selected
#define main original_main
#include "differential.c"
#undef main

unsigned er567_test_fusion_count;
unsigned er567_test_bulk_batches,er567_test_bulk_groups;
extern int er567_scroll_long_r06(u32,const Er13OverlayContext *);
extern int er567_scroll_bulk(u32,const Er13OverlayContext *);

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
 ctx.r2=cr2;ctx.r4=cr4;ctx.w2=cw2;ctx.w4=cw4;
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

static int required_bulk_admission(void)
{
 const struct {unsigned pc;int budget,batches,groups;} cases[]={
  {0x5d38e,93,1,2},{0x5d38e,92,0,0},{0x5d38e,120,1,2},
  {0x5d38e,121,1,2},{0x5d38e,153,1,3},{0x5d38e,180,1,3},
  {0x5d88e,97,1,2},{0x5d88e,96,0,0},{0x5d88e,124,1,2},
  {0x5d88e,125,1,2},{0x5d88e,159,1,3},{0x5d88e,186,1,3},
  {0x5d38e,7680,1,128},{0x5d88e,7936,1,128},
  {0x5d38e,15616,2,256},{0x5dd84,1000,0,0},
 };
 for(unsigned i=0;i<sizeof cases/sizeof *cases;i++){
  unsigned source=cases[i].pc>=0x5d88e?0x195000:0x194800;
  if(!bulk_check(cases[i].pc,31,cases[i].budget,source,0x196000,1,
                 cases[i].batches,cases[i].groups))return 0;
  admission_cases++;
 }
 /* ROM heads now require bulk coverage; partial entries retain R06 fallback. */
 const unsigned parts[]={0x5d38e,0x5d88e,0x5d390,0x5d392,0x5d890,0x5d892};
 for(unsigned p=0;p<sizeof parts/sizeof *parts;p++){
  unsigned source=p<2?0x90800:0x195000;
  if(!bulk_check(parts[p],15,300,source,0x196000,1,p<2?1:0,p<2?5:0))return 0;
  admission_cases++;
 }
 return 1;
}

static int aliases_and_budgets(void)
{
 for(unsigned reverse=0;reverse<2;reverse++)
  for(int delta=-16;delta<=16;delta+=2)
   for(int budget=1;budget<=190;budget++){
    unsigned pc=reverse?0x5d88e:0x5d38e;
    unsigned source=0x195fb2u+delta+(reverse?4u:0u);
    if(!bulk_check(pc,(unsigned)budget&31,budget,source,0x195fb2,1,-1,-1))return 0;
    alias_cases++;
   }
 const int budgets[]={1,12,13,14,15,32,33,34,35,59,60,61,62,63,92,93,96,97,120,121,124,125,180,186,244,10000};
 for(unsigned group=0;group<256;group++)for(unsigned part=0;part<=4;part+=2)
  for(unsigned b=0;b<sizeof budgets/sizeof *budgets;b++){
   unsigned pc=0x5d38eu+10*group+part;
   if(!bulk_check(pc,group&31,budgets[b],0x195000,0x196000,1,-1,-1))return 0;
   boundary_cases++;
  }
 const unsigned source[]={0x194000,0x194002,0x197ff8,0x197ffc,0x197ffe,0x195001,0x193ffc,0x198000,0xfffffffc};
 const unsigned dest[]={0x194000,0x197ff8,0x197ffc,0x197ffe,0x195001,0x193ffc,0x198000};
 for(unsigned reverse=0;reverse<2;reverse++)
  for(unsigned s=0;s<sizeof source/sizeof *source;s++)
   for(unsigned d=0;d<sizeof dest/sizeof *dest;d++)
    for(unsigned b=0;b<sizeof budgets/sizeof *budgets;b++){
     unsigned valid=!(source[s]&1u)&&
       (source[s]<=0xffffcu||source[s]-0x194000u<=0x3ffcu);
     unsigned pc=reverse?0x5d88e:0x5d38e;
     if(!bulk_check(pc,7,budgets[b],source[s]+(reverse?4u:0u),dest[d],valid,-1,-1))return 0;
     boundary_cases++;
    }
 return 1;
}

static int bulk_guards(void)
{
 for(unsigned i=0;i<39;i++){
  prepare(0x5d38e,1,600,0x195000,0x196000);
  Er13OverlayContext ctx=er13_overlay_context;unsigned entry=cpu.pc;
  switch(i){
   case 0:cpu.sr|=0x8000;break;case 1:cpu.nmi_pending=1;break;
   case 2:cpu.trace_pending=1;break;case 3:cpu.irq_level=5;break;
   case 4:cpu.stopped=1;break;case 5:cpu.cycles_remaining=0;break;
   case 6:cpu.model=M68K_MODEL_68010;break;case 7:cpu.exception_thrown=1;break;
   case 8:cpu.in_address_error=1;break;case 9:cpu.in_bus_error=1;break;
   case 10:cpu.fault_valid=1;break;case 11:cpu.group0_fault=1;break;
   case 12:cpu.fault_program_access=1;break;case 13:cpu.fault_trap_active=1;break;
   case 14:cpu.memory_callback_state=1;break;case 15:cpu.wait_bus=wait_bus_test;break;
   case 16:board.ram[0x106/2]=16;break;case 17:board.ram[0x11c/2]=0;break;
   case 18:cpu.pc++;entry++;break;
   case 19:cpu.fc_cb=observe_fc;break;case 20:cpu.instr_hook_cb=pc_callback_test;break;
   case 21:cpu.pc_changed_cb=pc_callback_test;break;
   case 22:ctx.abi_version++;break;case 23:ctx.context_bytes-=4;break;
   case 24:cpu.pc+=2;break;
   case 25:cpu.pc+=2;entry=cpu.pc;break;
   case 26:cpu.pc+=4;entry=cpu.pc;break;
   case 27:cpu.pc=entry=0x5d38c;break;case 28:cpu.pc=entry=0x5dd8e;break;
   case 29:cpu.a_regs[0].l=0x100000;break;
   case 30:cpu.a_regs[0].l=0x195001;break;
   case 31:cpu.a_regs[0].l=0x197ffe;break;
   case 32:cpu.a_regs[1].l=0x197ffe;break;
   case 33:cpu.a_regs[1].l=0x154000;break;
   case 34:cpu.cycles_remaining=92;break;
   case 35:cpu.pc=entry=0x5d88e;cpu.cycles_remaining=96;break;
   case 36:cpu.a_regs[0].l=0x197ffc;cpu.cycles_remaining=120;break;
   case 37:cpu.a_regs[1].l=0x197ffc;cpu.cycles_remaining=120;break;
   case 38:cpu.pc=entry=0x5d88e;cpu.a_regs[0].l=0x194004;cpu.cycles_remaining=124;break;
  }
  M68kCpu before=cpu;Board old=board;
  unsigned batches=er567_test_bulk_batches,groups=er567_test_bulk_groups;
  if(er567_scroll_bulk(entry,&ctx)||memcmp(&before,&cpu,sizeof cpu)||
     memcmp(&old,&board,sizeof board)||count||
     er567_test_bulk_batches!=batches||er567_test_bulk_groups!=groups){
   fprintf(stderr,"bulk guard failed %u\n",i);return 0;
  }
  guard_cases++;
 }
 const unsigned phases[][2]={{0,16},{4,20},{24,24},{24,28}};
 for(unsigned i=0;i<4;i++){
  prepare(0x5d38e,1,120,0x195000,0x196000);
  board.ram[0x106/2]=phases[i][0];board.ram[0x11c/2]=phases[i][1];
  if(!er567_scroll_bulk(cpu.pc,&er13_overlay_context)||cpu.pc!=0x5d3a2||
     cpu.cycles_remaining!=0||cpu.a_regs[0].l!=0x195008||cpu.a_regs[1].l!=0x196008){
   fprintf(stderr,"bulk positive phase failed %u\n",i);return 0;
  }
 }
 return 1;
}

int main(int argc,char **argv)
{
 FILE*f=fopen("project/cd/PROGRAM.BIN","rb");
 if(!f||fread(rom_data,1,sizeof rom_data,f)!=sizeof rom_data)return 2;
 fclose(f);
 if(!required_bulk_admission())return 20;
 if(argc>1&&!strcmp(argv[1],"admission"))return 0;
 if(!aliases_and_budgets())return 21;
 if(!bulk_guards())return 22;
 printf("{\"bulk_cases\":%u,\"admission_cases\":%u,\"alias_cases\":%u,\"boundary_cases\":%u,\"guard_cases\":%u,\"positive_phase_pairs\":4,\"bulk_batches\":%u,\"bulk_groups\":%u}\n",
  bulk_cases,admission_cases,alias_cases,boundary_cases,guard_cases,er567_test_bulk_batches,er567_test_bulk_groups);
 return 0;
}
