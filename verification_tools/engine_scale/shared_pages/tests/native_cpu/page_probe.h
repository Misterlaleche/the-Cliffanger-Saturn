#ifndef R06_PAGE_PROBE_H
#define R06_PAGE_PROBE_H
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "board.h"
#include "raster.h"

#define EVENT_CAPACITY 8192u
#define HELPER_PAGE 0xffffu

typedef struct {unsigned write,width,raw,value;} Event;
typedef struct {
 unsigned page,pc,reg,last,variant,base,sr,seed;
 int budget,offset;
 unsigned helper_op,has_base,raw,value;
} ProbeInput;

typedef struct {
 intptr_t board_offset;
 unsigned short mask;
 unsigned char kind,plane;
} ProbeMapping;

typedef struct {
 int accepted;
 unsigned helper_value;
 M68kCpu cpu_state;
 Board board_state;
 ErRasterFrame raster_state;
 unsigned short rows[2][512],bank_words[2][128];
 unsigned map_bits[4][2],row_bits[4],pal_bits[2],pal_gen;
 unsigned bx_value,bmask_value,latch_address,latch_value;
 unsigned bank_value,latched_value,region_value,raster_value;
 unsigned irqmode_value,irqv_value,irqr_value,vblank_value;
 unsigned recording,line_value;
 uintptr_t program_pointer;
 ProbeMapping mappings[0x58];
 unsigned event_count,event_overflow;
 Event events[EVENT_CAPACITY];
} ProbeOutput;

void original_probe(const ProbeInput *,unsigned char *,ProbeOutput *);
void candidate_probe(const ProbeInput *,unsigned char *,ProbeOutput *);
#endif
