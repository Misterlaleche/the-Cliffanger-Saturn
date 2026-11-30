/* Generated location adapter for the exact protected R06 Board source. */
#include "/workspace/scratch/5ff592c17efa/performance_recovery/work/project/logic/board.h"
#include "/workspace/scratch/5ff592c17efa/performance_recovery/work/project/logic/raster.h"
#ifdef ER_SATURN
#include "/workspace/scratch/5ff592c17efa/performance_recovery/work/project/logic/rom.h"
#endif
#include <string.h>
typedef struct {short source;unsigned char map[4],x,n;} Port;
#include "/workspace/scratch/5ff592c17efa/performance_recovery/work/project/logic/deco_table.inc"

Board board;
unsigned int map_dirty[4][2],pal_generation;
unsigned int er_row_dirty[4];
unsigned int er_pal_dirty[2];
M68kCpu cpu;
static unsigned char *program;
static unsigned short banks[2][128],bx,bmask,latchaddr,latchdata;
static unsigned char bank,latched,region,raster,irqmode,irqv,irqr,vblank;
static unsigned int line;
static ErRasterFrame raster_frame;
static unsigned short raster_visible_rows[2][512];
static unsigned char raster_recording;
const ErRasterFrame *board_raster_frame(void){return &raster_frame;}
const unsigned short (*board_raster_rows(void))[512]{return raster_visible_rows;}
/* Called before a changed control write. Rewrites to one register on the
   same line share its final visible value; no CPU/device state is changed. */
static void raster_control_write(unsigned bank,unsigned reg,unsigned value)
{
    unsigned index=bank*8+reg;
    if(raster_frame.changed_writes<65535)++raster_frame.changed_writes;
    for(unsigned i=raster_frame.count;i>0;){
        ErRasterEvent *event=&raster_frame.events[--i];
        if(event->line!=line)break;
        if(event->index==index){event->value=value;return;}
    }
    if(raster_frame.count==ER_RASTER_CAPACITY){
        raster_frame.overflow=1;
        return;
    }
    ErRasterEvent *event=&raster_frame.events[raster_frame.count++];
    event->value=value;event->line=line;event->index=index;
}
#ifdef PROFILE
unsigned int hits[0x80000],pages[4096];
static void hook(M68kCpu *c,u32 pc){(void)c;if(pc<0x100000)++hits[pc/2];}
#endif
typedef struct {unsigned short *words;unsigned short mask;unsigned char kind,plane;} BusPage;
enum {RAM_PAGE=1, MAP_PAGE, PAL_PAGE, ROW_PAGE};
/* map_bus assigns pages only through 0x57 (WRAM ending at 0x197fff).
 * I/O, sprites and DMA above that range use their ordered handlers below. */
static BusPage map_pages[0x58];
/* Accepted PAL spans stay within one 2048-word bus page. One bit covers
   64 words (32 colors); lo/hi are therefore both in 0..31. */
