/* A wrong branch, missing ordered access, CCR/debt or reported progress must
 * fail against the unchanged resident instruction body. No expected result is
 * computed with native object helpers. The empty stub must fail coverage. */
#include "board.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct {unsigned w,n,a,v;} ObjectAccess;
static ObjectAccess events[16384],expected_events[16384];
static unsigned event_count,group_count,groups_seen[256],cases,hits,declines,steps;
static unsigned char image[0x100000];
static void data_event(unsigned w,unsigned n,unsigned a,unsigned v)
{
 if(event_count>=16384)abort();
 events[event_count++]=(ObjectAccess){w,n,a,v};
}
static u8 object_r1(u32);
static u16 object_r2(u32);
static u32 object_r4(u32);
static void object_w1(u32,u8);
static void object_w2(u32,u16);
static void object_w4(u32,u32);
#define ER09_R1 object_r1
#define ER09_R2 object_r2
#define ER09_R4 object_r4
#define ER09_W1 object_w1
#define ER09_W2 object_w2
#define ER09_W4 object_w4
#include "oracle_board.inc"
static u8 object_r1(u32 a){u8 v=fr1(a);data_event(0,1,a,v);return v;}
static u16 object_r2(u32 a){u16 v=fr2(a);data_event(0,2,a,v);return v;}
static u32 object_r4(u32 a){unsigned hi=object_r2(a);return (hi<<16)|object_r2(a+2);}
static void object_w1(u32 a,u8 v){data_event(1,1,a,v);fw1(a,v);}
static void object_w2(u32 a,u16 v){data_event(1,2,a,v);fw2(a,v);}
static void object_w4(u32 a,u32 v){object_w2(a,v>>16);object_w2(a+2,v);}
#define ER_NATIVE_OBJECT_GROUP(id) do{++group_count;++groups_seen[(id)&255u];}while(0)
#define ER_NATIVE_OBJECT_DATA(w,n,a,v) data_event(w,n,a,v)
#include "er_native_objects.inc"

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
static void setup(unsigned pc,unsigned variant,unsigned ccr,int budget)
{
 board_reset(image,0x7fbf);
 for(unsigned i=0;i<8;i++)cpu.d_regs[i].l=0xa5800000u+i*0x10101u;
 cpu.pc=pc;cpu.ppc=pc-2;cpu.ir=0x4e71;cpu.sr=0x2700|(ccr&31);
 cpu.cycles_remaining=budget;cpu.target_cycles=0x123456;
 cpu.fault_pc=0xa55a1202;cpu.fault_pc_valid=variant&1;
 cpu.fault_bus_word=0xbeef;cpu.fault_bus_word_valid=(variant>>1)&1;
 cpu.fault_address=0xface;cpu.fault_ir=0xabcd;cpu.fault_ssw=0x55aa;
 cpu.a_regs[0].l=0x5fa4c;cpu.a_regs[1].l=0x1941b0;cpu.a_regs[3].l=0x1941b0;
 cpu.a_regs[5].l=0x195200;cpu.a_regs[6].l=0x194000;cpu.a_regs[7].l=0x197f00;
 cpu.d_regs[7].l=(variant&4)?0xa5a58000u:0;
 p4(0x197f00,0xc4ee);p4(0x195220,0x1941b0);
 p4(0x195204,(variant&1)?0xfffffff0u:0x007ffff0u);
 p4(0x195208,(variant&2)?0x800000ffu:0x00ffff80u);
 p2(0x195214,0);p2(0x19522c,variant?1:0x8000);
 p2(0x19522e,(unsigned[]){0,1,0xffff,0x8000,0x7fff,0x100,0xff00,0x80}[variant%8]);
 p2(0x195232,(unsigned[]){1,0xffff,0x8000,0x7fff,0,0xff80,0x80,0xff00}[variant%8]);
 p2(0x195236,(variant*4)&0x1fc);p2(0x195238,variant&3);
 p2(0x1941bc,(variant&1)?4:0);p2(0x1941ba,variant&1);
 p2(0x195226,(unsigned[]){0,4,0xc,0x1c,0x24,0x10,0x14,0x18}[variant%8]);
 p2(0x195224,0);p4(0x195228,0x196000);
 p2(0x196000,5);p1(0x196002,3);p1(0x196003,7);p4(0x196004,0x00000000);
 p2(0x196008,1);p2(0x19600a,0xffff);
 p2(0x195e28,(variant&1)?1:0x40);p2(0x195e40,variant*3);
 p1(0x195e59,variant);p2(0x195e5c,(variant*4)&0x1c);
 p1(0x19523f,variant&1?0x80:0);p2(0x19523a,variant*5);
 event_count=0;group_count=0;
}
static int check(unsigned pc,unsigned variant,unsigned ccr,int budget,int required)
{
 static Snapshot before,actual,reference;
 setup(pc,variant,ccr,budget);take(&before);
 int hit=er_native_objects(pc);take(&actual);
 unsigned n=event_count;memcpy(expected_events,events,n*sizeof *events);
 if(required&&!hit){fprintf(stderr,"coverage missing pc=%06x budget=%d\n",pc,budget);return 0;}
 if(!hit){
  if(memcmp(&before,&actual,sizeof before)||n||group_count){fprintf(stderr,"decline mutated pc=%06x\n",pc);return 0;}
  declines++;cases++;return 1;
 }
 if(!group_count||actual.c.cycles_remaining>=budget){fprintf(stderr,"empty progress pc=%06x\n",pc);return 0;}
 restore(&before);event_count=0;
 unsigned local_steps=0;
 while(cpu.cycles_remaining>actual.c.cycles_remaining){
  if(cpu.cycles_remaining<=0||++local_steps>2048){fprintf(stderr,"budget overshoot pc=%06x\n",pc);return 0;}
  unsigned op=fr2(cpu.pc);
  if(er09_instruction(cpu.pc,op,0)!=1){fprintf(stderr,"native retired unsupported original pc=%06x op=%04x\n",cpu.pc,op);return 0;}
 }
 take(&reference);
 if(memcmp(&actual,&reference,sizeof actual)||n!=event_count||memcmp(events,expected_events,n*sizeof *events)){
  fprintf(stderr,"mismatch start=%06x variant=%u ccr=%u budget=%d end=%06x/%06x debt=%d/%d sr=%04x/%04x events=%u/%u\n",pc,variant,ccr,budget,actual.c.pc,cpu.pc,actual.c.cycles_remaining,cpu.cycles_remaining,actual.c.sr,cpu.sr,n,event_count);
  for(unsigned i=0;i<8;i++)if(actual.c.d_regs[i].l!=cpu.d_regs[i].l||actual.c.a_regs[i].l!=cpu.a_regs[i].l)fprintf(stderr,"reg%u D=%08x/%08x A=%08x/%08x\n",i,actual.c.d_regs[i].l,cpu.d_regs[i].l,actual.c.a_regs[i].l,cpu.a_regs[i].l);
  for(unsigned i=0;i<n&&i<event_count;i++)if(memcmp(events+i,expected_events+i,sizeof *events)){ObjectAccess a=expected_events[i],b=events[i];fprintf(stderr,"event%u got %u/%u/%06x/%08x want %u/%u/%06x/%08x\n",i,a.w,a.n,a.a,a.v,b.w,b.n,b.a,b.v);break;}
  return 0;
 }
 hits++;cases++;steps+=local_steps;return 1;
}
int main(int argc,char**argv)
{
 FILE*f=fopen("project/cd/PROGRAM.BIN","rb");if(!f||fread(image,1,sizeof image,f)!=sizeof image)return 2;fclose(f);
 /* This assertion must be RED for an empty implementation. */
 if(!check(0x6090a,1,31,145,1))return 1;
 if(argc>1&&!strcmp(argv[1],"smoke"))return 0;
 const unsigned starts[]={0x60510,0x60524,0x60532,0x60544,0x6055a,0x60576,0x6058a,0x605c6,0x605e6,0x60606,0x6083c,0x60844,0x60854,0x6090a,0x6092c,0x60968,0x60a3a,0x60b30,0x60ba8,0x60cbe};
 const int budgets[]={1,4,8,12,16,20,21,31,40,41,56,57,64,65,84,85,100,120,121,144,145,163,164,165,200,211,212,213,300,500,751,1500,4096};
 for(unsigned p=0;p<sizeof starts/sizeof *starts;p++)for(unsigned v=0;v<8;v++)for(unsigned b=0;b<sizeof budgets/sizeof *budgets;b++)for(unsigned f=0;f<32;f++)
  if(!check(starts[p],v,f,budgets[b],0))return 1;
 for(unsigned p=0;p<sizeof starts/sizeof *starts;p++)if(!check(starts[p],1,31,4096,1))return 1;
 unsigned covered=0;for(unsigned i=0;i<256;i++)covered+=groups_seen[i]!=0;
 printf("{\"cases\":%u,\"hits\":%u,\"declines\":%u,\"original_steps\":%u,\"groups\":%u}\n",cases,hits,declines,steps,covered);
 return 0;
}
