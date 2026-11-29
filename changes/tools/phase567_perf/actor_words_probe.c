/* Real public actor entry, original ROM resolver and literal operand effects.
 * Count actual resolver invocations, without replacing their returned data. */
#define main original_main
#include "differential.c"
#undef main

extern int erov_entry(u32,const Er13OverlayContext *,u32,unsigned *);
static Er13Read16 real_rom16;
static unsigned resolved[64],nresolved;
static u16 counted_rom16(u32 address)
{
 if(nresolved>=64)abort();
 resolved[nresolved++]=address;
 return real_rom16(address);
}
static void setup_words(unsigned pc,unsigned a0,unsigned d0)
{
 prepare(pc,1,1,a0,0x195fb0u);
 cpu.a_regs[5].l=0x195200u;cpu.a_regs[6].l=0x194000u;
 cpu.d_regs[0].l=d0;cpu.d_regs[1].l=0xabcd1234u;cpu.sr=0x271fu;
 board.ram[(0x195220u-0x194000u)/2]=0x8001u;
 count=0;nresolved=0;
}
static int one(unsigned which)
{
 unsigned pc=(unsigned[]){0x62b5cu,0x62bb4u,0x62c4eu}[which];
 setup_words(pc,which==1?0x62b50u:0x62b56u,which==0?0x1234abcdu:which==1?4u:0u);
 Er13OverlayContext ctx=er13_overlay_context;
 ctx.r2=cr2;ctx.r4=cr4;ctx.w2=cw2;ctx.w4=cw4;
 real_rom16=ctx.rom16;ctx.rom16=counted_rom16;
 int hit=erov_entry(pc,&ctx,0,0);
 unsigned wanted_pc=(unsigned[]){0x62b60u,0x62bb8u,0x62c54u}[which];
 unsigned wanted_ir=(unsigned[]){0x302du,0x3230u,0x2b70u}[which];
 int debt=(int[]){-11,-13,-29}[which];
 int ok=hit==1&&cpu.pc==wanted_pc&&cpu.ppc==pc&&cpu.ir==wanted_ir&&cpu.cycles_remaining==debt;
 if(which==0)ok=ok&&cpu.d_regs[0].l==0x12348001u&&cpu.sr==0x2718u&&count==1&&accesses[0].w==0&&accesses[0].a==0x195220u&&accesses[0].v==0x8001u;
 else if(which==1)ok=ok&&cpu.d_regs[1].l==0xabcd1b7cu&&cpu.sr==0x2710u&&count==1&&accesses[0].w==0&&accesses[0].a==0x62b56u&&accesses[0].v==0x1b7cu;
 else ok=ok&&cpu.sr==0x2710u&&count==4&&
   accesses[0].w==0&&accesses[0].a==0x62b56u&&accesses[0].v==0x1b7cu&&
   accesses[1].w==0&&accesses[1].a==0x62b58u&&accesses[1].v==1u&&
   accesses[2].w==1&&accesses[2].a==0x19520cu&&accesses[2].v==0x1b7cu&&
   accesses[3].w==1&&accesses[3].a==0x19520eu&&accesses[3].v==1u&&
   board.ram[(0x19520cu-0x194000u)/2]==0x1b7cu&&board.ram[(0x19520eu-0x194000u)/2]==1u;
 printf("%s{\"case\":%u,\"state_ok\":%s,\"rom_resolutions\":[",which?",":"",which,ok?"true":"false");
 for(unsigned i=0;i<nresolved;i++)printf("%s%u",i?",":"",resolved[i]);
 printf("],\"data_accesses\":%u}",count);
 return ok;
}
int main(void)
{
 FILE*f=fopen("project/cd/PROGRAM.BIN","rb");
 if(!f||fread(rom_data,1,sizeof rom_data,f)!=sizeof rom_data)return 2;
 fclose(f);
 printf("{\"cases\":[");int ok=1;
 for(unsigned i=0;i<3;i++)ok=one(i)&&ok;
 puts("]}");return ok?0:1;
}
