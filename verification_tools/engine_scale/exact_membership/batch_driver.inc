
static unsigned batch_cases,batch_failures,batch_saved,batch_reference_calls,batch_candidate_calls,priority_cases,priority_failures;
static int logical_boundary(void){
 unsigned pc=cpu.pc;
 return cpu.cycles_remaining<=0||(pc&1u)||pc>0xffff6u||er_exact_test_candidate(pc)||
  ((pc>=0x68ff2u&&pc<0x69370u)&&(pc<0x6904eu||(pc>=0x69298u&&pc<0x692c8u)||(pc>=0x692d4u&&pc<0x69304u)||pc>=0x69310u))||
  (pc>=0xb920u&&pc<0xb94eu)||(pc==0x4d66u&&cpu.ppc==0x4d70u)||(pc==0xb1c4u&&cpu.ppc==0xb1ccu);
}
static unsigned complete(int candidate){
 unsigned calls=0;
 do{
  ++calls;
  int result=candidate?candidate_run(cpu.pc):er09_run(cpu.pc);
  if(!result||logical_boundary())break;
  if(calls>8){fprintf(stderr,"fixture runaway\n");exit(4);}
 }while(1);
 return calls;
}
static void batch_case(unsigned boundary,unsigned ccr,int budget,unsigned valid,unsigned second){
 initialize(0x4e71,ccr,budget);
 cpu.pc=boundary-2;cpu.ppc=boundary-4;
 cpu.fault_pc=0xdeadbe00u|ccr;cpu.fault_pc_valid=valid;
 cpu.fault_ir=0x01234567u;cpu.fault_ssw=0x89abcdefu;
 cpu.fault_address=0x76543210u;cpu.fault_bus_word=0x9abc;cpu.fault_bus_word_valid=valid;
 word(boundary-2,0x3080); /* MOVE.W D0,(A0): 8 cycles, writes the fault PC. */
 word(boundary,second);  /* Register/branch/NOP: clears valid, preserves raw PC. */
 word(boundary+2,0x4afc); /* Unsupported next operation returns to the core. */
 if(second==0x51c9){word(boundary+2,0x0002);word(boundary+4,0x4afc);cpu.d_regs[1].w=0;}
 Snapshot before,expected;before.processor=cpu;board_snapshot(&before.device);
 unsigned reference_calls=complete(0);expected.processor=cpu;board_snapshot(&expected.device);
 actual_count=access_count;memcpy(actual_accesses,accesses,actual_count*sizeof(Access));
 restore(&before);access_count=0;unsigned candidate_calls=complete(1);
 BoardState actual;board_snapshot(&actual);
 ++batch_cases;batch_reference_calls+=reference_calls;batch_candidate_calls+=candidate_calls;
 if(candidate_calls<reference_calls)++batch_saved;
 int cpu_diff=memcmp(&cpu,&expected.processor,sizeof cpu),board_diff=memcmp(&actual,&expected.device,sizeof actual);
 int trace_diff=access_count!=actual_count||memcmp(accesses,actual_accesses,access_count*sizeof(Access));
 if(cpu_diff||board_diff||trace_diff){
  if(batch_failures<8)fprintf(stderr,"FAIL pc=%06x second=%04x ccr=%02x budget=%d valid=%u cpu=%d board=%d trace=%d fault_pc=%08x expected=%08x fault_valid=%d/%d ppc=%06x/%06x calls=%u/%u\n",boundary,second,ccr,budget,valid,cpu_diff,board_diff,trace_diff,cpu.fault_pc,expected.processor.fault_pc,cpu.fault_pc_valid,expected.processor.fault_pc_valid,cpu.ppc,expected.processor.ppc,candidate_calls,reference_calls);
  ++batch_failures;
 }
}
static void priority_case(unsigned boundary){
 initialize(0x4e71,0,12);cpu.pc=boundary-2;cpu.ppc=boundary-4;
 word(boundary-2,0x3080);word(boundary,0x7201);word(boundary+2,0x4afc);
 Snapshot before,expected;before.processor=cpu;board_snapshot(&before.device);
 int reference=er09_run(cpu.pc);expected.processor=cpu;board_snapshot(&expected.device);
 restore(&before);access_count=0;int actual_result=candidate_run(cpu.pc);
 BoardState actual;board_snapshot(&actual);++priority_cases;
 if(reference!=1||actual_result!=1||cpu.pc!=boundary||memcmp(&cpu,&expected.processor,sizeof cpu)||memcmp(&actual,&expected.device,sizeof actual)){
  ++priority_failures;fprintf(stderr,"FAIL public overlay priority pc=%06x actual_pc=%06x expected_pc=%06x\n",boundary,cpu.pc,expected.processor.pc);
 }
}
int main(int argc,char **argv){
 if(argc==2 && !strcmp(argv[1],"missing-sync"))selected_run=missing_sync_run;
 else if(argc==2 && !strcmp(argv[1],"missing-collision"))selected_run=missing_collision_run;
 else if(argc!=1)return 2;
 const int budgets[]={0,1,7,8,9,12,13,32};
 const unsigned second[]={0x7201,0x4e71,0xd240,0x6002,0x51c9};
 for(unsigned ccr=0;ccr<32;++ccr)for(unsigned valid=0;valid<2;++valid)
  for(unsigned b=0;b<sizeof budgets/sizeof *budgets;++b)
   for(unsigned s=0;s<sizeof second/sizeof *second;++s)batch_case(0x9b40,ccr,budgets[b],valid,second[s]);
 unsigned removed_heads=0;
 for(unsigned pc=2;pc<0x68400u;pc+=2)if(er_legacy_candidate(pc)&&!er_exact_test_candidate(pc)){
  ++removed_heads;batch_case(pc,0x15,12,0,0x7201);batch_case(pc,0x0a,12,1,0x7201);
 }
 for(unsigned pc=0xdb0;pc<=0xdbc;pc+=2)priority_case(pc);
 printf("{\"passed\":%s,\"cases\":%u,\"failures\":%u,\"removed_false_positive_pcs_tested\":%u,\"cases_with_fewer_batch_calls\":%u,\"original_batch_calls\":%u,\"candidate_batch_calls\":%u,\"priority_cases\":%u,\"priority_failures\":%u,\"full_cpu_raw_latches_compared\":true,\"board_devices_dirty_raster_compared\":true,\"ordered_operand_accesses_compared\":true}\n",(batch_failures||priority_failures)?"false":"true",batch_cases,batch_failures,removed_heads,batch_saved,batch_reference_calls,batch_candidate_calls,priority_cases,priority_failures);
 return batch_failures||priority_failures?1:0;
}
