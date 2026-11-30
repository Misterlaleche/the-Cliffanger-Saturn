/* Additive, profiled phase-2 blocks for World version 3.
 * The accepted 22B translation remains unchanged and has first refusal.
 * These blocks retain the interpreter's guest cycle charges and may stop
 * after any original instruction. Out-of-contract inputs return a miss
 * before observing or changing guest memory.
 */
#ifndef ER17_PHASE2_CPU_INCLUDED
#define ER17_PHASE2_CPU_INCLUDED
#ifndef ER17_R1
#define ER17_R1 fr1
#endif
#ifndef ER17_R2
#define ER17_R2 fr2
#endif
#ifndef ER17_R4
#define ER17_R4 fr4
#endif
#ifndef ER17_W1
#define ER17_W1 fw1
#endif
#ifndef ER17_W2
#define ER17_W2 fw2
#endif
#ifndef ER17_W4
#define ER17_W4 fw4
#endif

static __attribute__((always_inline)) inline int er17_work_span(u32 address,unsigned last_byte)
{
 unsigned offset=(address&0xffffffu)-0x194000u;
 return !(offset&1u)&&offset<=0x3fffu-last_byte;
}

/* Publish the same architectural instruction boundary as m68k_step. */
#define ER17_FINISH(next,previous,opcode,charge) do { \
 cpu.pc=(next);cpu.ppc=(previous);cpu.ir=(opcode);cpu.sr=sr; \
 cpu.cycles_remaining-=(charge); \
 if(cpu.cycles_remaining<=0)return 1; \
} while(0)

static __attribute__((noinline,optimize("Os"))) int er17_actor_motion(unsigned pc)
{
 unsigned base=pc>=0x692d4u?0x692d4u:0x69298u;
 unsigned velocity=base==0x69298u?0x18u:0x20u;
 unsigned a5=A(5),a6=A(6),sr=cpu.sr;
 if(!er17_work_span(a5,0x27u)||!er17_work_span(a6,0x1e5bu))return 0;
 switch(pc-base){
 case 0:goto camera_word;
 case 4:goto subtract_word;
 case 8:goto camera_long;
 case 12:goto subtract_camera;
 case 16:goto velocity_x;
 case 20:goto velocity_y;
 case 24:goto subtract_x;
 case 28:goto subtract_y;
 case 32:goto mask_x;
 case 40:goto mask_y;
 default:return 0;
 }
camera_word:{
 u32 value=ER17_R2(a6+0x1e2au);cpu.d_regs[0].w=(u16)value;sr=fnz2(sr,value);
 ER17_FINISH(base+4,base,0x302e,12);
 }
subtract_word:{
 u32 source=(u16)D(0),value=ER17_R2(a5+4),result=(u16)(value-source);
 ER17_W2(a5+4,result);sr=fsub2(sr,value,source,result);
 ER17_FINISH(base+8,base+4,0x916d,16);
 }
camera_long:{
 u32 value=ER17_R4(a6+0x1e58u);D(0)=value;sr=fnz4(sr,value);
 ER17_FINISH(base+12,base+8,0x202e,16);
 }
subtract_camera:{
 u32 source=D(0),value=ER17_R4(a5+4),result=value-source;
 ER17_W4(a5+4,result);sr=fsub4(sr,value,source,result);
 ER17_FINISH(base+16,base+12,0x91ad,24);
 }
velocity_x:{
 u32 value=ER17_R4(a5+velocity);D(0)=value;sr=fnz4(sr,value);
 ER17_FINISH(base+20,base+16,0x202d,16);
 }
velocity_y:{
 u32 value=ER17_R4(a5+velocity+4);D(1)=value;sr=fnz4(sr,value);
 ER17_FINISH(base+24,base+20,0x222d,16);
 }
subtract_x:{
 u32 source=D(0),value=ER17_R4(a5+4),result=value-source;
 ER17_W4(a5+4,result);sr=fsub4(sr,value,source,result);
 ER17_FINISH(base+28,base+24,0x91ad,24);
 }
subtract_y:{
 u32 source=D(1),value=ER17_R4(a5+8),result=value-source;
 ER17_W4(a5+8,result);sr=fsub4(sr,value,source,result);
 ER17_FINISH(base+32,base+28,0x93ad,24);
 }
mask_x:{
 u32 value=ER17_R4(a5+4)&0x03ffffffu;ER17_W4(a5+4,value);sr=fnz4(sr,value);
 ER17_FINISH(base+40,base+32,0x02ad,32);
 }
mask_y:{
 u32 value=ER17_R4(a5+8)&0x01ffffffu;ER17_W4(a5+8,value);sr=fnz4(sr,value);
 ER17_FINISH(base+48,base+40,0x02ad,32);
 }
 return 1;
}

