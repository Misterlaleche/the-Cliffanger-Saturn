"""Catch exposure of offscreen DECO foreground at the edges of the320px port.

Executes the actual production video_blank function with host MMIO storage.
The window truth table is independent: SEGA VDP2 manual8.2, OR of transparent
regions. It catches a missing W0, inverted boundary, and incorrect W0/W1 logic.
"""
import ctypes
from pathlib import Path
import re
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]


class ViewportTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.temp = tempfile.TemporaryDirectory(prefix='edrandy-viewport-')
        path = Path(cls.temp.name)
        source = (ROOT / 'project/render.c').read_text()
        view = re.search(r'typedef struct \{[^}]+\} View;', source).group(0)
        blank = source[source.index('void video_blank(void)'):source.index('void video_menu(void)')]
        registers = sorted(set(re.findall(r'JO_VDP[12]_[A-Z0-9_]+', blank)) -
                           {'JO_VDP2_CRAM', 'JO_VDP2_VRAM_A1'})
        harness = r'''
#include <stdbool.h>
#include <string.h>
#include "phase34_graphics.h"
static unsigned video_clock,diagnostic_panel,displayed_tick,presented_states,omitted_states,shown_palette;
static unsigned game_phase,menu_frame_tag;
static bool menu,train,bank_hidden,menu_frame_ready;
static unsigned char vram[8192];
static unsigned short test_cram[2048];
#define JO_VDP2_CRAM test_cram
#define JO_VDP2_VRAM_A1 vram
#define DIAGNOSTIC_PALETTE 0
#define er16_trace_vblank_enter(a,b,c) ((void)(a),(void)(b),(void)(c))
#define er16_trace_present_pending(a,b,c,d) ((void)(a),(void)(b),(void)(c),(void)(d))
#define er_color_soft_contrast(a) (a)
#define jo_dma_copy(s,d,n) memcpy((d),(s),(n))
static bool __jo_vdp1_displayed_frame_changed(unsigned *tag){*tag=0;return true;}
'''
        harness += '\n'.join('static unsigned short '+r+';' for r in registers)
        # Alias pixels/ownership have their own real-renderer tests.
        harness += '\n'+view+'\nstatic View views[4];\n'
        harness += 'static void commit_foreground(View *v){(void)v;}\n'+blank
        harness += r'''
void configure(unsigned phase,unsigned is_train,unsigned split,unsigned sx0,unsigned sx1,unsigned *out)
{
 memset(views,0,sizeof(views));game_phase=phase;train=is_train;
 views[0].valid=1;views[0].split=split;views[0].sx[0]=sx0;views[0].sx[1]=sx1;
 video_blank();
 unsigned result[]={JO_VDP2_WCTLB,JO_VDP2_BGON,
 JO_VDP2_WPSX0,JO_VDP2_WPEX0,JO_VDP2_WPSY0,JO_VDP2_WPEY0,
 JO_VDP2_WPSX1,JO_VDP2_WPEX1,JO_VDP2_WPSY1,JO_VDP2_WPEY1};
 memcpy(out,result,sizeof(result));
}
'''
        # WCTLB is write-only: Mednafen1.32.1 RegsRead(0xd2) returns0.
        # A readable C variable conceals the bug in hardware read/modify/write.
        harness = harness.replace('static unsigned short JO_VDP2_WCTLB;',r'''
struct WriteOnlyWindowControl {
 unsigned short last_write;
 operator unsigned short() const {return 0;}
 WriteOnlyWindowControl &operator=(unsigned short v){last_write=v;return *this;}
 WriteOnlyWindowControl &operator|=(unsigned short v){return *this=(unsigned short)*this|v;}
};
static WriteOnlyWindowControl JO_VDP2_WCTLB;
''').replace('void configure(', 'extern "C" void configure(').replace(
            'unsigned result[]={JO_VDP2_WCTLB,', 'unsigned result[]={JO_VDP2_WCTLB.last_write,')
        (path / 'viewport.cpp').write_text(harness)
        subprocess.run(['g++','-std=c++11','-Wall','-Wextra','-Werror','-shared','-fPIC',
                        '-I'+str(ROOT/'project'),str(path/'viewport.cpp'),'-o',str(path/'viewport.so')],check=True)
        cls.lib = ctypes.CDLL(str(path / 'viewport.so'))

    @classmethod
    def tearDownClass(cls):
        cls.temp.cleanup()

    def registers(self, phase=2, train=0, split=248, sx0=992, sx1=992):
        out = (ctypes.c_uint * 10)()
        self.lib.configure(phase, train, split, sx0, sx1, out)
        return list(out)

    @staticmethod
    def visible(regs, layer, x, y):
        control, bgon = regs[:2]
        if not bgon & (1 << layer):
            return False
        byte = control >> (8 * (layer - 2)) & 255
        hidden = []
        for w in range(2):
            if byte & (2 << (2*w)):
                left,right,top,bottom = regs[2+w*4:6+w*4]
                inside = left//2 <= x <= right//2 and top <= y <= bottom
                hidden.append(not inside if byte & (1 << (2*w)) else inside)
        if not hidden:
            return True
        return not (all(hidden) if byte & 128 else any(hidden))

    def test_phase2_never_exposes_offscreen_foreground_columns(self):
        regs = self.registers()
        for x in (0,31,288,319):
            for y in (0,127,239):
                self.assertFalse(self.visible(regs,2,x,y),(x,y,'offscreen map leaked'))
        for x in (32,128,287):
            for y in (0,127,239):
                self.assertTrue(self.visible(regs,2,x,y),(x,y,'original viewport hidden'))

    def test_split_keeps_each_original_pixel_on_exactly_one_layer(self):
        for split in (1,37,120,203,239):
            regs = self.registers(split=split,sx1=128)
            for x in (0,31,32,128,287,288,319):
                for y in (0,split-1,split,239):
                    visible = [self.visible(regs,layer,x,y) for layer in (2,3)]
                    self.assertEqual(sum(visible),int(32<=x<=287),(split,x,y,visible))
                    if 32<=x<=287:
                        self.assertEqual(visible,[y<split,y>=split])

    def test_mirrored_viewport_and_split_keep_the_same_original_area(self):
        # prepare_view reverses split around240 and source positions around319.
        normal = self.registers(split=37,sx1=128)
        flipped = self.registers(split=203,sx0=128,sx1=992)
        for x in (0,31,32,100,287,288,319):
            for y in (0,36,37,239):
                self.assertEqual(self.visible(normal,2,x,y),self.visible(flipped,3,319-x,239-y))
                self.assertEqual(self.visible(normal,3,x,y),self.visible(flipped,2,319-x,239-y))

    def test_phase1_existing_viewport_and_train_split_are_preserved(self):
        regs = self.registers(phase=1)
        self.assertFalse(self.visible(regs,2,31,100))
        self.assertTrue(self.visible(regs,2,32,100))
        self.assertTrue(self.visible(regs,2,287,100))
        self.assertFalse(self.visible(regs,2,288,100))
        train = self.registers(phase=1,train=1,split=100,sx1=128)
        for x in (0,32,287,319):
            self.assertTrue(self.visible(train,2,x,99))
            self.assertFalse(self.visible(train,3,x,99))
            self.assertFalse(self.visible(train,2,x,100))
            self.assertTrue(self.visible(train,3,x,100))


if __name__ == '__main__':
    unittest.main()
