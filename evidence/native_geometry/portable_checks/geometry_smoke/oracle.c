/* Geometry oracle. Reference decoder and its comparisons are independently
 * pinned. Candidate data operations never calculate expected results.
 * Both direct retirement and the bounded private-gated run are compared. */
#include "board.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct {unsigned w,n,a,v;} GeometryAccess;
static GeometryAccess events[16384],expected_events[16384];
static unsigned event_count,group_count,groups_seen[4096],cases,hits,declines,steps,scenario;
static unsigned char image[0x100000];
static void data_event(unsigned w,unsigned n,unsigned a,unsigned v)
{
 if(event_count>=16384)abort();
 events[event_count++]=(GeometryAccess){w,n,a,v};
}
static u8 geometry_r1(u32);
static u16 geometry_r2(u32);
static u32 geometry_r4(u32);
static void geometry_w1(u32,u8);
static void geometry_w2(u32,u16);
static void geometry_w4(u32,u32);
#define ER09_R1 geometry_r1
#define ER09_R2 geometry_r2
#define ER09_R4 geometry_r4
#define ER09_W1 geometry_w1
#define ER09_W2 geometry_w2
#define ER09_W4 geometry_w4
#include "oracle_board.inc"
static u8 geometry_r1(u32 a){u8 v=fr1(a);data_event(0,1,a,v);return v;}
static u16 geometry_r2(u32 a){u16 v=fr2(a);data_event(0,2,a,v);return v;}
static u32 geometry_r4(u32 a){unsigned hi=geometry_r2(a);return (hi<<16)|geometry_r2(a+2);}
static void geometry_w1(u32 a,u8 v){data_event(1,1,a,v);fw1(a,v);}
static void geometry_w2(u32 a,u16 v){data_event(1,2,a,v);fw2(a,v);}
static void geometry_w4(u32 a,u32 v){geometry_w2(a,v>>16);geometry_w2(a+2,v);}
#define ER_NATIVE_GEOMETRY_GROUP(id) do{++group_count;++groups_seen[(id)&4095u];}while(0)
#define ER_NATIVE_GEOMETRY_DATA(k,a,v) data_event(((k)>>8)&1u,(k)&255u,a,v)
#include "er_native_geometry.inc"
#include "integrated_run.inc"
int erov_entry(unsigned pc,const Er13OverlayContext *c,unsigned op,unsigned *pending)
{(void)pc;(void)c;(void)op;(void)pending;return 0;}

