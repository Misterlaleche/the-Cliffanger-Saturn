/* Read-only offline pins from the unchanged core. No overlay or board build. */
#include "m68k.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static unsigned char memory[0x200000];
static unsigned fc, access_count;
typedef struct { unsigned write,size,address,value; } Access;
static Access accesses[32];
static const unsigned pcs[]={
#include "probe_pcs.inc"
};
int er_poll_unchanged(unsigned pc){(void)pc;return 0;}
static void fc_observer(M68kCpu*c,unsigned value){(void)c;fc=value;}
static void observe(unsigned write,unsigned size,unsigned address,unsigned value){
 if((fc&3u)==2u)return;
 if(access_count>=32)abort();
 accesses[access_count++]=(Access){write,size,address,value};
}
static u8 read1(M68kCpu*c,u32 a){(void)c;if(a>=sizeof memory)abort();unsigned v=memory[a];observe(0,1,a,v);return v;}
static u16 read2(M68kCpu*c,u32 a){(void)c;if(a+1>=sizeof memory)abort();unsigned v=(memory[a]<<8)|memory[a+1];observe(0,2,a,v);return v;}
static u32 read4(M68kCpu*c,u32 a){unsigned hi=read2(c,a);return (hi<<16)|read2(c,a+2);}
static void write1(M68kCpu*c,u32 a,u8 v){(void)c;if(a<0x194000||a>=0x198000)abort();observe(1,1,a,v);memory[a]=v;}
static void write2(M68kCpu*c,u32 a,u16 v){(void)c;if(a<0x194000||a+1>=0x198000)abort();observe(1,2,a,v);memory[a]=v>>8;memory[a+1]=v;}
static void write4(M68kCpu*c,u32 a,u32 v){write2(c,a,v>>16);write2(c,a+2,v);}
static void put2(unsigned a,unsigned v){memory[a]=v>>8;memory[a+1]=v;}
static void put4(unsigned a,unsigned v){put2(a,v>>16);put2(a+2,v);}
static void prepare(M68kCpu*c,unsigned pc,unsigned ccr,unsigned variation){
 memset(memory+0x194000,0,0x4000);
 m68k_init(c,memory,sizeof memory);
 for(unsigned i=0;i<8;i++){c->d_regs[i].l=0x12340000u+i;c->a_regs[i].l=0x195200u;}
 c->a_regs[0].l=0x628ee;c->a_regs[5].l=0x195200;c->a_regs[6].l=0x194000;c->a_regs[7].l=0x197ff0;
 c->d_regs[0].l=0x12340004;c->d_regs[1].l=0x56788000;c->d_regs[7].l=0x11223344;
 c->pc=pc;c->ppc=0x11223344;c->ir=0xabcd;c->sr=0x2700u|ccr;
 c->cycles_remaining=10000;c->target_cycles=12345;c->fault_pc=0x11223344;c->fault_pc_valid=1;
 c->fc_cb=fc_observer;c->read8_cb=read1;c->read16_cb=read2;c->read32_cb=read4;c->write8_cb=write1;c->write16_cb=write2;c->write32_cb=write4;
 put4(0x195204,variation?0x01800001:0x00000001);
 put4(0x195208,variation?0x01ff8000:0x00800001);
 put2(0x195220,variation?0x8000:1);put2(0x195222,variation?0xffff:0);
 put2(0x195224,variation?0xff80:0x1c80);put2(0x195226,variation?0x0060:0);
 put2(0x19522c,1);put2(0x19522e,1);
 put2(0x1941ac,0);put4(0x195e2e,variation?0xffffffffu:0);memory[0x195e55]=variation?0x80:0;memory[0x195e70]=variation?1:0;
 put4(0x197ff0,0xc4ee);
 access_count=0;fc=0;
}
int main(int argc,char**argv){
 if(argc!=2)return 2;FILE*f=fopen(argv[1],"rb");if(!f||fread(memory,1,0x100000,f)!=0x100000)return 2;fclose(f);
 puts("pc\tvariation\tinitial_ccr\topcode\tnext_pc\tcost\tppc\tfault_pc\tfault_valid\tfinal_sr\td0\td1\ta0\ta7\tbus\ttarget_cycles\texception");
 for(unsigned i=0;i<sizeof pcs/sizeof *pcs;i++)for(unsigned v=0;v<2;v++)for(unsigned ccr=0;ccr<32;ccr++){
  M68kCpu c;prepare(&c,pcs[i],ccr,v);m68k_step(&c);
  printf("%06x\t%u\t%u\t%04x\t%06x\t%d\t%06x\t%08x\t%u\t%04x\t%08x\t%08x\t%08x\t%08x\t",pcs[i],v,ccr,c.ir,c.pc,10000-c.cycles_remaining,c.ppc,c.fault_pc,c.fault_pc_valid,c.sr,c.d_regs[0].l,c.d_regs[1].l,c.a_regs[0].l,c.a_regs[7].l);
  for(unsigned j=0;j<access_count;j++)printf("%s%c%u:%06x:%08x",j?",":"",accesses[j].write?'w':'r',accesses[j].size,accesses[j].address,accesses[j].value);
  printf("\t%d\t%d\n",c.target_cycles,c.exception_thrown);
 }
 return 0;
}
