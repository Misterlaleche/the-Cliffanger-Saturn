/* Compact 68000 execution for the board's ordinary RAM/immutable ROM path.
 * Accepted static translations retain priority. Unsupported/device/fault
 * cases return to the preserved core, without architectural changes.
 * The instruction body completes one original instruction; the bounded run
 * groups admitted instructions until the next required execution boundary.
 */
#ifndef ER09_FAST_CPU_INCLUDED
#define ER09_FAST_CPU_INCLUDED
#ifndef ER09_R1
#define ER09_R1 fr1
#endif
#ifndef ER09_R2
#define ER09_R2 fr2
#endif
#ifndef ER09_R4
#define ER09_R4 fr4
#endif
#ifndef ER09_W1
#define ER09_W1 fw1
#endif
#ifndef ER09_W2
#define ER09_W2 fw2
#endif
#ifndef ER09_W4
#define ER09_W4 fw4
#endif
#ifdef ER_SATURN
/* Entry validation proves the whole instruction lies in immutable ROM.
 * Force only the resident fetch inline: -Os otherwise outlines er_rom16
 * even though it is declared inline, paying a call for every guest word. */
static __attribute__((always_inline)) inline unsigned er09_fetch16(unsigned address)
{
 const unsigned char *page=er_pages[address>>11];
 return page?*(const unsigned short *)(page+(address&2047u)):er_rom16(address);
}
#define ER09_FETCH16(a) er09_fetch16(a)
#else
static inline unsigned rp_generic_fetch(unsigned a)
{unsigned old=rp_intent;rp_intent=RP_FETCH;rp_region_pc=cpu.pc;rp_fetch(0,a==cpu.pc);unsigned v=ER09_R2(a);rp_intent=old;return v;}
#define ER09_FETCH16(a) rp_generic_fetch(a)
#endif
static const unsigned char er09_sizes[4]={1,2,4,8};

typedef struct __attribute__((aligned(4))) {unsigned char kind,reg,update,cost;} Er11EaMeta;
typedef struct {u32 address,value,after;Er11EaMeta meta;} Er09Ea;
enum {ER09_D,ER09_A,ER09_MEM,ER09_IMM};

/* Size-dependent decode metadata in native byte order. All registers of
 * modes 0..6 share kind/update/cost; mode 7 selects a submode by register.
 * Copy one aligned word; the three address/value fields stay dynamic. */
#define ER11_PAIR(k,r,u,c,delta) {{k,r,u,c},{k,r,u,c+delta}}
#define ER11_REGS(k,u,c,d) ER11_PAIR(k,0,u,c,d),ER11_PAIR(k,1,u,c,d), \
 ER11_PAIR(k,2,u,c,d),ER11_PAIR(k,3,u,c,d),ER11_PAIR(k,4,u,c,d), \
 ER11_PAIR(k,5,u,c,d),ER11_PAIR(k,6,u,c,d),ER11_PAIR(k,7,u,c,d)
static const Er11EaMeta er11_metadata[64][2]={
 ER11_REGS(ER09_D,0,0,0),ER11_REGS(ER09_A,0,0,0),ER11_REGS(ER09_MEM,0,4,4),
 ER11_REGS(ER09_MEM,1,4,4),ER11_REGS(ER09_MEM,1,6,4),
 ER11_REGS(ER09_MEM,0,8,4),ER11_REGS(ER09_MEM,0,10,4),
 ER11_PAIR(ER09_MEM,0,0,8,4),ER11_PAIR(ER09_MEM,1,0,12,4),
 ER11_PAIR(ER09_MEM,2,0,8,4),ER11_PAIR(ER09_MEM,3,0,10,4),
 ER11_PAIR(ER09_IMM,4,0,4,4),ER11_PAIR(ER09_MEM,5,0,0,0),
 ER11_PAIR(ER09_MEM,6,0,0,0),ER11_PAIR(ER09_MEM,7,0,0,0)};
#undef ER11_REGS
#undef ER11_PAIR
_Static_assert(sizeof(Er11EaMeta)==4 && sizeof(Er09Ea)==16,"EA descriptor layout");

static inline unsigned er09_mask(unsigned size)
{return size==4?~0u:size==2?65535u:255u;}
static inline unsigned er09_nz(unsigned sr,unsigned value,unsigned size)
{
 unsigned mask=er09_mask(size),sign=size==4?0x80000000u:size==2?32768u:128u;
 return (sr&~15u)|(!(value&mask)?4u:0u)|((value&sign)?8u:0u);
}
static inline unsigned er09_math(unsigned sr,unsigned dest,unsigned source,unsigned result,unsigned size,unsigned operation)
{
 unsigned mask=er09_mask(size),sign=size==4?0x80000000u:size==2?32768u:128u;
 dest&=mask;source&=mask;result&=mask;
 unsigned flags=er09_nz(sr,result,size),carry;
 if(operation==1){
  carry=result<dest;flags|=(~(dest^source)&(dest^result)&sign)?2u:0u;
 }else{
  carry=dest<source;flags|=((dest^source)&(dest^result)&sign)?2u:0u;
 }
 flags|=carry;
 if(operation!=3)flags=(flags&~16u)|(carry<<4);
 return flags;
}
static __attribute__((noinline)) int er09_condition(unsigned sr,unsigned condition)
{
 unsigned c=sr&1u,z=sr&4u,nv=((sr>>3)^(sr>>1))&1u;
 switch(condition){
 case 0:return 1;case 1:return 0;case 2:return !(c|z);case 3:return !!(c|z);
 case 4:return !c;case 5:return c;case 6:return !z;case 7:return !!z;
 case 8:return !(sr&2u);case 9:return !!(sr&2u);
 case 10:return !(sr&8u);case 11:return !!(sr&8u);
 case 12:return !nv;case 13:return nv;case 14:return !(nv|z);default:return !!(nv|z);
 }
}
static inline int er09_span(unsigned address,unsigned size,int write)
{
 address&=0xffffffu;
 if(size!=1 && (address&1u))return 0;
 if(address>=0x194000u && address<=0x198000u-size)return 1;
 return !write && address<=0x100000u-size;
}
static inline u32 er09_ar(unsigned reg,unsigned changed,unsigned value)
{return reg==changed?value:A(reg);}

