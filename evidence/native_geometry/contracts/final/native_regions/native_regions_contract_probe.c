/* R08 contract extension. The preserved R07 object probe is included with only
 * its top-level main mechanically renamed by the runner. Its assertions, and
 * the earlier installed-executor probe it includes, remain unchanged. */
static unsigned geometry_groups, geometry_last_group, geometry_data_events;
#define ER_NATIVE_GEOMETRY_GROUP(id) \
 do { ++geometry_groups; geometry_last_group=(unsigned)(id); } while (0)
#define ER_NATIVE_GEOMETRY_DATA(kind,address,value) \
 do { assert((kind)==1 || (kind)==2 || (kind)==257 || (kind)==258); ++geometry_data_events; } while (0)
#ifndef ER_R07_OBJECT_PROBE_ENTRY
#error "Define ER_R07_OBJECT_PROBE_ENTRY to the mechanically renamed R07 probe"
#endif
#include ER_R07_OBJECT_PROBE_ENTRY

/* PROGRAM.BIN[0x2a1c:0x2a2c]; SHA256
 * 22c81a405270954a5d3fb8cf7305ac131f8e278bf3ae029a868bc77ed1e860ef.
 * Six instructions: two MOVEQ, two MOVE.W (A4)+, CMPI.W, and taken BEQ.W. */
static const unsigned char geometry_program[]={
 0x78,0x00,0x7a,0x00,0x38,0x1c,0x3a,0x1c,0x0c,0x44,0x80,0x00,0x67,0x00,0x00,0xbe
};
static unsigned region_cases[2], region_admissions[2], region_fallbacks[2];
static unsigned region_readiness_cases, region_callback_cases, region_pending_cases;
static unsigned region_core_hook_cases, region_hook_calls;