static void mark_pal_words(const BusPage *page,unsigned first,unsigned count)
{
    unsigned lo=first>>6,hi=(first+count-1)>>6;
    er_pal_dirty[page->plane]|=(~0u<<lo)&(~0u>>(31-hi));
}
static void map_bus(void)
{
    for(unsigned t=0;t<2;t++){
        unsigned b=t*16;map_pages[b]=(BusPage){board.ctrl[t],7,RAM_PAGE,t};
        for(unsigned k=0;k<2;k++){
            unsigned plane=t*2+k;
            map_pages[b+4+2*k]=(BusPage){board.map[plane],2047,MAP_PAGE,plane};
            map_pages[b+12+2*k]=(BusPage){board.row[plane],1023,ROW_PAGE,plane};
        }
    }
    for(unsigned i=0;i<2;i++)map_pages[0x48+i]=(BusPage){board.pal+i*2048,2047,PAL_PAGE,i};
    for(unsigned i=0;i<4;i++)map_pages[0x54+i]=(BusPage){board.ram+i*2048,2047,RAM_PAGE,0};
}
static unsigned int device_addr(unsigned int a){return ((a>>3)&0x7800)|(a&0x7ff);}
static unsigned short read_port(unsigned int a)
{
    unsigned int k=device_addr(a),addr=k&2047;
    if ((k>>11)!=region) return 0;
    if (latched && addr==latchaddr){latched=0;return latchdata;}
    latched=0;
    const Port *p=port_table+(addr>>1);
    unsigned int w=0,result=0;
    if(p->source>=0)w=banks[bank][p->source>>1];
    else if(p->source==-1)w=board.pad;
    else if(p->source==-2)w=(board.system&~8)|(vblank?8:0);
    else w=board.dip;
    result=wiring[p->map[0]][w&15]|wiring[p->map[1]][(w>>4)&15]|wiring[p->map[2]][(w>>8)&15]|wiring[p->map[3]][w>>12];
    if(p->source==0x78)bank^=1;
    if(p->x)result^=bx;
    if(p->n)result&=~bmask;
    return (unsigned short)result;
}
static void write_port(unsigned int a,unsigned short value,unsigned short mask)
{
    unsigned int k=device_addr(a),addr=k&2047;
    if((k>>11)==8){if((addr&15)==2)region=value&15;return;}
    if((k>>11)!=region)return;
    latchaddr=addr;latchdata=value;latched=1;
    unsigned short *target=&banks[bank][(addr>>1)&127];
    *target=(*target&~mask)|(value&mask);
    if((addr&255)==0x2c)bx=(bx&~mask)|(value&mask);
    if((addr&255)==0x36)bmask=(bmask&~mask)|(value&mask);
    if((addr&255)==0x64 && board.sound_count<32)board.sounds[board.sound_count++]=value&255;
}
/* DECO bit4 selects raster1 (IRQ3) when set, raster2 (IRQ4) when clear. */
static void irq(void){m68k_set_irq(&cpu,irqv?5:irqr?((irqmode&16)?3:4):0);}
static u16 read16(M68kCpu *unused,u32 a);
static u16 rp_impl_read16(M68kCpu *unused,u32 a)
{
    (void)unused;
    #ifdef PROFILE
    if(a<0x100000)++pages[a>>8];
#endif
#ifdef ER_SATURN
    if(a<0x100000)return er_rom16(a);
#else
    if(a<0x100000)return ((u16)program[a]<<8)|program[a+1];
#endif
    if(a>=0x140000 && a<0x198000){
        BusPage *page=&map_pages[(a-0x140000)>>12];
        if(page->words)return page->words[(a>>1)&page->mask];
    }
    if((a>>11)==0x378)return board.sprites[(a>>1)&1023];
    if((a>=0x198000&&a<0x19c000)||(a>=0x1a0000&&a<0x1a4000))return read_port(a);
    if((a&~7u)==0x1a4000){
        switch(a&6){case 2:return 0xff00|raster;case 4:irqr=0;irq();return 0xffff;case 6:return 0xff80|(irqv<<4)|(irqr<<5)|(vblank<<1);}
    }
    return 0xffff;
}
static u16 read16(M68kCpu *unused,u32 a)
{
 rp_access_begin(RP_H_READ16,0,2,a);u16 value=rp_impl_read16(unused,a);rp_access_end();return value;
}
static void put(u32 a,u16 d,u16 mask);
static void rp_impl_put(u32 a,u16 d,u16 mask)
{
    if(a>=0x140000 && a<0x198000){
        BusPage *page=&map_pages[(a-0x140000)>>12];
        if(page->words){
            unsigned i=(a>>1)&page->mask;
            unsigned short *m=page->words+i;
            unsigned v=mask==65535?d:(*m&~mask)|(d&mask);
            if(page->kind==RAM_PAGE){
                if(a<0x160000u && raster_recording && line<248u && *m!=v)
                    raster_control_write(page->plane,i,v);
                *m=v;return;
            }
            if(page->kind==ROW_PAGE){*m=v;er_row_dirty[page->plane]|=1u<<(i>>5);return;}
            if(*m!=v){
                *m=v;
                if(page->kind==PAL_PAGE){er_pal_dirty[page->plane]|=1u<<(i>>6);++pal_generation;}
                else map_dirty[page->plane][i>>10]|=1u<<((i>>5)&31);
            }
            return;
        }
    }
    if((a>>11)==0x378){unsigned short *m=&board.sprites[(a>>1)&1023];*m=mask==65535?d:(*m&~mask)|(d&mask);return;}
    if((a>=0x198000&&a<0x19c000)||(a>=0x1a0000&&a<0x1a4000)){write_port(a,d,mask);return;}
    if(a==0x1ac000){memcpy(board.display,board.sprites,2048);++board.dmas;return;}
    if((a&~7u)==0x1a4000 && (mask&255)){
        if((a&6)==0){irqmode=d;if(d&2){irqr=0;irq();}}
        else if((a&6)==2)raster=d;else if((a&6)==4){irqv=0;irq();}
    }
}
static void put(u32 a,u16 d,u16 mask)
{
 rp_access_begin(RP_H_PUT,1,2,a);rp_impl_put(a,d,mask);rp_access_end();
}
int er_poll_unchanged(unsigned int pc)
{
    if(pc==0xb1c4)return vblank;
    return 1; /* This back-edge can only be released by the interrupt handler. */
}
static u8 read8(M68kCpu *c,u32 a){unsigned short v=read16(c,a&~1u);return (a&1)?v:v>>8;}
static u32 read32(M68kCpu *c,u32 a){u32 hi=read16(c,a);return (hi<<16)|read16(c,a+2);}
static void write8(M68kCpu *c,u32 a,u8 b){(void)c;if(a&1)put(a&~1u,b,255);else put(a,(u16)b<<8,0xff00);}
static void write16(M68kCpu *c,u32 a,u16 b){(void)c;put(a,b,65535);}
static void write32(M68kCpu *c,u32 a,u32 b){write16(c,a,b>>16);write16(c,a+2,b);}
#ifdef ER_TRANSLATE
#ifdef ER_SATURN
typedef u32 ram_long __attribute__((may_alias));
_Static_assert(__alignof__(Board)>=4 && (__builtin_offsetof(Board,ram)&3u)==0,
               "Native long RAM reads require the Board RAM base to be aligned");
