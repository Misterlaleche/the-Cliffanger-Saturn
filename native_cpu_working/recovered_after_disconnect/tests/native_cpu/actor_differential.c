/* Independent 78-head fixture: literal inventory transcribed from the real
 * ROM disassembly, never imported from the candidate generator. Oracle 1
 * compares raw M68kCpu, full Board/device/raster/dirty state, and ordered
 * operand bus operations (including ROM) with dynamic-opcode accepted primitive execution.
 * Oracle 2 compares the serialized architecture and valid fault metadata
 * against m68k_step for exactly the retired prefix. Invalid raw fault latches
 * are deliberately qualified: the accepted batched primitive synchronizes
 * once; the original core updates them during every instruction.
 */
#ifdef ER_NATIVE_LITERAL_TEST
static unsigned literal_oracle_head=~0u;
static void literal_validate_original_fetch(unsigned address);
#endif
static int actor_trace_fetch;
static unsigned actor_extension_fetch(unsigned address);
#include "fixture.inc"
#ifdef ER_NATIVE_LITERAL_TEST
#include "literal_expected_spans.inc"
#endif
/* Trace kind 2 denotes a LOGICAL instruction-extension or fault-reconstruction
 * word. Original fetches physically read ROM; literal candidate events return
 * constants. Core FC callbacks independently distinguish fetches/operands. */
static unsigned actor_extension_fetch(unsigned address)
{
#ifdef ER_NATIVE_LITERAL_TEST
 if(literal_oracle_head!=~0u)literal_validate_original_fetch(address);
#endif
 unsigned value=fr2(address);record(2,2,address,value);return value;
}
/* The candidate hook reports a LOGICAL extension-word event and returns
 * the generated literal. It performs no physical ROM read. All operand bus
 * instrumentation and both original execution oracles remain unchanged. */
static unsigned literal_extension_events;
#ifdef ER_NATIVE_LITERAL_TEST
static __attribute__((always_inline)) inline unsigned
literal_observed_word(unsigned address,unsigned value)
{literal_extension_events++;record(2,2,address,value);return value;}
#define ER_NATIVE_LITERAL_WORD(address,value) literal_observed_word(address,value)
#endif
/* m68k_execute has this link dependency under ER_TRANSLATE. The oracle uses
 * m68k_step exclusively; a fallback-only dispatcher keeps it independent. */
int er_fast(unsigned pc){(void)pc;return 0;}

typedef struct { unsigned pc,op; } ActorHead;
static const ActorHead heads[]={
 {0x60510,0x266d},{0x60514,0x376d},{0x6051a,0x376d},{0x60520,0x4eba},
 {0x60524,0x4e71},{0x60526,0x4a6d},{0x6052a,0x6706},{0x6052c,0x4eba},
 {0x60530,0x4e71},{0x60532,0x0fed},{0x60536,0x0c6d},{0x6053c,0x671c},
 {0x6053e,0x4a2d},{0x60542,0x6716},{0x60544,0x3b6d},{0x6054a,0x3b6d},
 {0x60550,0x2747},{0x60554,0x0fad},{0x60558,0x601c},{0x6055a,0x4280},
 {0x6055c,0x4281},{0x6055e,0x302d},{0x60562,0x322d},{0x60566,0x906b},
 {0x6056a,0x926b},{0x6056e,0x3740},{0x60572,0x3741},{0x60576,0x36ad},
 {0x6057a,0x376d},{0x60580,0x224b},{0x60582,0x322d},{0x60586,0x4eba},
 {0x6058a,0x4e71},{0x6058c,0x0c6d},{0x60592,0x6700},{0x60596,0x41fa},
 {0x6059a,0x4e71},{0x6059c,0x43f9},{0x605a2,0x0cad},{0x605aa,0x661a},
 {0x605ac,0xd1fc},{0x605b2,0xd3fc},{0x605b8,0x0c6d},{0x605be,0x6606},
 {0x605c0,0xd1fc},{0x605c6,0x302b},{0x605ca,0x2b70},{0x605d0,0x082b},
 {0x605d6,0x6608},{0x605d8,0x1b7c},{0x605de,0x6006},{0x605e0,0x1b7c},
 {0x605e6,0x7000},{0x605e8,0x102d},{0x605ec,0x6718},{0x605ee,0x41fa},
 {0x605f2,0x4e71},{0x605f4,0x2d70},{0x605fa,0x2d49},{0x605fe,0x3d47},
 {0x60602,0x1b47},{0x60606,0x4e75},
 {0x6090a,0x536d},{0x6090e,0x302d},{0x60912,0x48c0},{0x60914,0xe188},
 {0x60916,0x322d},{0x6091a,0x48c1},{0x6091c,0xe189},{0x6091e,0xd1ad},
 {0x60922,0xd3ad},{0x60926,0x026d},{0x6092c,0x302d},{0x60930,0x0240},
 {0x60934,0x41fa},{0x60938,0x4e71},{0x6093a,0x2070},{0x6093e,0x4ed0}
};
enum { HEAD_COUNT=sizeof(heads)/sizeof(heads[0]) };
static int fixture_member(unsigned pc)
{for(unsigned i=0;i<HEAD_COUNT;i++)if(heads[i].pc==pc)return 1;return 0;}
/* Independent chunk map: sorted fixture heads, maximum 32, reset at each
 * original region span. This inventory is never loaded from generated data. */