typedef struct {
 M68kCpu c;Board b;unsigned short ports[2][128],regs[4];
 unsigned char device[8];unsigned dirty[14],generation;
 ErRasterFrame frame;unsigned short rows[2][512];
} Snapshot;
static void take(Snapshot*s){
 memset(s,0,sizeof *s);s->c=cpu;s->b=board;memcpy(s->ports,banks,sizeof banks);
 s->regs[0]=bx;s->regs[1]=bmask;s->regs[2]=latchaddr;s->regs[3]=latchdata;
 s->device[0]=bank;s->device[1]=latched;s->device[2]=region;s->device[3]=raster;
 s->device[4]=irqmode;s->device[5]=irqv;s->device[6]=irqr;s->device[7]=vblank;
 memcpy(s->dirty,map_dirty,sizeof map_dirty);memcpy(s->dirty+8,er_row_dirty,sizeof er_row_dirty);
 memcpy(s->dirty+12,er_pal_dirty,sizeof er_pal_dirty);s->generation=pal_generation;
 s->frame=raster_frame;memcpy(s->rows,raster_visible_rows,sizeof raster_visible_rows);
}
static void restore(const Snapshot*s){
 cpu=s->c;board=s->b;memcpy(banks,s->ports,sizeof banks);
 bx=s->regs[0];bmask=s->regs[1];latchaddr=s->regs[2];latchdata=s->regs[3];
 bank=s->device[0];latched=s->device[1];region=s->device[2];raster=s->device[3];
 irqmode=s->device[4];irqv=s->device[5];irqr=s->device[6];vblank=s->device[7];
 memcpy(map_dirty,s->dirty,sizeof map_dirty);memcpy(er_row_dirty,s->dirty+8,sizeof er_row_dirty);
 memcpy(er_pal_dirty,s->dirty+12,sizeof er_pal_dirty);pal_generation=s->generation;
 raster_frame=s->frame;memcpy(raster_visible_rows,s->rows,sizeof raster_visible_rows);
}
static void p2(unsigned a,unsigned v){if(a>=0x194000&&a<=0x197ffe&&!(a&1))board.ram[(a-0x194000)/2]=v;}
static void p4(unsigned a,unsigned v){p2(a,v>>16);p2(a+2,v);}
static void p1(unsigned a,unsigned v){if(a>=0x194000&&a<0x198000){unsigned i=(a-0x194000)/2,w=board.ram[i];board.ram[i]=(a&1)?(w&0xff00)|(v&255):(w&255)|((v&255)<<8);}}
static unsigned randword=0x81932902u;
static unsigned random_word(void){randword^=randword<<13;randword^=randword>>17;randword^=randword<<5;return randword;}
static int geometry_wait(M68kCpu *c,u32 address,M68kSize size,bool write)
{(void)c;(void)address;(void)size;(void)write;return 0;}
static void setup(unsigned pc,unsigned variant,unsigned ccr,int budget)
{
 board_reset(image,0x7fbf);
 for(unsigned i=0;i<0x2000;i++)board.ram[i]=(u16)(i*37u+0x4321u+variant*13u);
 for(unsigned i=0;i<8;i++){cpu.d_regs[i].l=0xa5800000u+i*0x10101u;cpu.a_regs[i].l=0;}
 cpu.pc=pc;cpu.ppc=pc-2;cpu.ir=0x4e71;cpu.sr=0x2700|(ccr&31u);
 cpu.cycles_remaining=budget;cpu.target_cycles=0x123456;
 cpu.fault_pc=0xa55a1202;cpu.fault_pc_valid=variant&1;
 cpu.fault_bus_word=0xbeef;cpu.fault_bus_word_valid=(variant>>1)&1;
 cpu.fault_address=0xface;cpu.fault_ir=0xabcd;cpu.fault_ssw=0x55aa;
 unsigned actor=0x195200;
 if(scenario==1)actor=0x194000;
 if(scenario==2)actor=0x19410e;
 if(scenario==3)actor=0x194140;
 if(scenario==10)actor=0x197f92;
 cpu.a_regs[0].l=0x196100;cpu.a_regs[1].l=0x196900;
 cpu.a_regs[2].l=0x197100;cpu.a_regs[3].l=0x197300;
 cpu.a_regs[4].l=0x196000;cpu.a_regs[5].l=actor;
 cpu.a_regs[6].l=0x194000;cpu.a_regs[7].l=0x197f00;
 cpu.d_regs[0].l=0x32450007;cpu.d_regs[1].l=0xabcd0011;
 cpu.d_regs[2].w=(variant&4)?0xffff:0;
 cpu.d_regs[3].w=(variant&4)?0x8000:0x180;
 cpu.d_regs[4].w=(variant&4)?0x7fff:0x180;
 cpu.d_regs[5].w=(variant&4)?0xffff:0;
 cpu.d_regs[6].l=(variant&2)?0xfeff:0;
 cpu.d_regs[7].l=(variant&4)?0xa5a58000u:0;
 p4(0x197f00,0x2f1a);p4(actor+0xc,0x196018);
 p1(actor+0x10,(variant&2)?0x20:0);p2(actor+0x14,variant&4?0xffff:0);p2(actor+0x16,0);
 p2(0x1941a0,(variant&1)?0x100:0);p2(0x1941a2,0);
 p2(0x1941b0,0);p2(0x1941b2,(variant&2)?0x100:0);
 p2(0x1941ac,(variant&2)?0x10:0);p2(0x1941bc,(variant&2)?0x10:0);
 p2(0x194172,(variant&1)?0x80:0x180);p2(0x194174,0x180);
 p2(0x194176,0x180);p2(0x194178,(variant&2)?0x80:0x180);
 for(unsigned i=0;i<6;i++){p2(0x196000+i*4,(variant==7&&i&1)?0x8000:variant&4?0xffff:i);p2(0x196002+i*4,i*3);}
 if(variant==3)for(unsigned i=0;i<0x800;i+=2)p2(0x196100+i,0);
 switch(scenario){
 case 4:cpu.a_regs[4].l=actor+0x14;p4(actor+0xc,actor+0x14+0x18);break;
 case 5:cpu.a_regs[4].l=0x194170;p4(actor+0xc,0x194188);break;
 case 6:cpu.a_regs[0].l=actor+0x14;break;
 case 7:cpu.a_regs[2].l=actor+0x62;cpu.d_regs[2].w=cpu.d_regs[4].w=0;break;
 case 8:cpu.a_regs[3].l=actor+0x62;cpu.d_regs[2].w=cpu.d_regs[4].w=0;break;
 case 9:cpu.a_regs[7].l=actor+0x62;p4(actor+0x62,0x2f1a);break;
 case 11:cpu.a_regs[5].l=actor+1;break;
 case 12:cpu.a_regs[5].l=actor+0x1000000;break;
 case 13:cpu.a_regs[6].l=0x1194000;break;
 case 14:cpu.a_regs[4].l=0xffffe;break;
 case 15:cpu.a_regs[0].l=0x198000;break;
 case 16:cpu.a_regs[2].l=0x198000;break;
 case 17:p4(0x197f00,0x2f1b);break;
 case 18:cpu.a_regs[7].l=0x197ffe;break;
 case 19:cpu.a_regs[0].l=0x1000000+0x196100;break;
 case 20:cpu.a_regs[4].l=0x196001;break;
 case 21:cpu.a_regs[2].l=0xfffff;cpu.d_regs[2].w=cpu.d_regs[4].w=0;break;
 case 22:cpu.operand_program_space=1;break;
 case 23:cpu.exception_thrown=1;break;
 case 24:cpu.in_address_error=1;break;
 case 25:cpu.in_bus_error=1;break;
 case 26:cpu.fault_program_access=1;break;
 case 27:cpu.fault_valid=1;break;
 case 28:cpu.group0_fault=1;break;
 case 29:cpu.fault_trap_active=1;break;
 case 30:cpu.memory_callback_state=1;break;
 case 31:cpu.d_regs[2].w=1;p2(0x1941ac,1);break;
 case 32:cpu.d_regs[3].w=1;p2(0x1941bc,1);break;
 case 33:cpu.stopped=1;break;
 case 34:cpu.nmi_pending=1;break;
 case 35:cpu.trace_pending=1;break;
 case 36:cpu.sr|=0x8000;break;
 case 37:cpu.sr&=~0x700;cpu.irq_level=7;break;
 case 38:cpu.wait_bus=geometry_wait;break;
 case 39:cpu.model=M68K_MODEL_68010;break;
 case 40:cpu.a_regs[7].l=0x19416e;p4(0x19416e,0x2f1a);break;
 }
 er_scale_install_trusted(erov_entry);
 event_count=0;group_count=0;
}
static void report(void)
{
 unsigned covered=0;for(unsigned i=0;i<4096;i++)covered+=groups_seen[i]!=0;
 printf("{\"cases\":%u,\"hits\":%u,\"declines\":%u,\"original_steps\":%u,\"groups\":%u,\"group_heads\":[",cases,hits,declines,steps,covered);
 unsigned comma=0;for(unsigned i=0;i<4096;i++)if(groups_seen[i]){printf("%s\"%06x\"",comma?",":"",0x2000+i);comma=1;}puts("]}");
}
static int same(const Snapshot*actual,const Snapshot*reference,unsigned n,unsigned start,unsigned variant,unsigned ccr,int budget)
{
 if(!memcmp(actual,reference,sizeof *actual)&&n==event_count&&!memcmp(events,expected_events,n*sizeof *events))return 1;
 fprintf(stderr,"mismatch start=%06x variant=%u ccr=%u budget=%d scenario=%u end=%06x/%06x ppc=%06x/%06x ir=%04x/%04x debt=%d/%d sr=%04x/%04x fault=%x,%u/%x,%u events=%u/%u\n",start,variant,ccr,budget,scenario,actual->c.pc,cpu.pc,actual->c.ppc,cpu.ppc,actual->c.ir,cpu.ir,actual->c.cycles_remaining,cpu.cycles_remaining,actual->c.sr,cpu.sr,actual->c.fault_pc,actual->c.fault_pc_valid,cpu.fault_pc,cpu.fault_pc_valid,n,event_count);
 for(unsigned i=0;i<8;i++)if(actual->c.d_regs[i].l!=cpu.d_regs[i].l||actual->c.a_regs[i].l!=cpu.a_regs[i].l)fprintf(stderr,"reg%u D=%08x/%08x A=%08x/%08x\n",i,actual->c.d_regs[i].l,cpu.d_regs[i].l,actual->c.a_regs[i].l,cpu.a_regs[i].l);
 for(unsigned i=0;i<n&&i<event_count;i++)if(memcmp(events+i,expected_events+i,sizeof *events)){GeometryAccess a=expected_events[i],b=events[i];fprintf(stderr,"event%u got %u/%u/%06x/%08x want %u/%u/%06x/%08x\n",i,a.w,a.n,a.a,a.v,b.w,b.n,b.a,b.v);break;}
 return 0;
}
static int check(unsigned pc,unsigned variant,unsigned ccr,int budget,int required)
{
 static Snapshot before,actual,reference;
 setup(pc,variant,ccr,budget);take(&before);
 int hit=er_native_geometry(pc);take(&actual);
 unsigned n=event_count;memcpy(expected_events,events,n*sizeof *events);
 if(required>0&&!hit){fprintf(stderr,"coverage missing pc=%06x budget=%d scenario=%u\n",pc,budget,scenario);return 0;}
 if(required<0&&hit){fprintf(stderr,"forbidden admission pc=%06x budget=%d scenario=%u\n",pc,budget,scenario);return 0;}
 if(!hit){
  if(memcmp(&before,&actual,sizeof before)||n||group_count){fprintf(stderr,"decline mutated pc=%06x\n",pc);return 0;}
  declines++;cases++;return 1;
 }
 if(!group_count||actual.c.cycles_remaining>=budget){fprintf(stderr,"empty progress pc=%06x\n",pc);return 0;}
 restore(&before);event_count=0;unsigned local_steps=0;
 while(cpu.cycles_remaining>actual.c.cycles_remaining){
  if(cpu.cycles_remaining<=0||++local_steps>4096){fprintf(stderr,"budget overshoot pc=%06x\n",pc);return 0;}
  unsigned op=fr2(cpu.pc);
  if(er09_instruction(cpu.pc,op,0)!=1){fprintf(stderr,"native retired unsupported original pc=%06x op=%04x\n",cpu.pc,op);return 0;}
  /* Same conservative-bucket cuts as the original bounded run. No exact
   * legacy entry lies inside the native interval; 2f1a is its endpoint. */
  if(cpu.cycles_remaining>0&&cpu.pc-0x2f10u<0xau)er09_sync_fault(cpu.ppc,cpu.ir);
 }
 take(&reference);if(!same(&actual,&reference,n,pc,variant,ccr,budget))return 0;
 hits++;cases++;steps+=local_steps;return 1;
}
static int integrated(unsigned pc,unsigned variant,unsigned ccr,int budget,unsigned publication)
{
 static Snapshot before,actual,reference;
 setup(pc,variant,ccr,budget);
 switch(publication){
 case 1:board_overlay_install(erov_entry);break;
 case 2:board_overlay_install(0);break;
 case 3:board_overlay_uninstall();break;
 case 4:board_overlay_install(erov_entry);er_scale_install_trusted(erov_entry);break;
 }
 take(&before);int result=geometry_run(pc);take(&actual);
 unsigned n=event_count,ng=group_count;memcpy(expected_events,events,n*sizeof *events);
 if(publication>=1&&publication<=3&&ng){fprintf(stderr,"public revocation admitted native group publication=%u\n",publication);return 0;}
 if(!scenario&&(publication==0||publication==4)&&budget>=4096&&!ng){fprintf(stderr,"integrated native coverage missing\n");return 0;}
 restore(&before);event_count=0;int refresult=er09_run(pc);take(&reference);
 if(result!=refresult||!same(&actual,&reference,n,pc,variant,ccr,budget))return 0;
 cases++;hits+=!!ng;declines+=!ng;return 1;
}
static const unsigned starts[]={0x2902,0x2994,0x2948,0x29da,0x2958,0x29ea,0x2966,0x29f8,0x2a1c,0x2ae8,0x2bb4,0x2c8c,0x2d64,0x2e3c,0x2a74,0x2c0c,0x2ed2,0x2ef2,0x2f04,0x2f10,0x2f12,0x2ec0,0x2ec2,0x2f16,0x2f18};
static int essentials(void)
{
 const int budgets[]={-1,0,1,4,5,12,13,24,25,28,29,32,33,36,37,40,41,42,43,46,47,52,53,54,55,64,65,108,109,112,113,136,137,200,201,211,212,213,500,4096};
 for(unsigned p=0;p<sizeof starts/sizeof *starts;p++)for(unsigned v=0;v<8;v++)for(unsigned b=0;b<sizeof budgets/sizeof *budgets;b++)for(unsigned f=0;f<32;f++)
  if(!check(starts[p],v,f,budgets[b],0))return 0;
 for(unsigned v=0;v<8;v++)for(unsigned p=0;p<5;p++)for(unsigned s=0;s<2;s++)
  if(!integrated(s?0x2902:0x2994,v,31,4096,p))return 0;
 for(scenario=1;scenario<=40;scenario++)for(unsigned p=0;p<sizeof starts/sizeof *starts;p++)for(unsigned v=0;v<4;v++){
  if(scenario<33||scenario>39){int reject=(scenario>=11&&scenario<=13)||(scenario>=22&&scenario<=30);if(!check(starts[p],v*2,31,4096,reject?-1:0))return 0;}
  if((p==0||p==1||p==18)&&!integrated(starts[p],v*2,31,4096,0))return 0;
 }
 scenario=0;report();return 1;
}
int main(int argc,char**argv)
{
 FILE*f=fopen("project/cd/PROGRAM.BIN","rb");if(!f||fread(image,1,sizeof image,f)!=sizeof image)return 2;fclose(f);
 if(!check(0x2994,0,31,213,1)||!check(0x2f04,0,31,4096,1)||!check(0x2f04,0,31,43,1))return 1;
 if(argc>1&&!strcmp(argv[1],"smoke")){for(unsigned p=0;p<5;p++)if(!integrated(0x2994,0,31,4096,p))return 1;report();return 0;}
 if(!essentials())return 1;
 if(argc>1&&!strcmp(argv[1],"boundaries")){
  const unsigned flags[]={0,4,8,31};
  for(unsigned pc=0x2902;pc<0x2f1a;pc++)for(unsigned b=0;b<3;b++)for(unsigned f=0;f<4;f++)
   if(!check(pc,1,flags[f],(int[]){1,145,4096}[b],0))return 1;
  for(unsigned head=0;head<4096;head++)if(groups_seen[head])
   for(int budget=-1;budget<=216;budget++)for(unsigned v=0;v<4;v++)for(unsigned f=0;f<4;f++)
    if(!check(0x2000+head,v*2,flags[f],budget,0))return 1;
  report();
 }
 return 0;
}
