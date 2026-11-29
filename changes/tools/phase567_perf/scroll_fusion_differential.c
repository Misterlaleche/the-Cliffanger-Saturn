/* Isolated extension of the unchanged original interpreter/bus oracle. */
#define main original_main
#include "differential.c"
#undef main

unsigned er567_test_fusion_count;
extern int er567_scroll_long_r04(u32,const Er13OverlayContext *);

typedef struct {
 M68kCpu cpu;
 State state;
 unsigned char wire[256];
 size_t wire_length;
 unsigned bus_count;
 Access bus[4096];
} FusionSnapshot;
static FusionSnapshot actual_fusion,reference_fusion;
static unsigned directed_cases,value_cases,callback_cases;

static void snapshot(FusionSnapshot *s)
{
 s->cpu=cpu;take(&s->state);
 s->wire_length=m68k_serialize(&cpu,s->wire,sizeof s->wire);
 s->bus_count=count;memcpy(s->bus,accesses,count*sizeof(Access));
}

static int same_snapshot(const FusionSnapshot *a,const FusionSnapshot *b,const char *label)
{
 if(a->wire_length!=b->wire_length||memcmp(a->wire,b->wire,a->wire_length)||
    memcmp(&a->state,&b->state,sizeof(State))||a->bus_count!=b->bus_count||
    memcmp(a->bus,b->bus,a->bus_count*sizeof(Access))||
    a->cpu.fault_pc!=b->cpu.fault_pc||a->cpu.fault_pc_valid!=b->cpu.fault_pc_valid||
    a->cpu.exception_thrown!=b->cpu.exception_thrown){
  fprintf(stderr,"%s mismatch end=%x/%x debt=%d/%d bus=%u/%u fault=%x:%u/%x:%u\n",
   label,a->cpu.pc,b->cpu.pc,a->cpu.cycles_remaining,b->cpu.cycles_remaining,
   a->bus_count,b->bus_count,a->cpu.fault_pc,a->cpu.fault_pc_valid,
   b->cpu.fault_pc,b->cpu.fault_pc_valid);
  for(unsigned i=0;i<a->wire_length;i++)if(a->wire[i]!=b->wire[i])
   fprintf(stderr,"cpu byte %u %02x %02x\n",i,a->wire[i],b->wire[i]);
  return 0;
 }
 return 1;
}

static Er13OverlayContext traced_context(void)
{
 Er13OverlayContext ctx=er13_overlay_context;
 ctx.r2=cr2;ctx.r4=cr4;ctx.w2=cw2;ctx.w4=cw4;return ctx;
}

static void raw_long(unsigned a,unsigned value)
{
 board.ram[(a-0x194000u)/2]=value>>16;
 board.ram[(a-0x194000u)/2+1]=(u16)value;
}

static void prepare_values(unsigned pc,unsigned ccr,int budget,int reverse,
                           unsigned source,unsigned destination)
{
 prepare(pc,ccr,budget,0x195000u+(reverse?4u:0u),0x196000u);
 cpu.sr=0x2700u|ccr;
 raw_long(0x195000u,source);raw_long(0x196000u,destination);
}

