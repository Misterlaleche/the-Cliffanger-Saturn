#include "render.h"
#include "assets.h"
#include "logic/board.h"
#include "perf.h"
#include "color.h"
#include "scene_audio.h"
#include "presentation.h"
#include "er16_cadence_trace.h"
#include "../phase567/include/er567_trace_policy.h"
#include "phase34_graphics.h"
#include <internal/vdp1_command_pipeline.h>
#include <stddef.h>
static ErRenderSnapshot *frame_state;
static unsigned int game_phase=1;
/* Four Views, eight physical columns,32 rows; packed original tile patterns. */
static unsigned short *flame_views;
static unsigned int flame_generation,shown_flame_generation;
static unsigned short shown_foreground_flags;
static const unsigned char flame_columns[8]={14,15,30,31,32,33,48,49};
_Static_assert(offsetof(ErRenderSnapshot,ctrl)==offsetof(Board,ctrl),"render controls");
_Static_assert(offsetof(ErRenderSnapshot,map)==offsetof(Board,map),"render maps");
_Static_assert(offsetof(ErRenderSnapshot,row)==offsetof(Board,row),"render rows");
static void capture_palette(bool full);
bool video_init_state(void)
{
 if(frame_state)return true;
 ErRenderSnapshot *p=jo_malloc(sizeof(*p));
 if(!p)return false;
#ifdef ER_SATURN
 extern unsigned int _jo_work_end;
 if((unsigned int)p<(unsigned int)&_jo_work_end ||
    (unsigned int)p>JO_WORK_RAM_STACK_BOTTOM-sizeof(*p)){jo_free(p);return false;}
#endif
 jo_memset(p,0,sizeof(*p));frame_state=p;return true;
}
const ErRenderSnapshot *video_state(void){return frame_state;}
static void capture_rows(bool full)
{
 if(full)jo_memcpy(frame_state->row,board.row,sizeof(board.row));
 else for(unsigned k=0;k<4;k++){
  unsigned bits=er_row_dirty[k];
  for(unsigned block=0;bits;block++,bits>>=1)if(bits&1)
   jo_memcpy(frame_state->row[k]+block*32,board.row[k]+block*32,32*sizeof(unsigned short));
 }
 for(unsigned k=0;k<4;k++)er_row_dirty[k]=0;
}
void video_capture_state(void)
{
 /* Caller owns a completed, joined Board. This is the only transfer from
    the producer to rendering. VBlank consumes the independent View buffers. */
 bool full=!frame_state->valid;
 *(volatile unsigned char *)&frame_state->valid=0;
 __asm__ volatile("" ::: "memory");
 frame_state->mode=board.ram[0x100/2];frame_state->selector=board.ram[0x106/2];
 frame_state->ordinal4=board.ram[0x11c/2];frame_state->script=board.ram[0x1e28/2];
#ifdef ER_PHASE567
 frame_state->phase_key=frame_state->selector==0?board.ram[0x1e56/2]:
  frame_state->selector==4 || frame_state->selector==24?board.ram[0x1e34/2]:0;
 if(frame_state->selector==24 && frame_state->mode==0x14)
  frame_state->phase_key=board.ram[0x140/2];
#endif
 jo_memcpy(frame_state->ctrl,board.ctrl,sizeof(board.ctrl));
 if(full)jo_memcpy(frame_state->map,board.map,sizeof(board.map));
 else for(unsigned k=0;k<4;k++)for(unsigned bin=0;bin<2;bin++){
  unsigned bits=map_dirty[k][bin];
  for(unsigned block=0;bits;block++,bits>>=1)if(bits&1){
   unsigned first=bin*1024+block*32;
   jo_memcpy(frame_state->map[k]+first,board.map[k]+first,32*sizeof(unsigned short));
  }
 }
 capture_rows(full);
 if((game_phase!=1 || frame_state->selector==16 || frame_state->selector==20) &&
    board_raster_frame()->valid){
  /* Raster geometry belongs to visible lines 8..247. The following
     VBlank may already have prepared next frame's row tables. */
  const unsigned short (*visible)[512]=board_raster_rows();
  jo_memcpy(frame_state->row[2],visible[0],512*sizeof(unsigned short));
  jo_memcpy(frame_state->row[3],visible[1],512*sizeof(unsigned short));
 }
 capture_palette(full);
 jo_memcpy(frame_state->display,board.display,sizeof(board.display));
 jo_memcpy(frame_state->map_dirty,map_dirty,sizeof(map_dirty));
 jo_memcpy(frame_state->sounds,board.sounds,sizeof(board.sounds));
 jo_memcpy(&frame_state->raster,board_raster_frame(),sizeof(frame_state->raster));
 frame_state->sound_count=board.sound_count;frame_state->ticks=board.ticks;
 for(unsigned k=0;k<4;k++)map_dirty[k][0]=map_dirty[k][1]=0;
 __asm__ volatile("" ::: "memory");
 *(volatile unsigned char *)&frame_state->valid=1;
}
void video_capture_phase567_rows(const unsigned short before[66],unsigned previous_mode,unsigned previous_scene)
 __attribute__((noinline,noclone,optimize("Os")));