/* Decode both MOVE operands before committing either postincrement. The
 * overlay also applies to an address register used as the destination index.
 * access: 0 address only, 1 read, 2 write. No device access occurs here.
 */
static __attribute__((always_inline)) inline int er10_resolve(Er09Ea *e,unsigned code,unsigned size,
 unsigned *next,unsigned changed,unsigned changed_value,int access);
static __attribute__((always_inline)) inline int rp_impl_er10_resolve(Er09Ea *e,unsigned code,unsigned size,
 unsigned *next,unsigned changed,unsigned changed_value,int access)
{
 unsigned mode=(code>>3)&7u,reg=code&7u,ext,base;
 e->meta=er11_metadata[code&63u][size==4];
 if(mode<2){
  e->value=mode==0?D(reg):er09_ar(reg,changed,changed_value);return 1;
 }
 base=er09_ar(reg,changed,changed_value);
 switch(mode){
 case 2:e->address=base;break;
 case 3:e->address=base;e->after=base+((size==1&&reg==7)?2:size);break;
 case 4:e->address=base-((size==1&&reg==7)?2:size);e->after=e->address;break;
 case 5:e->address=base+(s32)(s16)ER09_FETCH16(*next);*next+=2;break;
 case 6:
  ext=ER09_FETCH16(*next);*next+=2;goto indexed;
 case 7:
  switch(reg){
  case 0:e->address=(s32)(s16)ER09_FETCH16(*next);*next+=2;break;
  case 1:e->address=((u32)ER09_FETCH16(*next)<<16)|ER09_FETCH16(*next+2);*next+=4;break;
  case 2:base=*next;e->address=base+(s32)(s16)ER09_FETCH16(*next);*next+=2;break;
  case 3:base=*next;ext=ER09_FETCH16(*next);*next+=2;goto indexed;
  case 4:
   if(access!=1)return 0;
   e->value=ER09_FETCH16(*next);*next+=2;
   if(size==4){e->value=(e->value<<16)|ER09_FETCH16(*next);*next+=2;}
   else e->value&=er09_mask(size);
   return 1;
  default:return 0;
  }
  break;
 default:return 0;
 }
 goto checked;
indexed:{
 unsigned index=(ext>>12)&7u;
 u32 value=(ext&0x8000u)?er09_ar(index,changed,changed_value):D(index);
 if(!(ext&0x800u))value=(s32)(s16)value;
 e->address=base+value+(s32)(s8)ext;
 }
checked:
 return !access || er09_span(e->address,size,access==2);
}
static __attribute__((always_inline)) inline int er10_resolve(Er09Ea *e,unsigned code,unsigned size,
 unsigned *next,unsigned changed,unsigned changed_value,int access)
{
 int result=rp_impl_er10_resolve(e,code,size,next,changed,changed_value,access);rp_decode(code,size,access,result);return result;
}
/* MOVE with two bus operands must validate both addresses before reading. */
static __attribute__((noinline)) int er09_ea(Er09Ea *e,unsigned code,unsigned size,
 unsigned *next,unsigned changed,unsigned changed_value,int access)
{
 return er10_resolve(e,code,size,next,changed,changed_value,access);
}
static __attribute__((always_inline)) inline unsigned er10_read_value(Er09Ea *e,unsigned size)
{
 unsigned value;
 if(e->meta.kind==ER09_MEM){
#ifdef ER_SATURN
  /* er09_ea already admitted the complete operand as Work RAM or ROM.
   * Ordinary RAM needs no second board dispatch or helper call. */
  unsigned address=e->address&0xffffffu;
  if(address>=0x194000u){
   const u8 *p=(const u8 *)board.ram+(address&0x3fffu);
   if(size==1)value=*p;
   else if(size==2)value=*(const u16 *)p;
   else if(!(address&3u))value=*(const ram_long *)p;
   else{const u16 *w=(const u16 *)p;value=((u32)w[0]<<16)|w[1];}
  }else
#endif
  value=size==1?ER09_R1(e->address):size==2?ER09_R2(e->address):ER09_R4(e->address);
  if(e->meta.update)A(e->meta.reg)=e->after;
 }else value=e->value;
 return value&er09_mask(size);
}
static __attribute__((noinline)) unsigned er09_read(Er09Ea *e,unsigned size)
{
 return er10_read_value(e,size);
}
/* The caller consumes this operand immediately. Only multi-operand MOVE
 * needs to supply an address register overlay while resolving a destination. */