#endif
/* RAM and resident-ROM byte/word reads stay leaf functions. Only missing
   ROM pages and device callbacks use the original ordered slow paths. */
static __attribute__((noinline,noclone)) u16 fr2_slow(u32 a)
{
#ifdef ER_SATURN
 if(a<0x100000)return er_rom16(a);
#endif
 return read16(&cpu,a);
}
static __attribute__((noinline,noclone)) u16 fr2(u32 a);
static __attribute__((noinline,noclone)) u16 rp_impl_fr2(u32 a)
{
 if((a&0xffc000)==0x194000)return *(u16 *)((u8 *)board.ram+(a&0x3ffeu));
 a&=0xffffff;
#ifdef ER_SATURN
 if(a<0x100000){
  const unsigned char *p=er_pages[a>>11];
  if(p)return *(const u16 *)(p+(a&2046));
 }
#endif
 return fr2_slow(a);
}
static __attribute__((noinline,noclone)) u16 fr2(u32 a)
{
 rp_access_begin(RP_H_FR2,0,2,a);unsigned value=rp_impl_fr2(a);rp_access_end();return value;
}
/* Keep the common RAM read a leaf on SH-2. The noinline boundaries prevent
   the ROM decoder and device callbacks from adding register saves to it. */
static __attribute__((noinline,noclone)) u32 fr4_slow(u32 a)
{
#ifdef ER_SATURN
 if(a<0x100000 && (a&2047)<2046){
  const u16 *p=(const u16 *)er_rom_pointer(a);
  if(!((unsigned long)p&3))return *(const ram_long *)p;
  return ((u32)p[0]<<16)|p[1];
 }
#endif
 u32 h=fr2(a);return (h<<16)|fr2(a+2);
}
static __attribute__((noinline,noclone)) u32 fr4(u32 a);
static __attribute__((noinline,noclone)) u32 rp_impl_fr4(u32 a)
{
#ifdef ER_SATURN
 if((a&0x00ffc002u)==0x00194000u)return *(const ram_long *)((const u8 *)board.ram+(a&0x3ffcu));
#endif
 a&=0xffffff;
 if(a>=0x194000 && a<0x197ffe){
  const u16 *p=(const u16 *)((const u8 *)board.ram+(a&0x3ffeu));
  return ((u32)p[0]<<16)|p[1];
 }
 return fr4_slow(a);
}
static __attribute__((noinline,noclone)) u32 fr4(u32 a)
{
 rp_access_begin(RP_H_FR4,0,4,a);unsigned value=rp_impl_fr4(a);rp_access_end();return value;
}
static __attribute__((noinline,noclone)) u8 fr1_slow(u32 a)
{
#ifdef ER_SATURN
 if(a<0x100000)return *er_rom_pointer(a);
#endif
 u16 v=fr2(a&~1u);return a&1?v:v>>8;
}
static __attribute__((noinline,noclone)) u8 fr1(u32 a);
static __attribute__((noinline,noclone)) u8 rp_impl_fr1(u32 a)
{
 if((a&0xffc000)==0x194000){
#ifdef ER_SATURN
  return ((u8 *)board.ram)[a&0x3fff];
#else
  u16 v=*(u16 *)((u8 *)board.ram+(a&0x3ffeu));return a&1?v:v>>8;
#endif
 }
 a&=0xffffff;
#ifdef ER_SATURN
 if(a<0x100000){
  const unsigned char *p=er_pages[a>>11];
  if(p)return p[a&2047];
 }
#endif
 return fr1_slow(a);
}
static __attribute__((noinline,noclone)) u8 fr1(u32 a)
{
 rp_access_begin(RP_H_FR1,0,1,a);unsigned value=rp_impl_fr1(a);rp_access_end();return value;
}
static inline void fw2(u32 a,u16 v);
static inline void rp_impl_fw2(u32 a,u16 v)
{
 a&=0xffffff;
 if((a&0xffc000)==0x194000){*(u16 *)((u8 *)board.ram+(a&0x3ffeu))=v;return;}
 if((a&0xfff800)==0x1bc000){*(u16 *)((u8 *)board.sprites+(a&2046u))=v;return;}
 put(a,v,65535);
}
static inline void fw2(u32 a,u16 v)
{
 rp_access_begin(RP_H_FW2,1,2,a);rp_impl_fw2(a,v);rp_access_end();
}
static inline void fw1(u32 a,u8 v);
static inline void rp_impl_fw1(u32 a,u8 v)
{
 a&=0xffffff;
#ifdef ER_SATURN
 if((a&0xffc000)==0x194000){((u8 *)board.ram)[a&0x3fff]=v;return;}
#endif
 write8(&cpu,a,v);
}
static inline void fw1(u32 a,u8 v)
{
 rp_access_begin(RP_H_FW1,1,1,a);rp_impl_fw1(a,v);rp_access_end();
}
/* Ordered non-RAM writes retain the normal bus helpers. The RAM path can
   tail-call this function without a stack frame of its own. */
