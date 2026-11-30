static unsigned local_hits[6];
#define ER_LOCAL_HIT(id) (++local_hits[id])
/* Reuses the untouched core/fixture state model; raw-address trace adaptation
 * lives in original_fixture.inc, generated only in this diagnostic directory. */
#define main er_original_fixture_main
#include "original_fixture.inc"
#undef main
#include "original_primitive.inc"

typedef struct {unsigned op,kind,width;} ScaleEncoding;
static ScaleEncoding scale_encodings[272];
static unsigned scale_count,scale_cases,scale_hits,scale_declines,scale_failures,scale_events;
static unsigned scale_boundary_cases,scale_unhandled_cases;
static unsigned char scale_known[65536];
static void scale_add(unsigned op,unsigned kind,unsigned width)
{scale_encodings[scale_count++]=(ScaleEncoding){op,kind,width};scale_known[op]=1;}
static int scale_compare(unsigned op,int required,const char *label)
{
 (void)required;
 Snapshot initial;initial.processor=cpu;board_snapshot(&initial.device);
 access_count=0;int actual_result=er09_instruction(TEST_PC,op,0);
 Snapshot actual;actual.processor=cpu;board_snapshot(&actual.device);
 unsigned event_count=access_count;Access actual_trace[ACCESS_CAPACITY];
 memcpy(actual_trace,accesses,event_count*sizeof(Access));
 ++scale_cases;scale_events+=event_count;
 if(actual_result)++scale_hits;else ++scale_declines;
 restore(&initial);access_count=0;
 int original_result=er_local_original_instruction(TEST_PC,op,0);
 Snapshot original;original.processor=cpu;board_snapshot(&original.device);
 if(actual_result!=original_result || memcmp(&actual.processor,&original.processor,sizeof(cpu)) ||
    memcmp(&actual.device,&original.device,sizeof(BoardState)) || event_count!=access_count ||
    memcmp(actual_trace,accesses,access_count*sizeof(Access))){
  fprintf(stderr,"FAIL local exact label=%s op=%04x results=%d/%d cpu=%d board=%d events=%u/%u\n",label,op,actual_result,original_result,
   memcmp(&actual.processor,&original.processor,sizeof(cpu)),memcmp(&actual.device,&original.device,sizeof(BoardState)),event_count,access_count);
  for(unsigned i=0;i<event_count&&i<access_count;i++)if(memcmp(actual_trace+i,accesses+i,sizeof(Access)))
   fprintf(stderr,"event%u actual=%u/%u/%08x/%08x expected=%u/%u/%08x/%08x\n",i,actual_trace[i].write,actual_trace[i].width,actual_trace[i].address,actual_trace[i].value,accesses[i].write,accesses[i].width,accesses[i].address,accesses[i].value);
  ++scale_failures;return 0;
 }
 return 1;
}
static void scale_prepare(unsigned op,unsigned flags,int budget,unsigned variant)
{
 prepare(op,flags,budget,variant);
 /* The primitive owns no fault synchronization: every existing raw latch,
  * including stale invalid fields, must remain byte-exact until its caller. */
 cpu.fault_address=0xab123456u;cpu.fault_pc=0x89abcdefu;cpu.fault_ir=0xa55a;
 cpu.fault_ssw=0x1357;cpu.fault_bus_word=0x2468;cpu.fault_valid=variant!=0;
 cpu.fault_pc_valid=variant==0;cpu.fault_bus_word_valid=variant!=0;
 cpu.fault_program_access=variant==0;cpu.operand_program_space=variant!=0;
 cpu.exception_thrown=variant?7:0;cpu.exception_depth=variant?3:0;
 access_count=0;
}
int main(void)
{
 for(unsigned i=0;i<sizeof rom_data;i+=2)word(i,0x4e71);
 for(unsigned r=0;r<8;r++){scale_add(0x0240u|r,0,2);scale_add(0x0268u|r,1,2);}
 for(unsigned s=0;s<8;s++)for(unsigned d=0;d<8;d++){
  scale_add(0x3140u|(d<<9)|s,2,2);scale_add(0x1028u|(d<<9)|s,3,1);
  scale_add(0xd1a8u|(d<<9)|s,4,4);scale_add(0xd040u|(d<<9)|s,5,2);
 }
 if(scale_count!=272)return 3;
 for(unsigned i=0;i<scale_count;i++){
  unsigned op=scale_encodings[i].op;
  for(unsigned c=0;c<32;c++)for(unsigned v=0;v<2;v++)for(unsigned b=0;b<2;b++){
   scale_prepare(op,c,b?752:1,v);if(!scale_compare(op,1,"all encodings and CCR"))goto done;
  }
  static const int budgets[]={-1,0,3,4,7,8,11,12,19,20,23,24,25};
  for(unsigned b=0;b<sizeof budgets/sizeof *budgets;b++)for(unsigned v=0;v<2;v++){
   scale_prepare(op,v?31:0,budgets[b],v);if(!scale_compare(op,1,"exact and partial budgets"))goto done;
  }
 }
 {
  /* Expected byte/word/long admission is literal, independent of the kernel. */
  static const struct {unsigned base,displacement;unsigned char valid[3];} edges[]={
   {0x00194000,0,{1,1,1}},{0x00194002,0,{1,1,1}},{0x00197fff,0,{1,0,0}},
   {0x00197ffe,0,{1,1,0}},{0x00197ffc,0,{1,1,1}},{0x00193ffe,0,{0,0,0}},
   {0x00198000,0,{0,0,0}},{0x00194001,0,{1,0,0}},{0x00080000,0,{0,0,0}},
   {0x001a0000,0,{0,0,0}},{0xab194000,0,{1,1,1}},{0xab194010,0xfff0,{1,1,1}},
   {0xff194000,0,{1,1,1}},{0x00194010,0xfff0,{1,1,1}},{0xfffffff0,0x20,{0,0,0}},
   {0x00197ff0,0x10,{0,0,0}},{0x00193ff0,0x10,{1,1,1}}
  };
  for(unsigned i=0;i<scale_count;i++){
   ScaleEncoding e=scale_encodings[i];if(e.kind==0||e.kind==5)continue;
   for(unsigned j=0;j<sizeof edges/sizeof *edges;j++)for(unsigned flags=0;flags<2;flags++){
    scale_prepare(e.op,flags?31:0,flags?1:752,flags);
    unsigned ar=e.kind==2?(e.op>>9)&7:e.op&7;
    cpu.a_regs[ar].l=edges[j].base;
    if(e.kind==1){word(TEST_PC+2,flags?0x8000:0xffff);word(TEST_PC+4,edges[j].displacement);}
    else word(TEST_PC+2,edges[j].displacement);
    unsigned wi=e.width==1?0:e.width==2?1:2;++scale_boundary_cases;
    if(!scale_compare(e.op,edges[j].valid[wi],"raw aliases and complete RAM spans"))goto done;
   }
  }
 }
 for(unsigned op=0;op<65536;op++)if(!scale_known[op]){
  scale_prepare(op,31,752,1);++scale_unhandled_cases;
  if(!scale_compare(op,0,"unsupported encodings leave state and operands untouched"))goto done;
 }
done:
 for(unsigned i=0;i<6;i++)if(!local_hits[i]){fprintf(stderr,"FAIL missing local specialization %u\n",i);++scale_failures;}
 fprintf(stderr,"local_hit_counts %u %u %u %u %u %u\n",local_hits[0],local_hits[1],local_hits[2],local_hits[3],local_hits[4],local_hits[5]);
 printf("{\"passed\":%s,\"cases\":%u,\"hits\":%u,\"declines\":%u,\"failures\":%u,\"selected_encodings\":%u,\"boundary_cases\":%u,\"unhandled_cases\":%u,\"ordered_raw_operand_events\":%u}\n",
  scale_failures?"false":"true",scale_cases,scale_hits,scale_declines,scale_failures,scale_count,scale_boundary_cases,scale_unhandled_cases,scale_events);
 return scale_failures?1:0;
}
