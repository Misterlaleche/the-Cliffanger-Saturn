/* Pinned World-v3 actor prefixes: 62b56/62b5c -> 62b6e and 62b7c -> 62b8e.
 * The selector admits only these three heads. A short budget or noncanonical
 * actor span declines before any data access or architectural mutation. */
static int er567_actor_prefix(const Er13OverlayContext *ctx,unsigned pc)
{
 M68kCpu*c=ctx->cpu;unsigned actor=c->a_regs[5].l,sr=c->sr;
 int first=pc==0x62b56u,y=pc==0x62b7cu;
 if(c->cycles_remaining<=(first?80:64)||!er567_ram_span(actor,0x24u))return 0;
 if(first)er567_col_w1(ctx,actor+0x11u,1);
 unsigned source=(u32)(s32)(s16)er567_r2(ctx,actor+0x20u+(y?2u:0u));
 source<<=8;c->d_regs[0].l=source;
 unsigned address=actor+(y?8u:4u),old=er567_r4(ctx,address),sum=old+source;
 er567_w4(ctx,address,sum);
 /* The original ANDI is WORD sized: low 16 bits survive, and only the
  * masked high word determines Z. Preserve its read after the ADD write. */
 unsigned high=er567_r2(ctx,address)&0x1ffu;
 er567_w2(ctx,address,high);
 unsigned next=y?0x62b8eu:0x62b6eu;
 c->pc=next;c->ppc=next-6;c->ir=0x026d;
 c->sr=(sr&~31u)|((sum<old)?16u:0u)|(high?0u:4u);
 c->fault_pc=next-2;c->fault_pc_valid=1;
 c->cycles_remaining-=first?100:84;
 return 1;
}
