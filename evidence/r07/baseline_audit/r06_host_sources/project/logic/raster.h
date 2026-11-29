#ifndef ER_RASTER_H
#define ER_RASTER_H

/* Display-only history. It is deliberately outside Board and its portable
   checkpoint ABI. Scanlines are the board's absolute 0..273 coordinates;
   visible lines are 8..247. A write at L first affects line L+1. */
#define ER_RASTER_CAPACITY 128

typedef struct {
    unsigned short value;
    unsigned char line,index; /* index = bank * 8 + register */
} ErRasterEvent;

typedef struct {
    unsigned short initial[2][8];
    ErRasterEvent events[ER_RASTER_CAPACITY];
    unsigned short count,changed_writes;
    unsigned char valid,overflow;
} ErRasterFrame;

/* Stable after board_step until the next reset/restore/board_step. The render
   owner must use its existing CPU/render barrier before reading this view. */
const ErRasterFrame *board_raster_frame(void);
/* First 512 row-scroll words of original planes2/3, captured before the
   line248 VBlank handler prepares the next frame. Valid when frame.valid. */
const unsigned short (*board_raster_rows(void))[512];

typedef struct {
    unsigned short ctrl[2][8];
    const ErRasterFrame *frame;
    unsigned short next;
    unsigned char fallback;
} ErRasterCursor;

/* Pure reconstruction helpers: no global Board access and no emulated work.
   An incomplete/overflowed history explicitly uses the final control state;
   callers can inspect fallback to report that degraded rendering. */
static inline void er_raster_begin(ErRasterCursor *cursor,
                                  const ErRasterFrame *frame,
                                  const unsigned short final_ctrl[2][8])
{
    cursor->frame=frame;
    cursor->next=0;
    cursor->fallback=!frame || !frame->valid || frame->overflow ||
                     frame->count>ER_RASTER_CAPACITY;
    for(unsigned bank=0;bank<2;bank++)
        for(unsigned reg=0;reg<8;reg++)
            cursor->ctrl[bank][reg]=cursor->fallback?
                final_ctrl[bank][reg]:frame->initial[bank][reg];
}

/* Request scanlines in ascending order (equal lines are also allowed). */
static inline void er_raster_at(ErRasterCursor *cursor,unsigned line)
{
    if(cursor->fallback)return;
    const ErRasterFrame *frame=cursor->frame;
    while(cursor->next<frame->count &&
          frame->events[cursor->next].line<line){
        const ErRasterEvent *event=&frame->events[cursor->next++];
        cursor->ctrl[event->index>>3][event->index&7]=event->value;
    }
}

#endif
