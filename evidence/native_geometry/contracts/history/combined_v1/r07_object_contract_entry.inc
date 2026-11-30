/* Extend the preserved installed-executor probe without editing its assertions.
 * This fixture enters the real er_fast -> er09_run gate, never the object helper
 * directly. The hook is only observational and is absent from production. */
static unsigned object_groups, object_last_group;
#define ER_NATIVE_OBJECT_GROUP(id) \
 do { ++object_groups; object_last_group=(unsigned)(id); } while (0)

#ifndef ER_OBJECT_ORIGINAL_PROBE
#error "Define ER_OBJECT_ORIGINAL_PROBE to the unchanged contract_probe.c"
#endif
#define main er_original_contract_main
#include ER_OBJECT_ORIGINAL_PROBE
#undef main

enum ObjectPublication {
 OBJECT_PUBLIC,
 OBJECT_TRUSTED,
 OBJECT_PUBLIC_SAME,
 OBJECT_PUBLIC_DIFFERENT,
 OBJECT_UNINSTALL,
 OBJECT_PUBLIC_NULL,
 OBJECT_PRIVATE_NULL,
 OBJECT_REGRANT
};

static unsigned object_cases, object_admissions, object_fallbacks;
static unsigned object_callback_cases, object_pending_cases;
static unsigned object_observed_group;

/* PROGRAM.BIN[0x6090a:0x6092c], exactly 34 bytes from the pinned original ROM.
 * SHA256 db652127d91e74e93ecaee407c8e29f657d832b5e689647799889365d96ec820.
 * Other ROM addresses remain the original contract probe's synthetic NOPs. */
static const unsigned char object_program[] = {
 0x53,0x6d,0x00,0x2c,0x30,0x2d,0x00,0x2e,0x48,0xc0,0xe1,0x88,
 0x32,0x2d,0x00,0x32,0x48,0xc1,0xe1,0x89,0xd1,0xad,0x00,0x04,
 0xd3,0xad,0x00,0x08,0x02,0x6d,0x01,0xff,0x00,0x08
};

static void object_publish(enum ObjectPublication publication)
{
 board_overlay_uninstall();
#ifdef ER_TEST_TRUSTED_API
 if(publication!=OBJECT_PUBLIC)er_scale_install_trusted(erov_entry);
#endif
 switch(publication){
 case OBJECT_PUBLIC:board_overlay_install(erov_entry);break;
 case OBJECT_PUBLIC_SAME:board_overlay_install(erov_entry);break;
 case OBJECT_PUBLIC_DIFFERENT:board_overlay_install(custom);break;
 case OBJECT_UNINSTALL:board_overlay_uninstall();break;
 case OBJECT_PUBLIC_NULL:board_overlay_install(0);break;
#ifdef ER_TEST_TRUSTED_API
 case OBJECT_PRIVATE_NULL:er_scale_install_trusted(0);break;
 case OBJECT_REGRANT:
  board_overlay_install(erov_entry);
  assert(!er_scale_resident_enabled());
  er_scale_install_trusted(erov_entry);break;
 case OBJECT_TRUSTED:break;
#else
 case OBJECT_TRUSTED:
 case OBJECT_PRIVATE_NULL:
 case OBJECT_REGRANT:assert(0);break;
#endif
 }
#ifdef ER_TEST_TRUSTED_API
 assert(!!er_scale_resident_enabled()==
        (publication==OBJECT_TRUSTED||publication==OBJECT_REGRANT));
#endif
}

static void object_prepare(unsigned pc,int budget)
{
 prepare(pc);
 board_overlay_uninstall();
 cpu.cycles_remaining=budget;
 cpu.a_regs[5].l=0x195200;
 fw2(0x19522c,1);fw2(0x19522e,1);fw2(0x195232,0xffff);
 fw4(0x195204,0x00123456);fw4(0x195208,0x000a4321);
 object_groups=object_last_group=0;
}

static unsigned first_difference(const void *a,const void *b,unsigned bytes)
{
 const unsigned char *x=a,*y=b;
 for(unsigned i=0;i<bytes;++i)if(x[i]!=y[i])return i;
 return bytes;
}

static void object_expect_same(const M68kCpu *actual_cpu,const Board *actual_board,
                               const char *kind,unsigned publication)
{
 if(memcmp(actual_cpu,&cpu,sizeof cpu)||memcmp(actual_board,&board,sizeof board)){
  fprintf(stderr,"%s state differs, publication=%u cpu-byte=%u board-byte=%u "
                 "actualpc=%x referencepc=%x actualcycles=%d referencecycles=%d\n",
          kind,publication,first_difference(actual_cpu,&cpu,sizeof cpu),
          first_difference(actual_board,&board,sizeof board),
          actual_cpu->pc,cpu.pc,actual_cpu->cycles_remaining,cpu.cycles_remaining);
  assert(0);
 }
}