static int check_values(int reverse,unsigned ccr,unsigned source,unsigned destination,
                        unsigned masked,unsigned flags)
{
 unsigned pc=reverse?0x5d88eu:0x5d38eu;int budget=reverse?35:33;
 prepare_values(pc,ccr,budget,reverse,source,destination);
 Er13OverlayContext ctx=traced_context();
 if(!er567_selected(pc,&ctx))return 0;
 snapshot(&actual_fusion);
 const M68kCpu *c=&actual_fusion.cpu;
 unsigned final=((unsigned)actual_fusion.state.b.ram[0x2000/2]<<16)|
                 actual_fusion.state.b.ram[0x2000/2+1];
 if(c->pc!=pc+10||c->ppc!=pc+4||c->ir!=0x0299||c->sr!=(0x2700u|flags)||
    c->fault_pc!=pc+10||!c->fault_pc_valid||c->cycles_remaining!=-27||
    c->target_cycles!=12345||c->d_regs[1].l!=source||
    c->a_regs[0].l!=(reverse?0x195000u:0x195004u)||c->a_regs[1].l!=0x196004u||
    final!=masked||actual_fusion.bus_count!=10){
  fprintf(stderr,"directed flags/state mismatch reverse=%d ccr=%u source=%x old=%x final=%x/%x sr=%x/%x\n",
          reverse,ccr,source,destination,final,masked,c->sr,0x2700u|flags);return 0;
 }
 int debt=cpu.cycles_remaining;
 prepare_values(pc,ccr,budget,reverse,source,destination);cpu.fc_cb=observe_fc;
 unsigned steps=0;
 do{m68k_step(&cpu);if(++steps>8)abort();}while(cpu.cycles_remaining>debt&&cpu.cycles_remaining>0);
 snapshot(&reference_fusion);
 if(!same_snapshot(&actual_fusion,&reference_fusion,"controlled values"))return 0;
 value_cases++;return 1;
}

static int directed_check(unsigned pc,unsigned seed,int budget,unsigned a0,unsigned a1,int hit)
{
 if(!check(pc,seed,budget,a0,a1,hit))return 0;
 directed_cases++;return 1;
}

static int budgets_aliases_and_boundaries(void)
{
 const unsigned budgets[]={1,12,13,14,15,32,33,34,35,59,60,61,62,63,94,95,120,121,122,123,244};
 const unsigned starts[]={0x5d38e,0x5d884,0x5d88e,0x5dd84};
 for(unsigned i=0;i<sizeof starts/sizeof *starts;i++)
  for(unsigned b=0;b<sizeof budgets/sizeof *budgets;b++)
   if(!directed_check(starts[i],7,budgets[b],0x90800,0x195fb2,1))return 0;
 for(unsigned reverse=0;reverse<2;reverse++){
  unsigned pc=reverse?0x5d88eu:0x5d38eu;
  for(unsigned part=2;part<=4;part+=2)
   for(unsigned b=0;b<sizeof budgets/sizeof *budgets;b++)
    if(!directed_check(pc+part,15,budgets[b],0x90800,0x195fb2,1))return 0;
  for(int delta=-4;delta<=4;delta+=2){
   unsigned source=0x195fb2u+delta;
   if(!directed_check(pc,31,125,source+(reverse?4u:0u),0x195fb2,1))return 0;
  }
  const unsigned sources[]={0x7fe,0x90800,0xffffc,0x194000,0x197ffc};
  const unsigned destinations[]={0x195fb2,0x197ffc,0x197ffe,0x198000,0x195001};
  for(unsigned s=0;s<sizeof sources/sizeof *sources;s++)
   for(unsigned d=0;d<sizeof destinations/sizeof *destinations;d++)
    if(!directed_check(pc,16,125,sources[s]+(reverse?4u:0u),destinations[d],1))return 0;
 }
 return 1;
}

typedef struct {unsigned pc,ppc,ir,sr,fault,valid,a0,a1,d1;int debt;} SourceView;
static SourceView source_views[32],control_views[32];
static unsigned source_view_count,source_mode;

static u32 observed_source(u32 a)
{
 if(source_view_count>=32)abort();
 source_views[source_view_count]=(SourceView){cpu.pc,cpu.ppc,cpu.ir,cpu.sr,
  cpu.fault_pc,cpu.fault_pc_valid,cpu.a_regs[0].l,cpu.a_regs[1].l,
  cpu.d_regs[1].l,cpu.cycles_remaining};
 if(source_view_count==0){
  if(source_mode==1)cpu.cycles_remaining=33;
  if(source_mode==2)cpu.a_regs[1].l=0x197ffc;
  if(source_mode==3)cpu.a_regs[1].l=0x198000;
  if(source_mode==4)cpu.cycles_remaining=32;
  if(source_mode==5)cpu.cycles_remaining=34;
  if(source_mode==6)cpu.cycles_remaining=35;
 }
 source_view_count++;return cr4(a);
}

