/* A wrong branch, missing ordered access, CCR/debt or reported progress must
 * fail against the unchanged resident instruction body. No expected result is
 * computed with native object helpers. The empty stub must fail coverage. */
#include "board.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct {unsigned w,n,a,v;} ObjectAccess;
static ObjectAccess events[16384],expected_events[16384];
static unsigned event_count,group_count,groups_seen[4096],cases,hits,declines,steps,scenario;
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
#define ER_NATIVE_OBJECT_GROUP(id) do{++group_count;++groups_seen[(id)&4095u];}while(0)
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
static void relocate_actor(unsigned a)
{
 u16 words[32];memcpy(words,board.ram+(0x195200-0x194000)/2,sizeof words);
 memcpy(board.ram+(a-0x194000)/2,words,sizeof words);cpu.a_regs[5].l=a;
}
static void directed_state(void)
{
 unsigned actor=cpu.a_regs[5].l,a;
 switch(scenario){
 case 1:relocate_actor(0x194000);break;
 case 2:relocate_actor(0x197fc0);break;
 case 3:relocate_actor(0x195202);break;
 case 4:case 5:case 6:case 7:case 8:
  a=actor+(unsigned[]){0,4,0xc,0x20,0x32}[scenario-4];
  cpu.a_regs[3].l=a;p4(actor+0x20,a);break;
 case 9:cpu.a_regs[3].l=0x197ff0;p4(actor+0x20,0x197ff0);break;
 case 10:case 11:case 12:case 13:case 34:
  a=scenario==10?actor+0x24:scenario==11?actor+0x28:scenario==12?0x197ff6:scenario==13?0xffff6:actor+0x36;
  cpu.a_regs[0].l=a;p4(actor+0x28,a);break;
 case 14:case 15:case 16:case 17:
  a=scenario==14?actor+8:scenario==15?actor+0x30:scenario==16?0x194004:0x197ffc;
  cpu.a_regs[7].l=a;p4(a,0xc4ee);break;
 case 18:cpu.a_regs[5].l=actor+1;break;
 case 19:cpu.a_regs[5].l=actor+0x1000000;break;
 case 20:cpu.a_regs[6].l=0x1194000;break;
 case 21:cpu.a_regs[3].l=0x198000;p4(actor+0x20,0x198000);break;
 case 22:cpu.a_regs[3].l=0x197ff8;p4(actor+0x20,0x197ff8);break;
 case 23:cpu.a_regs[0].l=0x198000;p4(actor+0x28,0x198000);break;
 case 24:cpu.a_regs[7].l=0x198002;break;
 case 25:cpu.a_regs[7].l=0x197f01;break;
 case 26:p4(0x197f00,0xc4ef);break;
 case 27:p4(0x197f00,0x100c4ee);break;
 case 28:p2(actor+0x26,0x3c);break;
 case 29:
  p2(actor+0x2c,0);p2(0x196000,0);p4(0x196002,0x196020);
  p2(0x196020,5);p2(0x196022,0x0307);p4(0x196024,0x00000000);
  p2(0x196028,1);p2(0x19602a,0xffff);break;
 case 30:p1(actor+0x26,0xf0);p4(0x196004,0x0000f024);break;
 case 31:p2(actor+0x14,0x10);p2(actor+0x38,0);break;
 case 32:relocate_actor(0x195e20);break;
 case 33:cpu.a_regs[3].l=actor;cpu.a_regs[0].l=actor+0xc;p2(actor+0xc,4);break;
 case 35:cpu.operand_program_space=1;break;
 case 36:cpu.exception_thrown=1;break;
 case 37:cpu.in_address_error=1;break;
 case 38:cpu.in_bus_error=1;break;
 case 39:cpu.fault_program_access=1;break;
 case 40:cpu.fault_valid=1;break;
 case 41:cpu.group0_fault=1;break;
 case 42:cpu.fault_trap_active=1;break;
 case 43:cpu.memory_callback_state=1;break;
 }
}
static void review_state(void);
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
 directed_state();review_state();
 event_count=0;group_count=0;
}
static int check(unsigned pc,unsigned variant,unsigned ccr,int budget,int required)
{
 static Snapshot before,actual,reference;
 setup(pc,variant,ccr,budget);take(&before);
 int hit=er_native_objects(pc);take(&actual);
 unsigned n=event_count;memcpy(expected_events,events,n*sizeof *events);
 if(required>0&&!hit){fprintf(stderr,"coverage missing pc=%06x budget=%d scenario=%u\n",pc,budget,scenario);return 0;}
 if(required<0&&hit){fprintf(stderr,"forbidden admission pc=%06x budget=%d scenario=%u\n",pc,budget,scenario);return 0;}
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
  fprintf(stderr,"mismatch start=%06x variant=%u ccr=%u budget=%d scenario=%u end=%06x/%06x ppc=%06x/%06x ir=%04x/%04x debt=%d/%d sr=%04x/%04x events=%u/%u\n",pc,variant,ccr,budget,scenario,actual.c.pc,cpu.pc,actual.c.ppc,cpu.ppc,actual.c.ir,cpu.ir,actual.c.cycles_remaining,cpu.cycles_remaining,actual.c.sr,cpu.sr,n,event_count);
  for(unsigned i=0;i<8;i++)if(actual.c.d_regs[i].l!=cpu.d_regs[i].l||actual.c.a_regs[i].l!=cpu.a_regs[i].l)fprintf(stderr,"reg%u D=%08x/%08x A=%08x/%08x\n",i,actual.c.d_regs[i].l,cpu.d_regs[i].l,actual.c.a_regs[i].l,cpu.a_regs[i].l);
  for(unsigned i=0;i<n&&i<event_count;i++)if(memcmp(events+i,expected_events+i,sizeof *events)){ObjectAccess a=expected_events[i],b=events[i];fprintf(stderr,"event%u got %u/%u/%06x/%08x want %u/%u/%06x/%08x\n",i,a.w,a.n,a.a,a.v,b.w,b.n,b.a,b.v);break;}
  return 0;
 }
 hits++;cases++;steps+=local_steps;return 1;
}
static void report(void)
{
 unsigned covered=0;for(unsigned i=0;i<4096;i++)covered+=groups_seen[i]!=0;
 printf("{\"cases\":%u,\"hits\":%u,\"declines\":%u,\"original_steps\":%u,\"groups\":%u,\"group_heads\":[",cases,hits,declines,steps,covered);
 unsigned comma=0;for(unsigned i=0;i<4096;i++)if(groups_seen[i]){printf("%s\"%06x\"",comma?",":"",0x60000+i);comma=1;}puts("]}");
}
static int directed(void)
{
 const unsigned starts[]={0x60510,0x60524,0x60532,0x60544,0x6055a,0x60576,0x6058a,0x605c6,0x605e6,0x60606,0x6083c,0x60844,0x60854,0x6090a,0x6092c,0x60968,0x60a3a,0x60b30,0x60ba8,0x60cbe};
 const int budgets[]={1,145,500,4096};
 const unsigned flags[]={0,4,8,31};
 /* Every byte in the region is a possible resumed or rejected entry. The
  * original decoder defines accepted-state behavior independently. */
 for(unsigned pc=0x60510;pc<0x60d92;pc++)for(unsigned b=0;b<4;b++)for(unsigned f=0;f<4;f++)
  if(!check(pc,1,flags[f],budgets[b],0))return 0;
 for(scenario=1;scenario<=43;scenario++)for(unsigned p=0;p<sizeof starts/sizeof *starts;p++)for(unsigned b=0;b<4;b++)for(unsigned v=0;v<2;v++)for(unsigned f=0;f<2;f++){
  int required=(scenario>=18&&scenario<=20)||scenario>=35?-1:0;
  if(!check(starts[p],v*7,flags[f*3],budgets[b],required))return 0;
 }
 scenario=0;
 if(!check(0x6090a,1,31,0,-1)||!check(0x6090a,1,31,-1,-1))return 0;
 report();return 1;
}
int oracle_original_main(int argc,char**argv)
{
 FILE*f=fopen("project/cd/PROGRAM.BIN","rb");if(!f||fread(image,1,sizeof image,f)!=sizeof image)return 2;fclose(f);
 /* This assertion must be RED for an empty implementation. */
 if(!check(0x6090a,1,31,145,1))return 1;
 if(argc>1&&!strcmp(argv[1],"smoke"))return 0;
 if(argc>1&&!strcmp(argv[1],"directed"))return directed()?0:1;
 const unsigned starts[]={0x60510,0x60524,0x60532,0x60544,0x6055a,0x60576,0x6058a,0x605c6,0x605e6,0x60606,0x6083c,0x60844,0x60854,0x6090a,0x6092c,0x60968,0x60a3a,0x60b30,0x60ba8,0x60cbe};
 const int budgets[]={1,4,8,12,16,20,21,31,40,41,56,57,64,65,84,85,100,120,121,144,145,163,164,165,200,211,212,213,300,500,751,1500,4096};
 for(unsigned p=0;p<sizeof starts/sizeof *starts;p++)for(unsigned v=0;v<8;v++)for(unsigned b=0;b<sizeof budgets/sizeof *budgets;b++)for(unsigned f=0;f<32;f++)
  if(!check(starts[p],v,f,budgets[b],0))return 1;
 for(unsigned p=0;p<sizeof starts/sizeof *starts;p++)if(!check(starts[p],1,31,4096,1))return 1;
 report();
 return 0;
}

