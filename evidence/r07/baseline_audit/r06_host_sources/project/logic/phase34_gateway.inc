/* Screen only the geometry head before er09. Every other PC first goes
 * through the existing generic batch. A stock overlay safely declines new PCs.
 * Set ER34_DISABLE_CPU for a measured cross-build control. */
static int er34_overlay_run(unsigned pc)
{
 if(pc!=0x2016u && er09_run(pc))return 1;
 if(pc!=0x2016u && pc!=0x21b0u && pc!=0x22c2u && pc!=0xb94eu &&
    (pc<0x6fb66u||pc>0x71bd0u))return 0;
 unsigned stage=board.ram[0x106/2];
 if((stage==16u||stage==20u) && er13_overlay_executor && er09_ready(pc) &&
    er13_overlay_executor(pc,&er13_overlay_context,0,0))return 1;
 return pc==0x2016u?er09_run(pc):0;
}