static int callback_visibility(void)
{
 const unsigned starts[]={0x5d38e,0x5d884,0x5d88e,0x5dd84};
 for(unsigned i=0;i<sizeof starts/sizeof *starts;i++)for(source_mode=0;source_mode<7;source_mode++){
  unsigned pc=starts[i];prepare(pc,31,245,0x90800,0x195fb2);
  Er13OverlayContext ctx=traced_context();ctx.r4=observed_source;source_view_count=0;
  if(!er567_scroll_long_r04(pc,&ctx))return 0;
  unsigned control_count=source_view_count;
  memcpy(control_views,source_views,control_count*sizeof(SourceView));
  snapshot(&reference_fusion);
  prepare(pc,31,245,0x90800,0x195fb2);ctx=traced_context();ctx.r4=observed_source;source_view_count=0;
  if(!er567_selected(pc,&ctx))return 0;
  snapshot(&actual_fusion);
  if(source_view_count!=control_count||memcmp(control_views,source_views,control_count*sizeof(SourceView))||
     !same_snapshot(&actual_fusion,&reference_fusion,"source callback")){
   fprintf(stderr,"source callback visibility mismatch pc=%x mode=%u calls=%u/%u\n",
           pc,source_mode,source_view_count,control_count);return 0;
  }
  if(source_mode==0&&pc!=0x5dd84&&control_count<2)return 0;
  callback_cases++;
 }
 return 1;
}

static int exact_fusion_admission(void)
{
 const struct {unsigned pc;int budget;unsigned groups;} cases[]={
  {0x5d38e,32,0},{0x5d38e,33,1},{0x5d38e,60,1},{0x5d38e,61,1},
  {0x5d38e,120,2},{0x5d38e,121,2},
  {0x5d88e,34,0},{0x5d88e,35,1},{0x5d88e,62,1},{0x5d88e,63,1},
  {0x5d884,94,1},{0x5d884,95,2},{0x5d884,122,2},{0x5d884,123,2},
  {0x5dd84,123,1},
 };
 for(unsigned i=0;i<sizeof cases/sizeof *cases;i++){
  unsigned before=er567_test_fusion_count;
  if(!directed_check(cases[i].pc,7,cases[i].budget,0x90800,0x195fb2,1))return 0;
  unsigned groups=er567_test_fusion_count-before;
  if(groups!=cases[i].groups){
   fprintf(stderr,"fusion admission missing/wrong pc=%x budget=%d groups=%u expected=%u\n",
           cases[i].pc,cases[i].budget,groups,cases[i].groups);return 0;
  }
 }
 return 1;
}

int main(int argc,char **argv)
{
 int result=original_main(argc,argv);if(result)return result;
 if(!budgets_aliases_and_boundaries())return 10;
 const struct {unsigned source,old,masked,flags;} pairs[]={
  {0xffffffff,1,0,20},{1,0x003fffff,0,4},{1,0x7fffffff,0,4},
  {0x80000000,0x80000000,0,20},{1,0,1,0},{0,0xffffffff,0x003fffff,0},
  {0xffffffff,0,0x003fffff,0},{0xffffffff,0xffffffff,0x003ffffe,16},
 };
 for(unsigned reverse=0;reverse<2;reverse++)for(unsigned ccr=0;ccr<32;ccr++)
  for(unsigned p=0;p<sizeof pairs/sizeof *pairs;p++)
   if(!check_values(reverse,ccr,pairs[p].source,pairs[p].old,pairs[p].masked,pairs[p].flags))return 11;
 if(!callback_visibility())return 12;
 if(!exact_fusion_admission())return 13;
 printf("{\"directed_cases\":%u,\"controlled_value_cases\":%u,\"callback_cases\":%u,\"fused_groups\":%u}\n",
        directed_cases,value_cases,callback_cases,er567_test_fusion_count);
 return 0;
}