static __attribute__((noinline)) int er10_operand(Er09Ea *e,unsigned code,unsigned size,
 unsigned *next,int access)
{
 if(!er10_resolve(e,code,size,next,8,0,access))return 0;
 e->value=er10_read_value(e,size);
 return 1;
}
static __attribute__((noinline)) void er09_write(Er09Ea *e,unsigned size,unsigned value,int low_first)
{
 if(e->meta.kind==ER09_D){
  if(size==4)D(e->meta.reg)=value;
  else if(size==2)cpu.d_regs[e->meta.reg].w=value;
  else D(e->meta.reg)=(D(e->meta.reg)&0xffffff00u)|(value&255u);
 }else if(e->meta.kind==ER09_A)A(e->meta.reg)=size==2?(s32)(s16)value:value;
 else{
#ifdef ER_SATURN
  /* Every admitted memory destination lies wholly in ordinary Work RAM.
   * Keep predecrement long stores low-word-first even when aligned. */
  u8 *p=(u8 *)board.ram+(e->address&0x3fffu);
  if(size==1)*p=value;
  else if(size==2)*(u16 *)p=value;
  else if(low_first){volatile u16 *w=(volatile u16 *)p;w[1]=value;w[0]=value>>16;}
  else if(!(e->address&3u))*(ram_long *)p=value;
  else{u16 *w=(u16 *)p;w[0]=value>>16;w[1]=value;}
#else
  if(size==1)ER09_W1(e->address,value);
  else if(size==2)ER09_W2(e->address,value);
  else if(low_first){ER09_W2(e->address+2,value);ER09_W2(e->address,value>>16);}
  else ER09_W4(e->address,value);
#endif
  if(e->meta.update)A(e->meta.reg)=e->after;
 }
}
static inline int er09_control(unsigned code)
{unsigned mode=(code>>3)&7,reg=code&7;return mode==2||mode==5||mode==6||(mode==7&&reg<4);}
static inline unsigned er09_control_cost(unsigned code,int jump)
{
 unsigned mode=(code>>3)&7,reg=code&7;
 if(mode==2)return jump?8:4;
 if(mode==6||(mode==7&&reg==3))return jump?14:12;
 if(mode==7&&reg==1)return 12;
 return jump?10:8;
}

static inline int er09_ready(unsigned pc)
{
 if((pc&1u)||pc>0xffff6u||cpu.cycles_remaining<=0||cpu.model!=M68K_MODEL_68000||
    cpu.stopped||cpu.nmi_pending||cpu.trace_pending||(cpu.sr&0x8000u)||
    cpu.irq_level>(int)((cpu.sr>>8)&7)||cpu.wait_bus||cpu.fc_cb||
    cpu.instr_hook_cb||cpu.pc_changed_cb)return 0;
 if((pc==0x4d66u&&cpu.ppc==0x4d70u)||(pc==0xb1c4u&&cpu.ppc==0xb1ccu))return 0;
 return 1;
}
#include "/workspace/scratch/5ff592c17efa/performance_recovery/work/project/logic/fast_fault.inc"
/* These two intervals have no possible earlier translator, raster or polling
 * entry. The frozen membership proof is checked by the candidate generator.
 * An opcode mismatch feeds the word already fetched to the generic executor. */
enum {ER11_PENDING=2,ER11_PREFIX_REJECT=3};
static __attribute__((noinline,optimize("Os"))) int er11_stream(unsigned pc,
 unsigned op,unsigned *pending);
