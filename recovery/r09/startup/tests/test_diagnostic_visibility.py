"""Programmed VDP2 visibility is distinct from write-only port readback.

Compile the real renderer functions under ER_FLOW_DIAGNOSTICS. The three
visibility ports retain writes for observation but every software read returns
zero, as in the native failure. Readable EDSR/TVSTAT remain independent.
"""
import ctypes
from pathlib import Path
import re
import subprocess
import tempfile
import unittest

ROOT=Path(__file__).resolve().parents[1]


def function(source, name):
    start=source.index(name+'(')
    # A preceding forward declaration may exist; take the definition.
    while source.index(';',start)<source.index('{',start):
        start=source.index(name+'(',start+len(name)+1)
    start=source.rfind('\n',0,start)+1
    first=source.index('{',start);depth=1;end=first+1
    while depth:
        depth+=(source[end]=='{')-(source[end]=='}');end+=1
    return source[start:end]


class DiagnosticVisibilityTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.temp=tempfile.TemporaryDirectory(prefix='er-diagnostic-visibility-');folder=Path(cls.temp.name)
        source=(ROOT/'project/render.c').read_text()
        functions='\n'.join(function(source,name) for name in
            ('hide_picture','layout','video_blank','video_diagnostics'))
        view=re.search(r'typedef struct \{[^}]+\} View;',source).group(0)
        registers=sorted(set(re.findall(r'JO_VDP[12]_[A-Z0-9_]+',functions))-
                         {'JO_VDP2_CRAM','JO_VDP2_VRAM_A1'})
        shadows='\n'.join(re.findall(r'^static volatile unsigned short diagnostic_[^;]+;',source,re.M))
        harness=r'''
#include <stdbool.h>
#include <string.h>
#include "phase34_graphics.h"
static unsigned video_clock,diagnostic_panel,displayed_tick,presented_states,omitted_states,shown_palette,pal_generation;
static unsigned game_phase,menu_frame_tag,diagnostic_frame_tag,test_tag;
static bool menu,train,bank_hidden,menu_frame_ready,diagnostic_frame_ready,test_changed;
static unsigned char vram[8192];
static unsigned short test_cram[2048];
unsigned short er_diagnostic_display[5];
#define JO_VDP2_CRAM test_cram
#define JO_VDP2_VRAM_A1 vram
#define DIAGNOSTIC_PALETTE 0
#define er16_trace_vblank_enter(a,b,c) ((void)(a),(void)(b),(void)(c))
#define er16_trace_present_pending(a,b,c,d) ((void)(a),(void)(b),(void)(c),(void)(d))
#define er_color_soft_contrast(a) (a)
#define jo_dma_copy(s,d,n) memcpy((d),(s),(n))
static bool __jo_vdp1_displayed_frame_changed(unsigned *tag){*tag=test_tag;return test_changed;}
struct WriteOnlyPort {
 unsigned short last_write;
 mutable unsigned reads;
 operator unsigned short() const {++reads;return 0;}
 unsigned short operator=(unsigned short value){last_write=value;return value;}
};
'''
        for name in registers:
            kind='WriteOnlyPort' if name in ('JO_VDP2_BGON','JO_VDP2_PRISA','JO_VDP2_PRISB') else 'unsigned short'
            harness+='static '+kind+' '+name+';\n'
        harness+='\n'+shadows+'\n'+view+'\nstatic View views[4];\n'
        harness+='static void commit_foreground(View *v){(void)v;}\n'+functions
        harness+=r'''
static struct {unsigned ticks;unsigned short ram[4096];} board;
static struct {unsigned ticks,phase_key;} *frame_state;
static unsigned logic_timer_invalid,logic_timer_wraps;
static unsigned labels;
static void diagnostic_text(int,int,const char *text){
 if(!strcmp(text,"BGON ULT. PROGRAMADO"))labels|=1;
 if(!strcmp(text,"PRISA/B ULT. PROGRAMADO"))labels|=2;
}
static void diagnostic_row(int,const char *,unsigned){}
static void diagnostic_hex(int,int,unsigned,unsigned){}
static void diagnostic_hexrow(int y,const char *text,unsigned,unsigned){diagnostic_text(16,y,text);}
'''+function(source,'diagnostic_scene')+r'''
extern "C" void probe(unsigned scenario,unsigned *out){
 memset(views,0,sizeof(views));memset(er_diagnostic_display,0,sizeof(er_diagnostic_display));
 diagnostic_panel=0;menu=false;train=false;bank_hidden=true;
 menu_frame_ready=diagnostic_frame_ready=false;test_tag=0;test_changed=true;
 JO_VDP1_EDSR=3;JO_VDP2_TVSTAT=14;
 JO_VDP2_BGON.reads=JO_VDP2_PRISA.reads=JO_VDP2_PRISB.reads=0;
 hide_picture();menu=false;
 game_phase=scenario==2?6:scenario==3?7:1;
 views[0].valid=1;views[0].split=248;
 if(scenario==3){views[0].split=100;views[0].sx[1]=128;}
 if(scenario==1){
  menu=true;menu_frame_ready=true;menu_frame_tag=0;
 }else if(scenario==4){
  bank_hidden=false;layout();
 }else if(scenario==5){
  diagnostic_panel=1;diagnostic_frame_ready=true;diagnostic_frame_tag=0;
 }
 video_blank();
 if(scenario==5)diagnostic_panel=0;
 out[0]=JO_VDP2_BGON.last_write;out[1]=JO_VDP2_PRISA.last_write;out[2]=JO_VDP2_PRISB.last_write;
 video_diagnostics(true);
 for(unsigned i=0;i<5;i++)out[3+i]=er_diagnostic_display[i];
 // Repeated panel calls must retain the pre-opening values while hardware
 // has already been hidden by the real transition.
 video_blank();video_diagnostics(true);
 for(unsigned i=0;i<5;i++)out[8+i]=er_diagnostic_display[i];
 out[13]=JO_VDP2_BGON.reads+JO_VDP2_PRISA.reads+JO_VDP2_PRISB.reads;
 out[14]=JO_VDP2_BGON.last_write;out[15]=JO_VDP2_PRISA.last_write;out[16]=JO_VDP2_PRISB.last_write;
 video_diagnostics(false);video_diagnostics(true);
 for(unsigned i=0;i<3;i++)out[17+i]=er_diagnostic_display[2+i];
 labels=0;diagnostic_scene();out[20]=labels;
}
'''
        (folder/'probe.cpp').write_text(harness)
        result=subprocess.run(['g++','-std=c++11','-DER_FLOW_DIAGNOSTICS','-shared','-fPIC',
            '-Wall','-Wextra','-Werror','-I'+str(ROOT/'project'),str(folder/'probe.cpp'),'-o',str(folder/'probe.so')],
            capture_output=True,text=True)
        if result.returncode:raise AssertionError(result.stderr)
        cls.lib=ctypes.CDLL(str(folder/'probe.so'))
        cls.lib.probe.argtypes=[ctypes.c_uint,ctypes.POINTER(ctypes.c_uint)]

    @classmethod
    def tearDownClass(cls):cls.temp.cleanup()

    def result(self,scenario):
        out=(ctypes.c_uint*21)();self.lib.probe(scenario,out);return list(out)

    def test_native_failure_keeps_programmed_visibility_and_readable_status(self):
        out=self.result(0)
        self.assertEqual(out[:3],[0x0107,0x0406,0x0702])
        self.assertEqual(out[3:8],[3,14,0x0107,0x0406,0x0702])
        self.assertEqual(out[8:13],out[3:8])
        self.assertEqual(out[13],0,'Diagnostics read a write-only visibility port')
        self.assertEqual(out[14:20],[0,0,0,0,0,0])

    def test_menu_late_phase_split_layout_and_panel_writes_are_tracked(self):
        for scenario,want in [(1,[0,0x0606,0x0606]),(2,[0x0407,0x0406,0x0702]),
                              (3,[0x0c0f,0x0406,0x0702]),(4,[0x0107,0x0406,0x0702]),
                              (5,[0,0x0406,0x0702])]:
            with self.subTest(scenario=scenario):
                out=self.result(scenario)
                self.assertEqual(out[:3],want)
                self.assertEqual(out[5:8],want)
                self.assertEqual(out[13],0)
                self.assertEqual(out[17:20],[0,0,0])

    def test_panel_labels_identify_last_programmed_values(self):
        self.assertEqual(self.result(0)[20],3)


if __name__=='__main__':unittest.main()
