/* Independent 150-head fixture: literal inventory transcribed from the real
 * accepted runtime profiles, never imported from the candidate generator. Oracle 1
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
static int geometry_trace_fetch;
static unsigned geometry_extension_fetch(unsigned address);
#include "fixture.inc"
#ifdef ER_NATIVE_LITERAL_TEST
#include "literal_expected_spans.inc"
#endif
/* Trace kind 2 denotes a LOGICAL instruction-extension or fault-reconstruction
 * word. Original fetches physically read ROM; literal candidate events return
 * constants. Core FC callbacks independently distinguish fetches/operands. */
static unsigned geometry_extension_fetch(unsigned address)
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

typedef struct { unsigned pc,op; } GeometryHead;
static const GeometryHead heads[]={
 {0x002376,0x082d},{0x00237c,0x6702},{0x00237e,0x4444},{0x002380,0xd86d},
 {0x002384,0xda6d},{0x002388,0x2404},{0x00238a,0x2605},{0x00238c,0xd46e},
 {0x002390,0xd66e},{0x002394,0x1d43},{0x002398,0x0242},{0x00239c,0x0243},
 {0x0023a0,0x0882},{0x0023a4,0x6740},{0x0023a6,0x0883},{0x0023aa,0x673a},
 {0x0023ac,0xe44a},{0x0023ae,0xe74b},{0x0023b0,0xd642},{0x0023b2,0x3030},
 {0x0023b6,0x672e},{0x0023b8,0x162e},{0x0023bc,0x0243},{0x0023c0,0x1b7c},
 {0x0023c6,0x7400},{0x0023c8,0x1400},{0x0023ca,0xe70a},{0x0023cc,0x0244},
 {0x0023d0,0xd842},{0x0023d2,0x342e},{0x0023d6,0x2672},{0x0023da,0x1833},
 {0x0023de,0x9803},{0x0023e0,0x1004},{0x0023e2,0x6000},{0x0023e6,0x2404},
 {0x0023e8,0x2605},{0x0023ea,0xd46e},{0x0023ee,0xd66e},{0x0023f2,0x1d43},
 {0x0023f6,0x0242},{0x0023fa,0x0243},{0x0023fe,0x0882},{0x002402,0x673e},
 {0x002442,0xda6e},{0x002446,0x3605},{0x002448,0x0243},{0x00244c,0xe44b},
 {0x00244e,0x47f9},{0x002454,0x3033},{0x002458,0x670e},{0x002468,0x7800},
 {0x00246a,0x7a00},{0x00246c,0x381c},{0x00246e,0x3a1c},{0x002470,0x0c44},
 {0x002474,0x6700},{0x002a1c,0x7800},{0x002a1e,0x7a00},{0x002a20,0x381c},
 {0x002a22,0x3a1c},{0x002a24,0x0c44},{0x002a28,0x6700},{0x002a2c,0x082d},
 {0x002a32,0x6702},{0x002a34,0x4444},{0x002a36,0xd86d},{0x002a3a,0xda6d},
 {0x002a3e,0x2404},{0x002a40,0x2605},{0x002a42,0xd46e},{0x002a46,0xd66e},
 {0x002a4a,0xbd42},{0x002a4c,0x1d42},{0x002a50,0x1d43},{0x002a54,0x0242},
 {0x002a58,0x0243},{0x002a5c,0x0882},{0x002a60,0x673a},{0x002a62,0x0883},
 {0x002a66,0x6734},{0x002a68,0xe44a},{0x002a6a,0xe74b},{0x002a6c,0xd642},
 {0x002a6e,0x3030},{0x002a72,0x6728},{0x002a74,0x162e},{0x002a78,0x182e},
 {0x002a7c,0x0243},{0x002a80,0x1b7c},{0x002a86,0x7400},{0x002a88,0x1400},
 {0x002a8a,0xe70a},{0x002a8c,0x0244},{0x002a90,0xd842},{0x002a92,0x1832},
 {0x002a96,0x9803},{0x002a98,0x1004},{0x002a9a,0x604c},{0x002a9c,0xd86e},
 {0x002aa0,0xda6e},{0x002aa4,0xbf44},{0x002aa6,0x3404},{0x002aa8,0x3605},
 {0x002aaa,0x0242},{0x002aae,0x0243},{0x002ab2,0x0882},{0x002ab6,0x6730},
 {0x002ae8,0x7800},{0x002aea,0x7a00},{0x002aec,0x381c},{0x002aee,0x3a1c},
 {0x002af0,0x0c44},{0x002af4,0x6700},{0x002af8,0x082d},{0x002afe,0x6702},
 {0x002b00,0x4444},{0x002b02,0xd86d},{0x002b06,0xda6d},{0x002b0a,0x2404},
 {0x002b0c,0x2605},{0x002b0e,0xd46e},{0x002b12,0xd66e},{0x002b16,0xbd42},
 {0x002b18,0x1d42},{0x002b1c,0x1d43},{0x002b20,0x0242},{0x002b24,0x0243},
 {0x002b28,0x0882},{0x002b2c,0x673a},{0x002b2e,0x0883},{0x002b32,0x6734},
 {0x002b34,0xe44a},{0x002b36,0xe74b},{0x002b38,0xd642},{0x002b3a,0x3230},
 {0x002b3e,0x6728},{0x002b40,0x162e},{0x002b44,0x182e},{0x002b48,0x0243},
 {0x002b4c,0x1b7c},{0x002b52,0x7400},{0x002b54,0x1401},{0x002b56,0xe70a},
 {0x002b58,0x0244},{0x002b5c,0xd842},{0x002b5e,0x1832},{0x002b62,0x9803},
 {0x002b64,0x1204},{0x002b66,0x604c},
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
  if(i<57)return 1;
  if(i<89)return 2;
  if(i<121)return 3;
  if(i<150)return 4;
 }
 return -1;
}

