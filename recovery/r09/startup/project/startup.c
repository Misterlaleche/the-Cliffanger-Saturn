#include "startup.h"
#include <string.h>

static unsigned be16(const unsigned char *p){return ((unsigned)p[0]<<8)|p[1];}
static unsigned be32(const unsigned char *p){return (be16(p)<<16)|be16(p+2);}

int er_startup_header(ErStartupInfo *i,const unsigned char *h,unsigned bytes)
{
 if(bytes<64||memcmp(h,"EIN1",4)||be16(h+4)!=1||be16(h+6)!=64||
    be16(h+8)!=320||be16(h+10)!=240||be16(h+20)||be16(h+22))return 0;
 i->ticks=be16(h+12);i->slots=be16(h+14);i->luts=be16(h+16);i->max_commands=be16(h+18);
 i->index_off=be32(h+24);i->stream_off=be32(h+28);i->atlas_off=be32(h+32);
 i->atlas_bytes=be32(h+36);i->lut_off=be32(h+40);i->total_bytes=be32(h+44);
 if(!i->ticks||i->ticks>4096||!i->slots||i->slots>ER_STARTUP_MAX_SLOTS||
    !i->luts||i->luts>4096||!i->max_commands||i->max_commands>630||
    i->total_bytes!=bytes||(bytes&3u)||be32(h+48)!=1||
    be32(h+52)!=6000000u||be32(h+56)!=103024u||be32(h+60)!=ER_STARTUP_PALETTES)return 0;
 if(i->index_off!=64||i->stream_off!=64+(i->ticks+1)*4u||
    i->atlas_off<i->stream_off||i->atlas_off>ER_STARTUP_MAX_PREFIX||(i->atlas_off&31u)||
    i->atlas_off>bytes||i->atlas_bytes!=bytes-i->atlas_off||
    i->atlas_bytes>0x80000u-ER_STARTUP_VRAM||(i->lut_off&31u)||
    i->lut_off>i->atlas_bytes||i->luts*32u!=i->atlas_bytes-i->lut_off)return 0;
 /* No font pixels are ever sourced as image data or lookup tables. */
 if(ER_STARTUP_VRAM+i->lut_off<ER_STARTUP_FONT_END &&
    ER_STARTUP_VRAM+i->atlas_bytes>ER_STARTUP_FONT_FIRST)return 0;
 return 1;
}

static int command_valid(const ErStartupInfo *i,const ErPresentationCommand *c)
{
 if(!c->size)return !c->x&&!c->y&&!c->srca&&!c->palette&&!c->flip;
 unsigned w=(c->size>>8)*8u,h=c->size&255u,start=c->srca*8u,bytes=w*h/2u;
 if(!w||w>320||!h||h>240||c->palette>=ER_STARTUP_PALETTES||c->flip>3||
    c->x<=32-(int)w||c->x>=288||c->y<=-(int)h||c->y>=240||
    start<ER_STARTUP_VRAM||start>ER_STARTUP_VRAM+i->lut_off||
    bytes>ER_STARTUP_VRAM+i->lut_off-start)return 0;
 return !(start<ER_STARTUP_FONT_END && start+bytes>ER_STARTUP_FONT_FIRST);
}

int er_startup_advance(ErStartup *s)
{
 const ErStartupInfo *i=&s->info;
 if(s->position>=i->ticks)return 0;
 unsigned off=be32(s->bank+i->index_off+s->position*4u);
 unsigned end=be32(s->bank+i->index_off+(s->position+1)*4u);
 if(off<i->stream_off||end<off||end>i->atlas_off||end-off<8u)return -1;
 const unsigned char *p=s->bank+off;
 unsigned updates=be16(p+2),palettes=be16(p+4),sounds=be16(p+6);
 unsigned size=8u+updates*14u+palettes*4u+sounds*2u;
 if(updates>i->slots||palettes>ER_STARTUP_PALETTES||sounds>32u||
    size>end-off||end-off-size>3u)return -1;
 s->background=be16(p);if(s->background&0x8000u)return -1;p+=8;
 for(unsigned n=0;n<updates;n++,p+=14){
  unsigned slot=be16(p);if(slot>=i->slots)return -1;
  ErPresentationCommand c;
  c.x=(short)be16(p+2);c.y=(short)be16(p+4);c.srca=be16(p+6);
  c.size=be16(p+8);c.palette=be16(p+10);c.flip=be16(p+12);
  if(!command_valid(i,&c))return -1;s->commands[slot]=c;
 }
 for(unsigned n=0;n<palettes;n++,p+=4){
  unsigned bank=be16(p),lut=be16(p+2);
  if(bank>=ER_STARTUP_PALETTES||lut>=i->luts)return -1;
  s->lookup[bank]=(ER_STARTUP_VRAM+i->lut_off)/8u+lut*4u;
 }
 s->sound_count=sounds;s->sounds=p;
 for(unsigned n=0;n<sounds;n++,p+=2){
  unsigned raw=be16(p);
  if(raw!=0 && raw!=1 && raw!=0x0f && raw!=0x1a && raw!=0x35)return -1;
 }
 while(p<s->bank+end)if(*p++)return -1;
 ++s->position;return 1;
}