/* Animation selection. Register indices can select only immutable ROM here;
 * unusual pointers leave the original instruction for the interpreter. RTS
 * remains in the core, retaining its stack/fault handling unchanged. */
static __attribute__((noinline,optimize("Os"))) int er17_select_sprite(unsigned pc)
{
 unsigned a5=A(5),a6=A(6),sr=cpu.sr;
 int initial_budget=cpu.cycles_remaining;
 if(!er17_work_span(a5,0x17u)||!er17_work_span(a6,0x1e61u))return 0;
 switch(pc){
 case 0x68ff2:goto p68ff2;
 case 0x68ff4:goto p68ff4;
 case 0x68ff8:goto p68ff8;
 case 0x68ffa:goto p68ffa;
 case 0x68ffe:goto p68ffe;
 case 0x69004:goto p69004;
 case 0x69006:goto p69006;
 case 0x6900a:goto p6900a;
 case 0x6900e:goto p6900e;
 case 0x69010:goto p69010;
 case 0x69014:goto p69014;
 case 0x69018:goto p69018;
 case 0x6901a:goto p6901a;
 case 0x6901e:goto p6901e;
 case 0x69020:goto p69020;
 case 0x69024:goto p69024;
 case 0x69026:goto p69026;
 case 0x6902a:goto p6902a;
 case 0x6902e:goto p6902e;
 case 0x69030:goto p69030;
 case 0x69032:goto p69032;
 case 0x69034:goto p69034;
 case 0x69038:goto p69038;
 case 0x6903a:goto p6903a;
 case 0x6903e:goto p6903e;
 case 0x69040:goto p69040;
 case 0x69042:goto p69042;
 case 0x69048:goto p69048;
 case 0x6904a:goto p6904a;
 default:return 0;
 }
p68ff2:
 D(0)=0;sr=fnz4(sr,0);ER17_FINISH(0x68ff4,0x68ff2,0x7000,4);
p68ff4:{
 u32 value=ER17_R1(a5+0x17u);D(0)=(D(0)&0xffffff00u)|value;sr=fnz1(sr,value);
 ER17_FINISH(0x68ff8,0x68ff4,0x102d,12);
 }
p68ff8:
 if(!(sr&4u)){ER17_FINISH(0x69004,0x68ff8,0x660a,10);goto p69004;}
 ER17_FINISH(0x68ffa,0x68ff8,0x660a,8);
p68ffa:{
 u32 value=(u8)D(7);ER17_W1(a5+0x11u,value);sr=fnz1(sr,value);
 ER17_FINISH(0x68ffe,0x68ffa,0x1b47,12);
 }
p68ffe:{
 u32 value=D(7);ER17_W4(a5+0xcu,value);sr=fnz4(sr,value);
 ER17_FINISH(0x69002,0x68ffe,0x2b47,16);return 1;
 }
p69004:
 D(4)=0;sr=fnz4(sr,0);ER17_FINISH(0x69006,0x69004,0x7800,4);
p69006:{
 u32 value=ER17_R1(a5+0x16u);D(4)=(D(4)&0xffffff00u)|value;sr=fnz1(sr,value);
 ER17_FINISH(0x6900a,0x69006,0x182d,12);
 }
p6900a:
 A(0)=0x69050;ER17_FINISH(0x6900e,0x6900a,0x41fa,8);
p6900e:
 ER17_FINISH(0x69010,0x6900e,0x4e71,4);
p69010:{
 u32 address=(A(0)+(s32)(s16)D(0))&0xffffffu;
 if((address&1u)||address>0xffffcu)return initial_budget!=cpu.cycles_remaining;
 A(0)=ER17_R4(address);ER17_FINISH(0x69014,0x69010,0x2070,18);
 }
p69014:{
 u32 value=ER17_R1(a5+0x15u);sr=fnz1(sr,value);
 ER17_FINISH(0x69018,0x69014,0x4a2d,12);
 }
p69018:
 if(sr&4u){ER17_FINISH(0x6902a,0x69018,0x6710,10);goto p6902a;}
 ER17_FINISH(0x6901a,0x69018,0x6710,8);
p6901a:{
 u32 value=(u8)D(0),result=(u8)(value-0x10u);sr=fcmp1(sr,value,0x10u,result);
 ER17_FINISH(0x6901e,0x6901a,0x0c00,8);
 }
p6901e:
 if(sr&4u){ER17_FINISH(0x68ffa,0x6901e,0x67da,10);goto p68ffa;}
 ER17_FINISH(0x69020,0x6901e,0x67da,8);
p69020:{
 u32 value=(u16)D(4),result=(u16)(value-4u);sr=fcmp2(sr,value,4,result);
 ER17_FINISH(0x69024,0x69020,0x0c44,8);
 }
p69024:
 if(!(sr&4u)){ER17_FINISH(0x6902a,0x69024,0x6604,10);goto p6902a;}
 ER17_FINISH(0x69026,0x69024,0x6604,8);
p69026:{
 u32 value=(u16)D(4),result=(u16)(value+0x1cu);cpu.d_regs[4].w=result;sr=fadd2(sr,value,0x1c,result);
 ER17_FINISH(0x6902a,0x69026,0x0644,8);
 }
p6902a:{
 u32 value=(u8)D(0),result=(u8)(value-4u);sr=fcmp1(sr,value,4,result);
 ER17_FINISH(0x6902e,0x6902a,0x0c00,8);
 }
p6902e:
 if(!(sr&4u)){ER17_FINISH(0x69042,0x6902e,0x6612,10);goto p69042;}
 ER17_FINISH(0x69030,0x6902e,0x6612,8);
p69030:{
 u32 value=(u16)D(4),result=(u16)(value<<3);cpu.d_regs[4].w=result;
 sr=(fnz2(sr,result)&~16u)|(((value>>13)&1u)*17u);
 ER17_FINISH(0x69032,0x69030,0xe74c,12);
 }
p69032:
 D(2)=0;sr=fnz4(sr,0);ER17_FINISH(0x69034,0x69032,0x7400,4);
p69034:{
 u32 value=ER17_R1(a6+0x1e61u);D(2)=(D(2)&0xffffff00u)|value;sr=fnz1(sr,value);
 ER17_FINISH(0x69038,0x69034,0x142e,12);
 }
p69038:{
 u32 value=(u8)D(2),result=(u8)(value-1u);D(2)=(D(2)&0xffffff00u)|result;sr=fsub1(sr,value,1,result);
 ER17_FINISH(0x6903a,0x69038,0x5302,4);
 }
p6903a:{
 u32 value=(u8)D(2)&7u;D(2)=(D(2)&0xffffff00u)|value;sr=fnz1(sr,value);
 ER17_FINISH(0x6903e,0x6903a,0x0202,8);
 }
p6903e:{
 u32 value=(u16)D(2),result=(u16)(value<<2);cpu.d_regs[2].w=result;
 sr=(fnz2(sr,result)&~16u)|(((value>>14)&1u)*17u);
 ER17_FINISH(0x69040,0x6903e,0xe54a,10);
 }
p69040:{
 u32 value=(u16)D(4),source=(u16)D(2),result=(u16)(value+source);
 cpu.d_regs[4].w=result;sr=fadd2(sr,value,source,result);
 ER17_FINISH(0x69042,0x69040,0xd842,4);
 }
p69042:{
 u32 address=(A(0)+(s32)(s16)D(4))&0xffffffu;
 if((address&1u)||address>0xffffcu)return initial_budget!=cpu.cycles_remaining;
 u32 value=ER17_R4(address);ER17_W4(a5+0xcu,value);sr=fnz4(sr,value);
 ER17_FINISH(0x69048,0x69042,0x2b70,30);
 }
p69048:
 if(!(sr&4u)){ER17_FINISH(0x6904e,0x69048,0x6604,10);return 1;}
 ER17_FINISH(0x6904a,0x69048,0x6604,8);
p6904a:{
 u32 value=(u8)D(7);ER17_W1(a5+0x11u,value);sr=fnz1(sr,value);
 ER17_FINISH(0x6904e,0x6904a,0x1b47,12);return 1;
 }
}

