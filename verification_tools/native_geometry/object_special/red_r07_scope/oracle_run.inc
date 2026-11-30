static __attribute__((noinline,optimize("Os"))) int special_candidate_run(unsigned pc)
{
 if(!er09_ready(pc))return 0;
 int progressed=0;
 do{
#ifdef ER_HAVE_NATIVE_OBJECTS
  /* These complete object bodies are reached inside a generic batch. Keep
   * the original boundary/fault tail and private publication contract. */
  if(pc-0x60510u<0x882u && er_scale_resident_enabled() &&
     er_native_objects(pc))goto retired;
#endif
  unsigned op=ER09_FETCH16(pc),pending;
execute:;
  int result=er09_instruction(pc,op,&pending);
  if(result!=1){
   if(!result)break;
   progressed=1;pc=cpu.pc;
   if(result==ER11_PREFIX_REJECT)break;
   op=pending;goto execute;
  }
#ifdef ER_HAVE_NATIVE_OBJECTS
retired:
#endif
  progressed=1;pc=cpu.pc;
  /* Preserve every original execution boundary. Exact legacy bits keep
   * translated first refusal; a nonzero byte is proved equivalent to the
   * old conservative 16-byte bucket. At its false positives, preserve the
   * fault latch update but continue without public dispatcher re-entry.
   * This admitted set changes only CCR, registers and ordinary Work RAM. */
  if(cpu.cycles_remaining<=0||(pc&1u)||pc>0xffff6u)break;
  unsigned legacy=pc<0x68400u?er_legacy_buckets_exact[pc>>4]:0;
  if((legacy&er_legacy_masks[(pc>>1)&7u])||
     ((pc>=0x68ff2u&&pc<0x69370u)&&
      (pc<0x6904eu||(pc>=0x69298u&&pc<0x692c8u)||
       (pc>=0x692d4u&&pc<0x69304u)||pc>=0x69310u))||
     (pc>=0xb920u&&pc<0xb94eu)||
     (pc==0x4d66u&&cpu.ppc==0x4d70u)||(pc==0xb1c4u&&cpu.ppc==0xb1ccu))break;
  if(legacy){
   /* The final collision bucket also belongs to the earlier public R06
    * overlay door. Preserve its literal first refusal on all seven PCs. */
   if(pc-0xdb0u<=0xcu)break;
   er09_sync_fault(cpu.ppc,cpu.ir);
  }
 }while(1);
 if(progressed)er09_sync_fault(cpu.ppc,cpu.ir);
 return progressed;
}