void video_capture_phase567_rows(const unsigned short before[66],unsigned previous_mode,unsigned previous_scene)
{
#ifdef ER_PHASE567
 if(!before || !frame_state || !frame_state->valid ||
    (frame_state->selector!=4 && frame_state->selector!=24))return;
 /* Audited against the original visible row tables on the complete route.
    VBlank prepares these66 words for the next frame. Setup and the first
    ending scene clear them during visible lines, so retain that final copy. */
 if(frame_state->mode==4 || (frame_state->selector==24 && frame_state->mode==0x14 &&
    frame_state->phase_key==4 && (previous_mode!=0x14 || previous_scene!=4)))return;
 frame_state->row[1][0]=before[0];frame_state->row[1][1]=before[1];
 jo_memcpy(frame_state->row[1]+512,before+2,64*sizeof(unsigned short));
#else
 (void)before;(void)previous_mode;(void)previous_scene;
#endif
}
static unsigned int epoch;
volatile unsigned int video_clock, presented_states, omitted_states;
volatile unsigned int diagnostic_panel;
static unsigned int displayed_tick;
static unsigned short map_shadow[3][2048],bank_shadow[3];
static unsigned int shown_palette;
static bool dirty,mirror,train;
static volatile bool menu=true,bank_hidden;
static volatile bool menu_frame_ready;
static volatile unsigned int menu_frame_tag;
static void install_bank_layout(void);
static void hide_picture(void)
{
 /* Stop VBlank from restoring a prior world while its banks are replaced.
    Sprite priority zero also hides the old HUD and mixed RGB menu pixels. */
 menu=true;menu_frame_ready=false;bank_hidden=true;
 JO_VDP2_BGON=0;JO_VDP2_PRISA=JO_VDP2_PRISB=0;
}
void video_train(bool enabled){train=enabled;}
static void release_foreground(void) __attribute__((noinline,optimize("Os")));
static void release_foreground(void)
{
 __asm__ volatile("" ::: "memory");
 unsigned short *old=flame_views;flame_views=0;if(old)jo_free(old);
 flame_generation=shown_flame_generation=0;
}
bool video_phase(unsigned int phase) __attribute__((noinline,noclone,optimize("Os")));
bool video_phase(unsigned int phase)
{
 if(phase<1 || phase>7)return false;
 if(phase==2 && !flame_views){
  /* Called after the48 original ROM-cache pages have their allocation. */
  flame_views=jo_malloc(4u*256u*sizeof(*flame_views));
  if(!flame_views)return false;
 }
 game_phase=phase;dirty=true;
 if(phase!=2)release_foreground();
 if(phase>=3)install_bank_layout();
 return true;
}
typedef struct {
 unsigned int lines[2][480];unsigned short color[2048],ys[3],sx[2],single[2],bottom,split,valid;
 unsigned int pal_version,source_tick,flame_revision;unsigned short foreground_flags;
} View;
static View views[4];
/* Canonical original/corrected RGB555 pairs, updated only by completed
   captures. Each View owns separate colors; pending/displayed Views are
   untouched until their own dirty mask is consumed on free-buffer reuse. */
static ErColorCacheEntry palette_colors[2048];
/* The canonical corrected colors reuse palette_colors. Capture never writes
   a View: a pending/displayed View keeps its own complete palette until free. */
static unsigned int palette_dirty[4][64];
_Static_assert(sizeof(palette_dirty)==1024,"palette dirty mask size");
static void capture_palette(bool full)
{
 if(!full && !(er_pal_dirty[0]|er_pal_dirty[1])){frame_state->pal_generation=pal_generation;return;}
 if(full)jo_memset(palette_dirty,0xff,sizeof(palette_dirty));
 for(unsigned half=0;half<2;half++){
  unsigned bits=full?~0u:er_pal_dirty[half];
  for(unsigned block=0;bits;block++,bits>>=1)if(bits&1){
   unsigned first=half*1024+block*32;
   for(unsigned i=first;i<first+32;i++){
  unsigned a=board.pal[i*2],b=board.pal[i*2+1];
  /* The canonical RGB555 cache already detects unchanged colors. Keeping
     another 8192-byte raw palette in the snapshot adds no render state. */
  unsigned short original=((b>>3)&31)|((b>>6)&0x3e0)|((a<<7)&0x7c00);
  unsigned short before=palette_colors[i].corrected;
  unsigned short after=er_color_soft_contrast_cached(&palette_colors[i],original);
  if(!full && before!=after){
   unsigned word=i>>5,bit=1u<<(i&31);
   palette_dirty[0][word]|=bit;palette_dirty[1][word]|=bit;
   palette_dirty[2][word]|=bit;palette_dirty[3][word]|=bit;
  }
   }
  }
 }
 er_pal_dirty[0]=er_pal_dirty[1]=0;
 frame_state->pal_generation=pal_generation;
}
static void prepare_palette(View *v)
{
 unsigned slot=(unsigned)(v-views);
 for(unsigned word=0;word<64;word++){
  unsigned bits=v->valid?palette_dirty[slot][word]:~0u;
  if(!bits)continue;
  for(unsigned bit=0;bits;bit++,bits>>=1){
   if(!(bits&1))continue;
   unsigned index=word*32+bit;
   v->color[index]=palette_colors[index].corrected;
  }
  palette_dirty[slot][word]=0;
 }
 /* A generation with no visual difference still has its original identity. */
 v->pal_version=frame_state->pal_generation;
}
#define DIAGNOSTIC_FONT 0xf000u
#define DIAGNOSTIC_PALETTE 2032u
/* Every command in this port uses window 0. At 640 commands both command
   tables end below 0xd000; this font is outside them and the texture cache. */
