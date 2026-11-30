/* World-v3 common objects. Included after er09_instruction and before its
 * bounded run. The caller owns private-publication trust and original batch
 * boundaries. Groups change no fault latches: the unchanged run tail owns
 * their virtual-cut synchronization. No legacy entry lies inside this code.
 * Unadmitted heads, short groups, device operands and external callees retain
 * the original decoder. Every data access remains in original guest order. */
#ifndef ER_NATIVE_OBJECTS_INCLUDED
#define ER_NATIVE_OBJECTS_INCLUDED
#ifndef ER_NATIVE_OBJECT_GROUP
#define ER_NATIVE_OBJECT_GROUP(id) ((void)0)
#endif
#ifndef ER_NATIVE_OBJECT_DATA
#define ER_NATIVE_OBJECT_DATA(w,n,a,v) ((void)0)
#endif
static __attribute__((always_inline)) inline int eno_ram(unsigned a,unsigned n)
{return !(a&1u)&&a-0x194000u<=0x4000u-n;}
static __attribute__((always_inline)) inline int eno_read(unsigned a,unsigned n)
{return !(a&1u)&&(a<=0x100000u-n||eno_ram(a,n));}
static __attribute__((always_inline)) inline unsigned eno_r2(unsigned a)
{
 unsigned v=a<0x100000u?fr2(a):board.ram[(a-0x194000u)>>1];
 ER_NATIVE_OBJECT_DATA(0,2,a,v);return v;
}
static __attribute__((always_inline)) inline unsigned eno_r4(unsigned a)
{unsigned hi=eno_r2(a);return (hi<<16)|eno_r2(a+2);}
static __attribute__((always_inline)) inline unsigned eno_r1(unsigned a)
{
 unsigned v;if(a<0x100000u)v=fr1(a);
 else{v=board.ram[(a-0x194000u)>>1];v=(a&1u)?v&255u:v>>8;}
 ER_NATIVE_OBJECT_DATA(0,1,a,v);return v;
}
static __attribute__((always_inline)) inline void eno_w2(unsigned a,unsigned v)
{ER_NATIVE_OBJECT_DATA(1,2,a,(u16)v);board.ram[(a-0x194000u)>>1]=(u16)v;}
static __attribute__((always_inline)) inline void eno_w4(unsigned a,unsigned v)
{eno_w2(a,v>>16);eno_w2(a+2,v);}
static __attribute__((always_inline)) inline void eno_w1(unsigned a,unsigned v)
{
 unsigned i=(a-0x194000u)>>1,w=board.ram[i];
 ER_NATIVE_OBJECT_DATA(1,1,a,v&255u);
 board.ram[i]=(a&1u)?(w&0xff00u)|(v&255u):(w&255u)|((v&255u)<<8);
}
/* Side-effect-free canonical Work RAM probes are admission only. Actual
 * accesses are still issued after preceding stores, in original order. */
static __attribute__((always_inline)) inline unsigned eno_peek4(unsigned a)
{const u16*p=board.ram+((a-0x194000u)>>1);return ((unsigned)p[0]<<16)|p[1];}
static __attribute__((always_inline)) inline unsigned eno_lsl(unsigned sr,unsigned v,unsigned n)
{return fnz4(sr&~16u,v<<n)|(((v>>(32-n))&1u)*17u);}
static __attribute__((always_inline)) inline unsigned eno_lsr(unsigned sr,unsigned v,unsigned n)
{return fnz4(sr&~16u,v>>n)|(((v>>(n-1))&1u)*17u);}