static int fixture_chunk(unsigned pc)
{
 for(unsigned i=0;i<HEAD_COUNT;i++)if(heads[i].pc==pc){
  if(i<32)return 0;
  if(i<62)return 1;
  if(i<78)return 2;
 }
 return -1;
}

#if defined(ACTOR_NOOP) || defined(ACTOR_ORACLE_CHECK)
static int er_native_actor_candidate(unsigned pc){return fixture_member(pc);}
#ifdef ACTOR_NOOP
static int er_native_actor_run(unsigned pc){(void)pc;return 0;}
#else
static int dynamic_region_execute(unsigned pc);
static int er_native_actor_run(unsigned pc){return dynamic_region_execute(pc);}
#endif
#else
#ifdef ER_AOT_SEMANTICS_NOOP
/* Deliberately broken semantic primitive. The macro lets the same RED test
 * exercise either the previous body or its er_aot_instruction replacement. */
static inline int er_aot_instruction(unsigned pc,unsigned op,unsigned *pending)
{(void)pc;(void)op;(void)pending;return 0;}
#define er09_instruction er_aot_instruction
#else
#include "er_native_semantics.inc"
#endif
#include "er_native_actor_decl.inc"
#include "er_native_actor_aot.inc"
#ifdef ER_AOT_SEMANTICS_NOOP
#undef er09_instruction
#endif
#endif

/* Negative test: expose the first real private chunk result directly,
 * modeling a public dispatcher that leaks its internal continuation value. */
static int native_public_probe(unsigned pc)
{
#ifdef ER_AOT_CHUNK_LEAK
 switch(fixture_chunk(pc)){
  case 0:return er_native_actor_chunk_0(pc);
  case 1:return er_native_actor_chunk_1(pc);
  case 2:return er_native_actor_chunk_2(pc);
  default:return 0;
 }
#else
 return er_native_actor_run(pc);
#endif
}

static unsigned actor_cases,primitive_matches,core_matches,retired_total;
static unsigned progress_cases,reject_cases,partial_cases,guard_cases;
static unsigned read_preflight_cases,core_fault_metadata_cases;
static unsigned extension_fetch_events,operand_events;
static unsigned head_accepts[HEAD_COUNT],head_attempts[HEAD_COUNT];
static unsigned current_pc,current_ccr,current_budget,current_case;
static int last_public_result;
static unsigned chunk_boundary_cases,cross_chunk_rejection_cases;
static unsigned cycle_boundary_cases,control_boundary_cases;