static __attribute__((noinline,optimize("Os"))) int rp_impl_er11_stream(unsigned pc,
 unsigned op,unsigned *pending)
{
 unsigned sr=cpu.sr,a,src,dst,val,retired=0;
#define ER11_RETIRE(target,charge) do { \
 cpu.ppc=pc;cpu.ir=op;cpu.sr=sr;cpu.pc=(target);cpu.cycles_remaining-=(charge); \
 retired=1;if(cpu.cycles_remaining<=0)goto boundary;pc=cpu.pc; \
} while(0)
#define ER11_EXPECT(expected) do {op=ER09_FETCH16(pc);if(op!=(expected))goto miss;} while(0)
 if(pc!=0x9b20u){
  /* Unrolled 68000 scanline arithmetic interleaves SUB.L D1,(A0)+ with
   * MOVE.L D0,D1 and ADD.L D0,D1. Consume each actual opcode in order. */
  for(;;){
   if(op==0x9398u){
    a=A(0);if(!er09_span(a,4,1))goto reject;
    dst=ER09_R4(a);A(0)=a+4;src=D(1);val=dst-src;
    sr=fsub4(sr,dst,src,val);ER09_W4(a,val);
    ER11_RETIRE(pc+2,20);
   }else if(op==0x2200u){
    D(1)=D(0);sr=fnz4(sr,D(1));ER11_RETIRE(pc+2,4);
   }else if(op==0xd280u){
    dst=D(1);src=D(0);val=dst+src;D(1)=val;
    sr=fadd4(sr,dst,src,val);ER11_RETIRE(pc+2,8);
   }else goto miss;
   if(pc>=0x683fcu)goto boundary;
   op=ER09_FETCH16(pc);
  }
 }
 for(;;){
  if(op!=0x34d0u)goto miss;
  a=A(0);dst=A(2);
  if(!er09_span(a,2,0)||!er09_span(dst,2,1))goto reject;
  val=ER09_R2(a);ER09_W2(dst,val);A(2)=dst+2;sr=fnz2(sr,val);
  ER11_RETIRE(pc+2,12);

  ER11_EXPECT(0x3028u);
  a=(A(0)+(s32)(s16)ER09_FETCH16(pc+2))&0xffffffu;
  if(!er09_span(a,2,0))goto reject;
  val=ER09_R2(a);cpu.d_regs[0].w=val;sr=fnz2(sr,val);
  ER11_RETIRE(pc+4,12);

  ER11_EXPECT(0x3228u);
  a=(A(0)+(s32)(s16)ER09_FETCH16(pc+2))&0xffffffu;
  if(!er09_span(a,2,0))goto reject;
  val=ER09_R2(a);cpu.d_regs[1].w=val;sr=fnz2(sr,val);
  ER11_RETIRE(pc+4,12);

  ER11_EXPECT(0x9041u);
  dst=(u16)D(0);src=(u16)D(1);val=dst-src;
  sr=fsub2(sr,dst,src,val);cpu.d_regs[0].w=val;
  ER11_RETIRE(pc+2,4);

  ER11_EXPECT(0x34c0u);
  dst=A(2);if(!er09_span(dst,2,1))goto reject;
  val=(u16)D(0);ER09_W2(dst,val);A(2)=dst+2;sr=fnz2(sr,val);
  ER11_RETIRE(pc+2,8);

  ER11_EXPECT(0x34e8u);
  a=A(0)+(s32)(s16)ER09_FETCH16(pc+2);dst=A(2);
  if(!er09_span(a,2,0)||!er09_span(dst,2,1))goto reject;
  val=ER09_R2(a);ER09_W2(dst,val);A(2)=dst+2;sr=fnz2(sr,val);
  ER11_RETIRE(pc+4,16);

  ER11_EXPECT(0x91fcu);
  src=(u32)ER09_FETCH16(pc+2)<<16;src|=ER09_FETCH16(pc+4);
  A(0)-=src;ER11_RETIRE(pc+6,16);

  ER11_EXPECT(0x5343u);
  dst=(u16)D(3);val=dst-1;cpu.d_regs[3].w=val;sr=fsub2(sr,dst,1,val);
  ER11_RETIRE(pc+2,4);

  ER11_EXPECT(0x66e4u);
  if(sr&4u){ER11_RETIRE(pc+2,8);goto boundary;}
  ER11_RETIRE(0x9b20u,10);
  op=ER09_FETCH16(pc);
 }
miss:
 *pending=op;return ER11_PENDING;
reject:
 return retired?ER11_PREFIX_REJECT:0;
boundary:
 return 1;
#undef ER11_EXPECT
#undef ER11_RETIRE
}
static __attribute__((noinline,optimize("Os"))) int er11_stream(unsigned pc,
 unsigned op,unsigned *pending)
{
 unsigned token=rp_enter(RP_GENERIC_STREAM,pc,cpu.cycles_remaining);
 int result=rp_impl_er11_stream(pc,op,pending);
 
 rp_leave(token,cpu.cycles_remaining,result,cpu.pc);return result;
}

/* Only the rejected Dn -> d16(An) word MOVE reaches this helper.
 * er09_ea already consumed its real extension, without a guest data access.
 * Keep the original device write and finish this batch immediately after
 * the single retirement. Value 3 is the existing completed-prefix boundary
 * protocol, so er09_run synchronizes the fault latch without reading pending.
 */
static __attribute__((noinline,optimize("Os"))) int er12_deco_write_word(
 unsigned pc,unsigned op,unsigned address,unsigned value)
{
 address&=0xffffffu;
 if((address&1u)||!((address-0x198000u<0x4000u)||(address-0x1a0000u<0x4000u)))return 0;
 ER09_W2(address,value);
 cpu.pc=pc+4;cpu.ppc=pc;cpu.ir=op;cpu.sr=fnz2(cpu.sr,value);cpu.cycles_remaining-=12;
 return ER11_PREFIX_REJECT;
}