int er_startup_init(ErStartup *s,const unsigned char *bank,const ErStartupInfo *i,
                    ErPresentationCommand *commands,unsigned short *lookup)
{
 s->info=*i;s->bank=bank;s->commands=commands;s->lookup=lookup;s->position=0;
 memset(commands,0,i->slots*sizeof(*commands));memset(lookup,0,ER_STARTUP_PALETTES*sizeof(*lookup));
 if(be32(bank+i->index_off)!=i->stream_off)return 0;
 /* Validate the full stream before publishing any visible frame. No optical
    read, allocation or cache mutation occurs while the opening is playing. */
 for(unsigned frame=0;frame<i->ticks;frame++){
  if(er_startup_advance(s)!=1)return 0;
  unsigned count=0;
  for(unsigned slot=0;slot<i->slots;slot++){
   const ErPresentationCommand *c=commands+slot;
   if(!c->size)continue;
   if(!lookup[c->palette])return 0;
   unsigned offset=0,height=c->size&255u;
   while(offset<height){
    unsigned h=height-offset;if(h>=64)h=64;else if(h>=32)h=32;else if(h>16)h=16;
    int top=c->y+((c->flip&2)?(int)(height-h-offset):(int)offset);
    if(top<240 && top+(int)h>0)++count;
    offset+=h;
   }
  }
  if(count>i->max_commands)return 0;
 }
 unsigned end=be32(bank+i->index_off+i->ticks*4u);
 if(end>i->atlas_off||i->atlas_off-end>=32u)return 0;
 for(unsigned n=end;n<i->atlas_off;n++)if(bank[n])return 0;
 memset(commands,0,i->slots*sizeof(*commands));memset(lookup,0,ER_STARTUP_PALETTES*sizeof(*lookup));
 s->position=0;s->background=s->sound_count=0;s->sounds=0;return 1;
}

unsigned er_startup_tick(unsigned vblanks,unsigned ticks)
{
 unsigned limit=(ticks*38634u+37608u)/37609u;
 return vblanks>=limit?ticks:vblanks*37609u/38634u;
}

#ifndef ER_STARTUP_HOST_TEST
#include <jo/jo.h>
#include "render.h"
#include "color.h"
#include "scene_audio.h"

static ErStartup opening;
_Static_assert(ER_STARTUP_MAX_PREFIX+ER_STARTUP_MAX_SLOTS*sizeof(ErPresentationCommand)+
 ER_STARTUP_PALETTES*2u<=ER_STARTUP_SCRATCH_BYTES,"Opening exceeds pregame low-WRAM scratch");

void release_startup_art(void)
{
 opening.bank=0;opening.commands=0;opening.lookup=0;opening.sounds=0;
}

bool load_startup_art(void)
{
 jo_file file;unsigned char header[64];ErStartupInfo info;
 unsigned short buffer[512] __attribute__((aligned(4)));
 release_startup_art();
 if(!jo_fs_open(&file,"INTRO.BIN"))return false;
 if(jo_fs_read_next_bytes(&file,(char *)header,64)!=64||
    !er_startup_header(&info,header,file.size)){jo_fs_close(&file);return false;}
 unsigned bytes=info.atlas_off+info.slots*sizeof(ErPresentationCommand)+ER_STARTUP_PALETTES*2u;
 if(bytes>ER_STARTUP_SCRATCH_BYTES){jo_fs_close(&file);return false;}
 unsigned char *memory=(unsigned char *)ER_STARTUP_SCRATCH;jo_memcpy(memory,header,64);
 for(unsigned off=64;off<info.atlas_off;){
  unsigned count=info.atlas_off-off;if(count>1024u)count=1024u;
  if(jo_fs_read_next_bytes(&file,(char *)memory+off,count)!=(int)count)goto failed;
  off+=count;
 }
 ErPresentationCommand *commands=(ErPresentationCommand *)(memory+info.atlas_off);
 unsigned short *lookup=(unsigned short *)(commands+info.slots);
 if(!er_startup_init(&opening,memory,&info,commands,lookup))goto failed;
 for(unsigned off=0;off<info.atlas_bytes;){
  unsigned count=info.atlas_bytes-off;if(count>sizeof(buffer))count=sizeof(buffer);
  /* Split the original font hole and palette boundary exactly; normal
     texture data are byte-identical four-bit ROM pens. */
  unsigned address=ER_STARTUP_VRAM+off;
  if(address<ER_STARTUP_FONT_FIRST && count>ER_STARTUP_FONT_FIRST-address)count=ER_STARTUP_FONT_FIRST-address;
  if(address>=ER_STARTUP_FONT_FIRST && address<ER_STARTUP_FONT_END && count>ER_STARTUP_FONT_END-address)count=ER_STARTUP_FONT_END-address;
  if(off<info.lut_off && count>info.lut_off-off)count=info.lut_off-off;
  if(jo_fs_read_next_bytes(&file,(char *)buffer,count)!=(int)count)goto failed;
  if(off>=info.lut_off){
   for(unsigned n=0;n<count/2u;n++)
    buffer[n]=((off-info.lut_off)/2u+n)%16u?0x8000u|er_color_soft_contrast(buffer[n]):0;
  }
  if(address<ER_STARTUP_FONT_FIRST||address>=ER_STARTUP_FONT_END)
   jo_dma_copy(buffer,(void *)(JO_VDP1_VRAM+address),count);
  off+=count;
 }
 jo_fs_close(&file);return true;
failed:
 jo_fs_close(&file);release_startup_art();return false;
}

int play_startup_art(unsigned vblanks)
{
 if(!opening.bank)return -1;
 unsigned target=er_startup_tick(vblanks,opening.info.ticks);
 if(opening.position==opening.info.ticks && target>=opening.info.ticks)return 0;
 if(opening.position<=target){
  if(er_startup_advance(&opening)!=1)return -1;
  for(unsigned n=0;n<opening.sound_count;n++){
   unsigned raw=be16(opening.sounds+2*n);
   if(raw==0||raw==1)audio_stop();
   else if(raw==0x0f)audio_start(14);
   else audio_effect(raw);
  }
 }
 draw_startup_art(opening.commands,opening.info.slots,opening.lookup,opening.background);
 return 1;
}
#endif