static void fail(const char *why,int got,int wanted)
{
 fprintf(stderr,"FAIL %s pc=%06x ccr=%02x budget=%u variant=%u actual=%d expected=%d\n",
         why,current_pc,current_ccr,current_budget,current_case,got,wanted);
 failures++;
}
static int native_synced(unsigned pc)
{
 if(cpu.pc!=pc||!er09_ready(pc)||!er_native_actor_candidate(pc))return 0;
 int result=native_public_probe(pc);
 if(result==1||result==3)er09_sync_fault(cpu.ppc,cpu.ir);
 return result;
}
static unsigned oracle_steps,oracle_prefix_accesses;
static int dynamic_region_execute(unsigned pc)
{
 oracle_steps=oracle_prefix_accesses=0;
 if(cpu.pc!=pc||!er09_ready(pc)||!fixture_member(pc))return 0;
 for(;;){
  unsigned pending=0,op=((unsigned)rom_data[pc]<<8)|rom_data[pc+1];
#ifdef ER_NATIVE_LITERAL_TEST
  literal_oracle_head=pc;
#endif
  int result=er09_instruction(pc,op,&pending);
#ifdef ER_NATIVE_LITERAL_TEST
  literal_oracle_head=~0u;
#endif
  if(result==0)return oracle_steps?3:0;
  if(result==2){fprintf(stderr,"oracle reached forbidden stream opcode\n");exit(3);}
  oracle_steps++;oracle_prefix_accesses=access_count;
  if(oracle_steps>512){fprintf(stderr,"oracle runaway\n");exit(3);}
  if(result==3)return 3;
  pc=cpu.pc;
  if(cpu.cycles_remaining<=0||!fixture_member(pc)||op==0x4e75||
     (op&0xffc0)==0x4e80||(op&0xffc0)==0x4ec0)return 1;
 }
}
static int dynamic_oracle(unsigned pc)
{int result=dynamic_region_execute(pc);if(result)er09_sync_fault(cpu.ppc,cpu.ir);return result;}

static void set_ram_word(unsigned address,unsigned value)
{address&=0xffffffu;if(address>=0x194000u&&address<0x198000u&&!(address&1))board.ram[(address-0x194000u)/2]=value;}
static void set_ram_long(unsigned address,unsigned value)
{set_ram_word(address,value>>16);set_ram_word(address+2,value);}

