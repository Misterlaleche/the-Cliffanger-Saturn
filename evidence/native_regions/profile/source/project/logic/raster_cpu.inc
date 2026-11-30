/* Original B920 raster interrupt, through the final MOVEM. RTE remains in
 * the preserved core. Every device access uses the real board bus, in the
 * original order, and every instruction retains its budget boundary.
 */
#ifndef ER09_RASTER_CPU_INCLUDED
#define ER09_RASTER_CPU_INCLUDED
#ifndef ER09_RASTER_R2
#define ER09_RASTER_R2 fr2
#endif
#ifndef ER09_RASTER_R4
#define ER09_RASTER_R4 fr4
#endif
#ifndef ER09_RASTER_W2
#define ER09_RASTER_W2 fw2
#endif

static inline int er09_raster_control(unsigned address)
{
 address&=0xffffffu;
 return !(address&1u)&&((address&~15u)==0x140000u||(address&~15u)==0x150000u);
}

#define ER09_RASTER_FINISH(next,previous,opcode,charge,fault) do { \
 cpu.pc=(next);cpu.ppc=(previous);cpu.ir=(opcode);cpu.sr=sr; \
 cpu.fault_pc=(fault);cpu.fault_pc_valid=true; \
 cpu.cycles_remaining-=(charge);progressed=1; \
 if(cpu.cycles_remaining<=0)return 1; \
} while(0)

static __attribute__((noinline,optimize("Os"))) int er09_raster(unsigned pc);
static __attribute__((noinline,optimize("Os"))) int rp_impl_er09_raster(unsigned pc)
{
 if(pc<0xb920u||pc>=0xb94eu||!er09_ready(pc))return 0;
 unsigned sr=cpu.sr;int progressed=0;
 switch(pc){
 case 0xb920:goto push;
 case 0xb924:goto destination;
 case 0xb928:goto index_word;
 case 0xb92c:goto table_address;
 case 0xb930:goto first_scroll;
 case 0xb934:goto second_scroll;
 case 0xb938:goto next_line;
 case 0xb940:goto advance_index;
 case 0xb944:goto acknowledge;
 case 0xb94a:goto pop;
 default:return 0;
 }
push:{
 unsigned stack=A(7);
 if(!er17_work_span(stack-12u,11u))return progressed;
 /* MOVEM predecrement emits A1, A0, D0, low word first. Its stack
  * register commits after all transfers, including aliased RAM. */
 ER09_RASTER_W2(stack-2,A(1));ER09_RASTER_W2(stack-4,A(1)>>16);
 ER09_RASTER_W2(stack-6,A(0));ER09_RASTER_W2(stack-8,A(0)>>16);
 ER09_RASTER_W2(stack-10,D(0));ER09_RASTER_W2(stack-12,D(0)>>16);
 A(7)=stack-12;
 ER09_RASTER_FINISH(0xb924,0xb920,0x48e7,32,0xb926);
 }
destination:{
 unsigned address=A(6)+0x200u;
 if(!er17_work_span(address,3u))return progressed;
 A(1)=ER09_RASTER_R4(address);
 ER09_RASTER_FINISH(0xb928,0xb924,0x226e,16,0xb926);
 }
index_word:{
 unsigned address=A(6)+0x204u;
 if(!er17_work_span(address,1u))return progressed;
 unsigned value=ER09_RASTER_R2(address);cpu.d_regs[0].w=value;sr=fnz2(sr,value);
 ER09_RASTER_FINISH(0xb92c,0xb928,0x302e,12,0xb92a);
 }
table_address:
 A(0)=A(6)+0x206u;
 ER09_RASTER_FINISH(0xb930,0xb92c,0x41ee,8,0xb92e);
first_scroll:{
 unsigned address=A(0)+(s32)(s16)D(0),target=A(1);
 if(!er17_work_span(address,1u)||!er09_raster_control(target))return progressed;
 unsigned value=ER09_RASTER_R2(address);sr=fnz2(sr,value);
 ER09_RASTER_W2(target,value);A(1)=target+2;
 ER09_RASTER_FINISH(0xb934,0xb930,0x32f0,18,0xb936);
 }
second_scroll:{
 unsigned address=A(0)+(s32)(s16)D(0)+2u,target=A(1);
 if(!er17_work_span(address,1u)||!er09_raster_control(target))return progressed;
 unsigned value=ER09_RASTER_R2(address);sr=fnz2(sr,value);
 ER09_RASTER_W2(target,value);A(1)=target+2;
 ER09_RASTER_FINISH(0xb938,0xb934,0x32f0,18,0xb93a);
 }
next_line:{
 unsigned address=A(0)+(s32)(s16)D(0)+10u;
 if(!er17_work_span(address,1u))return progressed;
 unsigned value=ER09_RASTER_R2(address);sr=fnz2(sr,value);
 ER09_RASTER_W2(0x1a4002u,value);
 ER09_RASTER_FINISH(0xb940,0xb938,0x33f0,26,0xb93e);
 }
advance_index:{
 unsigned address=A(6)+0x204u;
 if(!er17_work_span(address,1u))return progressed;
 unsigned value=ER09_RASTER_R2(address),result=(u16)(value+6u);
 ER09_RASTER_W2(address,result);sr=fadd2(sr,value,6u,result);
 ER09_RASTER_FINISH(0xb944,0xb940,0x5c6e,16,0xb942);
 }
acknowledge:{
 /* Reading the acknowledgement clears the raster IRQ and recomputes
  * the CPU IRQ level. A remaining vertical IRQ may require core entry. */
 unsigned value=ER09_RASTER_R2(0x1a4004u);cpu.d_regs[0].w=value;sr=fnz2(sr,value);
 ER09_RASTER_FINISH(0xb94a,0xb944,0x3039,16,0xb94a);
 if(!er09_ready(cpu.pc))return 1;
 }
pop:{
 unsigned stack=A(7);
 if(!er17_work_span(stack,11u))return progressed;
 D(0)=ER09_RASTER_R4(stack);A(0)=ER09_RASTER_R4(stack+4);A(1)=ER09_RASTER_R4(stack+8);
 A(7)=stack+12;
 ER09_RASTER_FINISH(0xb94e,0xb94a,0x4cdf,36,0xb950);
 }
 return 1;
}
static __attribute__((noinline,optimize("Os"))) int er09_raster(unsigned pc)
{
 unsigned token=rp_enter(RP_RASTER,pc,cpu.cycles_remaining);
 int result=rp_impl_er09_raster(pc);
 
 rp_leave(token,cpu.cycles_remaining,result,cpu.pc);return result;
}
#undef ER09_RASTER_FINISH
#endif
