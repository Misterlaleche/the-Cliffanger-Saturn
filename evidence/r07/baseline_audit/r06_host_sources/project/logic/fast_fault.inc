/* Reconstruct the preserved core's successful-instruction
 * fault-PC latch once at an execution boundary. The caller must supply the PC
 * and opcode of an instruction already admitted and completed by er09.
 *
 * A valid latch can survive until an interrupt stack access faults: interrupt
 * processing precedes the next instruction's fault_pc_valid reset in the core.
 * The invalid latch's raw PC is deliberately left untouched. No operand, ROM,
 * register, bus or CCR read is required; only opcode/extension lengths matter.
 */
static __attribute__((noinline,optimize("Os"))) void er09_sync_fault(unsigned pc,unsigned op)
{
 unsigned family=op>>12,mode=(op>>3)&7u,reg=op&7u;
 unsigned fault=pc+2,sizecode=(op>>6)&3u;
 unsigned is_long=sizecode==2;
 cpu.fault_pc_valid=false;

 if(family>=1&&family<=3){
  unsigned dmode=(op>>6)&7u;
  is_long=family==2;
  if(dmode>=2){
   /* Every memory MOVE destination replaces the source/EA latch with the
    * prefetch position after source extensions plus one additional word. */
   if(mode==5||mode==6)fault+=2;
   else if(mode==7)fault+=(reg==1||(reg==4&&is_long))?4:2;
   fault+=2;
   if(dmode==7&&((op>>9)&7u)==1&&mode<=1)fault+=2;
   goto valid;
  }
 }else{
  /* Branches, MOVEQ and register shifts never call an EA helper. NOP/RTS
   * are the only successfully admitted opcodes in the 0x4e7x group. */
  if(family==6||family==7||(op&0xfff0u)==0x4e70u)return;
  if(family==14){if(sizecode!=3)return;is_long=0;}
  else if(family>=8&&(op&0x1c0u)==0x1c0u)is_long=1;
  if(family==0){
   if((op&0x100u)||(op&0xf00u)==0x800u){
    /* Every bit-memory operand is byte sized; static bit numbers consume
     * an extension before EA resolution. */
    is_long=0;
    if(!(op&0x100u))fault+=2;
   }else fault+=is_long?4:2;
  }
 }

 /* Dn, An and immediate operands do not assign a fault PC. All admitted
  * remaining families use one EA at the position determined above. */
 if(mode<2||(mode==7&&reg>3))return;
 if(mode==4&&!is_long)fault+=2;
 if(mode==7&&reg<=1)fault+=2+(reg<<1);
valid:
 cpu.fault_pc=fault;
 cpu.fault_pc_valid=true;
}