static void actor_initialize(unsigned head,unsigned ccr,int budget,unsigned variant)
{
 initialize(0x4e71,ccr,budget);
 current_pc=cpu.pc=head;current_ccr=ccr;current_budget=budget;current_case=variant;
 cpu.ppc=0x60000;cpu.ir=0x4afc;cpu.fault_pc=0xa55aa55a;cpu.fault_pc_valid=(ccr&1)!=0;
 cpu.fault_address=0xc0ffee;cpu.fault_ir=0xabcd;cpu.fault_ssw=0x1234;
 cpu.fault_bus_word=0x5678;cpu.fault_bus_word_valid=(ccr&2)!=0;
 for(unsigned i=0;i<8192;i++)board.ram[i]=(unsigned short)(0x1357u+i*197u+variant*31u);
 for(unsigned i=0;i<8;i++)cpu.d_regs[i].l=0x80000000u+0x10101u*i+variant;
 cpu.d_regs[0].l=(variant&3)*4;cpu.d_regs[7].l=(variant&1)?0:31;
 cpu.a_regs[0].l=0x60940;cpu.a_regs[1].l=0x189000;
 cpu.a_regs[3].l=0x194e00;cpu.a_regs[5].l=0x194c00;
 cpu.a_regs[6].l=0x190000;cpu.a_regs[7].l=0x197f00;
 set_ram_long(0x194c20,(variant&2)?0x1941b0:0x194e00);
 set_ram_long(0x194c04,0x7fffff80u+variant*128u);
 set_ram_long(0x194c08,0x80000100u-variant*256u);
 set_ram_word(0x194c14,variant&1);set_ram_word(0x194c24,(variant&1)?0x0401:0);
 set_ram_word(0x194c26,(variant&3)==0?0x24:(variant&3)==1?0x1c:(variant&3)==2?0:0x3c);
 set_ram_word(0x194c2c,variant?1:0);set_ram_word(0x194c2e,variant&1?0x8000:0x7fff);
 set_ram_word(0x194c32,variant&2?0xffff:1);set_ram_word(0x194c38,0x10);
 set_ram_word(0x194e0c,(variant&3)*4);set_ram_word(0x1941bc,(variant&3)*4);
 set_ram_long(0x197f00,0x60000);
 /* Exercise nonzero side-state preservation, including live raster logging. */
 map_dirty[2][1]=0x12345678;er_row_dirty[3]=0x87654321;er_pal_dirty[1]=0x55aa55aa;
 raster_recording=1;line=125;raster_frame.valid=1;raster_frame.count=0;
 raster_visible_rows[1][173]=0x5a5a;board.sounds[0]=0xa7;board.sound_count=1;
 if(variant>=4){
  static const unsigned bases[]={0x194000,0x197ffc,0x197ffe,0x197fff,0x194c01,
   0xab194c00,0x00ffffe0,0xffffffe0,0x60940,0x198000,0x1a0000,0x1b0000,
   0x1b4000,0x1bc000,0x188000,0x180000,0x189000,0x000000,0x00ffffff};
  unsigned index=variant-4;
  if(index<sizeof(bases)/sizeof(bases[0]))cpu.a_regs[5].l=bases[index];
  else switch(index-sizeof(bases)/sizeof(bases[0])){
   case 0:cpu.a_regs[3].l=cpu.a_regs[5].l;set_ram_long(0x194c20,0x194c00);break;
   case 1:cpu.a_regs[7].l=cpu.a_regs[5].l;break;
   case 2:cpu.a_regs[6].l=cpu.a_regs[5].l;break;
   case 3:cpu.a_regs[3].l=cpu.a_regs[6].l=cpu.a_regs[7].l=cpu.a_regs[5].l;
          set_ram_long(0x194c20,0x194c00);break;
   case 4:cpu.a_regs[3].l=0x198000;set_ram_long(0x194c20,0x198000);break;
   case 5:cpu.a_regs[6].l=0x194000;break;
   case 6:cpu.a_regs[6].l=0x1a0000-0x4010;break;
   case 7:cpu.a_regs[6].l=0x1b0000-0x4010;break;
   case 8:cpu.a_regs[6].l=0x1b4000-0x4010;break;
   case 9:cpu.a_regs[6].l=0x1bc000-0x4010;break;
   case 10:cpu.a_regs[7].l=0x197fff;break;
   case 11:cpu.a_regs[7].l=0x198000;break;
   case 12:set_ram_long(0x197f00,0x60001);break;
   case 13:cpu.a_regs[0].l=0x198000;break;
   case 14:cpu.a_regs[0].l=0x60941;break;
   case 15:set_ram_long(0x197f00,0x6090a);break;
  }
 }
 access_count=0;actor_trace_fetch=0;
}

static void core_access_fc(M68kCpu *c,unsigned fc)
{actor_trace_fetch=((fc&3u)==2u)&&!c->operand_program_space;}