#if JO_VDP1_MAX_COMMANDS > 640
#error Diagnostic font placement requires at most 640 VDP1 commands
#endif
static void layout(void)
{
 JO_VDP2_RAMCTL=0x1300;
 /* Split VRAM arrays require paired CPU slots. Keep every display fetch in
    its original T0..T7 slot; precede each CPU run by no-access on both halves.
    Sprite records are read from these banks while the picture is displayed. */
 JO_VDP2_CYCA0L=0x0123;JO_VDP2_CYCA0U=0xfeee;
 JO_VDP2_CYCA1L=0xffff;JO_VDP2_CYCA1U=0xfeee;
 JO_VDP2_CYCB0L=JO_VDP2_CYCB1L=0xfeee;JO_VDP2_CYCB0U=JO_VDP2_CYCB1U=0x4567;
 JO_VDP2_CHCTLA=0x0101;JO_VDP2_CHCTLB=0x0011;
 JO_VDP2_PNCN0=JO_VDP2_PNCN1=JO_VDP2_PNCN2=JO_VDP2_PNCN3=0;
 JO_VDP2_PLSZ=JO_VDP2_MPOFN=0;
 JO_VDP2_MPABN0=JO_VDP2_MPCDN0=0x0100;JO_VDP2_MPABN1=JO_VDP2_MPCDN1=0x0302;
 JO_VDP2_MPABN2=JO_VDP2_MPCDN2=JO_VDP2_MPABN3=JO_VDP2_MPCDN3=0x0504;
 JO_VDP2_ZMXIN0=JO_VDP2_ZMYIN0=JO_VDP2_ZMXIN1=JO_VDP2_ZMYIN1=1;
 JO_VDP2_ZMXDN0=JO_VDP2_ZMYDN0=JO_VDP2_ZMXDN1=JO_VDP2_ZMYDN1=0;
 JO_VDP2_SCXIN0=JO_VDP2_SCXIN1=0;
 JO_VDP2_LSTA0U=JO_VDP2_LSTA1U=1;JO_VDP2_LSTA0L=0;JO_VDP2_LSTA1L=er_video_raster_xy(game_phase)?0x400:0x200;
 JO_VDP2_SPCTL=0;JO_VDP2_CRAOFA=JO_VDP2_CRAOFB=0;
 if(!bank_hidden){JO_VDP2_PRISA=0x0406;JO_VDP2_PRISB=0x0702;}
 JO_VDP2_PRINA=game_phase>=6?0x0503:game_phase!=1?0x0301:0x0501;
 JO_VDP2_PRINB=game_phase>=6?0x0101:game_phase!=1?0x0505:0x0303;
}
/*16x16 background patterns occupy four consecutive8x8 patterns:14-bit PN
  numbers are aligned to4. Pack all12 significant bits plus the original
  four attribute bits. Palette/flip reconstruction performs no asset lookup. */