static void object_publication_case(enum ObjectPublication publication)
{
 const unsigned pc=0x6090a;
 object_prepare(pc,145);object_publish(publication);
 M68kCpu before,actual_cpu;Board before_board,actual_board;
 memcpy(&before,&cpu,sizeof cpu);memcpy(&before_board,&board,sizeof board);
 assert(er_fast(pc)==1);
 memcpy(&actual_cpu,&cpu,sizeof cpu);memcpy(&actual_board,&board,sizeof board);
 unsigned groups=object_groups,last=object_last_group;
 /* Object PCs were never an original public overlay callback door. A revoked
  * private optimization must resume generic execution, without inventing one. */
 assert(!calls&&!pending_calls);
 unsigned expected=0;
#if defined(ER_SCALE_RESIDENT_KERNELS) && !defined(ER567_DISABLE_CPU)
 expected=publication==OBJECT_TRUSTED||publication==OBJECT_REGRANT;
#endif
 if(!!groups!=expected){
  fprintf(stderr,"object admission contract: publication=%u groups=%u expected=%u\n",
          publication,groups,expected);assert(0);
 }
 if(groups){object_admissions+=groups;object_observed_group=last;}
 else ++object_fallbacks;

 /* Independent generic single-instruction path, with the same raw initial
  * CPU/Board and ROM bytes. It does not call er09_run or the new kernel. */
 memcpy(&cpu,&before,sizeof cpu);memcpy(&board,&before_board,sizeof board);
 object_groups=object_last_group=0;
 unsigned steps=0;
 while(cpu.cycles_remaining>0){assert(++steps<64);assert(er09_step(cpu.pc)==1);}
 assert(!object_groups&&!calls&&!pending_calls);
 assert(steps==10&&cpu.pc==0x6092c&&cpu.cycles_remaining==-19);
 object_expect_same(&actual_cpu,&actual_board,"object",publication);
 ++object_cases;
}

static void object_callback_priority(void)
{
 /* These are genuine existing public doors. Keep the original probe's exact
  * callback PC/register/Board/cycle assertions and add zero object admissions. */
 const unsigned pcs[]={0x518,0xdb0,0xdbc,0x5d38e,0x5d88e,0x62b56,0x62b5c};
 for(unsigned i=0;i<sizeof pcs/sizeof *pcs;++i)
  for(unsigned transition=0;transition<3;++transition){
   object_groups=object_last_group=0;
   public_callback(pcs[i],transition);
   assert(!object_groups);++object_callback_cases;
  }
}

static void object_pending_case(unsigned pc,unsigned opcode,
                                enum ObjectPublication publication)
{
 prepare(pc);cpu.cycles_remaining=4;
 test_rom[pc]=opcode>>8;test_rom[pc+1]=opcode;
 object_groups=object_last_group=0;object_publish(publication);
 M68kCpu before,actual_cpu;Board before_board,actual_board;
 memcpy(&before,&cpu,sizeof cpu);memcpy(&before_board,&board,sizeof board);
 int has_executor=er13_overlay_executor!=0;
 int actual=er_fast(pc);
 assert(!object_groups);
 if(has_executor){
  assert(actual==0&&calls==1&&pending_calls==1&&seen_pc==pc);
  assert(!memcmp(&before,&cpu,sizeof cpu)&&!memcmp(&before_board,&board,sizeof board));
 }else{
  assert(!calls&&!pending_calls);
  memcpy(&actual_cpu,&cpu,sizeof cpu);memcpy(&actual_board,&board,sizeof board);
  memcpy(&cpu,&before,sizeof cpu);memcpy(&board,&before_board,sizeof board);
  assert(actual==er09_step(pc));
  object_expect_same(&actual_cpu,&actual_board,"pending-without-executor",publication);
 }
 ++object_pending_cases;
}

int er_r07_object_contract_main(void)
{
 assert(er_original_contract_main()==0);
 memcpy(test_rom+0x6090a,object_program,sizeof object_program);
 const enum ObjectPublication publications[]={
  OBJECT_PUBLIC,OBJECT_PUBLIC_SAME,OBJECT_PUBLIC_DIFFERENT,
  OBJECT_UNINSTALL,OBJECT_PUBLIC_NULL,
#ifdef ER_TEST_TRUSTED_API
  OBJECT_TRUSTED,OBJECT_PRIVATE_NULL,OBJECT_REGRANT,
#endif
 };
 for(unsigned i=0;i<sizeof publications/sizeof *publications;++i)
  object_publication_case(publications[i]);
 object_callback_priority();
 for(unsigned i=0;i<sizeof publications/sizeof *publications;++i){
  object_pending_case(0x68716,0x0c52,publications[i]);
  object_pending_case(0x6b82e,0x536d,publications[i]);
 }
#if defined(ER_SCALE_RESIDENT_KERNELS) && !defined(ER567_DISABLE_CPU)
 assert(object_admissions>=2);
#else
 assert(object_admissions==0);
#endif
 printf("{\"object_cases\":%u,\"object_admissions\":%u,\"object_group_id\":%u,"
        "\"object_fallbacks\":%u,\"callback_priority_cases\":%u,"
        "\"pending_cases\":%u,\"raw_cpu_board_reference\":true,"
        "\"original_contract_expectations_unchanged\":true}\n",
        object_cases,object_admissions,object_observed_group,object_fallbacks,
        object_callback_cases,object_pending_cases);
 return 0;
}