/* Additional inputs only. The check(), snapshot and reference execution
 * implementation are copied byte-for-byte from the original oracle. */
#include "heads.h"
static unsigned review_mode, review_sequence, review_rng, review_angle, review_sp;
static unsigned review_random(void)
{
 unsigned x=review_rng;x^=x<<13;x^=x>>17;x^=x<<5;return review_rng=x;
}
static void review_state(void)
{
 if(review_mode==2){
  p2(cpu.a_regs[5].l+0x36,review_angle);
  p2(cpu.a_regs[5].l+0x3a,review_angle);
  p2(0x195e5c,review_angle);
 }else if(review_mode==3){
  cpu.a_regs[7].l=review_sp;
  p4(review_sp,review_heads[review_sequence%(sizeof review_heads/sizeof *review_heads)]);
 }else if(review_mode==1){
  unsigned actor=0x194000u+((review_random()%0x1fe1u)*2u);
  unsigned a0,a3,sp,r;
  for(unsigned i=0;i<8;i++)cpu.d_regs[i].l=review_random();
  cpu.a_regs[5].l=actor;
  for(unsigned off=0;off<64;off+=2)p2(actor+off,review_random());
  const int offsets[]={-16,-8,-4,-2,0,2,4,6,8,10,12,14,16,24,32,36,38,40,42,44,46,48,50,54,56,58,60,62,64};
  a3=actor+(unsigned)offsets[review_random()%(sizeof offsets/sizeof *offsets)];
  r=review_random()%8;
  if(r==0)a3=0x194000;else if(r==1)a3=0x197ff0;else if(r==2)a3=0x197ffa;else if(r==3)a3|=1;
  a0=actor+(unsigned)offsets[review_random()%(sizeof offsets/sizeof *offsets)];
  r=review_random()%10;
  if(r==0)a0=0;else if(r==1)a0=0xffff6;else if(r==2)a0=0xffffe;
  else if(r==3)a0=0x5fa4c;else if(r==4)a0=0x197ff6;else if(r==5)a0|=1;
  sp=actor+(unsigned)offsets[review_random()%(sizeof offsets/sizeof *offsets)];
  r=review_random()%8;
  if(r==0)sp=0x194000;else if(r==1)sp=0x198000;else if(r==2)sp=0x197ffe;else if(r==3)sp|=1;
  cpu.a_regs[0].l=a0;cpu.a_regs[3].l=a3;cpu.a_regs[7].l=sp;
  p4(actor+0x20,a3);p4(actor+0x28,a0);
  if(review_sequence&1)p4(sp,review_heads[review_random()%(sizeof review_heads/sizeof *review_heads)]);
  else p4(sp,0xc4ee);
  p2(0x195e28,review_random());p2(0x195e40,review_random());
  p1(0x195e59,review_random());p2(0x195e5c,review_random());
  if(review_sequence%3==0){cpu.d_regs[2].w&=0x1fc;cpu.d_regs[3].w&=0x1fc;}
 }
}
static int review_check(unsigned pc,unsigned variant,unsigned ccr,int budget,int required)
{
 unsigned seed=review_rng;
 if(check(pc,variant,ccr,budget,required))return 1;
 fprintf(stderr,"review mode=%u case=%u rng_before=%08x angle=%04x sp=%08x pc=%06x budget=%d\n",review_mode,review_sequence,seed,review_angle,review_sp,pc,budget);
 return 0;
}
int main(int argc,char**argv)
{
 FILE*f=fopen("project/cd/PROGRAM.BIN","rb");if(!f||fread(image,1,sizeof image,f)!=sizeof image)return 2;fclose(f);
 if(argc>1&&!strcmp(argv[1],"fuzz")){
  review_mode=1;review_rng=0x6a51b8e3;
  for(review_sequence=0;review_sequence<350000;review_sequence++){
   unsigned pc=review_heads[review_random()%(sizeof review_heads/sizeof *review_heads)];
   unsigned flags=review_random()&31;
   int budget=1+(review_random()%440);if(!(review_sequence&31))budget=4096;
   if(!review_check(pc,review_sequence&7,flags,budget,0))return 1;
  }
 }else if(argc>1&&!strcmp(argv[1],"angles")){
  review_mode=2;
  const unsigned starts[]={0x60968,0x60a3a,0x60b30,0x60ba8,0x60cbe,0x60d2e,0x60bec};
  for(review_angle=0;review_angle<65536;review_angle++)for(unsigned p=0;p<sizeof starts/sizeof *starts;p++){
   review_sequence++;
   if(!review_check(starts[p],review_angle&7,review_angle&31,411,0))return 1;
  }
 }else if(argc>1&&!strcmp(argv[1],"stacks")){
  review_mode=3;
  const unsigned starts[]={0x60520,0x6052c,0x60586,0x60b80,0x60606,0x609a6,0x60aaa,0x60b86,0x60c1c,0x60d74,0x60d90};
  for(review_sp=0x193ffe;review_sp<=0x198002;review_sp+=2)for(unsigned p=0;p<sizeof starts/sizeof *starts;p++){
   review_sequence++;
   if(!review_check(starts[p],review_sequence&7,review_sequence&31,256,0))return 1;
  }
 }else{
  const unsigned flags[]={0,1,2,4,8,16,31};
  for(unsigned p=0;p<sizeof review_heads/sizeof *review_heads;p++)for(int b=-1;b<=220;b++)for(unsigned v=0;v<3;v++)for(unsigned f=0;f<sizeof flags/sizeof *flags;f++){
   review_sequence++;
   if(!review_check(review_heads[p],(unsigned[]){0,1,7}[v],flags[f],b,b<=0?-1:0))return 1;
  }
 }
 report();return 0;
}
