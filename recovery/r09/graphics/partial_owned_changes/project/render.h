#ifndef ED_RENDER_H
#define ED_RENDER_H
#include <jo/jo.h>
#include "logic/raster.h"
#include "presentation.h"
typedef struct {
 unsigned short ctrl[2][8],map[4][2048],row[4][1024],display[1024];
 unsigned int ticks,map_dirty[4][2],pal_generation;
 unsigned char sounds[32],sound_count,valid;
 unsigned short mode,selector,ordinal4,script;
 ErRasterFrame raster;
#ifdef ER_PHASE567
 unsigned short phase_key;
#endif
} ErRenderSnapshot;
bool video_init_state(void);
void video_capture_state(void);
/* Before[] is original plane1's first2 row words then64 column words,
   preserved before the joined logic step. Call after video_capture_state. */
void video_capture_phase567_rows(const unsigned short before[66],unsigned previous_mode,unsigned previous_scene);
const ErRenderSnapshot *video_state(void);
void video_reset(void);
void video_world(bool flipped);
void video_blank(void);
void video_menu(void);
void draw_ui(int x,int y,const char *text,int color);
void draw_title(unsigned int vblanks);
/* Startup x coordinates already include the native picture's32px margin.
   Each palette entry is an immutable VDP1 lookup-table address in8-byte units. */
void draw_startup_art(const ErPresentationCommand *slots,unsigned count,
                     const unsigned short *lookup,unsigned short background);
void draw_ui_centered(int y,const char *text,int color);
bool load_title_art(void);
void video_train(bool enabled);
void video_bank_begin(void);
bool video_phase(unsigned int phase);
void video_diagnostics(bool enabled);
#ifdef ER_FLOW_DIAGNOSTICS
void video_diagnostic_page(int direction);
void video_diagnostic_reset(void);
#endif
void draw_diagnostics(void);
extern volatile unsigned int video_clock, presented_states, diagnostic_panel;
#endif