static __attribute__((noinline,noclone)) void fw4_slow(u32 a,u32 v)
{
 fw2(a,v>>16);fw2(a+2,v);
}
static __attribute__((noinline,noclone)) void fw4(u32 a,u32 v);
static __attribute__((noinline,noclone)) void rp_impl_fw4(u32 a,u32 v)
{
#ifdef ER_SATURN
 if((a&0x00ffc003u)==0x00194000u){*(ram_long *)((u8 *)board.ram+(a&0x3ffcu))=v;return;}
#endif
 a&=0xffffff;
 if(a>=0x194000 && a<0x197ffe){u16 *p=(u16 *)((u8 *)board.ram+(a&0x3ffeu));
  p[0]=v>>16;p[1]=v;return;}
 fw4_slow(a,v);
}
static __attribute__((noinline,noclone)) void fw4(u32 a,u32 v)
{
 rp_access_begin(RP_H_FW4,1,4,a);rp_impl_fw4(a,v);rp_access_end();
}
#define MAKE_FLAGS(n,type,sign) \
static __attribute__((always_inline)) inline unsigned fnz##n(unsigned sr,unsigned z){return (sr&~15u)|(!(type)z?4:0)|((z&sign)?8:0);} \
static __attribute__((always_inline)) inline unsigned fadd##n(unsigned sr,unsigned y,unsigned x,unsigned z){unsigned c=(type)z<(type)y;return (fnz##n(sr,z)&~16u)|(c*17)|((~(y^x)&(y^z)&sign)?2:0);} \
static __attribute__((always_inline)) inline unsigned fcmp##n(unsigned sr,unsigned y,unsigned x,unsigned z){return fnz##n(sr,z)|((type)y<(type)x)|(((y^x)&(y^z)&sign)?2:0);} \
static __attribute__((always_inline)) inline unsigned fsub##n(unsigned sr,unsigned y,unsigned x,unsigned z){unsigned f=fcmp##n(sr,y,x,z);return (f&~16u)|((f&1)<<4);}
MAKE_FLAGS(1,u8,128u)
MAKE_FLAGS(2,u16,32768u)
MAKE_FLAGS(4,u32,0x80000000u)
#include "/workspace/scratch/5ff592c17efa/performance_recovery/work/project/logic/sprite_chain.inc"
#include "/workspace/scratch/5ff592c17efa/performance_recovery/work/project/logic/transfer.inc"
#include "/workspace/scratch/5ff592c17efa/performance_recovery/work/project/logic/palette.inc"
#include "/tmp/cliffanger_profile_8193_final/source/phase567/cpu/er_native_pages.inc"
#include "/tmp/cliffanger_profile_8193_final/source/project/logic/phase2_cpu.inc"
#include "/workspace/scratch/5ff592c17efa/performance_recovery/work/phase567/cpu/er_exact_legacy_membership.inc"
#if defined(ER_SATURN) || defined(ER13_OVERLAY_HOST_TEST)
#include "/tmp/cliffanger_profile_8193_final/source/phase567/cpu/er_scale_overlay_context.inc"
#endif
#include "/tmp/cliffanger_profile_8193_final/source/phase567/cpu/er_local_fast.inc"
#include "/tmp/cliffanger_profile_8193_final/source/project/logic/raster_cpu.inc"
#if (defined(ER_SATURN) || defined(ER13_OVERLAY_HOST_TEST)) && !defined(ER34_DISABLE_CPU)
#include "/workspace/scratch/5ff592c17efa/performance_recovery/work/project/logic/phase34_gateway.inc"
#define ER34_RUN er34_overlay_run
#else
#define ER34_RUN er09_run
#endif
#ifdef GUEST_PROFILE
unsigned int entries[0x80000],fallback[0x80000];
int er_fast(unsigned int pc){int ok=er_legacy_candidate(pc)?translated(pc):0;if(!ok)ok=phase2_translated(pc);if(!ok && pc-0xb920u<0x2eu)ok=er09_raster(pc);if(!ok)ok=ER34_RUN(pc);if(pc<0x100000){entries[pc/2]++;if(!ok)fallback[pc/2]++;}return ok;}
#else
int er_fast(unsigned int pc){int ok=er_legacy_candidate(pc)?translated(pc):0;if(!ok)ok=phase2_translated(pc);if(!ok && pc-0xb920u<0x2eu)ok=er09_raster(pc);return ok?ok:ER34_RUN(pc);}
#endif
#endif
void board_reset(unsigned char *rom,unsigned short dip)
{
    map_bus();program=rom;memset(&board,0,sizeof(board));memset(banks,255,sizeof(banks));
    memset(&raster_frame,0,sizeof(raster_frame));raster_recording=0;
    memset(raster_visible_rows,0,sizeof(raster_visible_rows));
    for(unsigned k=0;k<4;k++)er_row_dirty[k]=~0u;
    er_pal_dirty[0]=er_pal_dirty[1]=~0u;
    bx=bmask=latched=bank=region=raster=irqv=irqr=vblank=0;irqmode=2;line=0;
    board.pad=0xffff;board.system=0xfff7;board.dip=dip;
    m68k_init(&cpu,0,0);
    cpu.read8_cb=read8;cpu.read16_cb=read16;cpu.read32_cb=read32;
    cpu.write8_cb=write8;cpu.write16_cb=write16;cpu.write32_cb=write32;
    m68k_reset(&cpu);
#ifdef PROFILE
    cpu.instr_hook_cb=hook;
#endif
}
void board_step(unsigned short pad,unsigned short system)
{
    memcpy(raster_frame.initial,board.ctrl,sizeof(raster_frame.initial));
    raster_frame.count=raster_frame.changed_writes=0;
    raster_frame.valid=raster_frame.overflow=0;raster_recording=1;
    board.pad=pad;board.system=system;board.sound_count=0;
    for(line=0;line<274;line++){
        vblank=line<8 || line>=248;
        if(line==248){
            memcpy(raster_visible_rows[0],board.row[2],sizeof(raster_visible_rows[0]));
            memcpy(raster_visible_rows[1],board.row[3],sizeof(raster_visible_rows[1]));
            irqv=1;irq();
        }
        if(line==raster && line>=8 && line<248 && !(irqmode&2)){irqr=1;irq();}
        m68k_execute(&cpu,752);
        /* No device can wake this branch before the next display edge. */
        if (((cpu.pc==0x4d66 && cpu.ppc==0x4d70) ||
             (cpu.pc==0xb1c4 && cpu.ppc==0xb1cc && vblank)) &&
            cpu.irq_level<=(int)((cpu.sr>>8)&7)) {
            unsigned int next=line<8?8:line<248?248:274;
            if (!(irqmode&2) && raster>=8 && raster>line && raster<next)next=raster;
            rp_extra(RP_X_SKIPPED_SCANLINES,next-line-1);
            line=next-1;
        }
    }
    raster_recording=0;raster_frame.valid=1;
    ++board.ticks;
}
/* Portable power-on checkpoint captured before the first credit is inserted. Only
   architectural registers and device memory cross the host/SH-2 boundary. */
