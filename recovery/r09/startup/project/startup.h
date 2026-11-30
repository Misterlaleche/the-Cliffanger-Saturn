#ifndef ER_STARTUP_H
#define ER_STARTUP_H
#include "presentation.h"

#define ER_STARTUP_VRAM 0x10000u
#define ER_STARTUP_FONT_FIRST 0x36800u
#define ER_STARTUP_FONT_END 0x37400u
#define ER_STARTUP_MAX_PREFIX 0x60000u
#define ER_STARTUP_MAX_SLOTS 2048u
#define ER_STARTUP_PALETTES 128u
#define ER_STARTUP_SCRATCH 0x00200000u
#define ER_STARTUP_SCRATCH_BYTES 0x100000u

/* EIN1 stores observed arcade command changes, original ROM pens and RGB555
   lookup tables. Only its small timeline and mutable command slots use WRAM;
   both are revoked before assets_init reuses the same low-WRAM region for
   PROGRAM/ROMPACK. This scratch is never registered with the Jo heap. */
typedef struct {
 unsigned ticks,slots,luts,max_commands,index_off,stream_off;
 unsigned atlas_off,atlas_bytes,lut_off,total_bytes;
} ErStartupInfo;
typedef struct {
 ErStartupInfo info;
 const unsigned char *bank,*sounds;
 ErPresentationCommand *commands;
 unsigned short *lookup;
 unsigned position;
 unsigned short background,sound_count;
} ErStartup;

int er_startup_header(ErStartupInfo *info,const unsigned char *header,unsigned file_bytes);
int er_startup_init(ErStartup *state,const unsigned char *prefix,const ErStartupInfo *info,
                    ErPresentationCommand *commands,unsigned short *lookup);
int er_startup_advance(ErStartup *state);
unsigned er_startup_tick(unsigned vblanks,unsigned ticks);

#ifndef ER_STARTUP_HOST_TEST
#include <stdbool.h>
bool load_startup_art(void);
int play_startup_art(unsigned vblanks);
void release_startup_art(void);
#endif
#endif