static int compare_actor(unsigned argument)
{
 static Snapshot before,actual,expected;
 static Access native_accesses[ACCESS_CAPACITY],oracle_accesses[ACCESS_CAPACITY];
 static Access native_operands[ACCESS_CAPACITY];
 actor_cases++;before.processor=cpu;board_snapshot(&before.device);
 int result=native_synced(argument);
 last_public_result=result;
 if(result!=0&&result!=1&&result!=3){fail("public dispatcher leaked internal return",result,1);return 0;}
 actual.processor=cpu;board_snapshot(&actual.device);
 unsigned native_count=access_count;memcpy(native_accesses,accesses,access_count*sizeof(Access));
 restore(&before);access_count=0;actor_trace_fetch=0;
 int expected_result=dynamic_oracle(argument);
 expected.processor=cpu;board_snapshot(&expected.device);
 unsigned oracle_count=access_count;memcpy(oracle_accesses,accesses,access_count*sizeof(Access));
 if(result!=expected_result||memcmp(&actual.processor,&expected.processor,sizeof(cpu))||
    memcmp(&actual.device,&expected.device,sizeof(BoardState))||native_count!=oracle_count||
    memcmp(native_accesses,oracle_accesses,oracle_count*sizeof(Access))){
  fail("dynamic primitive/state/order",result,expected_result);
  fprintf(stderr,"native_pc=%06x oracle_pc=%06x native_cycles=%d oracle_cycles=%d steps=%u accesses=%u/%u\n",
   actual.processor.pc,expected.processor.pc,actual.processor.cycles_remaining,expected.processor.cycles_remaining,
   oracle_steps,native_count,oracle_count);return 0;
 }
 primitive_matches++;retired_total+=oracle_steps;
 unsigned native_operand_count=0,oracle_prefix_operands=0;
 for(unsigned i=0;i<native_count;i++){
  if(native_accesses[i].write==2){extension_fetch_events++;continue;}
  native_operands[native_operand_count++]=native_accesses[i];operand_events++;
  if(i<oracle_prefix_accesses)oracle_prefix_operands++;
 }
 if(!result){
  reject_cases++;
  if(memcmp(&before.processor,&actual.processor,sizeof(cpu))||memcmp(&before.device,&actual.device,sizeof(BoardState)))
   {fail("initial rejection mutated state",1,0);return 0;}
 }else {progress_cases++;if(result==3)partial_cases++;}
 /* Only RTS may have a read-only preflight suffix after the completed prefix. */
 unsigned suffix=native_operand_count-oracle_prefix_operands;
 if(suffix){
  if(suffix!=2||cpu.pc!=0x60606){fail("unexpected preflight suffix",suffix,2);return 0;}
  for(unsigned k=oracle_prefix_operands;k<native_operand_count;k++)
   if(native_operands[k].write||native_operands[k].address<0x194000||native_operands[k].address+2>0x198000)
    {fail("non-RAM rejection preflight",1,0);return 0;}
  read_preflight_cases++;
 }
 if(!oracle_steps)return 1;
 restore(&before);access_count=0;actor_trace_fetch=0;cpu.fc_cb=core_access_fc;
 for(unsigned i=0;i<oracle_steps;i++)m68k_step(&cpu);
 BoardState core_board;board_snapshot(&core_board);
 uint8_t native_serial[256],core_serial[256];
 size_t native_size=m68k_serialize(&actual.processor,native_serial,sizeof(native_serial));
 size_t core_size=m68k_serialize(&cpu,core_serial,sizeof(core_serial));
 if(!native_size||native_size!=core_size||memcmp(native_serial,core_serial,native_size)||
    memcmp(&actual.device,&core_board,sizeof(core_board))||access_count!=oracle_prefix_operands||
    memcmp(native_operands,accesses,access_count*sizeof(Access))||
    actual.processor.fault_pc_valid!=cpu.fault_pc_valid||
    (cpu.fault_pc_valid&&actual.processor.fault_pc!=cpu.fault_pc)){
  fail("original core architecture/state/order",result,expected_result);
  fprintf(stderr,"native_pc=%06x core_pc=%06x native_cycles=%d core_cycles=%d steps=%u accesses=%u/%u fault=%d:%06x/%d:%06x\n",
   actual.processor.pc,cpu.pc,actual.processor.cycles_remaining,cpu.cycles_remaining,oracle_steps,native_operand_count,access_count,
   actual.processor.fault_pc_valid,actual.processor.fault_pc,cpu.fault_pc_valid,cpu.fault_pc);
  for(unsigned i=0;i<native_size;i++)if(native_serial[i]!=core_serial[i])fprintf(stderr,"serialized byte %u native=%02x core=%02x\n",i,native_serial[i],core_serial[i]);
  for(unsigned i=0;i<native_operand_count||i<access_count;i++){
   if(i<native_operand_count)fprintf(stderr,"native access %u %u/%u/%06x/%08x\n",i,native_operands[i].write,native_operands[i].width,native_operands[i].address,native_operands[i].value);
   if(i<access_count)fprintf(stderr,"core access %u %u/%u/%06x/%08x\n",i,accesses[i].write,accesses[i].width,accesses[i].address,accesses[i].value);
  }
  return 0;
 }
 core_matches++;if(cpu.fault_pc_valid)core_fault_metadata_cases++;
 return 1;
}

static int wait_callback(M68kCpu *c,u32 a,M68kSize s,bool w)
{(void)c;(void)a;(void)s;(void)w;callback_calls++;return 1;}
static void fc_callback(M68kCpu *c,unsigned value){(void)c;(void)value;callback_calls++;}
static void pc_callback(M68kCpu *c,u32 value){(void)c;(void)value;callback_calls++;}

