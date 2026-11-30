/* World-v3 geometry: two preparations and six complete shared probes.
 * The bounded caller owns er09_ready(), private er_scale_resident_enabled(),
 * compile-time enable/disable and the unchanged legacy/fault tail.
 * No persistent guest/ROM pointer, no restrict, no reordered guest access.
 * DATA kind: read byte=1, read word=2, write byte=0x101, write word=0x102.
 */
#ifndef ER_NATIVE_GEOMETRY_INCLUDED
#define ER_NATIVE_GEOMETRY_INCLUDED
#ifndef ER_NATIVE_GEOMETRY_GROUP
#define ER_NATIVE_GEOMETRY_GROUP(id) ((void)0)
#endif
#ifndef ER_NATIVE_GEOMETRY_DATA
#define ER_NATIVE_GEOMETRY_DATA(kind,address,value) ((void)0)
#endif
static __attribute__((always_inline)) inline int eng_ram(unsigned a,unsigned n)
{return !(a&1u)&&a-0x194000u<=0x4000u-n;}
static __attribute__((always_inline)) inline int eng_read(unsigned a,unsigned n)
{return (n==1u||!(a&1u))&&(a<=0x100000u-n||(a>=0x194000u&&a<=0x198000u-n));}
static __attribute__((always_inline)) inline unsigned eng_r2(unsigned a)
{
 unsigned v=a<0x100000u?fr2(a):board.ram[(a-0x194000u)>>1];
 ER_NATIVE_GEOMETRY_DATA(2,a,v);return v;
}
static __attribute__((always_inline)) inline unsigned eng_r4(unsigned a)
{unsigned hi=eng_r2(a);return (hi<<16)|eng_r2(a+2);}
static __attribute__((always_inline)) inline unsigned eng_r1(unsigned a)
{
 unsigned v;if(a<0x100000u)v=fr1(a);
 else{v=board.ram[(a-0x194000u)>>1];v=(a&1u)?v&255u:v>>8;}
 ER_NATIVE_GEOMETRY_DATA(1,a,v);return v;
}
static __attribute__((always_inline)) inline unsigned eng_ar2(u16 *words,unsigned actor,unsigned o)
{unsigned v=words[o>>1];(void)actor;ER_NATIVE_GEOMETRY_DATA(2,actor+o,v);return v;}
static __attribute__((always_inline)) inline unsigned eng_ar1(u16 *words,unsigned actor,unsigned o)
{unsigned v=words[o>>1];v=(o&1u)?v&255u:v>>8;(void)actor;ER_NATIVE_GEOMETRY_DATA(1,actor+o,v);return v;}
static __attribute__((always_inline)) inline void eng_aw2(u16 *words,unsigned actor,unsigned o,unsigned v)
{(void)actor;ER_NATIVE_GEOMETRY_DATA(0x102,actor+o,(u16)v);words[o>>1]=(u16)v;}
static __attribute__((always_inline)) inline void eng_aw1(u16 *words,unsigned actor,unsigned o,unsigned v)
{
 unsigned i=o>>1,w=words[i];(void)actor;ER_NATIVE_GEOMETRY_DATA(0x101,actor+o,v&255u);
 words[i]=(o&1u)?(w&0xff00u)|(v&255u):(w&255u)|((v&255u)<<8);
}
static __attribute__((always_inline)) inline void eng_aw4(u16 *words,unsigned actor,unsigned o,unsigned v)
{eng_aw2(words,actor,o,v>>16);eng_aw2(words,actor,o+2,v);}
static __attribute__((always_inline)) inline unsigned eng_peek4(unsigned a)
{const u16 *p=board.ram+((a-0x194000u)>>1);return ((unsigned)p[0]<<16)|p[1];}
typedef struct {u16 base,next;u8 fallback,finish,result,flag;} EngProbe;
static const EngProbe eng_probes[6]={
 {0x2a1c,0x2ae8,0x80,0x6e,0,0x6c},
 {0x2ae8,0x2bb4,0x80,0x6e,1,0x6c},
 {0x2bb4,0x2c8c,0x86,0x72,0x62,0x6a},
 {0x2c8c,0x2d64,0x86,0x72,0x64,0x6a},
 {0x2d64,0x2e3c,0x86,0x72,0x66,0x6b},
 {0x2e3c,0x2f16,0x88,0x72,0x68,0x6b},
};
static __attribute__((noinline,noclone,optimize("Os"))) int er_native_geometry(unsigned pc);
static __attribute__((noinline,noclone,optimize("Os"))) int rp_impl_er_native_geometry(unsigned pc)
{
 unsigned actor=cpu.a_regs[5].l;
 if(cpu.pc!=pc||cpu.cycles_remaining<=0||cpu.a_regs[6].l!=0x194000u||
    !eng_ram(actor,0x6eu)||cpu.operand_program_space||cpu.exception_thrown||
    cpu.in_address_error||cpu.in_bus_error||cpu.fault_program_access||cpu.fault_valid||
    cpu.group0_fault||cpu.fault_trap_active||cpu.memory_callback_state)return 0;
 u16 *aw=board.ram+((actor-0x194000u)>>1);
 u16 *gw=board.ram;
 unsigned sr=cpu.sr,last=cpu.ppc,op=cpu.ir,progress=0;
 unsigned v,x,a,t,base,pindex,dst,field,flag,fb,offset,cost;
 int budget=cpu.cycles_remaining;
#define GD(r) cpu.d_regs[r].l
#define GW(r) cpu.d_regs[r].w
#define GA(r) cpu.a_regs[r].l
#define GB(r,vv) do{unsigned eb=(vv);GD(r)=(GD(r)&0xffffff00u)|(eb&255u);}while(0)
#define AR(o) eng_ar2(aw,actor,o)
#define AB(o) eng_ar1(aw,actor,o)
#define AW(o,vv) eng_aw2(aw,actor,o,vv)
#define AWB(o,vv) eng_aw1(aw,actor,o,vv)
#define GR(o) eng_ar2(gw,0x194000u,o)
#define GBR(o) eng_ar1(gw,0x194000u,o)
#define GWR(o,vv) eng_aw2(gw,0x194000u,o,vv)
#define GWB(o,vv) eng_aw1(gw,0x194000u,o,vv)
#define NEED(before_last) do{if(budget<=(before_last))goto done;}while(0)
#define GROUP() ER_NATIVE_GEOMETRY_GROUP(pc)
#define COMMIT(target,charge,ppc,opcode) do{unsigned et=(target),ep=(ppc),eo=(opcode);int ec=(charge);pc=et;budget-=ec;last=ep;op=eo;progress=1; \
 /* False positives of the real legacy entry 2f1a retain virtual cuts. */ \
 if(budget>0&&pc-0x2f10u<0xau)er09_sync_fault(last,op); \
 }while(0)
