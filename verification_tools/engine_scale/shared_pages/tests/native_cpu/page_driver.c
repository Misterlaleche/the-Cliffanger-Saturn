#include "page_probe.h"
typedef struct {unsigned page,pc,reg,last;} Head;
static const Head heads[]={
#include "page_heads.inc"
};
/* Only m68k_set_irq is reached from the preserved Board helpers. The full
 * original core has this unrelated link dependency; no core step is called. */
int er_poll_unchanged(unsigned pc){(void)pc;return 1;}
static unsigned char rom[1048578];
static ProbeOutput original,candidate;
static unsigned page_cases,helper_cases,rejected_entry_cases,events,accepted,declined;

static int check(const ProbeInput *in)
{
 original_probe(in,rom,&original);candidate_probe(in,rom,&candidate);
 if(original.event_overflow||candidate.event_overflow){fprintf(stderr,"event overflow\n");return 0;}
 if(memcmp(&original,&candidate,sizeof(original))){
  fprintf(stderr,"FAIL page=%u pc=%06x base=%08x variant=%u budget=%d helper=%u/%u offset=%d raw=%08x\n",
   in->page,in->pc,in->base,in->variant,in->budget,in->helper_op,in->has_base,in->offset,in->raw);
  fprintf(stderr,"result=%d/%d pc=%06x/%06x cycles=%d/%d events=%u/%u helper_value=%08x/%08x\n",
   original.accepted,candidate.accepted,original.cpu_state.pc,candidate.cpu_state.pc,
   original.cpu_state.cycles_remaining,candidate.cpu_state.cycles_remaining,original.event_count,candidate.event_count,
   original.helper_value,candidate.helper_value);
  const unsigned char *a=(const unsigned char *)&original,*b=(const unsigned char *)&candidate;
  for(unsigned k=0,n=0;k<sizeof(original)&&n<12;k++)if(a[k]!=b[k]){fprintf(stderr,"output byte%u=%02x/%02x\n",k,a[k],b[k]);n++;}
  return 0;
 }
 events+=original.event_count;if(original.accepted)accepted++;else declined++;
 return 1;
}

static unsigned address_class(unsigned variant,unsigned last)
{
 static const unsigned addresses[]={
  0x194000,0x194002,0x194800,0,0,0x197ffe,0x194801,
  0xab194800,0x000000,0x060000,0x0ffffe,0x198000,0x1a0000,
  0x1a4000,0x140000,0x144000,0x14c000,0x188000,0x1bc000,0xfffffff0,0x195000};
 if(variant==3)return 0x194000u+(last&~1u);
 if(variant==4)return 0x194002u+(last&~1u);
 return addresses[variant];
}

int main(int argc,char **argv)
{
 if(argc!=2){fprintf(stderr,"usage: page_differential PROGRAM.BIN\n");return 2;}
 FILE *f=fopen(argv[1],"rb");if(!f||fread(rom,1,1048576,f)!=1048576){fprintf(stderr,"ROM read failed\n");return 2;}fclose(f);
 /* Guard storage makes the original odd final-byte host ROM read defined;
  * both independently compiled paths receive the same immutable bytes. */
 rom[1048576]=rom[1048577]=0xff;
 if(sizeof(heads)/sizeof(heads[0])!=609){fprintf(stderr,"head inventory differs\n");return 2;}
 for(unsigned operation=0;operation<6;operation++)for(unsigned scenario=0;scenario<6;scenario++){
  ProbeInput in={0};in.seed=0x13579bdu+operation*97+scenario*31;in.page=HELPER_PAGE;
  in.sr=0x201f;in.budget=752;in.helper_op=operation;in.value=0xa5b6c7d8;
  in.reg=5;in.raw=0x194000;
  if(scenario==1)in.raw=0x198020;
  if(scenario==2){in.raw=operation%3==0?0xab060001u:0xffffffffu;in.offset=-5;}
  if(scenario>=3){in.has_base=1;in.base=16;in.raw=0x194020;}
  if(scenario==4){in.offset=-1;in.raw=0xab19401f;}
  if(scenario==5){in.base=8190;in.raw=0xab197ffc;}
  if(!check(&in))return 1;helper_cases++;
 }
 static const int budgets[]={-1,0,1,20,127,752};
 for(unsigned h=0;h<sizeof(heads)/sizeof(heads[0]);h++)
  for(unsigned variant=0;variant<21;variant++)for(unsigned budget=0;budget<6;budget++){
   ProbeInput in={0};in.seed=0x1234567u+h*977u+variant*73u+budget*13u;
   in.page=heads[h].page;in.pc=heads[h].pc;in.reg=heads[h].reg;in.last=heads[h].last;
   in.variant=variant;in.base=address_class(variant,in.last);in.sr=0x2000u|((variant*4+budget)&31u);
   in.budget=budgets[budget];
   if(!check(&in))return 1;page_cases++;
  }
 for(unsigned h=0;h<sizeof(heads)/sizeof(heads[0]);h++){
  if(h&&heads[h-1].page==heads[h].page)continue;
  for(unsigned offset=0;offset<1024;offset++){
   unsigned pc=heads[h].page*1024u+offset,is_head=0;
   for(unsigned k=h;k<sizeof(heads)/sizeof(heads[0])&&heads[k].page==heads[h].page;k++)
    if(heads[k].pc==pc)is_head=1;
   if(is_head)continue;
   ProbeInput in={0};in.seed=0x1357u+pc;in.page=heads[h].page;in.pc=pc;
   in.reg=heads[h].reg;in.last=heads[h].last;in.base=0x194000;in.sr=0x201f;in.budget=752;
   if(!check(&in))return 1;
   if(original.accepted||original.event_count){fprintf(stderr,"invalid entry accepted %06x\n",pc);return 1;}
   rejected_entry_cases++;
  }
 }
 printf("{\"paired_heads\":609,\"address_classes\":21,\"budgets\":6,\"page_cases\":%u,\"helper_cases\":%u,\"rejected_entry_cases\":%u,\"ordered_events\":%u,\"accepted\":%u,\"declined\":%u,\"failures\":0}\n",
  page_cases,helper_cases,rejected_entry_cases,events,accepted,declined);
 return page_cases==76734&&helper_cases==36&&rejected_entry_cases==28063?0:1;
}
