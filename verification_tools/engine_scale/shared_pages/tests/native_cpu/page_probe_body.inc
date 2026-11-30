/* Shared fixtures and snapshots only. Original/candidate page implementations
 * are separately copied verbatim from their own input files by the runner. */
static unsigned next_random(unsigned *state)
{unsigned x=*state;x^=x<<13;x^=x>>17;x^=x<<5;return *state=x;}

static unsigned helper_probe(const ProbeInput *in)
{
 u16 *base=in->has_base?board.ram+in->base:0;
#if PROBE_IS_ORIGINAL
 /* Contract oracle uses the original helpers directly, not the new wrappers. */
 switch(in->helper_op){
 case 0:return base?ram_inv_r1(base+in->offset,in->raw):fr1(in->raw);
 case 1:return base?ram_inv_r2(base+in->offset,in->raw):fr2(in->raw);
 case 2:return base?ram_inv_r4(base+in->offset,in->raw):fr4(in->raw);
 case 3:if(base)ram_inv_w1(base+in->offset,in->raw,in->value);else fw1(in->raw,in->value);break;
 case 4:if(base)ram_inv_w2(base+in->offset,in->raw,in->value);else fw2(in->raw,in->value);break;
 case 5:if(base)ram_inv_w4(base+in->offset,in->raw,in->value);else fw4(in->raw,in->value);break;
 default:abort();
 }
#else
 switch(in->helper_op){
 case 0:return er_native_r1(base,in->offset,in->raw);
 case 1:return er_native_r2(base,in->offset,in->raw);
 case 2:return er_native_r4(base,in->offset,in->raw);
 case 3:er_native_w1(base,in->offset,in->raw,in->value);break;
 case 4:er_native_w2(base,in->offset,in->raw,in->value);break;
 case 5:er_native_w4(base,in->offset,in->raw,in->value);break;
 default:abort();
 }
#endif
 return 0;
}

void PROBE_FUNCTION(const ProbeInput *in,unsigned char *rom,ProbeOutput *out)
{
 memset(out,0,sizeof(*out));observed=out;
 memset(&cpu,0,sizeof(cpu));memset(&board,0,sizeof(board));
 memset(&raster_frame,0,sizeof(raster_frame));memset(raster_visible_rows,0,sizeof(raster_visible_rows));
 memset(banks,0,sizeof(banks));memset(map_pages,0,sizeof(map_pages));map_bus();program=rom;
 unsigned random=in->seed;
 for(unsigned k=0;k<sizeof(board);k+=4){
  unsigned value=next_random(&random),n=sizeof(board)-k;if(n>4)n=4;
  memcpy((unsigned char *)&board+k,&value,n);
 }
 board.sound_count=0;
 for(unsigned k=0;k<8;k++){
  cpu.d_regs[k].l=next_random(&random);
  cpu.a_regs[k].l=0x195000u+(next_random(&random)&0x7feu);
 }
 cpu.a_regs[7].l=0x197f00;
 if(in->variant==20)for(unsigned k=0;k<8;k++)cpu.a_regs[k].l=in->base;
 cpu.a_regs[in->reg&7u].l=in->base;
 cpu.pc=in->pc;cpu.ppc=in->pc-2;cpu.ir=(u16)next_random(&random);
 cpu.sr=in->sr;cpu.cycles_remaining=in->budget;cpu.target_cycles=4096;
 cpu.fault_pc=next_random(&random);cpu.fault_pc_valid=(in->seed&1)!=0;
 cpu.fault_address=next_random(&random);cpu.fault_ir=(u16)next_random(&random);
 cpu.fault_ssw=(u16)next_random(&random);cpu.fault_bus_word=(u16)next_random(&random);
 for(unsigned k=0;k<8;k++)((unsigned *)map_dirty)[k]=next_random(&random);
 for(unsigned k=0;k<4;k++)er_row_dirty[k]=next_random(&random);
 for(unsigned k=0;k<2;k++)er_pal_dirty[k]=next_random(&random);
 pal_generation=17;
 for(unsigned k=0;k<256;k++)((u16 *)banks)[k]=(u16)next_random(&random);
 bx=0x1234;bmask=0x55aa;latchaddr=0x20;latchdata=0x6789;
 bank=0;latched=1;region=6;raster=123;irqmode=2;irqv=0;irqr=0;vblank=0;
 line=17+(in->seed%220);raster_recording=1;
 raster_visible_rows[1][173]=0x5a5a;
 if(in->page==HELPER_PAGE){out->helper_value=helper_probe(in);out->accepted=1;}
 else switch(in->page){
 PROBE_CASES
 default:fprintf(stderr,"unknown selected page %u\n",in->page);abort();
 }
 out->cpu_state=cpu;out->board_state=board;out->raster_state=raster_frame;
 memcpy(out->rows,raster_visible_rows,sizeof(out->rows));memcpy(out->bank_words,banks,sizeof(out->bank_words));
 memcpy(out->map_bits,map_dirty,sizeof(out->map_bits));memcpy(out->row_bits,er_row_dirty,sizeof(out->row_bits));
 memcpy(out->pal_bits,er_pal_dirty,sizeof(out->pal_bits));out->pal_gen=pal_generation;
 out->bx_value=bx;out->bmask_value=bmask;out->latch_address=latchaddr;out->latch_value=latchdata;
 out->bank_value=bank;out->latched_value=latched;out->region_value=region;out->raster_value=raster;
 out->irqmode_value=irqmode;out->irqv_value=irqv;out->irqr_value=irqr;out->vblank_value=vblank;
 out->recording=raster_recording;out->line_value=line;out->program_pointer=(uintptr_t)program;
 for(unsigned k=0;k<0x58;k++){
  out->mappings[k].board_offset=map_pages[k].words?(intptr_t)((uintptr_t)map_pages[k].words-(uintptr_t)&board):-1;
  out->mappings[k].mask=map_pages[k].mask;out->mappings[k].kind=map_pages[k].kind;out->mappings[k].plane=map_pages[k].plane;
 }
}