static void regions_observers_reset(void)
{
 object_groups=object_last_group=0;
 geometry_groups=geometry_last_group=geometry_data_events=0;
 region_hook_calls=0;
}
static void regions_prepare(unsigned geometry)
{
 if(geometry){
  prepare(0x2a1c);board_overlay_uninstall();
  cpu.cycles_remaining=33;cpu.sr=0x271f;
  cpu.a_regs[4].l=0x196000;cpu.a_regs[5].l=0x195200;cpu.a_regs[6].l=0x194000;
  fw2(0x196000,0x8000);fw2(0x196002,0x1234);
 }else object_prepare(0x6090a,145);
 /* The invalid latch's raw PC is deliberately observable at the branch tail. */
 cpu.fault_pc=0x13579;cpu.fault_pc_valid=1;
 regions_observers_reset();
}
static void regions_reference(unsigned geometry)
{
 unsigned steps=0;
 /* Execute only the unchanged generic instruction body, then its original
  * batch boundary latch. er09_step would sync invalid raw latches after every
  * instruction, which is not the production er09_run boundary contract. */
 while(cpu.cycles_remaining>0){
  unsigned pc=cpu.pc;
  assert(++steps<64);
  assert(er09_instruction(pc,ER09_FETCH16(pc),0)==1);
 }
 er09_sync_fault(cpu.ppc,cpu.ir);
 assert(!object_groups&&!geometry_groups&&!geometry_data_events&&!calls&&!pending_calls);
 if(geometry){
  assert(steps==6&&cpu.pc==0x2ae8&&cpu.ppc==0x2a28&&cpu.ir==0x6700);
  assert(cpu.cycles_remaining==-9&&cpu.sr==0x2714);
  assert(cpu.a_regs[4].l==0x196004&&cpu.d_regs[4].l==0x8000&&cpu.d_regs[5].l==0x1234);
  assert(!cpu.fault_pc_valid&&cpu.fault_pc==0x13579);
 }else assert(steps==10&&cpu.pc==0x6092c&&cpu.cycles_remaining==-19);
}
static void regions_publication_case(unsigned geometry,enum ObjectPublication publication)
{
 regions_prepare(geometry);object_publish(publication);
 M68kCpu before,actual_cpu;Board before_board,actual_board;
 memcpy(&before,&cpu,sizeof cpu);memcpy(&before_board,&board,sizeof board);
 assert(er_fast(cpu.pc)==1);
 memcpy(&actual_cpu,&cpu,sizeof cpu);memcpy(&actual_board,&board,sizeof board);
 assert(!calls&&!pending_calls);
 unsigned groups=geometry?geometry_groups:object_groups;
 unsigned last=geometry?geometry_last_group:object_last_group;
 unsigned expected=0;
#if defined(ER_SCALE_RESIDENT_KERNELS) && !defined(ER567_DISABLE_CPU)
 expected=publication==OBJECT_TRUSTED||publication==OBJECT_REGRANT;
#endif
 if(groups!=expected){
  fprintf(stderr,"%s admission contract: publication=%u groups=%u expected=%u\n",
          geometry?"geometry":"object-front",publication,groups,expected);
  assert(0);
 }
 assert(geometry?!object_groups:!geometry_groups);
 if(expected){
  assert(last==(geometry?0x2a1cu:0x6090au));
  assert(geometry?geometry_data_events==2:geometry_data_events==0);
  ++region_admissions[geometry];
 }else{assert(!geometry_data_events);++region_fallbacks[geometry];}
 if(geometry)assert(!memcmp(&actual_board,&before_board,sizeof board));
 memcpy(&cpu,&before,sizeof cpu);memcpy(&board,&before_board,sizeof board);
 board_overlay_uninstall();regions_observers_reset();
 regions_reference(geometry);
 object_expect_same(&actual_cpu,&actual_board,geometry?"geometry-front":"object-front",publication);
 ++region_cases[geometry];
}
static void regions_hook(M68kCpu *p,u32 pc)
{assert(p==&cpu);(void)pc;++region_hook_calls;}
static void regions_fc(M68kCpu *p,unsigned fc)
{assert(p==&cpu);(void)fc;++region_hook_calls;}
static int regions_wait(M68kCpu *p,u32 address,M68kSize size,bool write)
{assert(p==&cpu);(void)address;(void)size;(void)write;++region_hook_calls;return 0;}
static void regions_readiness_case(unsigned geometry,unsigned condition)
{
 regions_prepare(geometry);
#ifdef ER_TEST_TRUSTED_API
 object_publish(OBJECT_TRUSTED);
#else
 object_publish(OBJECT_PUBLIC);
#endif
 switch(condition){
 case 0:cpu.cycles_remaining=0;break;
 case 1:cpu.cycles_remaining=-1;break;
 case 2:cpu.stopped=1;break;
 case 3:cpu.nmi_pending=1;break;
 case 4:cpu.trace_pending=1;break;
 case 5:cpu.sr|=0x8000;break;
 case 6:cpu.sr=0x2600;cpu.irq_level=7;break;
 case 7:cpu.instr_hook_cb=regions_hook;break;
 case 8:cpu.pc_changed_cb=regions_hook;break;
 case 9:cpu.fc_cb=regions_fc;break;
 case 10:cpu.wait_bus=regions_wait;break;
 case 11:cpu.model=M68K_MODEL_68010;break;
 case 12:cpu.pc|=1;break;
 case 13:cpu.pc=0x100000;break;
 default:assert(0);
 }
 M68kCpu before;Board before_board;
 memcpy(&before,&cpu,sizeof cpu);memcpy(&before_board,&board,sizeof board);
 int handled=er_fast(cpu.pc);
 if(handled||object_groups||geometry_groups||geometry_data_events||calls||pending_calls||
    region_hook_calls||memcmp(&before,&cpu,sizeof cpu)||memcmp(&before_board,&board,sizeof board)){
  fprintf(stderr,"readiness priority: geometry=%u condition=%u handled=%d object=%u geometry_groups=%u\n",
          geometry,condition,handled,object_groups,geometry_groups);assert(0);
 }
 ++region_readiness_cases;
}
static void regions_core_hook_case(unsigned geometry)
{
 regions_prepare(geometry);
#ifdef ER_TEST_TRUSTED_API
 object_publish(OBJECT_TRUSTED);
#else
 object_publish(OBJECT_PUBLIC);
#endif
 cpu.instr_hook_cb=regions_hook;
 /* The front declines; the real core then observes the hook before executing
  * exactly one instruction. m68k_execute adds to the existing budget. */
 cpu.cycles_remaining=0;
 m68k_execute(&cpu,1);
 assert(region_hook_calls==1&&!object_groups&&!geometry_groups&&!geometry_data_events);
 assert(cpu.pc==(geometry?0x2a1eu:0x6090eu));
 ++region_core_hook_cases;
}
int main(void)
{
 assert(er_r07_object_contract_main()==0);
 assert(!geometry_groups&&!geometry_data_events);
 memcpy(test_rom+0x2a1c,geometry_program,sizeof geometry_program);
 const enum ObjectPublication publications[]={
  OBJECT_PUBLIC,OBJECT_PUBLIC_SAME,OBJECT_PUBLIC_DIFFERENT,
  OBJECT_UNINSTALL,OBJECT_PUBLIC_NULL,
#ifdef ER_TEST_TRUSTED_API
  OBJECT_TRUSTED,OBJECT_PRIVATE_NULL,OBJECT_REGRANT,
#endif
 };
 for(unsigned geometry=0;geometry<2;++geometry){
  for(unsigned i=0;i<sizeof publications/sizeof *publications;++i)
   regions_publication_case(geometry,publications[i]);
  for(unsigned condition=0;condition<14;++condition)regions_readiness_case(geometry,condition);
  regions_core_hook_case(geometry);
 }
 const unsigned callback_pcs[]={0x518,0xdb0,0xdbc,0x5d38e,0x5d88e,0x62b56,0x62b5c};
 for(unsigned i=0;i<sizeof callback_pcs/sizeof *callback_pcs;++i)
  for(unsigned transition=0;transition<3;++transition){
   regions_observers_reset();public_callback(callback_pcs[i],transition);
   assert(!object_groups&&!geometry_groups&&!geometry_data_events);++region_callback_cases;
  }
 for(unsigned i=0;i<sizeof publications/sizeof *publications;++i){
  regions_observers_reset();object_pending_case(0x68716,0x0c52,publications[i]);
  assert(!object_groups&&!geometry_groups&&!geometry_data_events);++region_pending_cases;
  regions_observers_reset();object_pending_case(0x6b82e,0x536d,publications[i]);
  assert(!object_groups&&!geometry_groups&&!geometry_data_events);++region_pending_cases;
 }
#if defined(ER_SCALE_RESIDENT_KERNELS) && !defined(ER567_DISABLE_CPU)
 assert(region_admissions[0]==2&&region_admissions[1]==2);
#else
 assert(!region_admissions[0]&&!region_admissions[1]);
#endif
 printf("{\"native_regions_contract\":true,\"object_front_cases\":%u,\"geometry_front_cases\":%u,"
        "\"object_front_admissions\":%u,\"geometry_front_admissions\":%u,"
        "\"object_front_fallbacks\":%u,\"geometry_front_fallbacks\":%u,"
        "\"readiness_priority_cases\":%u,\"actual_core_hook_cases\":%u,"
        "\"callback_priority_cases\":%u,\"pending_priority_cases\":%u,"
        "\"raw_cpu_board_reference\":true,\"unauthorized_admissions\":0,"
        "\"original_and_r07_expectations_unchanged\":true}\n",
        region_cases[0],region_cases[1],region_admissions[0],region_admissions[1],
        region_fallbacks[0],region_fallbacks[1],region_readiness_cases,region_core_hook_cases,
        region_callback_cases,region_pending_cases);
 return 0;
}