static inline unsigned short foreground_pack(unsigned word,unsigned pattern)
{return (word&0xf000u)|(pattern>>2);}
static inline unsigned foreground_unpack(unsigned packed,unsigned flags)
{return er_scene_tile(packed&0xf000u,flags&255u,(packed&4095u)<<2,16,(flags>>8)&1u);}
static void prepare_foreground(View *v,const unsigned short *c) __attribute__((noinline,optimize("Os")));
static void prepare_foreground(View *v,const unsigned short *c)
{
 unsigned control=(c[6]>>8)&255u,flags=control|((unsigned)mirror<<8);
 if(game_phase==2 && flame_views){
  if(c[3]==256 && (c[4]==0 || c[4]==128) &&
     (c[5]&0xff00)==0x8000 && !control)flags|=0x200u;
  if(dirty || frame_state->map_dirty[1][0] || frame_state->map_dirty[1][1] ||
     bank_shadow[2]!=((control&3u)<<1))++flame_generation;
  if(dirty || !v->valid || v->flame_revision!=flame_generation || v->foreground_flags!=flags){
   unsigned short *cache=flame_views+(unsigned)(v-views)*256;
   for(unsigned row=0;row<32;row++)for(unsigned edge=0;edge<8;edge++){
    unsigned col=flame_columns[edge],at=(col&31)+32*row+1024*(col>>5);
    if(mirror)at=2047-at;
    if(flags&0x200u){
     col=(at&31)|((at>>5)&32);
     if(col==14 || col==15)at+=16;
     else if(col==32 || col==33)at-=1008;
    }
    unsigned w=frame_state->map[1][at];
    *cache++=foreground_pack(w,background_pattern(1,w&4095));
   }
  }
  v->flame_revision=flame_generation;
 }else v->flame_revision=0;
 v->foreground_flags=flags;
}
static void commit_foreground(View *v) __attribute__((noinline,optimize("Os")));
static void commit_foreground(View *v)
{
 unsigned flags=v->foreground_flags;
 if(game_phase==2 && flame_views &&
    (flags!=shown_foreground_flags || v->flame_revision!=shown_flame_generation)){
  const unsigned short *cache=flame_views+(unsigned)(v-views)*256;
  volatile unsigned int *map=(volatile unsigned int *)(JO_VDP2_VRAM_A0+16384);
  /* Both orientations share this list. Original entries restore the old
     aliases while the new View's aliases are installed in the same VBlank. */
  for(unsigned row=0;row<32;row++)for(unsigned edge=0;edge<8;edge++){
   unsigned col=flame_columns[edge],at=(col&31)+32*row+1024*(col>>5);
   map[at]=foreground_unpack(*cache++,flags);
  }
 }
 shown_foreground_flags=flags;shown_flame_generation=v->flame_revision;
}
static void patch_maps(void)
{
 static const unsigned char bias[4]={0,16,32,80};
 for(unsigned int s=0;s<3;s++){
  unsigned int k=er_video_plane(game_phase,s);
  volatile unsigned int *map=(volatile unsigned int *)(JO_VDP2_VRAM_A0+s*8192);
  unsigned int upper=k>=2 && !(frame_state->ctrl[k>>1][7]>>(8*(k&1))&0xf0);
  unsigned int control=(frame_state->ctrl[k>>1][6]>>(8*(k&1)))&255u;
  unsigned int bank_flags=upper|((control&3u)<<1);
  bool all=dirty || bank_shadow[s]!=bank_flags;
  bank_shadow[s]=bank_flags;
  for(unsigned int bin=0;bin<2;bin++){
   unsigned int bits=all?0xffffffff:frame_state->map_dirty[k][bin];
   frame_state->map_dirty[k][bin]=0;
   for(unsigned int block=0;bits;block++,bits>>=1){
    if(!(bits&1))continue;
    unsigned int last=bin*1024+(block+1)*32;
    for(unsigned int i=last-32;i<last;i++){
   unsigned short w=frame_state->map[k][i];
   if(!all && map_shadow[s][i]==w)continue;
   map_shadow[s][i]=w;
   unsigned int code=w&4095;
   if(upper)code+=4096;
   unsigned at=mirror?2047-i:i;
   if(game_phase==2 && s==2 && flame_views){
    /* Keep the displayed View's cached columns intact until its successor
       commits. All other original map writes retain their existing path. */
    unsigned col=((at&31)|((at>>5)&32))&~1u;
    if(col==14 || col==30 || col==32 || col==48)continue;
   }
   unsigned int pattern=background_pattern(k,code);
   map[at]=er_scene_tile(w,control,pattern,bias[k],mirror);
  }
   }
  }
 }
 dirty=false;
}
static void menu_image_emitted(void)
{
 if(menu && bank_hidden && !menu_frame_ready){
  /* Latch the first actual menu image, not each later frame built while
     VDP1 is still drawing. Its full tag survives the four-View wrap. */
  menu_frame_tag=__jo_vdp1_frame_tag();
  __asm__ volatile("" ::: "memory");menu_frame_ready=true;
 }
}
static void piece(int x,int y,unsigned int width,unsigned int height,unsigned int source,unsigned int color,unsigned int flip,unsigned int pmod)
{
 if(x>=320 || y>=240 || x+(int)width<=0 || y+(int)height<=0)return;
 /* Keep integral texture sampling for normal sprites in both console and software renderers. */
 unsigned int offset=0;
 while(offset<height){
  unsigned int h=height-offset;if(h>=64)h=64;else if(h>=32)h=32;else if(h>16)h=16;
  int top=y+((flip&2)?(int)(height-h-offset):(int)offset);
  if(top<240 && top+(int)h>0){
   jo_vdp1_command *c=__jo_vdp1_add_command(0);if(!c)return;
   c->ctrl=flip<<4;c->pmod=JO_VDP1_END_CODE_DISABLE|pmod;c->colr=color;
   /* Multiply before converting bytes to VDP1 address units: cropped
      eight-pixel title columns may span more than one vertical piece. */
   c->srca=source+(pmod==JO_VDP1_COLOR_MODE_RGB?((offset*width)>>2):((offset*width)>>4));
   c->size=((width/8)<<8)|h;c->xa=x;c->ya=top;
   menu_image_emitted();
  }
  offset+=h;
 }
}
typedef struct {unsigned char x,y;unsigned short srca,colr;} HudTile;
_Static_assert(sizeof(HudTile)==6,"HUD tile cache changed size");
static HudTile hud[32*30];
static unsigned char hud_row_counts[30];
static unsigned hud_count;
typedef unsigned int ErCommandWord __attribute__((may_alias));
static inline unsigned int er_pack16(unsigned int high,unsigned int low)
{
#if __BYTE_ORDER__ == __ORDER_BIG_ENDIAN__
 return ((unsigned int)(unsigned short)high<<16)|(unsigned short)low;
#else
 return ((unsigned int)(unsigned short)low<<16)|(unsigned short)high;
#endif
}
static inline void er_write_normal(jo_vdp1_command *cmd,unsigned ctrl,unsigned pmod,unsigned colr,unsigned srca,unsigned size,int x,int y)
{
 ErCommandWord *w=(ErCommandWord *)cmd;
 w[0]=er_pack16(ctrl,0);w[1]=er_pack16(pmod,colr);
 w[2]=er_pack16(srca,size);w[3]=er_pack16(x,y);cmd->grda=0;
}
/* Rendering owns this snapshot while the slave advances the live Board. */
static void prepare_hud(void)
{
#ifdef ER_PHASE567
 if(game_phase==7 && frame_state->mode==0x14)return;
#endif
 unsigned low=frame_state->map_dirty[0][0],high=frame_state->map_dirty[0][1];
 if(!(low|high))return;
 for(unsigned y=0;y<30;y++){
  /* The visible half of map row y+1 is one even 32-word dirty block. */
  unsigned block=2*(y+1),bits=block<32?low:high;
  if(!(bits&(1u<<(block&31))))continue;
  HudTile *row=hud+y*32;unsigned count=0;
  for(unsigned x=0;x<32;x++){
   unsigned w=frame_state->map[0][(y+1)*64+x];
   if(w&4095)row[count++]=(HudTile){x*8,y*8,font_source(w&4095),0xc000|((w>>12)*16)};
  }
  hud_count=hud_count-hud_row_counts[y]+count;
  hud_row_counts[y]=(unsigned char)count;
 }
 frame_state->map_dirty[0][0]=frame_state->map_dirty[0][1]=0;
}
#ifdef ER_PHASE567
static void ending_hud_span(jo_vdp1_command *commands,unsigned short *keys,unsigned room,
 unsigned *used,unsigned first,unsigned last,unsigned source_y,unsigned scroll,unsigned flags)
 __attribute__((noinline,noclone,optimize("Os")));
static void ending_hud_span(jo_vdp1_command *commands,unsigned short *keys,unsigned room,
 unsigned *used,unsigned first,unsigned last,unsigned source_y,unsigned scroll,unsigned flags)
{
 if(!(flags&0x100u))return;
 unsigned blank=font_source(0),clipped=0;
 unsigned count=32u+((scroll&7u)!=0);
 int top=(int)first-(int)(source_y&7u);
 for(unsigned col=0;col<count;col++){
  unsigned word=frame_state->map[0][(source_y>>3)*64+(((scroll>>3)+col)&63u)];
  unsigned source=font_source(word&4095u);if(source==blank)continue;
  if(!clipped){
   if(room-*used<2)return;
   jo_vdp1_command *clip=commands+*used;keys[(*used)++]=__jo_vdp1_sort_key(0);
   jo_memset(clip,0,sizeof(*clip));clip->ctrl=8;
   clip->xa=32;clip->xc=287;
   clip->ya=mirror?240-last:first;clip->yc=mirror?239-first:last-1;
   clipped=1;
  }
  if(*used>=room)return;
  unsigned palette=word>>12,flip=0;
  if((word&0x8000u) && (flags&3u)){palette&=7u;flip=flags&3u;}
  int x=(int)(col*8)-(int)(scroll&7u);
  jo_vdp1_command *cmd=commands+*used;keys[(*used)++]=__jo_vdp1_sort_key(0);
  er_write_normal(cmd,(flip^(mirror?3u:0u))<<4,
   JO_VDP1_END_CODE_DISABLE|JO_VDP1_COLOR_MODE_16_BANK|0x400u,
   0xc000u|palette*16u,source,0x108u,mirror?280-x:32+x,mirror?232-top:top);
  ++hud_count;
 }
}
/* Ending pictures and credits use the original8x8 map, including horizontal
   row scroll. Split only at source-cell/raster boundaries and clip each span;
   glyph pixels still come from the complete original font atlas. */
