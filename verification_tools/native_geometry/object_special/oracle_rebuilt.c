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
#define ER13_OVERLAY_HOST_TEST 1
#include "overlay_api.h"
#undef ER13_OVERLAY_HOST_TEST
#include "oracle_context.inc"
#include "er_native_objects.inc"
#define ER_HAVE_NATIVE_OBJECTS 1
#include "oracle_run.inc"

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

/* Independent instruction heads from the disassembled immutable ROM, including
 * all interiors, original-only devices and external-call continuations. */
static const unsigned starts[]={
 0x60640,0x60644,0x60646,0x60648,0x6064c,0x60652,0x60656,0x6065a,
 0x6065c,0x60660,0x60662,0x60666,0x60668,0x6066e,0x60672,0x60678,
 0x6067c,0x60680,0x60682,0x60688,0x6068c,0x60690,0x60692,0x60696,
 0x6069c,0x606a0,0x606a2,0x606a6,0x606a8,0x606ac,0x606ae,0x606b6,
 0x606ba,0x606be,0x606c0,0x606c6,0x606ca,0x606cc,0x606ce,0x606d6,
 0x606dc,0x606de,0x606e6,0x606ea,0x606ee,0x606f2,0x606f8,0x606fa,
 0x606fe,0x60700,0x60702,0x60706,0x6070a,0x6070e,0x60712,0x60716,
 0x6071e,0x60722};
static const unsigned required_heads[]={
 0x60640,0x6065c,0x60660,0x6066e,0x60672,0x60678,0x60682,
 0x60688,0x60692,0x60696,0x6069c,0x606a0,0x606a8,0x606ae,
 0x606c0,0x606c6,0x606cc,0x606ce,0x606de,0x606e6,0x606ee,
 0x606f2,0x606f8,0x606fa,0x60700,0x60702,0x60722};