/* Actor position/status checks. Bit operations preserve every flag except Z,
 * which describes the old bit. The second entry writes a complete status byte.
 * All six RTS boundaries remain in the interpreter. */
static __attribute__((noinline,optimize("Os"))) int er17_actor_position(unsigned pc)
{
 unsigned a5=A(5),sr=cpu.sr;
 if(!er17_work_span(a5,0x15u))return 0;
 switch(pc){
 case 0x69310:goto p69310;
 case 0x69314:goto p69314;
 case 0x69318:goto p69318;
 case 0x6931c:goto p6931c;
 case 0x69320:goto p69320;
 case 0x69324:goto p69324;
 case 0x69326:goto p69326;
 case 0x6932a:goto p6932a;
 case 0x6932c:goto p6932c;
 case 0x69332:goto p69332;
 case 0x69336:goto p69336;
 case 0x69338:goto p69338;
 case 0x6933e:goto p6933e;
 case 0x69342:goto p69342;
 case 0x69344:goto p69344;
 case 0x6934a:goto p6934a;
 case 0x69350:goto p69350;
 case 0x69354:goto p69354;
 case 0x69358:goto p69358;
 case 0x6935a:goto p6935a;
 case 0x6935e:goto p6935e;
 case 0x69360:goto p69360;
 case 0x69366:goto p69366;
 case 0x6936a:goto p6936a;
 case 0x6936c:goto p6936c;
 default:return 0;
 }
p69310:{
 u32 value=ER17_R1(a5+0x14u);sr=fnz1(sr,value);
 ER17_FINISH(0x69314,0x69310,0x4a2d,12);
 }
p69314:
 if(sr&4u){ER17_FINISH(0x69318,0x69314,0x6702,10);goto p69318;}
 ER17_FINISH(0x69316,0x69314,0x6702,8);return 1;
p69318:{
 u32 value=ER17_R1(a5+0x11u),bit=1u<<(D(7)&7u);
 ER17_W1(a5+0x11u,value|bit);sr=(sr&~4u)|((value&bit)?0u:4u);
 ER17_FINISH(0x6931c,0x69318,0x0fed,16);
 }
p6931c:{
 u32 value=ER17_R2(a5+4);cpu.d_regs[1].w=(u16)value;sr=fnz2(sr,value);
 ER17_FINISH(0x69320,0x6931c,0x322d,12);
 }
p69320:{
 u32 value=ER17_R1(a5+0x15u);sr=fnz1(sr,value);
 ER17_FINISH(0x69324,0x69320,0x4a2d,12);
 }
p69324:
 if(!(sr&4u)){ER17_FINISH(0x69332,0x69324,0x660c,10);goto p69332;}
 ER17_FINISH(0x69326,0x69324,0x660c,8);
p69326:{
 u32 value=(u16)D(1),result=(u16)(value-0x120u);sr=fcmp2(sr,value,0x120u,result);
 ER17_FINISH(0x6932a,0x69326,0x0c41,8);
 }
p6932a:
 if(sr&1u){ER17_FINISH(0x69330,0x6932a,0x6504,10);return 1;}
 ER17_FINISH(0x6932c,0x6932a,0x6504,8);
p6932c:{
 u32 value=ER17_R1(a5+0x11u),bit=1u<<(D(7)&7u);
 ER17_W1(a5+0x11u,value&~bit);sr=(sr&~4u)|((value&bit)?0u:4u);
 ER17_FINISH(0x69330,0x6932c,0x0fad,16);return 1;
 }
p69332:{
 u32 value=(u16)D(1),result=(u16)(value-0x100u);sr=fcmp2(sr,value,0x100u,result);
 ER17_FINISH(0x69336,0x69332,0x0c41,8);
 }
p69336:
 if(sr&1u){ER17_FINISH(0x6933c,0x69336,0x6504,10);return 1;}
 ER17_FINISH(0x69338,0x69336,0x6504,8);
p69338:{
 u32 value=ER17_R1(a5+0x11u),bit=1u<<(D(7)&7u);
 ER17_W1(a5+0x11u,value&~bit);sr=(sr&~4u)|((value&bit)?0u:4u);
 ER17_FINISH(0x6933c,0x69338,0x0fad,16);return 1;
 }
p6933e:{
 u32 value=ER17_R1(a5+0x14u);sr=fnz1(sr,value);
 ER17_FINISH(0x69342,0x6933e,0x4a2d,12);
 }
p69342:
 if(sr&4u){ER17_FINISH(0x6934a,0x69342,0x6706,10);goto p6934a;}
 ER17_FINISH(0x69344,0x69342,0x6706,8);
p69344:{
 u32 value=(u8)D(7);ER17_W1(a5+0x11u,value);sr=fnz1(sr,value);
 ER17_FINISH(0x69348,0x69344,0x1b47,12);return 1;
 }
p6934a:
 ER17_W1(a5+0x11u,2);sr=fnz1(sr,2);
 ER17_FINISH(0x69350,0x6934a,0x1b7c,16);
p69350:{
 u32 value=ER17_R2(a5+4);cpu.d_regs[1].w=(u16)value;sr=fnz2(sr,value);
 ER17_FINISH(0x69354,0x69350,0x322d,12);
 }
p69354:{
 u32 value=ER17_R1(a5+0x15u);sr=fnz1(sr,value);
 ER17_FINISH(0x69358,0x69354,0x4a2d,12);
 }
p69358:
 if(!(sr&4u)){ER17_FINISH(0x69366,0x69358,0x660c,10);goto p69366;}
 ER17_FINISH(0x6935a,0x69358,0x660c,8);
p6935a:{
 u32 value=(u16)D(1),result=(u16)(value-0x120u);sr=fcmp2(sr,value,0x120u,result);
 ER17_FINISH(0x6935e,0x6935a,0x0c41,8);
 }
p6935e:
 if(sr&1u){ER17_FINISH(0x69364,0x6935e,0x6504,10);return 1;}
 ER17_FINISH(0x69360,0x6935e,0x6504,8);
p69360:{
 u32 value=(u8)D(7);ER17_W1(a5+0x11u,value);sr=fnz1(sr,value);
 ER17_FINISH(0x69364,0x69360,0x1b47,12);return 1;
 }
p69366:{
 u32 value=(u16)D(1),result=(u16)(value-0x100u);sr=fcmp2(sr,value,0x100u,result);
 ER17_FINISH(0x6936a,0x69366,0x0c41,8);
 }
p6936a:
 if(sr&1u){ER17_FINISH(0x69370,0x6936a,0x6504,10);return 1;}
 ER17_FINISH(0x6936c,0x6936a,0x6504,8);
p6936c:{
 u32 value=(u8)D(7);ER17_W1(a5+0x11u,value);sr=fnz1(sr,value);
 ER17_FINISH(0x69370,0x6936c,0x1b47,12);return 1;
 }
}

static int phase2_translated(unsigned pc);
static int rp_impl_phase2_translated(unsigned pc)
{
 if(pc<0x68ff2u||pc>=0x69370u)return 0;
 if(cpu.cycles_remaining<=0||cpu.stopped||cpu.nmi_pending||(cpu.sr&0x8000u)||
    cpu.irq_level>(int)((cpu.sr>>8)&7)||cpu.wait_bus||cpu.fc_cb||
    cpu.instr_hook_cb||cpu.pc_changed_cb)return 0;
 if((pc>=0x69298u&&pc<0x692c8u)||(pc>=0x692d4u&&pc<0x69304u))
  return er17_actor_motion(pc);
 if(pc>=0x68ff2u&&pc<0x6904eu)return er17_select_sprite(pc);
 if(pc>=0x69310u&&pc<0x69370u)return er17_actor_position(pc);
 return 0;
}
static int phase2_translated(unsigned pc)
{
 unsigned token=rp_enter(RP_PHASE2,pc,cpu.cycles_remaining);
 int result=rp_impl_phase2_translated(pc);
 
 rp_leave(token,cpu.cycles_remaining,result,cpu.pc);return result;
}

#undef ER17_FINISH
#endif
