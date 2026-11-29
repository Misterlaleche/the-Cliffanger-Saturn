/* These contiguous loops are emitted only for the recognized MOVE.W and
   branch sequences. Device registers retain individual ordered accesses. */
static int transfer_words(u32 pc,unsigned src_reg,unsigned dst_reg,unsigned count_reg,
                          unsigned fixed,unsigned stride)
{
    u32 a=cpu.a_regs[src_reg].l,d=cpu.a_regs[dst_reg].l;
    if((a|d)&1 || d<0x140000 || d>=0x198000 || src_reg==dst_reg)return 0;
    BusPage *pd=&map_pages[(d-0x140000)>>12];
    if(!pd->words)return 0;
    unsigned count=fixed?fixed:(u16)cpu.d_regs[count_reg].l+1u;
    if(!fixed && count>32)count=32;
    if(!fixed && cpu.cycles_remaining<(int)(22*count)){
        count=((unsigned)cpu.cycles_remaining+21)/22;
    }
    if(!count || ((d>>1)&pd->mask)+count>pd->mask+1u)return 0;
    unsigned short *dst=pd->words+((d>>1)&pd->mask);
    const unsigned short *src=0;
    if(a<0x100000 && (a&2047)+(count-1)*stride+2<=2048){
#ifdef ER_SATURN
        src=(const unsigned short *)er_rom_pointer(a);
#endif
    }else if(a>=0x140000 && a<0x198000){
        BusPage *ps=&map_pages[(a-0x140000)>>12];
        if(ps->words && ((a>>1)&ps->mask)+(count-1)*stride/2<=ps->mask)
            src=ps->words+((a>>1)&ps->mask);
        else return 0;
    }else return 0;
    u16 val=0;unsigned dirty=0;
    for(unsigned i=0;i<count;i++){
        val=src?src[i*(stride/2)]:fr2(a+i*stride);
        dirty|=dst[i]^val;dst[i]=val;
    }
    if(dirty){
        if(pd->kind==MAP_PAGE){
            unsigned lo=(d>>1)&2047,hi=lo+count-1;
            for(unsigned block=lo>>5;block<=hi>>5;block++)
                map_dirty[pd->plane][block>>5]|=1u<<(block&31);
        }else if(pd->kind==PAL_PAGE){mark_pal_words(pd,(d>>1)&pd->mask,count);++pal_generation;}
        else if(pd->kind==ROW_PAGE){unsigned row_first=(d>>1)&pd->mask;for(unsigned row_block=(row_first)>>5;row_block<=(row_first+count-1)>>5;row_block++)er_row_dirty[pd->plane]|=1u<<row_block;}
    }
    cpu.a_regs[src_reg].l=a+stride*count;cpu.a_regs[dst_reg].l=d+2*count;
    cpu.sr=fnz2(cpu.sr,val);
    if(fixed){
        cpu.pc=pc+4*count;cpu.ppc=cpu.pc-2;cpu.cycles_remaining-=20*count;
    }else{
        unsigned left=(u16)(cpu.d_regs[count_reg].l-count);
        cpu.d_regs[count_reg].l=(cpu.d_regs[count_reg].l&0xffff0000u)|left;
        cpu.pc=left==65535?pc+6:pc;cpu.ppc=pc+2;cpu.cycles_remaining-=22*count;
    }
    return 1;
}

static int copy_longs(unsigned pc,unsigned count)
{
    unsigned a=cpu.a_regs[0].l,d=cpu.a_regs[1].l;
    if((a|d)&1 || d<0x140000 || d>=0x198000)return 0;
    BusPage *pd=&map_pages[(d-0x140000)>>12];
    unsigned di=(d>>1)&pd->mask,words=count*2;
    if(!pd->words || di+words>pd->mask+1u)return 0;
    const u16 *src=0;
    if(a>=0x140000 && a<0x198000){
        BusPage *ps=&map_pages[(a-0x140000)>>12];unsigned si=(a>>1)&ps->mask;
        if(!ps->words || si+words>ps->mask+1u)return 0;
        src=ps->words+si;
    }else if(a<0x100000 && (a&2047)+4*count<=2048){
#ifdef ER_SATURN
        src=(const u16 *)er_rom_pointer(a);
#endif
    }else return 0;
    u16 *dst=pd->words+di;unsigned different=0,hi=0,lo=0;
    for(unsigned i=0;i<words;i+=2){
        hi=src?src[i]:fr2(a+2*i);lo=src?src[i+1]:fr2(a+2*i+2);
        different|=(hi^dst[i])|(lo^dst[i+1]);dst[i]=hi;dst[i+1]=lo;
    }
    if(different){
        if(pd->kind==PAL_PAGE){mark_pal_words(pd,di,words);++pal_generation;}
        if(pd->kind==MAP_PAGE)
            for(unsigned b=di>>5;b<=(di+words-1)>>5;b++)
                map_dirty[pd->plane][b>>5]|=1u<<(b&31);
        else if(pd->kind==ROW_PAGE){for(unsigned row_block=(di)>>5;row_block<=(di+words-1)>>5;row_block++)er_row_dirty[pd->plane]|=1u<<row_block;}
    }
    cpu.a_regs[0].l+=4*count;cpu.a_regs[1].l+=4*count;
    cpu.sr=fnz4(cpu.sr,(hi<<16)|lo);cpu.pc=pc+count*2;cpu.ppc=cpu.pc-2;
    cpu.cycles_remaining-=12*count;return 1;
}

static int fill_longs(unsigned pc,unsigned value_reg,unsigned addr_reg,unsigned counter_reg)
{
    unsigned d=cpu.a_regs[addr_reg].l;
    if(d<0x140000 || d>=0x198000 || (d&1) || value_reg==counter_reg)return 0;
    BusPage *pd=&map_pages[(d-0x140000)>>12];
    if(!pd->words)return 0;
    unsigned i=(d>>1)&pd->mask;
    unsigned room=(pd->mask+1u-i)/2;
    if(!room)return 0;
    unsigned total=(u16)cpu.d_regs[counter_reg].l+1u;
    unsigned count=((unsigned)cpu.cycles_remaining+21)/22;
    if(count>total)count=total;
    if(count>room)count=room;
    if(!count)return 0;
    unsigned v=cpu.d_regs[value_reg].l;
    u16 *out=pd->words+i;
    for(unsigned j=0;j<count;j++){*out++=v>>16;*out++=v;}
    if(pd->kind==MAP_PAGE){
        for(unsigned b=i>>5;b<=(i+2*count-1)>>5;b++)
            map_dirty[pd->plane][b>>5]|=1u<<(b&31);
    }else if(pd->kind==PAL_PAGE){mark_pal_words(pd,i,2*count);++pal_generation;}
    else if(pd->kind==ROW_PAGE){for(unsigned row_block=(i)>>5;row_block<=(i+2*count-1)>>5;row_block++)er_row_dirty[pd->plane]|=1u<<row_block;}
    cpu.a_regs[addr_reg].l+=4*count;
    cpu.d_regs[counter_reg].l=(cpu.d_regs[counter_reg].l&0xffff0000u)|(u16)(total-count-1);
    cpu.sr=fnz4(cpu.sr,v);cpu.pc=count==total?pc+6:pc;cpu.ppc=pc+2;
    cpu.cycles_remaining-=(int)(22*count+(count==total?4:0));return 1;
}