static void draw_ending_hud(void) __attribute__((noinline,noclone,optimize("Os")));
static void draw_ending_hud(void)
{
 unsigned room,used=0;unsigned short *keys;
 jo_vdp1_command *commands=__jo_vdp1_reserve_commands(JO_VDP1_MAX_COMMANDS,&keys,&room);
 ErRasterCursor cursor;er_raster_begin(&cursor,&frame_state->raster,frame_state->ctrl);
 unsigned first=0,source_y=0,scroll=0,flags=0;hud_count=0;
 for(unsigned scan=0;scan<=240;scan++){
  unsigned sy=0,dx=0,state=0;
  if(scan<240){
   er_raster_at(&cursor,scan+8);const unsigned short *c=cursor.ctrl[0];
   sy=(scan+8+c[2])&255u;dx=c[1];
   if((c[6]&0x60u)==0x40u)dx+=frame_state->row[0][sy>>((c[5]>>3)&15u)];
   dx&=511u;state=(c[6]&255u)|((c[5]&0x80u)<<1);
  }
  if(scan && (scan==240 || (sy>>3)!=(source_y>>3) ||
     sy!=source_y+scan-first || dx!=scroll || state!=flags)){
   ending_hud_span(commands,keys,room,&used,first,scan,source_y,scroll,flags);
   first=scan;
  }
  if(scan==first){source_y=sy;scroll=dx;flags=state;}
 }
 __jo_vdp1_commit_commands(used);
}
#endif
/* Only the master emits VDP1 commands, from its captured HUD. */
static void draw_hud(void)
{
#ifdef ER_PHASE567
 if(game_phase==7 && frame_state->mode==0x14){draw_ending_hud();return;}
#endif
 unsigned short *keys;unsigned room,used=0;
 jo_vdp1_command *commands=__jo_vdp1_reserve_commands(hud_count,&keys,&room);
 for(unsigned y=0;y<30 && used<room;y++){
  const HudTile *row=hud+y*32;
  unsigned count=hud_row_counts[y];if(count>room-used)count=room-used;
  for(unsigned i=0;i<count;i++){
   const HudTile *h=row+i;
   jo_vdp1_command *c=commands+used;keys[used++]=__jo_vdp1_sort_key(0);
   er_write_normal(c,mirror?0x30:0,JO_VDP1_END_CODE_DISABLE|JO_VDP1_COLOR_MODE_16_BANK,h->colr,h->srca,0x108,mirror?280-h->x:32+h->x,mirror?232-h->y:h->y);
  }
 }
 __jo_vdp1_commit_commands(used);
}
static void objects(void)
{
 unsigned room,used=0;unsigned short *keys;
 jo_vdp1_command *commands=__jo_vdp1_reserve_commands(JO_VDP1_MAX_COMMANDS,&keys,&room);
 for(unsigned int i=0;i<1024;i+=4){
  unsigned int y=frame_state->display[i],code=frame_state->display[i+1],x=frame_state->display[i+2];
  if(!code || ((y&0x1000) && !(frame_state->ticks&1)))continue;
  unsigned int count=1u<<((y>>9)&3),flip=(y>>13)&3,pri=x>>14;
  int xx=240-((int)(x&255)-(int)(x&256));xx=((xx+64)&511)-32;
  int yy=232-((int)(y&255)-(int)(y&256))-(int)(count-1)*16;
  unsigned int color=((pri>2?2:pri)<<14)|((48+((x>>9)&31))*16);
  for(unsigned int col=0;col<=((y>>11)&1);++col){
   int px=xx-col*16,py=yy;
   if(mirror){px=304-px;py=240-py-(int)count*16;}
   if(px<=-16 || px>=320 || py+(int)count*16<=0 || py>=240)continue;
   int id=(int)(code&-count)-(int)(col*count);if(id<0)id+=40960;
   int source=sprite_source(id,epoch);if(source<0)continue;
   unsigned flags=flip^(mirror?3:0),h=count==8?64:count*16;
   for(unsigned at=0;at<count*16;at+=h){
    int top=py+((flags&2)?(int)(count*16-h-at):(int)at);
    if(top>=240 || top+(int)h<=0 || used>=room)continue;
    jo_vdp1_command *cmd=commands+used;keys[used++]=__jo_vdp1_sort_key(0);
    er_write_normal(cmd,flags<<4,JO_VDP1_END_CODE_DISABLE|JO_VDP1_COLOR_MODE_16_BANK,color,source+at,0x200|h,px,top);
   }
  }
 }
 __jo_vdp1_commit_commands(used);
}
void video_bank_begin(void)
{
 /* VBlank can interrupt lengthy CD reads. Prevent both old maps and
    old VDP1 commands from becoming visible with the replacement bank. */
 hide_picture();
 if(flame_views)release_foreground();
}
static void install_bank_layout(void)
{
 /* Reuse the joined snapshot and its canonical palette. Clear all four
    display tags so a previously submitted frame cannot unblank this bank. */
 for(unsigned i=0;i<4;i++)views[i].valid=0;
 if(frame_state){
  frame_state->map_dirty[0][0]=frame_state->map_dirty[0][1]=~0u;
  shown_palette=frame_state->pal_generation-1;
 }
 dirty=true;layout();menu=false;
}
void video_reset(void)
{
 hide_picture();
 if(frame_state)frame_state->valid=0;
 map_dirty[0][0]=map_dirty[0][1]=~0u;
 hud_count=0;jo_memset(hud_row_counts,0,sizeof(hud_row_counts));
 displayed_tick=0;presented_states=omitted_states=0;
 ++pal_generation;shown_palette=pal_generation-1;jo_memset(views,0,sizeof(views));assets_reset_video();dirty=true;layout();menu=false;
 diagnostic_panel=0;
 er_perf_reset(video_clock,board.ticks,presented_states,jo_get_ticks());
}
static View *pending_view;
static void prepare_view(void)
{
 View *v=pending_view;
 prepare_palette(v);
 if(er_video_raster_xy(game_phase)){
  er_video_raster_lines(game_phase,v->lines[0],v->lines[1],&frame_state->raster,frame_state->ctrl,frame_state->row,mirror);
  v->ys[0]=v->ys[1]=v->single[0]=v->single[1]=0;
  if(game_phase>=6){
   ErRasterCursor cursor;er_raster_begin(&cursor,&frame_state->raster,frame_state->ctrl);
   er_raster_at(&cursor,8);const unsigned short *c=cursor.ctrl[0];
   if(((c[6]>>8)&0x60u)==0x20u){
    er_video_columns(v->lines[1],c,frame_state->row[1],mirror);
    int dx=(int)c[3]-32;
    v->lines[1][64]=(unsigned)((mirror?704-dx:dx)&1023);
    unsigned sy=(8u+c[4])&511u;
    v->ys[1]=mirror?(512u-240u-sy)&511u:sy;v->single[1]=2;
   }
  }
 }else for(unsigned int s=0;s<2;s++){
  unsigned int k=er_video_plane(game_phase,s);
  const unsigned short *c=frame_state->ctrl[k>>1];
  if((game_phase==4 || game_phase==5) && frame_state->raster.valid && !frame_state->raster.overflow)
   c=frame_state->raster.initial[k>>1];
  er_scene_lines(v->lines[s],c,frame_state->row[k],k,mirror,&v->ys[s],&v->single[s]);
 }
 unsigned int k=er_video_plane(game_phase,2),half=k&1u,start=1+2*half;
 const unsigned short *c=frame_state->ctrl[k>>1];
 prepare_foreground(v,c);
 unsigned int y=(c[start+1]+8)&511;
 v->ys[2]=mirror?(512-240-y)&511:y;
 unsigned int h=(c[5]>>(3+8*half))&15;
 for(unsigned int i=0;i<2;i++){
  int dx=(int)c[start]-32;
  if((c[6]>>(8*half))&0x40)dx+=frame_state->row[k][(i*256)>>h];
  v->sx[i]=(mirror?1024-320-dx:dx)&1023;
 }
 v->bottom=(y>>8)&1;v->split=256-(y&255);
 if(mirror){if(v->split<240){v->split=240-v->split;v->bottom^=1;}}
 prepare_hud();
}
void video_world(bool flipped)
{
 if(!frame_state || !frame_state->valid)return;
 ++epoch;
 if(mirror!=flipped){dirty=true;mirror=flipped;}
 pending_view=&views[__jo_vdp1_frame_tag()&3];
 assets_set_render_tick(frame_state->ticks);
 audio_begin_reads();
 unsigned int started=jo_get_ticks();
 prepare_view();
 /* This inherited counter now measures View/HUD preparation on master;
    it is no longer a slave wait and is not an R15 A/B timing sample. */
 er_perf_add(ER_PERF_SLAVE,jo_get_ticks()-started);
 started=jo_get_ticks();
 patch_maps();
 er_perf_add(ER_PERF_MAPS,jo_get_ticks()-started);
 started=jo_get_ticks();
 objects();
 draw_hud();
 er_perf_add(ER_PERF_SPRITES,jo_get_ticks()-started);
 started=jo_get_ticks();
 audio_end_reads();
 er_perf_add(ER_PERF_SOUND,jo_get_ticks()-started);
 pending_view->source_tick=frame_state->ticks;
 pending_view->valid=1;
}
void video_blank(void)
{
 ++video_clock;
 unsigned trace_edsr=JO_VDP1_EDSR,trace_tvstat=JO_VDP2_TVSTAT;
 er16_trace_vblank_enter(video_clock,trace_edsr,trace_tvstat);
 if(diagnostic_panel){
  JO_VDP2_BGON=0;
  volatile unsigned short *p=(volatile unsigned short *)JO_VDP2_CRAM;
  p[DIAGNOSTIC_PALETTE]=er_color_soft_contrast(0);
  for(unsigned int i=1;i<16;i++)p[DIAGNOSTIC_PALETTE+i]=er_color_soft_contrast(0x7fff);
  return;
 }
 unsigned int tag;if(!__jo_vdp1_displayed_frame_changed(&tag))return;
 if(menu){
  if(bank_hidden && menu_frame_ready && tag==menu_frame_tag){
   JO_VDP2_PRISA=JO_VDP2_PRISB=0x0606;
   bank_hidden=false;menu_frame_ready=false;
  }
  return;
 }
 View *v=&views[tag&3];if(!v->valid)return;
 commit_foreground(v);
 if(v->source_tick!=displayed_tick){
  if(displayed_tick && v->source_tick>displayed_tick)omitted_states+=v->source_tick-displayed_tick-1;
  ++presented_states;displayed_tick=v->source_tick;
 }
 JO_VDP2_SCYIN0=v->ys[0];JO_VDP2_SCYIN1=v->ys[1];JO_VDP2_SCYN2=JO_VDP2_SCYN3=v->ys[2];
 JO_VDP2_SCXN2=v->sx[v->bottom];JO_VDP2_SCXN3=v->sx[1-v->bottom];
 unsigned window_control=0;JO_VDP2_BGON=game_phase>=6?0x0407:0x0107;
 if(game_phase==1 && !train){JO_VDP2_WPSX0=64;JO_VDP2_WPEX0=574;JO_VDP2_WPSY0=0;JO_VDP2_WPEY0=239;window_control=3;}
 else if(v->split<240 && v->sx[0]!=v->sx[1]){
  JO_VDP2_WPSX1=0;JO_VDP2_WPEX1=638;JO_VDP2_WPSY1=0;JO_VDP2_WPEY1=v->split-1;window_control=0x080c;JO_VDP2_BGON=game_phase>=6?0x0c0f:0x010f;
 }
 if(game_phase==2){
  /* Only the full-flame View has original edge strips for the new margins.
     W0 and its aliases change together; OR preserves the independent W1 split. */
  JO_VDP2_WPSX0=(v->foreground_flags&0x200u)?0:64;
  JO_VDP2_WPEX0=(v->foreground_flags&0x200u)?638:574;
  JO_VDP2_WPSY0=0;JO_VDP2_WPEY0=239;
  window_control|=0x0303;
 }
 /* WCTLB is write-only. Compose both windows before the single HW write. */
 JO_VDP2_WCTLB=window_control;
 unsigned columns=game_phase>=6 && v->single[1]==2;
 JO_VDP2_SCXIN1=columns?v->lines[1][64]:0;
 /* NBG1 cell scroll uses a table fetch in A1/T0. The table reuses the
    existing second XY buffer: no sprite stash or additional RAM is needed. */
 JO_VDP2_CYCA1L=columns?0xfffd:0xffff;
 if(columns){JO_VDP2_VCSTAU=1;JO_VDP2_VCSTAL=0x400;}
 JO_VDP2_SCRCTL=columns?0x0106:er_video_raster_xy(game_phase)?0x0606:(v->single[0]?0x12:0x02)|(v->single[1]?0x1200:0x0200);
 for(unsigned int s=0;s<2;s++){
  /* F2-F7 have no S0VB sprite dependency. Its first 1920 bytes hold the
     second XY table; assets_enter_phase(1) restores that stash on restart. */
  volatile unsigned int *ptr=(volatile unsigned int *)(JO_VDP2_VRAM_A1+s*(er_video_raster_xy(game_phase)?0x800:0x400));
  unsigned int count=columns && s==1?64:er_video_raster_xy(game_phase)?480:v->single[s]?120:240;
  jo_dma_copy(v->lines[s],(void *)ptr,count*sizeof(unsigned int));
 }
 volatile unsigned short *cram=(volatile unsigned short *)JO_VDP2_CRAM;
 if(shown_palette!=v->pal_version)jo_dma_copy(v->color,(void *)cram,sizeof(v->color));
 shown_palette=v->pal_version;
 if(bank_hidden){JO_VDP2_PRISA=0x0406;JO_VDP2_PRISB=0x0702;bank_hidden=false;}
 er16_trace_present_pending(v->source_tick,tag,video_clock,JO_VDP2_TVSTAT);
}
void video_menu(void)
{
 hide_picture();
 /* VBlank returns while menu is set, before it can consume this cache. */
 release_foreground();
 JO_VDP2_SPCTL=0x20;
 volatile unsigned short *p=(volatile unsigned short *)JO_VDP2_CRAM;
 for(unsigned i=0;i<8;i++){
  unsigned l=i==1?3:i==0?0:17+2*i;
  p[i]=er_color_soft_contrast(l|(l<<5)|(l<<10));
  p[i+16]=er_color_soft_contrast(l|((l>3?l-2:l)<<5)|((l/3)<<10));
  p[i+32]=er_color_soft_contrast((l/2)|((l*2/3)<<5)|((l*3/4)<<10));
 }
}
static ErPresentationHeader title_header;
bool load_title_art(void)
{
 jo_file f;if(!jo_fs_open(&f,"FRONT.BIN"))return false;
 if(jo_fs_read_next_bytes(&f,(char *)&title_header,64)!=64||
    !er_presentation_header_valid(&title_header,f.size)){jo_fs_close(&f);return false;}
 unsigned short line[512] __attribute__((aligned(4)));
 volatile unsigned char *bank=(volatile unsigned char *)(JO_VDP1_VRAM+ER_PRESENTATION_VRAM);
 jo_dma_copy(&title_header,(void *)bank,64);
 for(unsigned int off=64;off<title_header.total_bytes;){
  unsigned int count=title_header.total_bytes-off;if(count>sizeof(line))count=sizeof(line);
  if(jo_fs_read_next_bytes(&f,(char *)line,count)!=(int)count){jo_fs_close(&f);return false;}
  jo_dma_copy(line,(void *)(bank+off),count);off+=count;
 }
 jo_fs_close(&f);
 if(!er_presentation_records_valid(bank,&title_header))return false;
 /* The bank and its original RGB555 palette stay unchanged. Each load
    derives CRAM once from that source, including returning after a game. */
 const volatile unsigned short *original=(const volatile unsigned short *)(bank+title_header.palette_off);
 volatile unsigned short *palette=(volatile unsigned short *)JO_VDP2_CRAM;
 for(unsigned int i=0;i<title_header.palette_banks*16u;i++)
  palette[ER_PRESENTATION_PALETTE+i]=er_color_soft_contrast(original[i]);
 if(!jo_fs_open(&f,"MENUFONT.BIN"))return false;
 for(unsigned int i=0;i<96;i++){
  if(jo_fs_read_next_bytes(&f,(char*)line,32)!=32){jo_fs_close(&f);return false;}
  jo_dma_copy(line,(void *)(JO_VDP1_VRAM+0x36800+32*i),32);
  jo_dma_copy(line,(void *)(JO_VDP1_VRAM+DIAGNOSTIC_FONT+32*i),32);
 }
 jo_fs_close(&f);return true;
}
void draw_title(unsigned int vblanks)
{
 const volatile unsigned char *bank=(const volatile unsigned char *)(JO_VDP1_VRAM+ER_PRESENTATION_VRAM);
 const volatile unsigned short *ticks=(const volatile unsigned short *)(bank+title_header.tick_index_off);
 unsigned int tick=er_presentation_tick(vblanks,&title_header);
 unsigned int list=tick<title_header.tick_count?ticks[tick]:title_header.final_list;
 const volatile ErPresentationList *lists=(const volatile ErPresentationList *)(bank+title_header.list_off);
 const volatile ErPresentationCommand *c=(const volatile ErPresentationCommand *)(bank+title_header.commands_off+lists[list].offset);
 for(unsigned int i=0;i<lists[list].count;i++)
  piece(c[i].x,c[i].y,(c[i].size>>8)*8u,c[i].size&255u,
        ER_PRESENTATION_VRAM/8+c[i].srca,ER_PRESENTATION_PALETTE+c[i].palette*16u,
        c[i].flip,JO_VDP1_COLOR_MODE_16_BANK);
}
void draw_startup_art(const ErPresentationCommand *slots,unsigned count,
                     const unsigned short *lookup,unsigned short background)
 __attribute__((noinline,noclone,optimize("Os")));