static int check_guards(void)
{
 for(unsigned i=0;i<16;i++){
  actor_initialize(0x6090a,0,752,0);unsigned argument=cpu.pc;
  switch(i){
   case 0:cpu.cycles_remaining=0;break;case 1:cpu.cycles_remaining=-1;break;
   case 2:cpu.model=M68K_MODEL_68010;break;case 3:cpu.stopped=1;break;
   case 4:cpu.nmi_pending=1;break;case 5:cpu.trace_pending=1;break;
   case 6:cpu.sr|=0x8000;break;case 7:cpu.irq_level=5;break;
   case 8:cpu.wait_bus=wait_callback;break;case 9:cpu.fc_cb=fc_callback;break;
   case 10:cpu.instr_hook_cb=pc_callback;break;case 11:cpu.pc_changed_cb=pc_callback;break;
   case 12:cpu.pc++;argument=cpu.pc;break;case 13:argument=0x6090e;break;
   case 14:cpu.pc=argument=0x60608;break;case 15:cpu.pc=argument=0x60940;break;
  }
  if(!compare_actor(argument))return 0;
  if(callback_calls){fail("entry guard invoked callback",callback_calls,0);return 0;}
  guard_cases++;
 }
 return 1;
}

static int expected_chunk_case(unsigned expected_result,unsigned steps,unsigned pc,int cycles)
{
 if(!compare_actor(cpu.pc))return 0;
 if(last_public_result!=(int)expected_result||oracle_steps!=steps||cpu.pc!=pc||cpu.cycles_remaining!=cycles){
  fail("deterministic chunk boundary",last_public_result,expected_result);
  fprintf(stderr,"steps=%u/%u pc=%06x/%06x cycles=%d/%d\n",oracle_steps,steps,cpu.pc,pc,cpu.cycles_remaining,cycles);
  return 0;
 }
 chunk_boundary_cases++;return 1;
}

static int check_chunk_boundaries(void)
{
 /* All immutable JSR targets are outside the admitted actor inventory. */
 static const unsigned calls[][2]={{0x60520,0x6083c},{0x6052c,0x60724},{0x60586,0x611ae}};
 for(unsigned i=0;i<3;i++){
  actor_initialize(calls[i][0],0,752,0);
  if(!expected_chunk_case(1,1,calls[i][1],734))return 0;
  control_boundary_cases++;
 }
 /* RTS and indirect JMP must terminate even when another chunk owns target. */
 static const unsigned returns[]={0x60510,0x6090a};
 for(unsigned i=0;i<2;i++){
  actor_initialize(0x60606,0,752,0);set_ram_long(0x197f00,returns[i]);
  if(fixture_chunk(0x60606)==fixture_chunk(returns[i])){fail("RTS fixture lacks cross-chunk target",1,0);return 0;}
  if(!expected_chunk_case(1,1,returns[i],736))return 0;
  control_boundary_cases++;
 }
 static const unsigned jumps[]={0x60510,0x6058a};
 for(unsigned i=0;i<2;i++){
  actor_initialize(0x6093e,0,752,0);cpu.a_regs[0].l=jumps[i];
  if(fixture_chunk(0x6093e)==fixture_chunk(jumps[i])){fail("JMP fixture lacks cross-chunk target",1,0);return 0;}
  if(!expected_chunk_case(1,1,jumps[i],744))return 0;
  control_boundary_cases++;
 }
 /* Budget equality at the last instruction of each actor chunk. The first
  * manager chunk ends in JSR, so there is no ordinary continuation edge. */
 actor_initialize(0x60586,0,18,0);
 if(!expected_chunk_case(1,1,0x611ae,0))return 0;cycle_boundary_cases++;
 actor_initialize(0x60606,0,16,0);set_ram_long(0x197f00,0x6090a);
 if(!expected_chunk_case(1,1,0x6090a,0))return 0;cycle_boundary_cases++;
 actor_initialize(0x6093e,0,8,0);cpu.a_regs[0].l=0x60510;
 if(!expected_chunk_case(1,1,0x60510,0))return 0;cycle_boundary_cases++;
 return 1;
}

