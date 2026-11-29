/* Three ROM routines fade one four-byte RGB entry per DBF iteration.
   Keep the architectural register effects, flags and emulated scanline budget. */
static int palette_loop(unsigned pc)
{
    unsigned a=cpu.a_regs[0].l,d=cpu.a_regs[1].l;
    if(d==a+2 || (a|d)&1 || d<0x194000 || d>0x197ffc)return 0;
    unsigned count=(u16)cpu.d_regs[1].l+1, limit=(0x198000-d)/4;
    if(a<0x100000){
        unsigned page_left=(2048-(a&2047))/4;
        if(limit>page_left)limit=page_left;
    }else if(a>=0x194000 && a<=0x197ffc){
        unsigned left=(0x198000-a)/4;if(limit>left)limit=left;
    }else return 0;
    if(!limit)return 0;
    const u16 *src=0;
    if(a>=0x194000)src=board.ram+((a-0x194000)/2);
#ifdef ER_SATURN
    else src=(const u16 *)er_rom_pointer(a);
#endif
    u16 *dst=board.ram+((d-0x194000)/2);
    unsigned reg=cpu.d_regs[0].l, amount=(u16)cpu.d_regs[5].l, threshold=(u8)amount;
    /* The original min/max routines can also accept a full D5 word. Let
       individual instructions handle that rare case. */
    if(amount>255 && pc!=0x5090)return 0;
    static u16 lookup[256];
    static unsigned lookup_key;
    unsigned key=(pc<<8)|threshold;
    if(lookup_key!=key){
        for(unsigned i=0;i<256;i++){
            unsigned changed=pc==0x50e0?i>=threshold:i<threshold;
            unsigned value=pc==0x5090?(changed?0:i-threshold):(changed?threshold:i);
            lookup[i]=value|(changed<<8);
        }
        lookup_key=key;
    }
    unsigned iterations=0,sr=cpu.sr,last=0;int spent=0;
    do {
        unsigned first=src?src[0]:fr2(a), packed=src?src[1]:fr2(a+2);
        unsigned x=lookup[first&255],y=lookup[packed>>8],z=lookup[packed&255];
        dst[0]=(u8)x;dst[1]=(y<<8)|(u8)z;
        if(pc==0x5090 && ((x|y|z)&256))reg=0;
        last=z;
        if(src)src+=2;
        dst+=2;a+=4;iterations++;spent+=110+4*((x>>8)+(y>>8)+(z>>8));
    }while(iterations<count && iterations<limit && spent<cpu.cycles_remaining);
    reg=(reg&0xffff0000u)|(u8)last;
    if(pc==0x5090)sr=(sr&~16u)|((last>>4)&16u);
    cpu.a_regs[0].l=a;cpu.a_regs[1].l+=4*iterations;
    cpu.d_regs[0].l=reg;cpu.d_regs[1].l=(cpu.d_regs[1].l&0xffff0000u)|(u16)(count-iterations-1);
    cpu.sr=fnz1(sr,(u8)reg);cpu.pc=iterations==count?pc+38:pc;
    cpu.ppc=pc+34;cpu.cycles_remaining-=spent;return 1;
}