#include "/workspace/scratch/5ff592c17efa/performance_recovery/work/phase567/cpu/er_local_forms.inc"
static __attribute__((always_inline)) inline int er09_instruction(unsigned pc,unsigned op,unsigned *pending);
static __attribute__((always_inline)) inline int rp_impl_er09_instruction(unsigned pc,unsigned op,unsigned *pending)
{
 unsigned next=pc+2,sr=cpu.sr,cost=0;
 /* Branches use no effective-address fields. Resolve this frequent family
  * before materializing the ordinary opcode's mode/register/size fields. */
 if((op&0xf000u)==0x6000u){
  int displacement=(s8)op;
  unsigned condition=(op>>8)&15;
  if(!(op&255u)){displacement=(s16)ER09_FETCH16(next);next+=2;}
  int take=condition==6?!(sr&4u):condition==7?!!(sr&4u):
           condition==1||er09_condition(sr,condition);
  if(take){
   unsigned target=pc+2+displacement;
   if(target&1u)return 0;
   if(condition==1){
    unsigned stack=A(7)-4;if(!er09_span(stack,4,1))return 0;
    ER09_W4(stack,next);A(7)=stack;cost=18;
   }else cost=10;
   next=target;
  }else cost=(op&255u)?8:12;
  goto finish;
 }
 unsigned family=op>>12;
 if(family==4){
  if(op==0x4e71){cost=4;goto finish;}
  if(op==0x4e75){
   unsigned stack=A(7);if(!er09_span(stack,4,0)||((stack&0xffffffu)<0x194000u))return 0;
   unsigned target=ER09_R4(stack);if(target&1u)return 0;
   A(7)=stack+4;next=target;cost=16;goto finish;
  }
 }
 unsigned code=op&63u,mode=(op>>3)&7u,reg=op&7u,dreg=(op>>9)&7u;
 unsigned size=er09_sizes[(op>>6)&3u],source,dest,result,kind;
 Er09Ea ea,other;

 if(family>=1&&family<=3){
  unsigned dmode=(op>>6)&7u;
  size=family==1?1:family==3?2:4;
  if((dmode==1&&size==1)||(dmode==7&&dreg>1)||(mode==7&&reg>4))return 0;
  /* Register operands require no effective-address object or bus callback.
   * In particular, the dominant d16(An)->Dn form decodes only its source. */
  if(dmode<=1){
   if(size==1&&mode==5&&dmode==0){
   unsigned local_address=A(reg)+(s32)(s16)ER09_FETCH16(next);
   unsigned local_physical=local_address&0xffffffu;
   if(local_physical-0x194000u<0x4000u){
#ifdef ER_SATURN
    source=*((const u8 *)board.ram+(local_physical&0x3fffu));
#else
    source=ER09_R1(local_address);
#endif
    D(dreg)=(D(dreg)&0xffffff00u)|(source&255u);
    sr=fnz1(sr,source);next+=2;cost=12;ER_LOCAL_HIT(3);goto finish;
   }
   }
   /* Only MOVE reaches this word/displacement specialization; other
    * instruction families keep their existing dispatch cost. */
   if(size==2&&mode==5&&dmode==0){
    unsigned address=(A(reg)+(s32)(s16)ER09_FETCH16(next))&0xffffffu;
    if(address&1u)return 0;
    unsigned value;
    if(address-0x194000u<0x4000u){
#ifdef ER_SATURN
     value=board.ram[(address&0x3fffu)>>1];
#else
     value=ER09_R2(address);
#endif
    }else{
     if(address>=0x100000u)return 0;
     value=ER09_FETCH16(address);
    }
    cpu.d_regs[dreg].w=value;
    sr=fnz2(sr,value);next+=2;cost=12;goto finish;
   }
   if(mode<=1){source=mode==0?D(reg):A(reg);cost=4;}
   else{
    if(!er10_operand(&ea,code,size,&next,1))return 0;
    source=ea.value;cost=4+ea.meta.cost;
   }
   if(dmode==1)A(dreg)=size==2?(s32)(s16)source:source;
   else{
    if(size==4)D(dreg)=source;
    else if(size==2)cpu.d_regs[dreg].w=source;
    else D(dreg)=(D(dreg)&0xffffff00u)|(source&255u);
    sr=er09_nz(sr,source,size);
   }
   goto finish;
  }
  if(mode<=1){
   source=mode==0?D(reg):A(reg);
   if(size==2&&mode==0&&dmode==5){
   unsigned local_address=A(dreg)+(s32)(s16)ER09_FETCH16(next);
   unsigned local_physical=local_address&0xffffffu;
   if(!(local_physical&1u) && local_physical-0x194000u<=0x3ffeu){
#ifdef ER_SATURN
    *(u16 *)((u8 *)board.ram+(local_physical&0x3fffu))=source;
#else
    ER09_W2(local_address,source);
#endif
    sr=fnz2(sr,source);next+=2;cost=12;ER_LOCAL_HIT(2);goto finish;
   }
   }
   if(!er09_ea(&other,(dmode<<3)|dreg,size,&next,8,0,2)){
    if(size==2&&mode==0&&dmode==5)return er12_deco_write_word(pc,op,other.address,source);
    return 0;
   }
   er09_write(&other,size,source,dmode==4&&size==4);
   sr=er09_nz(sr,source,size);cost=other.meta.cost+(dmode==4?2:4);goto finish;
  }
  if(pending&&op==0x34d0u&&pc==0x9b20u)return er11_stream(pc,op,pending);
  if(!er09_ea(&ea,code,size,&next,8,0,1))return 0;
  if(!er09_ea(&other,(dmode<<3)|dreg,size,&next,ea.meta.update?ea.meta.reg:8,ea.meta.update?ea.after:0,2))return 0;
  source=er09_read(&ea,size);
  er09_write(&other,size,source,dmode==4&&size==4);
  if(dmode!=1)sr=er09_nz(sr,source,size);
  cost=ea.meta.cost+other.meta.cost+(dmode==4?2:4);
  goto finish;
 }
 switch(family){
 case 7:
  if(op&0x100u)return 0;
  D(dreg)=(s32)(s8)op;sr=er09_nz(sr,D(dreg),4);cost=4;break;
 case 5:
#ifdef ER13_HAVE_STREAM
  /* The opcode has already been read by the unchanged bounded executor.
   * Pending exists only in that executor; single-step keeps its12 path. */
  if(pending && op==0x536du && pc==0x6b82eu && er13_overlay_executor)
   return er13_stream_enter(pc,op,pending);
#endif
  if(size==8){
   unsigned condition=(op>>8)&15;
   if(mode==1){
    int displacement=(s16)ER09_FETCH16(next);next+=2;
    if(er09_condition(sr,condition)){cost=12;break;}
    result=(u16)(D(reg)-1);
    if(result!=65535){if((pc+2+displacement)&1u)return 0;next=pc+2+displacement;cost=10;}
    else cost=14;
    cpu.d_regs[reg].w=result;break;
   }
   if(mode==7&&reg>1)return 0;
   if(!er09_ea(&ea,code,1,&next,8,0,2))return 0;
   result=er09_condition(sr,condition)?255:0;
   er09_write(&ea,1,result,0);cost=ea.meta.cost+(mode==0?(result?6:4):8);break;
  }
  if((mode==1&&size==1)||(mode==7&&reg>1))return 0;
  source=dreg?dreg:8;
  if(mode==1){A(reg)=(op&0x100)?A(reg)-source:A(reg)+source;cost=8;break;}
  if(!er10_operand(&ea,code,size,&next,2))return 0;
  dest=ea.value;kind=(op&0x100)?2:1;
  result=kind==1?dest+source:dest-source;
  sr=er09_math(sr,dest,source,result,size,kind);er09_write(&ea,size,result,0);
  cost=ea.meta.cost+(mode==0?(size==4?8:4):(size==4?12:8));break;
 case 0:
#ifdef ER13_HAVE_STREAM
  if(pending && op==0x0c52u && pc==0x68716u && er13_overlay_executor)
   return er13_stream_enter(pc,op,pending);
#endif
  kind=(op>>8)&15u;
  if((op&0x100u)||kind==8){
   unsigned bit,sub=(op>>6)&3;
   if(mode==1||(mode==7&&reg>(sub?1u:4u))||(kind==8&&mode==7&&reg==4))return 0;
   if(kind==8){bit=ER09_FETCH16(next);next+=2;}else bit=D(dreg);
   size=mode==0?4:1;bit&=size==4?31:7;
   if(!er10_operand(&ea,code,size,&next,sub?2:1))return 0;
   dest=ea.value;sr=(sr&~4u)|((dest&(1u<<bit))?0u:4u);
   if(sub){result=sub==1?dest^(1u<<bit):sub==2?dest&~(1u<<bit):dest|(1u<<bit);er09_write(&ea,size,result,0);}
   if(kind==8)cost=mode==0?(sub==0?10:sub==2?12:10)+(sub&&bit>=16?2:0):(sub?12:8);
   else cost=mode==0?(sub==0?6:sub==2?8:6)+(sub&&bit>=16?2:0):(sub?8:(mode==7&&reg==4?6:4));
   cost+=ea.meta.cost;break;
  }
  if(size==8||!(kind==0||kind==2||kind==4||kind==6||kind==10||kind==12)||
     mode==1||(mode==7&&reg>1))return 0;
  source=ER09_FETCH16(next);next+=2;
  if(size==4){source=(source<<16)|ER09_FETCH16(next);next+=2;}else source&=er09_mask(size);
  if(kind==2&&size==2){
   if(mode==0){
   result=(u16)D(reg)&source;cpu.d_regs[reg].w=result;
   sr=fnz2(sr,result);cost=8;ER_LOCAL_HIT(0);goto finish;
   }
   if(mode==5){
   unsigned local_address=A(reg)+(s32)(s16)ER09_FETCH16(next);
   unsigned local_physical=local_address&0xffffffu;
   if(!(local_physical&1u) && local_physical-0x194000u<=0x3ffeu){
#ifdef ER_SATURN
    u16 *local_p=(u16 *)((u8 *)board.ram+(local_physical&0x3fffu));
    result=*local_p&source;*local_p=result;
#else
    result=ER09_R2(local_address)&source;ER09_W2(local_address,result);
#endif
    sr=fnz2(sr,result);next+=2;cost=20;ER_LOCAL_HIT(1);goto finish;
   }
   }
  }
  if(!er10_operand(&ea,code,size,&next,kind==12?1:2))return 0;
  dest=ea.value;
  if(kind==4||kind==12){result=dest-source;sr=er09_math(sr,dest,source,result,size,kind==12?3:2);}
  else if(kind==6){result=dest+source;sr=er09_math(sr,dest,source,result,size,1);}
  else{result=kind==0?dest|source:kind==2?dest&source:dest^source;sr=er09_nz(sr,result,size);}
  if(kind!=12)er09_write(&ea,size,result,0);
  if(kind==12)cost=size==4?(mode==0?6:4):4;
  else cost=mode==0?(size==4?8:4):(size==4?12:8);
  cost+=ea.meta.cost+(size==4?8:4);break;
 case 13:
  if(size==2&&mode==0&&!(op&0x100u)){
   source=(u16)D(reg);dest=(u16)D(dreg);result=dest+source;
   cpu.d_regs[dreg].w=result;sr=fadd2(sr,dest,source,result);
   cost=4;ER_LOCAL_HIT(5);goto finish;
  }
  if(size==4&&mode==5&&(op&0x100u)){
   unsigned local_address=A(reg)+(s32)(s16)ER09_FETCH16(next);
   unsigned local_physical=local_address&0xffffffu;
   if(!(local_physical&1u) && local_physical-0x194000u<=0x3ffcu){
#ifdef ER_SATURN
    u8 *local_p=(u8 *)board.ram+(local_physical&0x3fffu);
    if(!(local_physical&3u))dest=*(const ram_long *)local_p;
    else{const u16 *local_w=(const u16 *)local_p;dest=((u32)local_w[0]<<16)|local_w[1];}
#else
    dest=ER09_R4(local_address);
#endif
    source=D(dreg);result=dest+source;
#ifdef ER_SATURN
    if(!(local_physical&3u))*(ram_long *)local_p=result;
    else{u16 *local_w=(u16 *)local_p;local_w[0]=result>>16;local_w[1]=result;}
#else
    ER09_W4(local_address,result);
#endif
    sr=fadd4(sr,dest,source,result);next+=2;cost=24;ER_LOCAL_HIT(4);goto finish;
   }
  }
  /* Other ADD shapes retain the common arithmetic path below. */
 case 8:case 9:case 11:case 12:{
  unsigned opmode=(op>>6)&7,dir=opmode>=4,addr=opmode==3||opmode==7;
  if(addr){
   if(family!=9&&family!=11&&family!=13)return 0;
   size=opmode==3?2:4;
   if(mode==7&&reg>4)return 0;
   if(!er10_operand(&ea,code,size,&next,1))return 0;
   source=ea.value;if(size==2)source=(s32)(s16)source;
   dest=A(dreg);result=family==13?dest+source:dest-source;
   if(family==11)sr=er09_math(sr,dest,source,result,4,3);else A(dreg)=result;
   cost=ea.meta.cost+(family==11?6:size==2?8:(mode<=1||(mode==7&&reg==4))?8:6);break;
  }
  size=er09_sizes[opmode&3u];
  if(dir&&mode<2){
   if(family!=11||mode==1)return 0; /* X/BCD/EXG/CMPM stay in the core. */
  }
  if((dir&&mode==7&&reg>1)||(!dir&&((mode==1&&size==1)||(mode==7&&reg>4))))return 0;
  if((family==8||family==12)&&mode==1)return 0;
  if(pending&&op==0x9398u&&pc-0x6836cu<0x90u)return er11_stream(pc,op,pending);
  if(!er10_operand(&ea,code,size,&next,dir?2:1))return 0;
  unsigned operand=ea.value,data=D(dreg)&er09_mask(size);
  source=dir?data:operand;dest=dir?operand:data;
  if(family==9||(family==11&&!dir)){result=dest-source;sr=er09_math(sr,dest,source,result,size,family==11?3:2);}
  else if(family==13){result=dest+source;sr=er09_math(sr,dest,source,result,size,1);}
  else{result=family==8?dest|source:family==12?dest&source:dest^source;sr=er09_nz(sr,result,size);}
  if(family!=11||dir){
   if(dir)er09_write(&ea,size,result,0);
   else{other.meta.kind=ER09_D;other.meta.reg=dreg;er09_write(&other,size,result,0);}
  }
  if(family==11&&!dir)cost=size==4?6:4;
  else if(dir)cost=mode==0?(size==4?8:4):(size==4?12:8);
  else cost=size==4?(mode<=1||(mode==7&&reg==4)?8:6):4;
  cost+=ea.meta.cost;break;
 }
 case 4:
  if((op&0xfff8u)==0x4840u){result=(D(reg)<<16)|(D(reg)>>16);D(reg)=result;sr=er09_nz(sr,result,4);cost=4;break;}
  if((op&0xffb8u)==0x4880u){
   if(op&0x40u){D(reg)=(s32)(s16)D(reg);size=4;}else{cpu.d_regs[reg].w=(s16)(s8)D(reg);size=2;}
   sr=er09_nz(sr,D(reg),size);cost=4;break;
  }
  if((op&0xf1c0u)==0x41c0u||(op&0xffc0u)==0x4840u||(op&0xff80u)==0x4e80u){
   int jump=(op&0xff80u)==0x4e80u;
   int push=(op&0xffc0u)==0x4840u||(jump&&!(op&0x40u));
   unsigned address;
   if(code==58u){address=next+(s32)(s16)ER09_FETCH16(next);next+=2;}
   else{if(!er09_control(code)||!er09_ea(&ea,code,2,&next,8,0,0))return 0;address=ea.address;}
   if(jump&&(address&1u))return 0;
   if(push){
    unsigned stack=A(7)-4;if(!er09_span(stack,4,1))return 0;
    ER09_W4(stack,jump?next:address);A(7)=stack;
   }
   if(jump)next=address;else if(!push)A(dreg)=address;
   cost=er09_control_cost(code,jump)+(push?8:0);break;
  }
  kind=(op>>8)&15u;
  if(size==8||!(kind==2||kind==4||kind==6||kind==10)||mode==1||(mode==7&&reg>1))return 0;
  if(!er10_operand(&ea,code,size,&next,kind==10?1:2))return 0;
  dest=ea.value;
  /* Preserve the oracle's two reads for a memory CLR. Neither may be
   * silently removed if this path is later extended to another bus region. */
  if(kind==2&&ea.meta.kind==ER09_MEM){
   if(size==1)(void)ER09_R1(ea.address);
   else if(size==2)(void)ER09_R2(ea.address);
   else (void)ER09_R4(ea.address);
  }
  result=kind==2?0:kind==4?0u-dest:kind==6?~dest:dest;
  sr=kind==4?er09_math(sr,0,dest,result,size,2):er09_nz(sr,result,size);
  if(kind!=10)er09_write(&ea,size,result,0);
  cost=ea.meta.cost+(kind==10?4:mode==0?(size==4?6:4):(size==4?12:8));break;
 case 14:{
  unsigned count,type,left=(op>>8)&1u,mem=size==8;
  if(mem){
   if(mode<2||(mode==7&&reg>1))return 0;
   size=2;count=1;type=(op>>9)&3u;
   if(!er10_operand(&ea,code,size,&next,2))return 0;
   dest=ea.value;cost=8+ea.meta.cost;
  }else{
   count=(op&32u)?D(dreg)&63u:dreg?dreg:8u;type=(op>>3)&3u;
   dest=D(reg)&er09_mask(size);cost=(size==4?8:6)+2*count;
   ea.meta.kind=ER09_D;ea.meta.reg=reg;
  }
  unsigned bits=size*8,mask=er09_mask(size),sign=1u<<(bits-1);
  unsigned carry=0,overflow=0,extend=(sr>>4)&1u;
  result=dest;
  if(!count){
   if(type==2)carry=extend;
  }else if(type<2){
   if(left){
    carry=count<=bits?((dest>>(bits-count))&1u):0;
    result=count<bits?(dest<<count)&mask:0;
    if(type==0)overflow=count>=bits?dest!=0:((dest^(dest<<1))&mask&(mask<<(bits-count)))!=0;
   }else{
    carry=count<=bits?(dest>>(count-1))&1u:(type==0&&!!(dest&sign));
    if(type==0){
     s32 value=size==1?(s8)dest:size==2?(s16)dest:(s32)dest;
     result=count<bits?(u32)(value>>count)&mask:(dest&sign?mask:0);
    }else result=count<bits?dest>>count:0;
   }
   extend=carry;
  }else if(type==3){
   unsigned rotate=count&(bits-1);
   if(rotate)result=left?((dest<<rotate)|(dest>>(bits-rotate)))&mask:
                              ((dest>>rotate)|(dest<<(bits-rotate)))&mask;
   carry=left?result&1u:!!(result&sign);
  }else{
   unsigned rotate=count;while(rotate>=bits+1)rotate-=bits+1;
   while(rotate--){
    carry=left?!!(result&sign):result&1u;
    result=left?((result<<1)|extend)&mask:(result>>1)|(extend?sign:0);
    extend=carry;
   }
   carry=extend;
  }
  sr=er09_nz(sr,result,size)|carry|(overflow?2u:0u);
  if(count&&type!=3)sr=(sr&~16u)|(extend<<4);
  er09_write(&ea,size,result,0);break;
 }
 default:return 0;
 }
finish:
 cpu.pc=next;cpu.ppc=pc;cpu.ir=op;cpu.sr=sr;cpu.cycles_remaining-=cost;
 return 1;
}
static __attribute__((always_inline)) inline int er09_instruction(unsigned pc,unsigned op,unsigned *pending)
{
 int budget=cpu.cycles_remaining;rp_region_pc=pc;
 unsigned token=rp_enter(RP_GENERIC_INSTRUCTION,pc,budget);
 int delegated=pending && ((op==0x34d0u && pc==0x9b20u) ||
   (op==0x9398u && pc-0x6836cu<0x90u)
#ifdef ER13_HAVE_STREAM
   || (er13_overlay_executor && ((op==0x536du && pc==0x6b82eu) || (op==0x0c52u && pc==0x68716u)))
#endif
 );
 int result=rp_impl_er09_instruction(pc,op,pending);
 rp_instruction(pc,op,result,delegated,budget-cpu.cycles_remaining);
 rp_leave(token,cpu.cycles_remaining,result,cpu.pc);return result;
}
/* Exposed inside this translation unit for the independent single-step
 * oracle. Production uses the same body inside the bounded run below. */