int main(int argc,char **argv)
{
 if(argc!=3){fprintf(stderr,"usage: actor_differential PROGRAM.BIN smoke|full\n");return 2;}
 FILE *f=fopen(argv[1],"rb");if(!f||fread(rom_data,1,sizeof(rom_data),f)!=sizeof(rom_data)){fprintf(stderr,"real ROM read failed\n");return 2;}fclose(f);
 if(HEAD_COUNT!=78){fprintf(stderr,"independent inventory count wrong\n");return 2;}
 for(unsigned i=0;i<HEAD_COUNT;i++){
  unsigned op=((unsigned)rom_data[heads[i].pc]<<8)|rom_data[heads[i].pc+1];
  if(op!=heads[i].op){fprintf(stderr,"pinned opcode mismatch at %06x\n",heads[i].pc);return 2;}
 }
 /* First check must expose a no-op or missing implementation. */
 actor_initialize(0x60510,0,1,0);compare_actor(cpu.pc);
 if(failures)goto done;
 if(!strcmp(argv[2],"smoke"))goto done;
 if(!check_chunk_boundaries())goto done;
 if(!strcmp(argv[2],"boundaries"))goto done;
 for(unsigned pc=0x60500;pc<0x60950;pc++)
  if(!!er_native_actor_candidate(pc)!=fixture_member(pc)){current_pc=pc;fail("exact selector membership",er_native_actor_candidate(pc),fixture_member(pc));goto done;}
 static const int budgets[]={1,4,12,13,16,64,752};
 for(unsigned h=0;h<HEAD_COUNT;h++)for(unsigned variant=0;variant<4;variant++)
  for(unsigned ccr=0;ccr<32;ccr++)for(unsigned b=0;b<sizeof(budgets)/sizeof(budgets[0]);b++){
   actor_initialize(heads[h].pc,ccr,budgets[b],variant);head_attempts[h]++;
   if(!compare_actor(cpu.pc))goto done;
   if(oracle_steps)head_accepts[h]++;
  }
 for(unsigned h=0;h<HEAD_COUNT;h++)for(unsigned variant=4;variant<39;variant++)
  for(unsigned ccr=0;ccr<32;ccr+=15)for(unsigned b=0;b<2;b++){
   actor_initialize(heads[h].pc,ccr,b?752:1,variant);head_attempts[h]++;
   if(!compare_actor(cpu.pc))goto done;
   if(oracle_steps)head_accepts[h]++;
  }
 if(!check_guards())goto done;
 for(unsigned h=0;h<HEAD_COUNT;h++)if(!head_accepts[h]){current_pc=heads[h].pc;fail("head never retired",0,1);}
done:
#ifdef ER_NATIVE_LITERAL_TEST
 if(!literal_extension_events)fail("literal extension hook unused",0,1);
 if(!strcmp(argv[2],"full")&&literal_original_unique_words()!=LITERAL_EXPECTED_WORDS)
  fail("original extension whitelist coverage",literal_original_unique_words(),LITERAL_EXPECTED_WORDS);
#endif
 printf("{\"cases\":%u,\"primitive_exact_matches\":%u,\"core_architecture_matches\":%u,\"retired_instructions\":%u,\"progress_cases\":%u,\"initial_rejections\":%u,\"partial_or_device_boundaries\":%u,\"entry_guards\":%u,\"read_only_RTS_preflights\":%u,\"valid_fault_metadata_cases\":%u,\"extension_fetch_events\":%u,\"literal_extension_events\":%u,\"original_extension_words_seen\":%u,\"operand_events\":%u,\"chunk_boundary_cases\":%u,\"cross_chunk_rejection_cases\":%u,\"cycle_boundary_cases\":%u,\"control_boundary_cases\":%u,\"heads\":%u,\"failures\":%u}\n",
  actor_cases,primitive_matches,core_matches,retired_total,progress_cases,reject_cases,partial_cases,guard_cases,read_preflight_cases,core_fault_metadata_cases,extension_fetch_events,literal_extension_events,
#ifdef ER_NATIVE_LITERAL_TEST
  literal_original_unique_words(),
#else
  0u,
#endif
  operand_events,chunk_boundary_cases,cross_chunk_rejection_cases,cycle_boundary_cases,control_boundary_cases,HEAD_COUNT,failures);
 return failures?1:0;
}
