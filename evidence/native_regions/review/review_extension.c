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