#define ADDW(r,ss) do{unsigned es=(ss),ed=GW(r);GW(r)=ed+es;sr=fadd2(sr,ed,es,ed+es);}while(0)
#define SUBW(r,ss) do{unsigned es=(ss),ed=GW(r);GW(r)=ed-es;sr=fsub2(sr,ed,es,ed-es);}while(0)
#define ANDW(r,mask) do{GW(r)&=(mask);sr=fnz2(sr,GW(r));}while(0)
#define CLRBIT(r,bit) do{unsigned mask=1u<<(bit);v=GD(r);sr=(sr&~4u)|((v&mask)?0u:4u);GD(r)=v&~mask;}while(0)
#define SHIFT_INDEX() do{v=GW(2);GW(2)=v>>2;sr=fnz2(sr&~16u,GW(2))|(((v>>1)&1u)*17u); \
 v=GW(3);GW(3)=v<<3;sr=fnz2(sr&~16u,GW(3))|(((v>>13)&1u)*17u);ADDW(3,GW(2));}while(0)
#define SHIFT_HEIGHT() do{v=GD(2)&255u;GB(2,v<<3);sr=fnz1(sr&~16u,GD(2))|(((v>>5)&1u)*17u);ANDW(4,7u);ADDW(4,GW(2));}while(0)
 for(;;){
  if(budget<=0)break;
  switch(pc){
  case 0x2902:case 0x2994:
   NEED(200);GROUP();base=pc;
   v=AR(0x14)&0x1ffu;AW(0x14,v);sr=fnz2(sr,v);
   v=AR(0x16)&0x1ffu;AW(0x16,v);sr=fnz2(sr,v);
   eng_aw4(aw,actor,0x62,GD(7));eng_aw4(aw,actor,0x66,GD(7));eng_aw4(aw,actor,0x6a,GD(7));
   GD(0)=GD(1)=0;GW(2)=0x180;GW(3)=GW(2);
   SUBW(3,GR(0x1a0));GWR(0x172,GW(3));
   GW(3)=GW(2);SUBW(3,GR(0x1a2));GWR(0x174,GW(3));
   GW(3)=GW(2);SUBW(2,GR(0x1b0));GWR(0x176,GW(2));
   SUBW(3,GR(0x1b2));GWR(0x178,GW(3));sr=fnz2(sr,GW(3));
   COMMIT(base+0x46,212,base+0x42,0x3d43);continue;
  case 0x2948:case 0x29da:
   NEED(36);GROUP();base=pc;GD(6)=0;GW(2)=GR(0x1ac);sr=fnz2(sr,GW(2));CLRBIT(2,4);
   if(!(sr&4u)){GW(6)=0xfeff;sr=fnz2(sr,GW(6));COMMIT(base+0x10,44,base+0xc,0x3c3c);}
   else{COMMIT(base+0x10,38,base+0xa,0x6704);}continue;
  case 0x2958:case 0x29ea:
   NEED(32);GROUP();base=pc;GW(3)=GR(0x1bc);sr=fnz2(sr,GW(3));CLRBIT(3,4);
   if(!(sr&4u)){GW(7)=0xfeff;sr=fnz2(sr,GW(7));COMMIT(base+0xe,40,base+0xa,0x3e3c);}
   else{COMMIT(base+0xe,34,base+8,0x6704);}continue;
  case 0x2966:case 0x29f8:
   NEED(pc==0x2966?136:108);
   a=0x178u+(u32)(s32)(s16)GW(2);t=0x178u+(u32)(s32)(s16)GW(3);
   if(!eng_read(a,4)||!eng_read(t,4))goto done;
   GROUP();base=pc;GA(1)=pc==0x2966?0xa6dae:0xa6d06;
   GA(0)=eng_r4(GA(1)+(u32)(s32)(s16)GW(2));GA(1)=0xa6d06;
   GA(1)=eng_r4(GA(1)+(u32)(s32)(s16)GW(3));GA(3)=0x178;
   GA(2)=eng_r4(a);GA(3)=eng_r4(t);
   v=AR(0xc);GA(4)=(v<<16)|AR(0xe);GA(4)-=0x18;
   if(base==0x2966){COMMIT(0x2a1c,146,0x2990,0x6000);}
   else{COMMIT(0x2a1c,124,0x2a16,0x99fc);}continue;
  case 0x2ec0:case 0x2f16:
   NEED(4);a=GA(7);if(!eng_ram(a,4)||(eng_peek4(a)&1u))goto done;
   GROUP();base=pc;GD(7)=0;sr=fnz4(sr,0);
   /* 2f16 MOVEQ reaches a conservative bucket before the RTS. */
   if(base==0x2f16)er09_sync_fault(base,0x7e00);
   t=eng_r4(a);GA(7)=a+4;COMMIT(t,20,base+2,0x4e75);continue;
  case 0x2ec2:case 0x2f18:
   a=GA(7);if(!eng_ram(a,4)||(eng_peek4(a)&1u))goto done;
   GROUP();base=pc;t=eng_r4(a);GA(7)=a+4;COMMIT(t,16,base,0x4e75);continue;
  default:break;
  }
  if(pc<0x2a1c||pc>=0x2f16)break;
  pindex=pc<0x2bb4?(pc<0x2ae8?0:1):pc<0x2d64?(pc<0x2c8c?2:3):(pc<0x2e3c?4:5);
  const EngProbe *probe=eng_probes+pindex;
  base=probe->base;fb=probe->fallback;field=probe->result;flag=probe->flag;dst=pindex<2?pindex:2;
  offset=pc-base;if(offset>=fb)offset=0x100u+offset-fb;
  switch(offset){
  case 0:
   NEED(32);a=GA(4);if(!eng_read(a,4))goto done;
   GROUP();GD(4)=GD(5)=0;GW(4)=eng_r2(a);GA(4)=a+2;GW(5)=eng_r2(GA(4));GA(4)+=2;
   sr=fcmp2(sr,GW(4),0x8000,GW(4)-0x8000);
   COMMIT(GW(4)==0x8000?probe->next:base+0x10,GW(4)==0x8000?42:44,base+0xc,0x6700);break;
  case 0x10:
   NEED(24);GROUP();v=AB(0x10);sr=(sr&~4u)|((v&0x20u)?0u:4u);
   if(v&0x20u){x=GW(4);GW(4)=0u-x;sr=fsub2(sr,0,x,0u-x);COMMIT(base+0x1a,28,base+0x18,0x4444);}
   else{COMMIT(base+0x1a,26,base+0x16,0x6702);}break;
  case 0x1a:
   NEED(112);GROUP();ADDW(4,AR(0x14));ADDW(5,AR(0x16));GD(2)=GD(4);GD(3)=GD(5);
   ADDW(2,GR(0x172));ADDW(3,GR(0x174));GW(2)^=GW(6);sr=fnz2(sr,GW(2));
   GWB(0x171,GD(2));GWB(0x170,GD(3));ANDW(2,0x1f8);ANDW(3,0x1f8);CLRBIT(2,8);
   COMMIT((sr&4u)?base+fb:base+0x46,(sr&4u)?122:120,base+0x44,pindex<2?0x673a:pindex==5?0x6742:0x6740);break;
  case 0x46:
   NEED(12);GROUP();CLRBIT(3,8);
   COMMIT((sr&4u)?base+fb:base+0x4c,(sr&4u)?22:20,base+0x4a,pindex<2?0x6734:pindex==5?0x673c:0x673a);break;
  case 0x4c:case 0x122:
   NEED(40);v=(u16)(((GW(3)<<3)&65535u)+(GW(2)>>2));a=GA(offset==0x4c?0:1)+(u32)(s32)(s16)v;
   if(!eng_read(a,2))goto done;
   GROUP();SHIFT_INDEX();GW(dst)=eng_r2(a);sr=fnz2(sr,GW(dst));
   if(offset==0x4c){COMMIT(GW(dst)?base+0x58:base+fb,GW(dst)?48:50,base+0x56,pindex<2?0x6728:pindex==5?0x6730:0x672e);}
   else{COMMIT(GW(dst)?base+fb+0x2e:probe->next,GW(dst)?48:50,base+fb+0x2c,pindex<2?0x671e:0x6724);}break;
  case 0x58:
   NEED(52);GROUP();
   if(pindex>=2){AW(field,GW(2));ANDW(2,255);}
   GB(3,GBR(0x170));GB(4,GBR(0x171));ANDW(3,7);AWB(flag,0x10);
   if(pindex<2){GD(2)=0;GB(2,GD(dst));sr=fnz1(sr,GD(2));COMMIT(base+0x6e,56,base+0x6c,0x1400+dst);}
   else{sr=fnz1(sr,0x10);COMMIT(base+0x72,68,base+0x6c,0x1b7c);}break;
  case 0x6e:case 0x72:
   if(offset!=probe->finish)goto done;
   NEED(pindex==5?42:pindex<2?46:54);
   v=(u16)((GW(4)&7u)+(GD(2)&0xff00u)+(((GD(2)&255u)<<3)&255u));a=GA(2)+(u32)(s32)(s16)v;if(!eng_read(a,1))goto done;
   GROUP();SHIFT_HEIGHT();GB(4,eng_r1(a));x=GD(4)&255u;v=GD(3)&255u;GB(4,x-v);sr=fsub1(sr,x,v,x-v);
   if(pindex<2){GB(dst,GD(4));sr=fnz1(sr,GD(dst));COMMIT(probe->next,56,base+0x7e,0x604c);}
   else{AWB(field+1,GD(4));sr=fnz1(sr,GD(4));
    if(pindex==5){COMMIT(0x2ec0,54,base+0x80,0x1b44);}
    else{COMMIT(probe->next,64,base+0x84,0x6052);}}
   break;
  case 0x100:
   NEED(64);GROUP();ADDW(4,GR(0x176));ADDW(5,GR(0x178));GW(4)^=GW(7);sr=fnz2(sr,GW(4));
   GW(2)=GW(4);GW(3)=GW(5);ANDW(2,0x1f8);ANDW(3,0x1f8);CLRBIT(2,8);
   COMMIT((sr&4u)?probe->next:base+fb+0x1c,(sr&4u)?74:72,base+fb+0x1a,pindex<2?0x6730:0x6736);break;
  case 0x11c:
   NEED(12);GROUP();CLRBIT(3,8);
   COMMIT((sr&4u)?probe->next:base+fb+0x22,(sr&4u)?22:20,base+fb+0x20,pindex<2?0x672a:0x6730);break;
  case 0x12e:
   NEED(28);GROUP();
   if(pindex>=2){AW(field,GW(2));ANDW(2,255);}
   ANDW(5,7);AWB(flag,0x20);
   if(pindex<2){GD(2)=0;GB(2,GD(dst));sr=fnz1(sr,GD(2));COMMIT(base+fb+0x3c,32,base+fb+0x3a,0x1400+dst);}
   else{sr=fnz1(sr,0x20);COMMIT(base+fb+0x40,44,base+fb+0x3a,0x1b7c);}break;
  case 0x13c:case 0x140:
   if(offset!=(pindex<2?0x13cu:0x140u))goto done;
   NEED(42);v=(u16)((GW(4)&7u)+(GD(2)&0xff00u)+(((GD(2)&255u)<<3)&255u));a=GA(3)+(u32)(s32)(s16)v;if(!eng_read(a,1))goto done;
   GROUP();SHIFT_HEIGHT();GB(4,eng_r1(a));
   /* For the sixth lower-plane probe, the read reaches 2f10 and SUB
    * reaches 2f12. Both are old conservative-bucket fault boundaries. */
   if(pindex==5)er09_sync_fault(0x2f0c,0x1833);
   x=GD(4)&255u;v=GD(5)&255u;GB(4,x-v);sr=fsub1(sr,x,v,x-v);
   if(pindex==5)er09_sync_fault(0x2f10,0x9805);
   if(pindex<2){GB(dst,GD(4));sr=fnz1(sr,GD(dst));COMMIT(probe->next,46,base+fb+0x4a,0x1004+(dst<<9));}
   else{AWB(field+1,GD(4));sr=fnz1(sr,GD(4));COMMIT(probe->next,54,base+fb+0x4e,0x1b44);}break;
  default:goto done;
  }
 }
done:
 if(progress){cpu.pc=pc;cpu.ppc=last;cpu.ir=op;cpu.sr=sr;cpu.cycles_remaining=budget;}
#undef GD
#undef GW
#undef GA
#undef GB
#undef AR
#undef AB
#undef AW
#undef AWB
#undef GR
#undef GBR
#undef GWR
#undef GWB
#undef NEED
#undef GROUP
#undef COMMIT
#undef ADDW
#undef SUBW
#undef ANDW
#undef CLRBIT
#undef SHIFT_INDEX
#undef SHIFT_HEIGHT
 return progress;
}
static __attribute__((noinline,noclone,optimize("Os"))) int er_native_geometry(unsigned pc)
{
 pp_geometry_before(pc);int result=rp_impl_er_native_geometry(pc);pp_geometry_after(pc,result);return result;
}
#endif
