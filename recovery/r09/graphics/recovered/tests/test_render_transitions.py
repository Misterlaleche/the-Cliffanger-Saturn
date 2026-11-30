"""Exercise production renderer visibility across asynchronous VDP1 swaps.

The Saturn register and command buffers are the external boundary. The complete
render.c is compiled unchanged; the harness independently controls the building
tag and the *displayed* tag, which need not advance together during CD reads.

Regressions caught: exposing old game pixels under the menu RGB/palette mode;
revealing a replacement bank before its first View; chasing each newer menu
tag so a delayed first menu frame never reveals; and accepting an old menu
frame after a second resource transition. No CPU or asset decoder is replaced
in production. Existing asset/graphics tests continue to cover their bytes.
"""
import ctypes as C
from pathlib import Path
import re
import subprocess
import tempfile
import unittest

from test_phase34_graphics import SHIM, VIDEO_SHIM

ROOT = Path(__file__).resolve().parents[1]
PROJECT = ROOT / "project"

HOST = r'''
#include <stdint.h>
#include "render.c"
unsigned char vdp1[524288],vdp2[524288];
unsigned short color_ram[2048],registers[100];
Board board;
ErPerfStats er_perf;
unsigned map_dirty[4][2],pal_generation,er_row_dirty[4],er_pal_dirty[2];
static ErRasterFrame test_raster;
static unsigned short visible_rows[2][512];
void *jo_malloc(unsigned size){return calloc(1,size);}
void jo_free(void *memory){free(memory);}
bool jo_fs_open(jo_file *file,const char *name){(void)file;(void)name;return false;}
int jo_fs_read_next_bytes(jo_file *file,char *out,unsigned size)
{(void)file;(void)out;(void)size;return 0;}
void jo_fs_close(jo_file *file){(void)file;}
const ErRasterFrame *board_raster_frame(void){return &test_raster;}
const unsigned short (*board_raster_rows(void))[512]{return visible_rows;}
void er_perf_reset(unsigned field,unsigned tick,unsigned presented,unsigned ms)
{(void)field;(void)tick;(void)presented;(void)ms;}
void er_perf_add(enum ErPerfStage stage,unsigned ms){(void)stage;(void)ms;}
void audio_begin_reads(void){}
void audio_end_reads(void){}
void assets_reset_video(void){}
void assets_set_render_tick(unsigned tick){(void)tick;}
unsigned font_source(unsigned code){return 0xcf1c+code*4;}
unsigned short background_pattern(unsigned plane,unsigned tile)
{(void)plane;(void)tile;return 8192;}
int sprite_source(unsigned code,unsigned epoch){(void)code;(void)epoch;return 0x2000;}

void probe_begin(unsigned building){tag=building;command_count=0;}
void probe_present(unsigned displayed,unsigned changed){
 test_displayed_tag=displayed;test_display_changed=changed!=0;video_blank();
 test_display_changed=false;
}
void probe_capture(unsigned tick){
 board.ticks=tick;
 memset(map_dirty,255,sizeof(map_dirty));memset(er_row_dirty,255,sizeof(er_row_dirty));
 memset(er_pal_dirty,255,sizeof(er_pal_dirty));++pal_generation;
 video_capture_state();
}
int probe_seed_world(void){
 release_foreground();
 memset(&board,0,sizeof(board));memset(registers,0,sizeof(registers));
 memset(color_ram,0,sizeof(color_ram));memset(views,0,sizeof(views));
 diagnostic_panel=0;test_display_changed=false;
 if(!video_init_state() || !video_phase(1))return 0;
 board.map[0][64]=0x1001;board.map[0][29*64]=0x1002;
 board.display[0]=232;board.display[1]=8;board.display[2]=240;
 video_reset();probe_capture(200);probe_begin(10);video_world(false);
 probe_present(10,1);return 1;
}
void probe_menu(void){video_menu();}
void probe_menu_frame(unsigned building){
 probe_begin(building);draw_ui(32,112,"PULSA START",0);
}
void probe_menu_more(void){draw_ui(32,128,"COMENZAR PARTIDA",0);}
unsigned probe_first_menu_source(void){return command_count?commands[0].srca:0;}
void probe_empty_frame(unsigned building){probe_begin(building);}
void probe_replace_texture_bank(void){
 memset(vdp1+ER_PRESENTATION_VRAM,0xa5,ER_PRESENTATION_BYTES);
}
void probe_bank_begin(void){video_bank_begin();}
int probe_reset_phase(unsigned phase){
 if(!video_phase(phase))return 0;
 video_reset();probe_capture(300);return 1;
}
void probe_world_frame(unsigned building){probe_begin(building);video_world(false);}
unsigned probe_hardware(unsigned field){
 const unsigned value[]={JO_VDP2_BGON,JO_VDP2_PRISA,JO_VDP2_PRISB,
  JO_VDP2_SPCTL,bank_hidden,displayed_tick,command_count,flame_views!=NULL};
 return value[field];
}
'''


class RenderTransitionTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.temporary = tempfile.TemporaryDirectory(prefix="er-render-transitions-")
        base = Path(cls.temporary.name)
        (base / "jo").mkdir()
        (base / "internal").mkdir()
        regnames = sorted(set(re.findall(r"JO_VDP[12]_[A-Z0-9]+", (PROJECT / "render.c").read_text()))
                          - {"JO_VDP1_COLOR", "JO_VDP1_END", "JO_VDP1_MAX", "JO_VDP1_VRAM",
                             "JO_VDP2_VRAM", "JO_VDP2_CRAM"})
        registers = "".join(f"#define {name} registers[{number}]\n"
                            for number, name in enumerate(regnames))
        video_shim = VIDEO_SHIM.replace(
            "{*shown=tag;return true;}",
            "{*shown=test_displayed_tag;return test_display_changed;}")
        video_shim = video_shim.replace(
            "static unsigned command_count,tag;",
            "static unsigned command_count,tag,test_displayed_tag;\n"
            "static bool test_display_changed;")
        (base / "jo/jo.h").write_text(SHIM.replace("#endif", video_shim + registers + "#endif"))
        (base / "internal/vdp1_command_pipeline.h").write_text("")
        (base / "host.c").write_text(HOST)
        library = base / "host.so"
        built = subprocess.run([
            "cc", "-std=c11", "-shared", "-fPIC", "-O2", "-Wall", "-Wextra",
            "-Werror", "-I" + str(base), "-I" + str(PROJECT), str(base / "host.c"),
            str(PROJECT / "color.c"), str(PROJECT / "presentation.c"),
            str(PROJECT / "er16_cadence_trace.c"), "-o", str(library),
        ], capture_output=True, text=True)
        if built.returncode:
            raise AssertionError("Renderer harness did not compile:\n" + built.stderr)
        cls.lib = C.CDLL(str(library))
        cls.lib.probe_hardware.argtypes = [C.c_uint]
        cls.lib.probe_hardware.restype = C.c_uint
        cls.lib.probe_present.argtypes = [C.c_uint, C.c_uint]
        cls.lib.probe_menu_frame.argtypes = [C.c_uint]

    @classmethod
    def tearDownClass(cls):
        cls.temporary.cleanup()

    def setUp(self):
        self.assertTrue(self.lib.probe_seed_world())
        self.assertEqual(self.hardware()[:3], (0x0107, 0x0406, 0x0702))

    def hardware(self):
        return tuple(self.lib.probe_hardware(field) for field in range(8))

    def assert_hidden(self):
        self.assertEqual(self.hardware()[:3], (0, 0, 0),
                         "The old VDP1 framebuffer remains visible during replacement")

    def test_attract_exit_hides_old_hud_before_menu_palette_and_texture_replace(self):
        self.lib.probe_menu()
        self.assert_hidden()
        self.lib.probe_replace_texture_bank()
        for changed in (0, 1, 0, 1):
            self.lib.probe_present(10, changed)
            self.assert_hidden()
        self.lib.probe_empty_frame(11)
        self.lib.probe_present(11, 1)
        self.assert_hidden()
        self.lib.probe_menu_frame(12)
        self.assertGreater(self.hardware()[6], 0)
        self.lib.probe_present(11, 1)
        self.assert_hidden()
        self.lib.probe_present(12, 1)
        self.assertEqual(self.hardware()[:3], (0, 0x0606, 0x0606))

    def test_delayed_menu_presentation_reveals_first_emitted_frame_not_latest_build(self):
        self.lib.probe_menu()
        self.lib.probe_menu_frame(11)
        self.lib.probe_menu_more()
        self.lib.probe_menu_frame(12)
        self.lib.probe_present(10, 1)
        self.assert_hidden()
        self.lib.probe_present(11, 1)
        self.assertEqual(self.hardware()[:3], (0, 0x0606, 0x0606))
        self.lib.probe_menu_frame(13)
        self.lib.probe_present(12, 1)
        self.assertEqual(self.hardware()[:3], (0, 0x0606, 0x0606))

    def test_second_menu_load_revokes_unpresented_first_menu_frame(self):
        self.lib.probe_menu()
        self.lib.probe_menu_frame(11)
        self.lib.probe_menu()
        self.lib.probe_menu_frame(13)
        self.lib.probe_present(11, 1)
        self.assert_hidden()
        self.lib.probe_present(13, 1)
        self.assertEqual(self.hardware()[:3], (0, 0x0606, 0x0606))

    def test_loading_menu_uses_font_outside_reused_sprite_texture_cache(self):
        self.lib.probe_menu()
        self.lib.probe_menu_frame(11)
        # P is glyph48 in the immutable0xf000 MENUFONT copy. The previous
        # menu copy at0x36800 is also one of the gameplay texture-cache slots.
        self.assertEqual(self.lib.probe_first_menu_source(), 0x1ec0)

    def test_menu_frame_zero_is_valid_and_uses_full_tag_not_view_ring_slot(self):
        self.lib.probe_menu()
        self.lib.probe_menu_frame(0)
        self.lib.probe_present(0xfffffffc, 1)
        self.assert_hidden()
        self.lib.probe_present(0, 0)
        self.assert_hidden()
        self.lib.probe_present(0, 1)
        self.assertEqual(self.hardware()[:3], (0, 0x0606, 0x0606))

    def test_world_reset_waits_for_its_first_new_view_after_old_menu_pixels(self):
        self.lib.probe_menu()
        self.lib.probe_menu_frame(11)
        self.lib.probe_present(11, 1)
        self.assertTrue(self.lib.probe_reset_phase(1))
        self.assert_hidden()
        for stale in (10, 11):
            self.lib.probe_present(stale, 1)
            self.assert_hidden()
        self.lib.probe_world_frame(12)
        self.lib.probe_present(11, 1)
        self.assert_hidden()
        self.lib.probe_present(12, 1)
        self.assertEqual(self.hardware()[:3], (0x0107, 0x0406, 0x0702))
        self.assertEqual(self.hardware()[5], 300)

    def test_phase_two_reset_keeps_bank_hidden_and_allocated_foreground_until_presented(self):
        self.lib.probe_bank_begin()
        self.assert_hidden()
        self.assertTrue(self.lib.probe_reset_phase(2))
        self.assertEqual(self.hardware()[7], 1, "Reset released the new phase-two foreground")
        self.assert_hidden()
        self.lib.probe_present(10, 1)
        self.assert_hidden()
        self.lib.probe_world_frame(11)
        self.lib.probe_present(11, 1)
        self.assertEqual(self.hardware()[:3], (0x0107, 0x0406, 0x0702))


if __name__ == "__main__":
    unittest.main()