#if defined(GEOMETRY_NOOP) || defined(GEOMETRY_ORACLE_CHECK)
static int er_native_geometry_candidate(unsigned pc){return fixture_member(pc);}
#ifdef GEOMETRY_NOOP
static int er_native_geometry_run(unsigned pc){(void)pc;return 0;}
#else
static int dynamic_region_execute(unsigned pc);
static int er_native_geometry_run(unsigned pc){return dynamic_region_execute(pc);}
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
#include "er_native_geometry_decl.inc"
#include "er_native_geometry_aot.inc"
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
  case 0:return er_native_geometry_chunk_0(pc);
  case 1:return er_native_geometry_chunk_1(pc);
  case 2:return er_native_geometry_chunk_2(pc);
  case 3:return er_native_geometry_chunk_3(pc);
  case 4:return er_native_geometry_chunk_4(pc);
  default:return 0;
 }
#else
 return er_native_geometry_run(pc);
#endif
}

static unsigned geometry_cases,primitive_matches,core_matches,retired_total;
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
 if(cpu.pc!=pc||!er09_ready(pc)||!er_native_geometry_candidate(pc))return 0;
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

static void geometry_initialize(unsigned head,unsigned ccr,int budget,unsigned variant)
{
 initialize(0x4e71,ccr,budget);
 current_pc=cpu.pc=head;current_ccr=ccr;current_budget=budget;current_case=variant;
 cpu.ppc=0x60000;cpu.ir=0x4afc;cpu.fault_pc=0xa55aa55a;cpu.fault_pc_valid=(ccr&1)!=0;
 cpu.fault_address=0xc0ffee;cpu.fault_ir=0xabcd;cpu.fault_ssw=0x1234;
 cpu.fault_bus_word=0x5678;cpu.fault_bus_word_valid=(ccr&2)!=0;
 for(unsigned i=0;i<8192;i++)board.ram[i]=(unsigned short)(0x1357u+i*197u+variant*31u);
 for(unsigned i=0;i<8;i++)cpu.d_regs[i].l=(variant&3)*2;
 cpu.d_regs[4].l=(variant&1)?0xffffffffu:0x000001ffu;
 cpu.d_regs[5].l=(variant&1)?0x000001ffu:0xffffffffu;
 cpu.d_regs[7].l=(variant&1)?0:31;
 for(unsigned i=0;i<6;i++)cpu.a_regs[i].l=0x194200u+i*0x200u;
 cpu.a_regs[5].l=0x194c00;cpu.a_regs[6].l=0x190000;cpu.a_regs[7].l=0x197f00;
 set_ram_long(0x194c4c,0x194800);
 set_ram_word(0x194c14,variant&1?0xffff:0x80);
 set_ram_word(0x194c16,variant&1?0x8000:0x7fff);
 set_ram_word(0x194c00,variant&1);set_ram_word(0x194c02,variant&2);
 set_ram_word(0x194800,variant&1?0:0x7fff);set_ram_word(0x194802,variant&2?0xffff:1);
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
   case 14:cpu.a_regs[0].l=0x194201;break;
  }
 }
 access_count=0;geometry_trace_fetch=0;
}

