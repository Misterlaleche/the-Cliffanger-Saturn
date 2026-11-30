"""Run the original-opening command boundary through the production renderer.

Literal command expectations catch LUT addressing, native-window clipping,
sprite flips/strides, accidental CRAM writes and premature menu publication.
The source art/stream decoder has its own independent pixel comparisons.
"""
import ctypes as C
from pathlib import Path
import re
import subprocess
import tempfile
import unittest

from test_render_transitions import HOST, SHIM, VIDEO_SHIM

ROOT = Path(__file__).resolve().parents[1]
PROJECT = ROOT / "project"

EXTRA = r'''
static ErPresentationCommand opening_slots[5];
static unsigned short opening_lookup[128];
void probe_opening_setup(void){
 video_menu();probe_begin(20);
 for(unsigned i=0;i<128;i++)opening_lookup[i]=0x3000+i*4;
 opening_slots[0]=(ErPresentationCommand){40,40,0x2000,0,0,0};
 opening_slots[1]=(ErPresentationCommand){28,-4,0x2300,0x248,7,0};
 opening_slots[2]=(ErPresentationCommand){280,230,0x2600,0x110,127,3};
 opening_slots[3]=(ErPresentationCommand){-40,0,0x2800,0x110,0,0};
 opening_slots[4]=(ErPresentationCommand){40,40,0x2900,0x108,1,1};
}
void probe_draw_opening(unsigned count,unsigned background){
 draw_startup_art(opening_slots,count,opening_lookup,(unsigned short)background);
}
const void *probe_commands(void){return commands;}
const void *probe_colors(void){return color_ram;}
const void *probe_slots(void){return opening_slots;}
const void *probe_lookup(void){return opening_lookup;}
'''


class Command(C.Structure):
    _fields_ = [(name, C.c_ushort) for name in ("ctrl", "link", "pmod", "colr", "srca", "size")]
    _fields_ += [(name, C.c_short) for name in ("xa", "ya", "xb", "yb", "xc", "yc", "xd", "yd")]
    _fields_ += [(name, C.c_ushort) for name in ("grda", "padding")]


class StartupRenderTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.temporary = tempfile.TemporaryDirectory(prefix="er-startup-render-")
        base = Path(cls.temporary.name)
        (base / "jo").mkdir()
        (base / "internal").mkdir()
        regnames = sorted(set(re.findall(r"JO_VDP[12]_[A-Z0-9]+", (PROJECT / "render.c").read_text()))
                          - {"JO_VDP1_COLOR", "JO_VDP1_END", "JO_VDP1_MAX", "JO_VDP1_VRAM",
                             "JO_VDP2_VRAM", "JO_VDP2_CRAM"})
        registers = "".join(f"#define {name} registers[{number}]\n"
                            for number, name in enumerate(regnames))
        shim = VIDEO_SHIM.replace("{*shown=tag;return true;}",
                                  "{*shown=test_displayed_tag;return test_display_changed;}")
        shim = shim.replace("static unsigned command_count,tag;",
                            "static unsigned command_count,tag,test_displayed_tag;\n"
                            "static bool test_display_changed;")
        shim += "\n#define JO_VDP1_COLOR_MODE_16_LOOKUP 8u\n"
        (base / "jo/jo.h").write_text(SHIM.replace("#endif", shim + registers + "#endif"))
        (base / "internal/vdp1_command_pipeline.h").write_text("")
        (base / "host.c").write_text(HOST + EXTRA)
        library = base / "host.so"
        built = subprocess.run([
            "cc", "-std=c11", "-shared", "-fPIC", "-O2", "-Wall", "-Wextra", "-Werror",
            "-I" + str(base), "-I" + str(PROJECT), str(base / "host.c"),
            str(PROJECT / "color.c"), str(PROJECT / "presentation.c"),
            str(PROJECT / "er16_cadence_trace.c"), "-o", str(library),
        ], capture_output=True, text=True)
        if built.returncode:
            raise AssertionError("Startup renderer harness did not compile:\n" + built.stderr)
        cls.lib = C.CDLL(str(library))
        for name in ("probe_commands", "probe_colors", "probe_slots", "probe_lookup"):
            getattr(cls.lib, name).restype = C.c_void_p

    @classmethod
    def tearDownClass(cls):
        cls.temporary.cleanup()

    def setUp(self):
        self.assertTrue(self.lib.probe_seed_world())
        self.lib.probe_opening_setup()

    def commands(self):
        count = self.lib.probe_hardware(6)
        return (Command * count).from_address(self.lib.probe_commands())

    def test_lut_sprites_keep_exact_addresses_flips_and_split_stride_inside_original_window(self):
        self.lib.probe_draw_opening(5, 0x7fff)
        command = self.commands()
        self.assertEqual(len(command), 7)
        self.assertEqual((command[0].ctrl, command[0].xa, command[0].ya, command[0].xc, command[0].yc),
                         (8, 32, 0, 287, 239))
        self.assertEqual((command[1].ctrl, command[1].pmod, command[1].colr), (4, 0xc0, 0xffff))
        self.assertEqual((command[1].xa, command[1].ya, command[1].xb, command[1].yb,
                          command[1].xc, command[1].yc, command[1].xd, command[1].yd),
                         (32, 0, 287, 0, 287, 239, 32, 239))
        sprites = [(c.ctrl, c.pmod, c.colr, c.srca, c.size, c.xa, c.ya) for c in command[2:6]]
        self.assertEqual(sprites, [
            (0, 0x488, 0x301c, 0x2300, 0x240, 28, -4),
            (0, 0x488, 0x301c, 0x2340, 0x208, 28, 60),
            (0x30, 0x488, 0x31fc, 0x2600, 0x110, 280, 230),
            (0x10, 0x488, 0x3004, 0x2900, 0x108, 40, 40),
        ])
        self.assertEqual((command[6].ctrl, command[6].xa, command[6].ya, command[6].xc, command[6].yc),
                         (8, 0, 0, 319, 239))

    def test_drawing_uses_immutable_lut_addresses_without_changing_palette_or_source_slots(self):
        before = [C.string_at(self.lib.probe_colors(), 4096),
                  C.string_at(self.lib.probe_slots(), 5 * 12), C.string_at(self.lib.probe_lookup(), 256)]
        self.lib.probe_draw_opening(5, 0)
        after = [C.string_at(self.lib.probe_colors(), 4096),
                 C.string_at(self.lib.probe_slots(), 5 * 12), C.string_at(self.lib.probe_lookup(), 256)]
        self.assertEqual(after, before)

    def test_background_only_frame_reveals_only_after_its_own_displayed_tag(self):
        self.lib.probe_draw_opening(0, 0)
        self.assertEqual(len(self.commands()), 3)
        self.assertEqual(self.commands()[1].colr, 0x8000)
        self.lib.probe_present(10, 1)
        self.assertEqual((self.lib.probe_hardware(1), self.lib.probe_hardware(2)), (0, 0))
        self.lib.probe_present(20, 1)
        self.assertEqual((self.lib.probe_hardware(1), self.lib.probe_hardware(2)), (0x0606, 0x0606))


if __name__ == "__main__":
    unittest.main()
