#ifndef ED_BOARD_H
#define ED_BOARD_H
#include "core/include/m68k.h"
typedef struct {
    unsigned short ctrl[2][8],map[4][2048],row[4][1024],pal[4096];
    unsigned short ram[8192],sprites[1024],display[1024];
    unsigned short pad,dip,system;
    unsigned int ticks,dmas,wait_pc;
    unsigned char sounds[32],sound_count;
} Board;
extern unsigned int map_dirty[4][2],pal_generation;
extern unsigned int er_row_dirty[4];
extern unsigned int er_pal_dirty[2];
extern Board board;
extern M68kCpu cpu;
void board_reset(unsigned char *program,unsigned short dip);
void board_restore_native(const unsigned short *words,unsigned short dip);
void board_step(unsigned short pad,unsigned short system);
#endif