static void core_access_fc(M68kCpu *c,unsigned fc)
{geometry_trace_fetch=((fc&3u)==2u)&&!c->operand_program_space;}

static int compare_geometry(unsigned argument)
{
 static Snapshot before,actual,expected;
 static Access native_accesses[ACCESS_CAPACITY],oracle_accesses[ACCESS_CAPACITY];
 static Access native_operands[ACCESS_CAPACITY];
 geometry_cases++;before.processor=cpu;board_snapshot(&before.device);
 int result=native_synced(argument);
 last_public_result=result;
 if(result!=0&&result!=1&&result!=3){fail("public dispatcher leaked internal return",result,1);return 0;}
 actual.processor=cpu;board_snapshot(&actual.device);
 unsigned native_count=access_count;memcpy(native_accesses,accesses,access_count*sizeof(Access));
 restore(&before);access_count=0;geometry_trace_fetch=0;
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
 /* This selected geometry inventory contains no RTS. A rejected instruction
  * therefore has no operand preflight suffix after its completed prefix. */
 unsigned suffix=native_operand_count-oracle_prefix_operands;
 if(suffix){
  fail("unexpected preflight suffix",suffix,0);return 0;
 }
 if(!oracle_steps)return 1;
 restore(&before);access_count=0;geometry_trace_fetch=0;cpu.fc_cb=core_access_fc;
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
  geometry_initialize(0x2a1c,0,752,0);unsigned argument=cpu.pc;
  switch(i){
   case 0:cpu.cycles_remaining=0;break;case 1:cpu.cycles_remaining=-1;break;
   case 2:cpu.model=M68K_MODEL_68010;break;case 3:cpu.stopped=1;break;
   case 4:cpu.nmi_pending=1;break;case 5:cpu.trace_pending=1;break;
   case 6:cpu.sr|=0x8000;break;case 7:cpu.irq_level=5;break;
   case 8:cpu.wait_bus=wait_callback;break;case 9:cpu.fc_cb=fc_callback;break;
   case 10:cpu.instr_hook_cb=pc_callback;break;case 11:cpu.pc_changed_cb=pc_callback;break;
   case 12:cpu.pc++;argument=cpu.pc;break;case 13:argument=0x2a1e;break;
   case 14:cpu.pc=argument=0x2478;break;case 15:cpu.pc=argument=0x2b68;break;
  }
  if(!compare_geometry(argument))return 0;
  if(callback_calls){fail("entry guard invoked callback",callback_calls,0);return 0;}
  guard_cases++;
 }
 return 1;
}

static int expected_chunk_case(unsigned expected_result,unsigned steps,unsigned pc,int cycles)
{
 if(!compare_geometry(cpu.pc))return 0;
 if(last_public_result!=(int)expected_result||oracle_steps!=steps||cpu.pc!=pc||cpu.cycles_remaining!=cycles){
  fail("deterministic chunk boundary",last_public_result,expected_result);
  fprintf(stderr,"steps=%u/%u pc=%06x/%06x cycles=%d/%d\n",oracle_steps,steps,cpu.pc,pc,cpu.cycles_remaining,cycles);
  return 0;
 }
 chunk_boundary_cases++;return 1;
}