static inline int er09_step(unsigned pc)
{
 if(!er09_ready(pc)||!er09_instruction(pc,ER09_FETCH16(pc),0))return 0;
 er09_sync_fault(cpu.ppc,cpu.ir);
 return 1;
}

#define ER09_HAVE_RUN 1
static __attribute__((noinline,optimize("Os"))) int er09_run(unsigned pc);
static __attribute__((noinline,optimize("Os"))) int rp_impl_er09_run(unsigned pc)
{
 if(!er09_ready(pc))return 0;
 int progressed=0;
 do{
  unsigned op=ER09_FETCH16(pc),pending;
execute:;
  int result=er09_instruction(pc,op,&pending);
  if(result!=1){
   if(!result)break;
   progressed=1;pc=cpu.pc;
   if(result==ER11_PREFIX_REJECT)break;
   op=pending;goto execute;
  }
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
static __attribute__((noinline,optimize("Os"))) int er09_run(unsigned pc)
{
 unsigned token=rp_enter(RP_GENERIC_RUN,pc,cpu.cycles_remaining);
 rp_last_generic_result=99;
 int result=rp_impl_er09_run(pc);
 unsigned next=cpu.pc,why=RP_X_RUN_OTHER;
 if(cpu.cycles_remaining<=0)why=RP_X_RUN_BUDGET;
 else if((next==0x4d66u&&cpu.ppc==0x4d70u)||(next==0xb1c4u&&cpu.ppc==0xb1ccu))why=RP_X_RUN_POLL;
 else if(next<0x68400u&&(er_legacy_buckets_exact[next>>4]&er_legacy_masks[(next>>1)&7u]))why=RP_X_RUN_LEGACY;
 else if((next>=0x68ff2u&&next<0x69370u)&&(next<0x6904eu||(next>=0x69298u&&next<0x692c8u)||(next>=0x692d4u&&next<0x69304u)||next>=0x69310u))why=RP_X_RUN_PHASE2;
 else if(next>=0xb920u&&next<0xb94eu)why=RP_X_RUN_RASTER;
 else if(rp_last_generic_result==3)why=RP_X_RUN_PREFIX;
 else if(!result||rp_last_generic_result==0)why=RP_X_RUN_DECLINE;
 rp_extra(why,1);rp_leave(token,cpu.cycles_remaining,result,next);return result;
}
#endif
