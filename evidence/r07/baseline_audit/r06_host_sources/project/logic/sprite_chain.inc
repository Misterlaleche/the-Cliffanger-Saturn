#define ER22_ACCESS(object) (*(volatile __typeof__(object) *)&(object))
/* The object-list writer repeats this sequence for each metasprite component.
   Each specialized entry is an exact instruction sequence in World v3. If
   either pointer references a device, retain the individual bus accesses. */
static int sprite_chain_28_0(u32 pc)
{
    const unsigned bytes = 28;
    const int mirrored = 0;
    unsigned d=ER22_ACCESS(cpu.a_regs[4].l);
    unsigned a=ER22_ACCESS(cpu.a_regs[3].l);
    if(a>=0xffff0 || d<0x1bc000 || d>0x1bc7f8)return 0;
    unsigned dx=ER22_ACCESS(cpu.d_regs[1].l);
    unsigned attr=ER22_ACCESS(cpu.d_regs[3].l);
    unsigned sr=ER22_ACCESS(cpu.sr);
    unsigned dy=ER22_ACCESS(cpu.d_regs[0].l);
    unsigned flags=ER22_ACCESS(cpu.d_regs[4].l);
    unsigned value=0;
#ifdef ER_SATURN
    const unsigned short *next_part=0;
    unsigned page_end=0;
#endif
    do {
        unsigned y0,ymode,code,x0,xmode;
#ifdef ER_SATURN
        /* The ROM lookup can evict a FIFO page. Reuse a pointer only for
           consecutive complete records before another page lookup is needed. */
        if(a+10>page_end){
            page_end=(a|2047u)+1u;
            if(a+10<=page_end)next_part=(const u16 *)er_rom_pointer(a);
            else next_part=0;
        }
        if(next_part){
            ymode=ER22_ACCESS(next_part[1]);
            code=ER22_ACCESS(next_part[2]);
            x0=ER22_ACCESS(next_part[3]);
            xmode=ER22_ACCESS(next_part[4]);
            y0=ER22_ACCESS(next_part[0]);
            next_part+=5;
        }else
#endif
        {
            y0=fr2(a);ymode=fr2(a+2);code=fr2(a+4);x0=fr2(a+6);xmode=fr2(a+8);
        }
        unsigned short *obj=&board.sprites[(d-0x1bc000)/2];
        ER22_ACCESS(obj[0])=((y0+dy)&511)+ymode+flags;
        ER22_ACCESS(obj[1])=code;
        int remaining=ER22_ACCESS(cpu.cycles_remaining);
        unsigned base=((mirrored?0u-x0-16u:x0)+dx)&511;
        value=(u16)(base+xmode);a+=10;d+=4;
        if(value&0x8000){
            sr=fadd2(sr,base,xmode,value);
            ER22_ACCESS(cpu.pc)=pc+bytes;
            ER22_ACCESS(cpu.ppc)=pc+bytes-2;
            ER22_ACCESS(cpu.cycles_remaining)=remaining-(mirrored?108:96);
            break;
        }
        unsigned sum=(u16)(value+attr);ER22_ACCESS(obj[2])=sum;d+=4;
        ER22_ACCESS(cpu.ppc)=pc-2;ER22_ACCESS(cpu.pc)=pc;
        remaining-=mirrored?128:116;
        ER22_ACCESS(cpu.cycles_remaining)=remaining;
        if(remaining<=0 || a>=0xffff0 || d>0x1bc7f8){
            /* ADD.W sets X on carry. MOVE.W replaces N/Z and clears V/C.
               A following component overwrites all five flags before exit. */
            unsigned extend=sum<value?16u:0u;
            sr=fnz2((sr&~16u)|extend,sum);
            value=sum;
            break;
        }
    }while(1);
    unsigned previous_d2=ER22_ACCESS(cpu.d_regs[2].l);
    ER22_ACCESS(cpu.a_regs[3].l)=a;ER22_ACCESS(cpu.a_regs[4].l)=d;
    ER22_ACCESS(cpu.d_regs[2].l)=(previous_d2&0xffff0000u)|value;ER22_ACCESS(cpu.sr)=sr;
    return 1;
}
static int sprite_chain_34_1(u32 pc)
{
    const unsigned bytes = 34;
    const int mirrored = 1;
    unsigned d=ER22_ACCESS(cpu.a_regs[4].l);
    unsigned a=ER22_ACCESS(cpu.a_regs[3].l);
    if(a>=0xffff0 || d<0x1bc000 || d>0x1bc7f8)return 0;
    unsigned dx=ER22_ACCESS(cpu.d_regs[1].l);
    unsigned attr=ER22_ACCESS(cpu.d_regs[3].l);
    unsigned sr=ER22_ACCESS(cpu.sr);
    unsigned dy=ER22_ACCESS(cpu.d_regs[0].l);
    unsigned flags=ER22_ACCESS(cpu.d_regs[4].l);
    unsigned value=0;
#ifdef ER_SATURN
    const unsigned short *next_part=0;
    unsigned page_end=0;
#endif
    do {
        unsigned y0,ymode,code,x0,xmode;
#ifdef ER_SATURN
        /* The ROM lookup can evict a FIFO page. Reuse a pointer only for
           consecutive complete records before another page lookup is needed. */
        if(a+10>page_end){
            page_end=(a|2047u)+1u;
            if(a+10<=page_end)next_part=(const u16 *)er_rom_pointer(a);
            else next_part=0;
        }
        if(next_part){
            ymode=ER22_ACCESS(next_part[1]);
            code=ER22_ACCESS(next_part[2]);
            x0=ER22_ACCESS(next_part[3]);
            xmode=ER22_ACCESS(next_part[4]);
            y0=ER22_ACCESS(next_part[0]);
            next_part+=5;
        }else
#endif
        {
            y0=fr2(a);ymode=fr2(a+2);code=fr2(a+4);x0=fr2(a+6);xmode=fr2(a+8);
        }
        unsigned short *obj=&board.sprites[(d-0x1bc000)/2];
        ER22_ACCESS(obj[0])=((y0+dy)&511)+ymode+flags;
        ER22_ACCESS(obj[1])=code;
        int remaining=ER22_ACCESS(cpu.cycles_remaining);
        unsigned base=((mirrored?0u-x0-16u:x0)+dx)&511;
        value=(u16)(base+xmode);a+=10;d+=4;
        if(value&0x8000){
            sr=fadd2(sr,base,xmode,value);
            ER22_ACCESS(cpu.pc)=pc+bytes;
            ER22_ACCESS(cpu.ppc)=pc+bytes-2;
            ER22_ACCESS(cpu.cycles_remaining)=remaining-(mirrored?108:96);
            break;
        }
        unsigned sum=(u16)(value+attr);ER22_ACCESS(obj[2])=sum;d+=4;
        ER22_ACCESS(cpu.ppc)=pc-2;ER22_ACCESS(cpu.pc)=pc;
        remaining-=mirrored?128:116;
        ER22_ACCESS(cpu.cycles_remaining)=remaining;
        if(remaining<=0 || a>=0xffff0 || d>0x1bc7f8){
            /* ADD.W sets X on carry. MOVE.W replaces N/Z and clears V/C.
               A following component overwrites all five flags before exit. */
            unsigned extend=sum<value?16u:0u;
            sr=fnz2((sr&~16u)|extend,sum);
            value=sum;
            break;
        }
    }while(1);
    unsigned previous_d2=ER22_ACCESS(cpu.d_regs[2].l);
    ER22_ACCESS(cpu.a_regs[3].l)=a;ER22_ACCESS(cpu.a_regs[4].l)=d;
    ER22_ACCESS(cpu.d_regs[2].l)=(previous_d2&0xffff0000u)|value;ER22_ACCESS(cpu.sr)=sr;
    return 1;
}
#undef ER22_ACCESS
static int clear_unused_sprites(void)
{
    unsigned a=cpu.a_regs[4].l,n=(u16)cpu.d_regs[0].l+1u;
    if(a<0x1bc000 || a>=0x1bc800 || n>(0x1bc800-a+7)/8)return 0;
    unsigned limit=(unsigned)(cpu.cycles_remaining+27)/28;
    if(!limit)limit=1;
    unsigned count=n<limit?n:limit;
    unsigned short *dst=&board.sprites[(a-0x1bc000)/2];
    for(unsigned i=0;i<count;i++)dst[i*4]=cpu.d_regs[1].l;
    cpu.a_regs[4].l=a+count*8;cpu.cycles_remaining-=28*count;
    cpu.d_regs[0].l=(cpu.d_regs[0].l&0xffff0000u)|(u16)(n-count-1);
    cpu.sr=fnz2(cpu.sr,cpu.d_regs[1].l);cpu.pc=count==n?0xe93e:0xe936;cpu.ppc=0xe93a;
    return 1;
}