static int check_chunk_boundaries(void)
{
 /* A positive budget crosses each adjacent boundary; an exact budget
  * stops before the next chunk can fetch or execute its first instruction. */
 geometry_initialize(0x23da,0,14,0);
 if(!expected_chunk_case(1,1,0x23de,0))return 0;cycle_boundary_cases++;
 geometry_initialize(0x23da,0,15,0);
 if(!expected_chunk_case(1,2,0x23e0,-3))return 0;
 geometry_initialize(0x2a7c,0,8,0);
 if(!expected_chunk_case(1,1,0x2a80,0))return 0;cycle_boundary_cases++;
 geometry_initialize(0x2a7c,0,9,0);
 if(!expected_chunk_case(1,2,0x2a86,-15))return 0;
 geometry_initialize(0x2b0c,0,4,0);cpu.a_regs[6].l=0x194000;
 if(!expected_chunk_case(1,1,0x2b0e,0))return 0;cycle_boundary_cases++;
 geometry_initialize(0x2b0c,0,5,0);cpu.a_regs[6].l=0x194000;
 if(!expected_chunk_case(1,2,0x2b12,-11))return 0;
 /* First instruction in the destination chunk rejects. Public result is3
  * because the preceding chunk retired; rejection must never be retried. */
 geometry_initialize(0x2a7c,0,9,0);cpu.a_regs[5].l=0x198000;
 if(!expected_chunk_case(3,1,0x2a80,1))return 0;cross_chunk_rejection_cases++;
 geometry_initialize(0x2b0c,0,5,0);cpu.a_regs[6].l=0x198000;
 if(!expected_chunk_case(3,1,0x2b0e,1))return 0;cross_chunk_rejection_cases++;
 /* The same rejected heads entered without a prior prefix must return0. */
 geometry_initialize(0x2a80,0,752,0);cpu.a_regs[5].l=0x198000;
 if(!expected_chunk_case(0,0,0x2a80,752))return 0;
 geometry_initialize(0x2b0e,0,752,0);cpu.a_regs[6].l=0x198000;
 if(!expected_chunk_case(0,0,0x2b0e,752))return 0;
 return 1;
}

int main(int argc,char **argv)
{
 if(argc!=3){fprintf(stderr,"usage: geometry_differential PROGRAM.BIN smoke|full\n");return 2;}
 FILE *f=fopen(argv[1],"rb");if(!f||fread(rom_data,1,sizeof(rom_data),f)!=sizeof(rom_data)){fprintf(stderr,"real ROM read failed\n");return 2;}fclose(f);
 if(HEAD_COUNT!=150){fprintf(stderr,"independent inventory count wrong\n");return 2;}
 for(unsigned i=0;i<HEAD_COUNT;i++){
  unsigned op=((unsigned)rom_data[heads[i].pc]<<8)|rom_data[heads[i].pc+1];
  if(op!=heads[i].op){fprintf(stderr,"pinned opcode mismatch at %06x\n",heads[i].pc);return 2;}
 }
 /* First check must expose a no-op or missing implementation. */
 geometry_initialize(0x2376,0,1,0);compare_geometry(cpu.pc);
 if(failures)goto done;
 if(!strcmp(argv[2],"smoke"))goto done;
 if(!check_chunk_boundaries())goto done;
 if(!strcmp(argv[2],"boundaries"))goto done;
 for(unsigned pc=0x2200;pc<0x2c00;pc++)
  if(!!er_native_geometry_candidate(pc)!=fixture_member(pc)){current_pc=pc;fail("exact selector membership",er_native_geometry_candidate(pc),fixture_member(pc));goto done;}
 static const int budgets[]={1,4,12,13,16,64,752};
 for(unsigned h=0;h<HEAD_COUNT;h++)for(unsigned variant=0;variant<4;variant++)
  for(unsigned ccr=0;ccr<32;ccr++)for(unsigned b=0;b<sizeof(budgets)/sizeof(budgets[0]);b++){
   geometry_initialize(heads[h].pc,ccr,budgets[b],variant);head_attempts[h]++;
   if(!compare_geometry(cpu.pc))goto done;
   if(oracle_steps)head_accepts[h]++;
  }
 for(unsigned h=0;h<HEAD_COUNT;h++)for(unsigned variant=4;variant<38;variant++)
  for(unsigned ccr=0;ccr<32;ccr+=15)for(unsigned b=0;b<2;b++){
   geometry_initialize(heads[h].pc,ccr,b?752:1,variant);head_attempts[h]++;
   if(!compare_geometry(cpu.pc))goto done;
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
  geometry_cases,primitive_matches,core_matches,retired_total,progress_cases,reject_cases,partial_cases,guard_cases,read_preflight_cases,core_fault_metadata_cases,extension_fetch_events,literal_extension_events,
#ifdef ER_NATIVE_LITERAL_TEST
  literal_original_unique_words(),
#else
  0u,
#endif
  operand_events,chunk_boundary_cases,cross_chunk_rejection_cases,cycle_boundary_cases,control_boundary_cases,HEAD_COUNT,failures);
 return failures?1:0;
}