#ifdef ER_EXPORT
#include <stdio.h>
static void wordout(FILE *f,unsigned int v){fputc(v>>8,f);fputc(v&255,f);}
static void longout(FILE *f,unsigned int v){wordout(f,v>>16);wordout(f,v);}
void board_capture(const char *path)
{
 FILE *f=fopen(path,"wb");fwrite("ERB1",1,4,f);
 for(unsigned int i=0;i<8;i++)longout(f,cpu.d_regs[i].l);
 for(unsigned int i=0;i<8;i++)longout(f,cpu.a_regs[i].l);
 longout(f,cpu.pc);longout(f,cpu.ppc);longout(f,cpu.ssp);longout(f,cpu.usp);wordout(f,cpu.sr);
 const unsigned short *w=&board.ctrl[0][0];for(unsigned int i=0;i<offsetof(Board,pad)/2;i++)wordout(f,w[i]);
 for(unsigned int i=0;i<2;i++)for(unsigned j=0;j<128;j++)wordout(f,banks[i][j]);
 unsigned short tail[]={bx,bmask,latchaddr,latchdata,bank,latched,region,raster,irqmode,irqv,irqr,vblank};
 for(unsigned int i=0;i<12;i++)wordout(f,tail[i]);fclose(f);
}
#endif
static unsigned int take_long(const unsigned short **words)
{unsigned int a=*(*words)++;return (a<<16)|*(*words)++;}
void board_restore_native(const unsigned short *w,unsigned short dip)
{
 board_reset(program,dip);w+=2;
 for(unsigned int i=0;i<8;i++)cpu.d_regs[i].l=take_long(&w);
 for(unsigned int i=0;i<8;i++)cpu.a_regs[i].l=take_long(&w);
 cpu.pc=take_long(&w);cpu.ppc=take_long(&w);cpu.ssp=take_long(&w);cpu.usp=take_long(&w);cpu.sr=*w++;
 unsigned short *dest=&board.ctrl[0][0];
 for(unsigned int i=0;i<offsetof(Board,pad)/2;i++)dest[i]=*w++;
 for(unsigned int i=0;i<2;i++)for(unsigned j=0;j<128;j++)banks[i][j]=*w++;
 bx=*w++;bmask=*w++;latchaddr=*w++;latchdata=*w++;bank=*w++;latched=*w++;region=*w++;raster=*w++;irqmode=*w++;irqv=*w++;irqr=*w++;vblank=*w++;irq();
 board.ticks=85;
}