void draw_startup_art(const ErPresentationCommand *slots,unsigned count,
                     const unsigned short *lookup,unsigned short background)
{
 jo_vdp1_command *c=__jo_vdp1_add_command(0);if(!c)return;
 jo_memset(c,0,sizeof(*c));c->ctrl=8;
 c->xa=32;c->xc=287;c->yc=239;
 c=__jo_vdp1_add_command(0);if(!c)return;
 jo_memset(c,0,sizeof(*c));c->ctrl=4;c->pmod=0xc0;
 c->colr=er_color_soft_contrast(background)|0x8000u;
 c->xa=c->xd=32;c->xb=c->xc=287;c->yc=c->yd=239;
 /* Empty/fading opening frames still own a complete background image. */
 menu_image_emitted();
 for(unsigned i=0;i<count;i++){
  const ErPresentationCommand *s=slots+i;if(!s->size)continue;
  /* PMOD8 uses16-color VDP1 lookup words. Palette bytes are immutable in
     their captured bank, so no CRAM update races a pending opening frame. */
  piece(s->x,s->y,(s->size>>8)*8u,s->size&255u,s->srca,
        lookup[s->palette],s->flip,8u|0x400u);
 }
 /* Later menu prompts retain the ordinary320px user window. */
 c=__jo_vdp1_add_command(0);if(!c)return;
 jo_memset(c,0,sizeof(*c));c->ctrl=8;c->xc=319;c->yc=239;
}
void draw_ui(int x,int y,const char *s,int col)
{
 /* The identical low-VRAM font survives every menu/startup/game bank swap. */
 for(;*s;s++,x+=8)if(*s>32 && *s<127)piece(x,y,8,8,DIAGNOSTIC_FONT/8+(*s-32)*4,col*16,0,JO_VDP1_COLOR_MODE_16_BANK);
}
void draw_ui_centered(int y,const char *s,int col){draw_ui(er_ui_center_x(s),y,s,col);}
void video_diagnostics(bool enabled)
{
 diagnostic_panel=enabled;
 /* The diagnostic palette must not suppress a game's pending palette DMA. */
 if(!enabled)shown_palette=pal_generation-1;
}
static void diagnostic_text(int x,int y,const char *s)
{
 for(;*s;s++,x+=8)if(*s>32 && *s<127)
  piece(x,y,8,8,DIAGNOSTIC_FONT/8+(*s-32)*4,
        0xc000|DIAGNOSTIC_PALETTE,0,JO_VDP1_COLOR_MODE_16_BANK);
}
static void diagnostic_number(int x,int y,unsigned int value,bool decimal)
{
 char text[12];unsigned int n=sizeof(text)-1;text[n]=0;
 if(decimal){text[--n]='0'+value%10;value/=10;text[--n]='.';}
 /* Five digits keep long stalls inside the panel's fixed columns. */
 if(value>99999)value=99999;
 do{text[--n]='0'+value%10;value/=10;}while(value);
 diagnostic_text(x,y,text+n);
}
static void diagnostic_resource(int y,const char *label,unsigned kind,unsigned id,unsigned tick)
{
 diagnostic_text(16,y,label);
 if(!kind){diagnostic_text(88,y,"---");return;}
 diagnostic_text(80,y,kind==ER_PERF_RESOURCE_SPRITE?"S":"F");
 diagnostic_number(96,y,id,false);
 diagnostic_text(160,y,"T");diagnostic_number(176,y,tick,false);
}
void draw_diagnostics(void)
{
 static const char *labels[ER_PERF_STAGE_COUNT]={
  "LOGICA","MAPAS","SPRITES","VISTA Y HUD","SONIDO","LECTURA VRAM","ACCESO CD"
 };
 /* A panel frame carries no game view. On closing, VBlank waits for the
    first newly rendered game frame before restoring its backgrounds. */
 views[__jo_vdp1_frame_tag()&3].valid=0;
 diagnostic_text(16,16,"R17 - FASE");diagnostic_number(104,16,game_phase,false);
 diagnostic_text(16,36,"LOGICA");diagnostic_number(80,36,er_perf.logic_tenths,true);
 diagnostic_text(160,36,"IMAGEN");diagnostic_number(224,36,er_perf.presented_tenths,true);
 diagnostic_text(16,54,"TIEMPO (MS)");
 diagnostic_text(176,54,"ULT.");diagnostic_text(248,54,"MAX.");
 for(unsigned int i=0;i<ER_PERF_STAGE_COUNT;i++){
  int y=70+i*12;
  diagnostic_text(16,y,labels[i]);
  diagnostic_number(176,y,er_perf.stage[i].last_ms,false);
  diagnostic_number(248,y,er_perf.stage[i].max_ms,false);
 }
 diagnostic_text(16,156,"PAUSA MAX (MS)");diagnostic_number(192,156,er_perf.max_gap_ms,false);
 diagnostic_text(16,168,"SOLICITUDES CD");diagnostic_number(192,168,er_perf.stage[ER_PERF_CD].count,false);
 diagnostic_text(16,180,"DESCARTES CACHE");diagnostic_number(192,180,er_perf.cache_drops,false);
 diagnostic_resource(196,"ULT CD",er_perf.cd_last_kind,er_perf.cd_last_id,er_perf.cd_last_tick);
 diagnostic_resource(208,"PICO CD",er_perf.cd_peak_kind,er_perf.cd_peak_id,er_perf.cd_peak_tick);
 diagnostic_text(16,224,"X VOLVER   Y BORRAR");
}