static __attribute__((noinline,noclone,optimize("Os"))) int er_native_objects(unsigned pc)
{
 unsigned actor=cpu.a_regs[5].l;
 if(cpu.pc!=pc||cpu.cycles_remaining<=0||cpu.a_regs[6].l!=0x194000u||
    !eno_ram(actor,0x40u)||cpu.operand_program_space||cpu.exception_thrown||
    cpu.in_address_error||cpu.in_bus_error||cpu.fault_program_access||cpu.fault_valid||
    cpu.group0_fault||cpu.fault_trap_active||cpu.memory_callback_state)return 0;
 unsigned sr=cpu.sr,last=cpu.ppc,op=cpu.ir,progress=0;
 unsigned v,x,a,i,t,charge;int budget=cpu.cycles_remaining;
#define ND(r) cpu.d_regs[r].l
#define NW(r) cpu.d_regs[r].w
#define NA(r) cpu.a_regs[r].l
#define NEED(before_last) do{if(budget<=(before_last))goto done;}while(0)
#define GROUP() ER_NATIVE_OBJECT_GROUP(pc)
#define COMMIT(target,cost,ppc,opcode) do{unsigned et=(target),el=(ppc),eo=(opcode);int ec=(cost);pc=et;budget-=ec;last=el;op=eo;progress=1;}while(0)
#define ADD_LONG(addr,source) do{unsigned aa=(addr),ss=(source),dd=eno_r4(aa),rr=dd+ss;eno_w4(aa,rr);sr=fadd4(sr,dd,ss,rr);}while(0)
#define SUB_LONG(addr,source) do{unsigned aa=(addr),ss=(source),dd=eno_r4(aa),rr=dd-ss;eno_w4(aa,rr);sr=fsub4(sr,dd,ss,rr);}while(0)
#define MASK_WORD(addr,mask) do{unsigned aa=(addr),vv=eno_r2(aa)&(mask);eno_w2(aa,vv);sr=fnz2(sr,vv)^16u;}while(0)
 for(;;){
  switch(pc){
  case 0x60510u:
   NEED(36);a=eno_peek4(actor+0x20);if(!eno_ram(a,8))goto done;
   GROUP();NA(3)=eno_r4(actor+0x20);
   v=eno_r2(actor+4);eno_w2(NA(3)+4,v);sr=fnz2(sr,v);
   v=eno_r2(actor+8);eno_w2(NA(3)+6,v);sr=fnz2(sr,v);
   COMMIT(0x60520,56,0x6051a,0x376d);break;
  case 0x60520u:case 0x6052cu:case 0x60586u:case 0x60b80u:
   a=NA(7)-4;if(!eno_ram(a,4))goto done;
   GROUP();t=pc==0x60520?0x6083c:pc==0x6052c?0x60724:pc==0x60586?0x611ae:0x110;
   v=pc+(pc==0x60b80?6:4);eno_w4(a,v);NA(7)=a;
   charge=pc==0x60b80?20:18;COMMIT(t,charge,pc,pc==0x60b80?0x4eb9:0x4eba);break;
  case 0x60524u:
   NEED(16);GROUP();v=eno_r2(actor+0x14);sr=fnz2(sr,v);
   COMMIT(v?0x6052c:0x60532,v?24:26,0x6052a,0x6706);break;
  case 0x60530u:case 0x608aeu:case 0x608cau:case 0x608e6u:case 0x60908u:
   GROUP();COMMIT(pc+2,4,pc,0x4e71);break;
  case 0x60532u:
   NEED(52);GROUP();v=eno_r1(actor+0x11);x=1u<<(ND(7)&7u);
   sr=(sr&~4u)|((v&x)?0:4);eno_w1(actor+0x11,v|x);
   v=eno_r2(actor+0x26);sr=fcmp2(sr,v,0x24,v-0x24);
   if(v==0x24){COMMIT(0x6055a,42,0x6053c,0x671c);break;}
   v=eno_r1(actor+0x25);sr=fnz1(sr,v);
   COMMIT(v?0x60544:0x6055a,v?60:62,0x60542,0x6716);break;
  case 0x60544u:
   NEED(72);if(!eno_ram(NA(3),8))goto done;GROUP();
   v=eno_r2(actor+0x2e);eno_w2(actor+4,v);sr=fnz2(sr,v);
   v=eno_r2(actor+0x32);eno_w2(actor+8,v);sr=fnz2(sr,v);
   eno_w4(NA(3)+4,ND(7));sr=fnz4(sr,ND(7));
   v=eno_r1(actor+0x11);x=1u<<(ND(7)&7u);sr=(sr&~4u)|((v&x)?0:4);eno_w1(actor+0x11,v&~x);
   COMMIT(0x60576,82,0x60558,0x601c);break;
  case 0x6055au:
   NEED(72);if(!eno_ram(NA(3),8))goto done;GROUP();ND(0)=ND(1)=0;
   NW(0)=eno_r2(actor+4);NW(1)=eno_r2(actor+8);
   x=eno_r2(NA(3)+4);v=NW(0);NW(0)=v-x;sr=fsub2(sr,v,x,v-x);
   x=eno_r2(NA(3)+6);v=NW(1);NW(1)=v-x;sr=fsub2(sr,v,x,v-x);
   eno_w2(NA(3)+4,NW(0));sr=fnz2(sr,NW(0));eno_w2(NA(3)+6,NW(1));sr=fnz2(sr,NW(1));
   COMMIT(0x60576,84,0x60572,0x3741);break;
  case 0x60576u:
   NEED(40);if(!eno_ram(NA(3),4))goto done;GROUP();
   v=eno_r2(actor+4);eno_w2(NA(3),v);sr=fnz2(sr,v);
   v=eno_r2(actor+8);eno_w2(NA(3)+2,v);sr=fnz2(sr,v);
   NA(1)=NA(3);NW(1)=eno_r2(actor+0x38);sr=fnz2(sr,NW(1));
   COMMIT(0x60586,52,0x60582,0x322d);break;
  case 0x6058au:
   NEED(20);GROUP();v=eno_r2(actor+0x26);sr=fcmp2(sr,v,0x24,v-0x24);
   COMMIT(v==0x24?0x60640:0x60596,v==0x24?30:32,0x60592,0x6700);break;
  case 0x60596u:
   NEED(48);GROUP();NA(0)=0x60d92;NA(1)=0x189000;v=eno_r4(actor+0x20);sr=fcmp4(sr,v,0x1941b0,v-0x1941b0);
   COMMIT(v!=0x1941b0?0x605c6:0x605ac,v!=0x1941b0?58:56,0x605aa,0x661a);break;
  case 0x605acu:
   NEED(48);GROUP();NA(0)+=0x20;NA(1)+=0xc0;v=eno_r2(actor+0x26);sr=fcmp2(sr,v,0x1c,v-0x1c);
   COMMIT(v!=0x1c?0x605c6:0x605c0,v!=0x1c?58:56,0x605be,0x6606);break;
  case 0x605c0u:
   GROUP();NA(0)+=0x20;COMMIT(0x605c6,16,0x605c0,0xd1fc);break;
  case 0x605c6u:
   NEED(58);if(!eno_ram(NA(3),0xe))goto done;
   i=board.ram[(NA(3)+0xc-0x194000u)>>1];a=NA(0)+(u32)(s32)(s16)i;if(!eno_read(a,4))goto done;
   GROUP();NW(0)=eno_r2(NA(3)+0xc);v=eno_r4(a);eno_w4(actor+0xc,v);sr=fnz4(sr,v);
   v=eno_r1(NA(3)+0xd);sr=(sr&~4u)|((v&16)?0:4);
   COMMIT(v&16?0x605e0:0x605d8,v&16?68:66,0x605d6,0x6608);break;
  case 0x605d8u:
   NEED(16);GROUP();eno_w1(actor+0x10,0);sr=fnz1(sr,0);COMMIT(0x605e6,26,0x605de,0x6006);break;
  case 0x605e0u:
   GROUP();eno_w1(actor+0x10,0x20);sr=fnz1(sr,0x20);COMMIT(0x605e6,16,0x605e0,0x1b7c);break;
  case 0x605e6u:
   NEED(16);GROUP();ND(0)=eno_r1(actor+0x24);sr=fnz1(sr,ND(0));
   COMMIT(ND(0)?0x605ee:0x60606,ND(0)?24:26,0x605ec,0x6718);break;
  case 0x605eeu:
   NEED(8);GROUP();NA(0)=0x60608;COMMIT(0x605f4,12,0x605f2,0x4e71);break;
  case 0x60602u:
   GROUP();eno_w1(actor+0x24,ND(7));sr=fnz1(sr,ND(7));COMMIT(0x60606,12,0x60602,0x1b47);break;
  case 0x60606u:case 0x609a6u:case 0x60aaau:case 0x60b86u:
  case 0x60c1cu:case 0x60d74u:case 0x60d90u:
   a=NA(7);if(!eno_ram(a,4)||(eno_peek4(a)&1u))goto done;
   GROUP();t=eno_r4(a);NA(7)=a+4;COMMIT(t,16,pc,0x4e75);break;
  case 0x6083cu:
   NEED(12);GROUP();v=eno_r2(actor+0x2c);sr=fnz2(sr,v);
   COMMIT(v?0x6090a:0x60844,v?22:24,0x60840,0x6600);break;
  case 0x60844u:
   NEED(32);a=eno_peek4(actor+0x28);if(!eno_read(a,2))goto done;
   GROUP();NA(0)=eno_r4(actor+0x28);v=eno_r2(NA(0));NA(0)+=2;eno_w2(actor+0x2c,v);sr=fnz2(sr,v);
   COMMIT(v?0x60854:0x6084e,v?42:40,0x6084c,0x6606);break;
  case 0x6084eu:
   NEED(24);if(!eno_read(NA(0),4))goto done;GROUP();v=eno_r4(NA(0));eno_w4(actor+0x28,v);sr=fnz4(sr,v);
   COMMIT(0x6083c,34,0x60852,0x60e8);break;
  case 0x60854u:
   NEED(80);if(!eno_read(NA(0),10))goto done;GROUP();
   a=NA(0);v=eno_r1(a);NA(0)=a+1;eno_w1(actor+0x39,v);sr=fnz1(sr,v);
   a=NA(0);v=eno_r1(a);NA(0)=a+1;ND(0)=(ND(0)&0xffffff00u)|v;sr=fnz1(sr,v);
   a=NA(0);v=eno_r4(a);NA(0)=a+4;eno_w4(actor+0x24,v);sr=fnz4(sr,v);
   a=NA(0);v=eno_r2(a);NA(0)=a+2;eno_w2(actor+0x2e,v);sr=fnz2(sr,v);
   a=NA(0);v=eno_r2(a);NA(0)=a+2;eno_w2(actor+0x32,v);sr=fnz2(sr,v);
   eno_w4(actor+0x28,NA(0));sr=fnz4(sr,NA(0));COMMIT(0x6086a,96,0x60866,0x2b48);break;
  case 0x6086au:
   NEED(44);GROUP();v=eno_r2(actor+0x14);sr=fcmp2(sr,v,0x10,v-0x10);
   if(v!=0x10){COMMIT(0x6087e,26,0x60870,0x660c);break;}
   v=eno_r2(actor+0x38);sr=fnz2(sr,v);
   if(v){COMMIT(0x6087e,46,0x60876,0x6606);break;}
   v=eno_r1(actor+0x16);sr=(sr&~4u)|((v&4)?0:4);eno_w1(actor+0x16,v|4);
   COMMIT(0x6087e,64,0x60878,0x08ed);break;
  case 0x6087eu:case 0x608b0u:case 0x608ccu:case 0x608e8u:
   NEED(20);GROUP();i=pc==0x6087e?6:pc==0x608b0?5:pc==0x608cc?4:7;
   v=eno_r1(actor+0x26);x=1u<<i;sr=(sr&~4u)|((v&x)?0:4);eno_w1(actor+0x26,v&~x);
   t=pc==0x6087e?0x608b0:pc==0x608b0?0x608cc:pc==0x608cc?0x608e8:0x6090a;
   COMMIT((v&x)?pc+8:t,(v&x)?28:30,pc+6,pc==0x6087e?0x672a:pc==0x608e8?0x671a:0x6714);break;
  case 0x60886u:
   NEED(32);GROUP();eno_w1(actor+0x3f,1);eno_w1(0x195e70,1);NW(5)=0x3a;sr=fnz2(sr,NW(5));
   COMMIT(0x60896,40,0x60892,0x3a3c);break;
  case 0x6089cu:case 0x608b8u:case 0x608d4u:case 0x608f0u:case 0x608fau:
   GROUP();NW(5)=pc==0x6089c?0x1f:pc==0x608f0?0x2d:pc==0x608fa?0x54:0x3a;sr=fnz2(sr,NW(5));
   COMMIT(pc+4,8,pc,0x3a3c);break;
  case 0x608a6u:case 0x608c2u:case 0x608deu:
   NEED(4);GROUP();ND(0)=pc==0x608a6?0xe:pc==0x608c2?0xf:0x10;sr=fnz4(sr,ND(0));NA(0)=actor;
   COMMIT(pc+4,8,pc+2,0x204d);break;
  case 0x6090au:
   NEED(144);GROUP();v=eno_r2(actor+0x2c);eno_w2(actor+0x2c,v-1);
   ND(0)=(u32)(s32)(s16)eno_r2(actor+0x2e)<<8;
   ND(1)=(u32)(s32)(s16)eno_r2(actor+0x32)<<8;
   ADD_LONG(actor+4,ND(0));ADD_LONG(actor+8,ND(1));MASK_WORD(actor+8,0x1ff);
   COMMIT(0x6092c,164,0x60926,0x026d);break;
  case 0x6092cu:
   NEED(32);GROUP();NW(0)=eno_r2(actor+0x26)&0x3c;sr=fnz2(sr,NW(0));NA(0)=0x60940;
   NA(0)=eno_r4(NA(0)+NW(0));COMMIT(0x6093e,50,0x6093a,0x2070);break;
  case 0x6093eu:
   if(NA(0)&1u)goto done;GROUP();COMMIT(NA(0),8,0x6093e,0x4ed0);break;
  case 0x60968u:
   NEED(114);i=board.ram[(actor+0x36-0x194000u)>>1];if(i&1u)goto done;
   GROUP();NA(0)=0x5fa4c;NW(2)=eno_r2(actor+0x36);
   v=eno_r2(actor+0x36);eno_w2(actor+0x36,v+4);sr=fadd2(sr,v,4,v+4);MASK_WORD(actor+0x36,0x1ff);
   ND(0)=(u32)(s32)(s16)eno_r2(NA(0)+(u32)(s32)(s16)NW(2));sr=eno_lsl(sr,ND(0),4);ND(0)<<=4;
   ADD_LONG(actor+4,ND(0));MASK_WORD(actor+4,0x1ff);COMMIT(0x6098c,134,0x60986,0x026d);break;
  case 0x6098cu:
   NEED(52);a=NA(0)+(u32)(s32)(s16)NW(2)+2;
   if(!eno_read(a,2)||!eno_ram(NA(3),0xe))goto done;GROUP();
   ND(1)=(u32)(s32)(s16)eno_r2(a);sr=eno_lsl(sr,ND(1),7);ND(1)<<=7;
   v=eno_r2(NA(3)+0xc);sr=fnz2(sr,v);COMMIT(v?0x6099a:0x6099c,v?60:62,0x60998,0x6702);break;
  case 0x6099au:
   GROUP();sr=eno_lsr(sr,ND(1),1);ND(1)>>=1;COMMIT(0x6099c,10,0x6099a,0xe289);break;
  case 0x6099cu:
   NEED(24);GROUP();ADD_LONG(actor+8,ND(1));MASK_WORD(actor+8,0x1ff);COMMIT(0x609a6,44,0x609a0,0x026d);break;
  case 0x60a3au:
   NEED(112);i=board.ram[(actor+0x36-0x194000u)>>1];if(i&1u)goto done;
   GROUP();NA(0)=0x60aac;NW(2)=eno_r2(actor+0x36)&0x3f;
   NW(0)=eno_r2(NA(0)+NW(2));NW(1)=eno_r2(NA(0)+NW(2)+2);
   v=eno_r2(actor+4);x=NW(0);eno_w2(actor+4,v+x);sr=fadd2(sr,v,x,v+x);
   v=eno_r2(actor+8);x=NW(1);eno_w2(actor+8,v+x);sr=fadd2(sr,v,x,v+x);
   MASK_WORD(actor+4,0x1ff);MASK_WORD(actor+8,0x1ff);COMMIT(0x60a64,132,0x60a5e,0x026d);break;
  case 0x60a64u:
   NEED(130);GROUP();NA(0)=0x5fa4c;NW(2)=eno_r2(actor+0x36);
   v=eno_r2(actor+0x36);eno_w2(actor+0x36,v+4);sr=fadd2(sr,v,4,v+4);MASK_WORD(actor+0x36,0x3ff);
   NW(2)&=0x1fc;ND(0)=(u32)(s32)(s16)eno_r2(NA(0)+NW(2)+2);sr=eno_lsl(sr,ND(0),8);ND(0)<<=8;
   ADD_LONG(actor+8,ND(0));MASK_WORD(actor+8,0x1ff);COMMIT(0x60a8c,150,0x60a86,0x026d);break;
  case 0x60a8cu:
   NEED(54);if(!eno_ram(NA(3),0xe))goto done;GROUP();charge=0;
   v=eno_r1(NA(3)+0xd);sr=(sr&~4u)|((v&16)?0:4);charge+=v&16?24:26;
   if(v&16){x=ND(0);ND(0)=0u-x;sr=fsub4(sr,0,x,ND(0));charge+=6;}
   v=eno_r1(actor+0x36);sr=(sr&~4u)|((v&2)?0:4);
   if(v&2){COMMIT(0x60aa0,charge+26,0x60a9c,0x6602);}
   else{x=ND(0);ND(0)=0u-x;sr=fsub4(sr,0,x,ND(0));COMMIT(0x60aa0,charge+30,0x60a9e,0x4480);}
   break;
  case 0x60aa0u:
   NEED(24);GROUP();ADD_LONG(actor+4,ND(0));MASK_WORD(actor+4,0x1ff);COMMIT(0x60aaa,44,0x60aa4,0x026d);break;
  case 0x60b30u:
   NEED(148);i=board.ram[(actor+0x36-0x194000u)>>1];if(i&1u)goto done;
   GROUP();NA(0)=0x60b88;NW(2)=eno_r2(actor+0x36)&0x1f;
   v=eno_r2(actor+0x36);eno_w2(actor+0x36,v+4);sr=fadd2(sr,v,4,v+4);MASK_WORD(actor+0x36,0x1ff);
   NW(0)=eno_r2(NA(0)+NW(2));NW(1)=eno_r2(NA(0)+NW(2)+2);
   v=eno_r2(actor+4);x=NW(0);eno_w2(actor+4,v+x);sr=fadd2(sr,v,x,v+x);
   v=eno_r2(actor+8);x=NW(1);eno_w2(actor+8,v+x);sr=fadd2(sr,v,x,v+x);
   MASK_WORD(actor+4,0x1ff);MASK_WORD(actor+8,0x1ff);COMMIT(0x60b64,168,0x60b5e,0x026d);break;
  case 0x60b64u:
   NEED(20);GROUP();NW(0)=eno_r2(0x195e28)&0x3f;sr=fnz2(sr,NW(0));
   COMMIT(NW(0)?0x60b86:0x60b6e,NW(0)?30:28,0x60b6c,0x6618);break;
  case 0x60b6eu:
   NEED(36);GROUP();NW(5)=0x27;NW(0)=eno_r2(0x195e28)&0x7f;sr=fnz2(sr,NW(0));
   if(NW(0)){COMMIT(0x60b80,38,0x60b7a,0x6604);}
   else{NW(5)=0x29;sr=fnz2(sr,NW(5));COMMIT(0x60b80,44,0x60b7c,0x3a3c);}break;
  case 0x60ba8u:
   NEED(80);GROUP();NA(0)=0x5fa4c;NW(2)=eno_r2(actor+0x36);
   v=eno_r2(actor+0x36);eno_w2(actor+0x36,v+4);sr=fadd2(sr,v,4,v+4);MASK_WORD(actor+0x36,0x1ff);
   ND(1)=12;v=eno_r1(0x195e59);ND(3)=(ND(3)&0xffffff00u)|v;
   ND(1)=(u8)(12-v);sr=fsub1(sr,12,v,ND(1));ND(3)=ND(1);
   v=(u8)ND(1);x=(u8)(v<<3);ND(1)=(ND(1)&0xffffff00u)|x;sr=fnz1(sr&~16u,x)|(((v>>5)&1u)*17u);
   COMMIT(0x60bc6,92,0x60bc4,0xe709);break;
  case 0x60bc6u:
   NEED(34);a=NA(0)+(u32)(s32)(s16)NW(2)+2;if(!eno_read(a,2))goto done;GROUP();
   NW(0)=eno_r2(a);sr=fnz2(sr,NW(0));charge=24;
   if(NW(0)&0x8000u){v=NW(1);NW(1)=0u-v;sr=fsub2(sr,0,v,NW(1));charge=26;}
   v=NW(0);x=NW(1);NW(0)=v+x;sr=fadd2(sr,v,x,NW(0));ND(0)=(u32)(s32)(s16)NW(0);
   sr=eno_lsl(sr,ND(0),7);ND(0)<<=7;COMMIT(0x60bd4,charge+30,0x60bd2,0xef88);break;
  case 0x60bd4u:
   NEED(82);GROUP();ND(1)=ND(0);sr=eno_lsl(sr,ND(0),1);ND(0)<<=1;
   SUB_LONG(actor+4,ND(0));MASK_WORD(actor+4,0x1ff);ADD_LONG(actor+8,ND(1));MASK_WORD(actor+8,0x1ff);
   COMMIT(0x60bec,102,0x60be6,0x026d);break;
  case 0x60becu:
   NEED(36);i=board.ram[0x1e5c/2];if(i&1u)goto done;GROUP();NA(0)=0x5b676;NW(0)=eno_r2(0x195e5c);
   ND(3)=(ND(3)<<16)|(ND(3)>>16);sr=eno_lsr(sr,ND(3),2);ND(3)>>=2;
   ND(1)=eno_r4(NA(0)+(u32)(s32)(s16)NW(0));sr=fnz4(sr,ND(1));COMMIT(0x60bfc,54,0x60bf8,0x2230);break;
  case 0x60bfcu:
   NEED(22);GROUP();
   if(sr&4u){COMMIT(0x60c04,10,0x60bfc,0x6706);break;}
   charge=26;if(sr&8u){v=ND(3);ND(3)=0u-v;sr=fsub4(sr,0,v,ND(3));charge=30;}
   v=ND(1);x=ND(3);ND(1)=v+x;sr=fadd4(sr,v,x,ND(1));COMMIT(0x60c04,charge,0x60c02,0xd283);break;
  case 0x60c04u:
   NEED(72);GROUP();ADD_LONG(actor+8,ND(1));MASK_WORD(actor+8,0x1ff);NW(0)=eno_r2(0x195e40);
   v=eno_r2(actor+4);x=NW(0);eno_w2(actor+4,v-x);sr=fsub2(sr,v,x,v-x);MASK_WORD(actor+4,0x1ff);
   COMMIT(0x60c1c,92,0x60c16,0x026d);break;
  case 0x60cbeu:
   NEED(122);GROUP();NA(0)=0x5fa4c;NW(2)=eno_r2(actor+0x36);
   v=eno_r2(actor+0x36);eno_w2(actor+0x36,v+0x40);sr=fadd2(sr,v,0x40,v+0x40);MASK_WORD(actor+0x36,0x1ff);
   NW(3)=NW(2);NW(2)=(u16)(NW(2)+0x80)&0x1fc;
   ND(0)=(u32)(s32)(s16)eno_r2(NA(0)+NW(2)+2);sr=eno_lsl(sr,ND(0),8);ND(0)<<=8;
   ADD_LONG(actor+4,ND(0));COMMIT(0x60ce8,146,0x60ce4,0xd1ad);break;
  case 0x60ce8u:
   NEED(106);a=NA(0)+(u32)(s32)(s16)NW(3)+2;if(!eno_read(a,2))goto done;GROUP();
   ND(1)=(u32)(s32)(s16)eno_r2(a);sr=eno_lsl(sr,ND(1),8);ND(1)<<=8;ADD_LONG(actor+8,ND(1));
   v=eno_r1(actor+0x3f);sr=(sr&~4u)|((v&0x80)?0:4);charge=112;
   if(v&0x80){v=eno_r2(actor+8);eno_w2(actor+8,v-4);sr=fsub2(sr,v,4,v-4);charge=126;}
   MASK_WORD(actor+8,0x1ff);COMMIT(0x60d06,charge,0x60d00,0x026d);break;
  case 0x60d06u:
   NEED(86);GROUP();ND(0)=0x2000;NW(1)=eno_r2(actor+4)&0x1e0;v=NW(1);sr=fcmp2(sr,v,0x80,v-0x80);
   if(v==0x80){COMMIT(0x60d28,50,0x60d18,0x670e);break;}
   charge=102;if(v>=0x80){ND(0)=0u-ND(0);charge=106;}
   ADD_LONG(actor+4,ND(0));MASK_WORD(actor+4,0x1ff);COMMIT(0x60d28,charge,0x60d22,0x026d);break;
  case 0x60d28u:
   NEED(12);if(!eno_ram(NA(3),0xc))goto done;GROUP();v=eno_r2(NA(3)+0xa);sr=fnz2(sr,v);
   COMMIT(v?0x60d76:0x60d2e,v?22:20,0x60d2c,0x6648);break;
  case 0x60d2eu:
   NEED(150);GROUP();NA(0)=0x5fa4c;NW(2)=eno_r2(actor+0x3a);
   v=eno_r2(actor+0x3a);eno_w2(actor+0x3a,v+1);sr=fadd2(sr,v,1,v+1);MASK_WORD(actor+0x3a,0x1ff);
   NW(3)=NW(2);NW(2)=(u16)(NW(2)+0x80)&0x1fc;NW(3)&=0x1fc;
   ND(0)=(u32)(s32)(s16)eno_r2(NA(0)+NW(2)+2);sr=eno_lsl(sr,ND(0),6);ND(0)<<=6;
   ADD_LONG(actor+4,ND(0));MASK_WORD(actor+4,0x1ff);COMMIT(0x60d62,170,0x60d5c,0x026d);break;
  case 0x60d62u:
   NEED(58);a=NA(0)+(u32)(s32)(s16)NW(3)+2;if(!eno_read(a,2))goto done;GROUP();
   ND(1)=(u32)(s32)(s16)eno_r2(a);sr=eno_lsl(sr,ND(1),4);ND(1)<<=4;
   ADD_LONG(actor+8,ND(1));MASK_WORD(actor+8,0x1ff);COMMIT(0x60d74,78,0x60d6e,0x026d);break;
  case 0x60d76u:
   NEED(36);GROUP();ND(0)=0x4000;sr=fnz4(sr,ND(0));v=eno_r1(actor+0xd);sr=(sr&~4u)|((v&16)?0:4);
   if(v&16){COMMIT(0x60d86,38,0x60d82,0x6602);}
   else{ND(0)=0u-ND(0);sr=fsub4(sr,0,0x4000,ND(0));COMMIT(0x60d86,42,0x60d84,0x4480);}break;
  case 0x60d86u:
   NEED(24);GROUP();ADD_LONG(actor+4,ND(0));MASK_WORD(actor+4,0x1ff);COMMIT(0x60d90,44,0x60d8a,0x026d);break;
  default:goto done;
  }
  if(budget<=0)break;
 }
done:
 if(progress){cpu.pc=pc;cpu.ppc=last;cpu.ir=op;cpu.sr=sr;cpu.cycles_remaining=budget;}
 return progress;
#undef ND
#undef NW
#undef NA
#undef NEED
#undef GROUP
#undef COMMIT
#undef ADD_LONG
#undef SUB_LONG
#undef MASK_WORD
}
#endif