static void relocate_actor(unsigned a)
{
 u16 words[32];memcpy(words,board.ram+(0x195200-0x194000)/2,sizeof words);
 memcpy(board.ram+(a-0x194000)/2,words,sizeof words);cpu.a_regs[5].l=a;
}
static void directed_state(void)
{
 unsigned actor=cpu.a_regs[5].l;
 switch(scenario){
 case 1:relocate_actor(0x194000);break;
 case 2:relocate_actor(0x197fc0);break;
 case 3:relocate_actor(0x194fa0);break; /* +38/+39 alias global fd8/fd9. */
 case 4:relocate_actor(0x194fb0);break; /* +28 long store aliases fd8/fd9. */
 case 5:relocate_actor(0x194fc8);break; /* +10 byte store aliases fd8. */
 case 6:relocate_actor(0x195202);break;
 case 7:cpu.a_regs[7].l=actor+0x30;p4(actor+0x30,0xc4ee);break;
 case 8:cpu.a_regs[7].l=actor+0x3c;p4(actor+0x3c,0xc4ee);break;
 case 9:cpu.a_regs[7].l=actor+0x28;p4(actor+0x28,0xc4ee);break;
 case 10:cpu.a_regs[7].l=0x194fdc;p4(0x194fdc,0xc4ee);break;
 case 11:cpu.a_regs[7].l=0x194004;p4(0x194004,0xc4ee);break;
 case 12:cpu.a_regs[7].l=0x197ffc;p4(0x197ffc,0xc4ee);break;
 case 13:cpu.a_regs[7].l=0x198000;break;
 case 14:cpu.a_regs[7].l=0x194000;break;
 case 15:cpu.a_regs[7].l=0x197f01;break;
 case 16:cpu.a_regs[7].l=0x1197f00;break;
 case 17:p4(0x197f00,0xc4ef);break;
 case 18:p4(0x197f00,0x100c4ee);break;
 case 19:p4(0x197f00,0x606a0);break; /* Dynamic local continuation. */
 case 20:cpu.a_regs[5].l=actor+1;break;
 case 21:cpu.a_regs[5].l=actor+0x1000000;break;
 case 22:cpu.a_regs[6].l=0x1194000;break;
 case 23:cpu.a_regs[5].l=0x197fc2;break;
 case 24:cpu.a_regs[5].l=0x198000;break;
 case 25:cpu.operand_program_space=1;break;
 case 26:cpu.exception_thrown=1;break;
 case 27:cpu.in_address_error=1;break;
 case 28:cpu.in_bus_error=1;break;
 case 29:cpu.fault_program_access=1;break;
 case 30:cpu.fault_valid=1;break;
 case 31:cpu.group0_fault=1;break;
 case 32:cpu.fault_trap_active=1;break;
 case 33:cpu.memory_callback_state=1;break;
 }
}
static void setup(unsigned pc,unsigned variant,unsigned ccr,int budget)
{
 board_reset(image,0x7fbf);
 for(unsigned i=0;i<8;i++)cpu.d_regs[i].l=0xa5800000u+i*0x10101u;
 cpu.pc=pc;cpu.ppc=pc-2;cpu.ir=0x4e71;cpu.sr=0x2700|(ccr&31);
 cpu.cycles_remaining=budget;cpu.target_cycles=0x123456;
 cpu.fault_pc=0xa55a1202;cpu.fault_pc_valid=variant&1;
 cpu.fault_bus_word=0xbeef;cpu.fault_bus_word_valid=(variant>>1)&1;
 cpu.fault_address=0xface;cpu.fault_ir=0xabcd;cpu.fault_ssw=0x55aa;
 cpu.a_regs[0].l=0x60620;cpu.a_regs[1].l=0x1941b0;cpu.a_regs[3].l=0x1941b0;
 cpu.a_regs[5].l=0x195200;cpu.a_regs[6].l=0x194000;cpu.a_regs[7].l=0x197f00;
 cpu.d_regs[7].l=(unsigned[]){0,1,7,0x80000007u,0xffffffffu,0x80,0x8000,0xa5a50000u}[variant%8];
 cpu.d_regs[0].w=(unsigned[]){0,0x2f,0x30,0x31,0xffff,0x8000,0xfe,0x1c}[variant%8];
 cpu.d_regs[1].l=(cpu.d_regs[1].l&0xffffff00u)|((variant&3)<<6);
 p4(0x197f00,0xc4ee);p4(0x195220,0x1941b0);
 p1(0x195224,(variant&3)<<6);
 p1(0x195225,(unsigned[]){0,4,0x28,0x30,0x80,0xfe,0xff,1}[(variant>>2)&7]);
 p2(0x19522c,(unsigned[]){1,0,0x20,0x8000,0xffff,0x1f,0xffe0,0x100}[variant%8]);
 p2(0x195238,(variant&8)?1:0);
 p1(0x19523f,(unsigned[]){0,1,0x80,0xff}[(variant>>1)&3]);
 p1(0x194fd8,(unsigned[]){0,1,0x80,0xff}[(variant>>1)&3]);
 p1(0x194fd9,(variant&4)?1:0);
 p1(0x194021,(variant*11)&0xff);
 directed_state();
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

static int coverage(void)
{
 scenario=0;
 /* R07 is expected RED here: it has no special-path group. */
 if(!check(0x60640,0,31,4096,1))return 0;
 for(unsigned p=0;p<sizeof required_heads/sizeof *required_heads;p++)
  if(!check(required_heads[p],0,31,4096,1))return 0;
 return 1;
}
static int directed(void)
{
 const int budgets[]={1,23,81,145,500,4096};
 const unsigned flags[]={0,4,8,31};
 /* Includes every byte, not just known opcode starts. No partial instruction
  * or odd entry may gain admission accidentally. */
 for(unsigned pc=0x60640;pc<0x60724;pc++)for(unsigned b=0;b<6;b++)for(unsigned f=0;f<4;f++)
  if(!check(pc,0,flags[f],budgets[b],pc&1?-1:0))return 0;
 for(scenario=1;scenario<=33;scenario++)
  for(unsigned p=0;p<sizeof starts/sizeof *starts;p++)
   for(unsigned b=0;b<6;b++)for(unsigned v=0;v<8;v++)for(unsigned f=0;f<2;f++)
    if(!check(starts[p],v*4,flags[f*3],budgets[b],scenario>=20?-1:0))return 0;
 scenario=0;
 for(unsigned p=0;p<sizeof starts/sizeof *starts;p++)
  if(!check(starts[p],0,31,0,-1)||!check(starts[p],0,31,-1,-1))return 0;
 return 1;
}
static int probe_costs(void)
{
 puts("pc,opcode,variant,cost,next,accepted");
 for(unsigned p=0;p<sizeof starts/sizeof *starts;p++)for(unsigned v=0;v<2;v++){
  setup(starts[p],v?15:0,v?31:0,4096);
  unsigned op=fr2(cpu.pc),start=cpu.pc;int before=cpu.cycles_remaining;
  int ret=er09_instruction(cpu.pc,op,0);
  printf("%06x,%04x,%u,%d,%06x,%d\n",start,op,v,before-cpu.cycles_remaining,cpu.pc,ret);
 }
 return 1;
}
static int dummy_overlay(unsigned pc,const Er13OverlayContext*ctx,unsigned op,unsigned*pending)
{(void)pc;(void)ctx;(void)op;(void)pending;return 0;}
static int dummy_wait(M68kCpu*c,u32 a,M68kSize s,bool w)
{(void)c;(void)a;(void)s;(void)w;return 0;}
static unsigned run_cases,run_hits;
static int check_run(unsigned pc,unsigned variant,unsigned ccr,int budget,unsigned contract)
{
 static Snapshot before,actual,reference;
 scenario=0;setup(pc,variant,ccr,budget);
 er_scale_install_trusted(dummy_overlay);
 if(contract==1)board_overlay_install(dummy_overlay);
 if(contract==2)board_overlay_uninstall();
 if(contract==3){cpu.sr=ccr&31;cpu.irq_level=7;}
 if(contract==4)cpu.trace_pending=1;
 if(contract==5)cpu.nmi_pending=1;
 if(contract==6)cpu.sr|=0x8000;
 if(contract==7)cpu.stopped=1;
 if(contract==8)cpu.wait_bus=dummy_wait;
 take(&before);int hit=special_candidate_run(pc);take(&actual);
 unsigned n=event_count,g=group_count;memcpy(expected_events,events,n*sizeof *events);
 restore(&before);event_count=0;group_count=0;
 int ref=er09_run(pc);take(&reference);
 if(hit!=ref||memcmp(&actual,&reference,sizeof actual)||n!=event_count||memcmp(events,expected_events,n*sizeof *events)){
  fprintf(stderr,"run mismatch start=%06x variant=%u ccr=%u budget=%d contract=%u pc=%06x/%06x ppc=%06x/%06x ir=%04x/%04x debt=%d/%d faultpc=%08x/%08x events=%u/%u\n",pc,variant,ccr,budget,contract,actual.c.pc,cpu.pc,actual.c.ppc,cpu.ppc,actual.c.ir,cpu.ir,actual.c.cycles_remaining,cpu.cycles_remaining,actual.c.fault_pc,cpu.fault_pc,n,event_count);return 0;
 }
 if(contract&&g){fprintf(stderr,"forbidden run groups contract=%u groups=%u\n",contract,g);return 0;}
 if(!contract&&pc==0x60640&&variant==0&&budget==4096&&!g){fprintf(stderr,"run coverage missing\n");return 0;}
 run_cases++;run_hits+=g!=0;return 1;
}
static int runs(void)
{
 const int budgets[]={1,4,8,10,12,13,16,17,20,21,22,23,24,28,29,30,40,44,45,58,59,80,81,88,89,90,91,145,164,200,751,4096};
 for(unsigned p=0;p<sizeof starts/sizeof *starts;p++)for(unsigned v=0;v<32;v++)
  for(unsigned b=0;b<sizeof budgets/sizeof *budgets;b++)for(unsigned f=0;f<4;f++)
   if(!check_run(starts[p],v,(unsigned[]){0,4,8,31}[f],budgets[b],0))return 0;
 for(unsigned c=1;c<=8;c++)for(unsigned p=0;p<sizeof starts/sizeof *starts;p++)
  for(unsigned v=0;v<4;v++)if(!check_run(starts[p],v*7,31,4096,c))return 0;
 printf("{\"run_cases\":%u,\"run_hits\":%u}\n",run_cases,run_hits);return 1;
}
int main(int argc,char**argv)
{
 FILE*f=fopen("project/cd/PROGRAM.BIN","rb");if(!f||fread(image,1,sizeof image,f)!=sizeof image)return 2;fclose(f);
 if(argc>1&&!strcmp(argv[1],"costs"))return probe_costs()?0:1;
 if(!coverage())return 1;
 if(argc>1&&!strcmp(argv[1],"smoke")){report();return 0;}
 if(argc>1&&!strcmp(argv[1],"run"))return runs()?0:1;
 if(argc>1&&!strcmp(argv[1],"directed")){if(!directed())return 1;report();return 0;}
 if(argc>1&&!strcmp(argv[1],"boundaries")){
  for(unsigned p=0;p<sizeof starts/sizeof *starts;p++)for(int budget=1;budget<=200;budget++)
   for(unsigned v=0;v<32;v++)for(unsigned f=0;f<4;f++)
    if(!check(starts[p],v,(unsigned[]){0,4,8,31}[f],budget,0))return 1;
  report();return 0;
 }
 const int budgets[]={1,4,8,12,13,16,17,20,21,22,23,24,28,29,30,40,44,45,58,59,80,81,88,89,90,91,145,164,200,751,4096};
 for(unsigned p=0;p<sizeof starts/sizeof *starts;p++)for(unsigned v=0;v<32;v++)
  for(unsigned b=0;b<sizeof budgets/sizeof *budgets;b++)for(unsigned f=0;f<32;f++)
   if(!check(starts[p],v,f,budgets[b],0))return 1;
 report();return 0;
}
