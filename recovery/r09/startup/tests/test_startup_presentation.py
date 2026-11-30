"""Original opening route and bounded native-sprite timeline contracts."""
import ctypes
import hashlib
import importlib.util
import io
from pathlib import Path
import struct
import subprocess
import tempfile
import unittest
import wave

ROOT=Path(__file__).resolve().parents[1]
PROJECT=ROOT/'project'


class StartupRoute(unittest.TestCase):
    def test_cold_boot_enters_original_opening_before_the_title(self):
        source=(PROJECT/'main.c').read_text()
        entry=source[source.index('void jo_main(void)'):]
        harness=r'''
#include <stdbool.h>
#include <stdio.h>
enum Screen {TITLE,SELECT,OPTIONS,STARTING,PLAY,FINISHED,ERROR_SCREEN,INTRO};
static int screen=-1;
enum {JO_COLOR_Black=0};
static void jo_core_init(int x){(void)x;}
static void video_menu(void){}
static bool load_title_art(void){return true;}
static bool load_startup_art(void){return true;}
static bool audio_load_file(const char *s){(void)s;return true;}
static void enter(int next){screen=next;}
static void video_blank(void){}
static void frame(void){}
static void jo_core_add_vblank_callback(void (*f)(void)){(void)f;}
static void jo_core_add_callback(void (*f)(void)){(void)f;}
static void jo_core_run(void){}
'''+entry+'\nint main(void){jo_main();printf("%d\\n",screen);return 0;}\n'
        with tempfile.TemporaryDirectory() as tmp:
            p=Path(tmp);(p/'probe.c').write_text(harness)
            subprocess.run(['cc','-std=c11',str(p/'probe.c'),'-o',str(p/'probe')],check=True,capture_output=True)
            result=subprocess.check_output([str(p/'probe')],text=True)
        self.assertEqual(int(result),7,'Cold boot still skips the original Data East logo and entrance')

    def test_intro_releases_scratch_before_menu_and_first_game_frame_contains_no_loading_text(self):
        source=(PROJECT/'main.c').read_text()
        function=source[source.index('static void frame(void)'):source.index('void jo_main(void)')]
        harness=r'''
#include <assert.h>
#include <stdbool.h>
enum Screen {TITLE,SELECT,OPTIONS,STARTING,PLAY,FINISHED,ERROR_SCREEN,INTRO};
enum {JO_KEY_START=1};
static int screen,age,setup_time,coins,ui,world,released,result,start,sound_start;
static bool demo;
static unsigned short dip=0x7fbf;
static unsigned video_clock,entered_vblank,audio_tick,last_vblank;
static struct {unsigned ticks,sound_count;unsigned char sounds[32];} board;
static bool down(unsigned key){return key==JO_KEY_START && start;}
static void release_startup_art(void){++released;}
static int play_startup_art(unsigned ticks){(void)ticks;return result;}
static void title_again(int next){assert(released==1);screen=next;}
static void enter(int next){screen=next;age=0;}
static void audio_stop(void){}
static void video_menu(void){}
static void gameplay(void){}
static void menu_frame(void){}
static bool load_game(void){return true;}
static void draw_ui_centered(int y,const char *text,int color){(void)y;(void)text;(void)color;++ui;}
static void video_reset(void){}
static void video_capture_state(void){}
static void video_train(bool train){(void)train;}
static void video_world(bool flip){(void)flip;++world;}
static void music_command(unsigned raw){assert(raw==8);}
static void board_step(unsigned p,unsigned s){(void)p;(void)s;board.sound_count=sound_start;board.sounds[0]=8;}
'''+function+r'''
int main(void){
 screen=INTRO;start=1;frame();assert(screen==SELECT && released==1 && !ui && !world);
 screen=INTRO;start=0;released=0;result=0;frame();assert(screen==TITLE && released==1);
 screen=INTRO;released=0;result=-1;frame();assert(screen==ERROR_SCREEN && released==1);
 screen=STARTING;age=1;demo=true;frame();assert(screen==PLAY && !ui && world==1);
 screen=STARTING;age=1;demo=false;sound_start=1;world=0;frame();assert(screen==PLAY && !ui && world==1);
 screen=STARTING;age=0;world=0;frame();assert(screen==STARTING && ui==1 && !world);
 return 0;
}
'''
        with tempfile.TemporaryDirectory() as tmp:
            p=Path(tmp);(p/'probe.c').write_text(harness)
            subprocess.run(['cc','-std=c11',str(p/'probe.c'),'-o',str(p/'probe')],check=True,capture_output=True)
            subprocess.run([str(p/'probe')],check=True,capture_output=True)


class StartupTimeline(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.tmp=tempfile.TemporaryDirectory();p=Path(cls.tmp.name)
        (p/'probe.c').write_text(r'''
#include "startup.h"
#include <stdlib.h>
int timeline_probe(const unsigned char *data,unsigned size,unsigned *out,unsigned cap){
 ErStartupInfo info;ErStartup state;
 if(!er_startup_header(&info,data,size))return -1;
 ErPresentationCommand *commands=calloc(info.slots,sizeof(*commands));
 unsigned short lookup[128];
 if(!er_startup_init(&state,data,&info,commands,lookup)){free(commands);return -2;}
 unsigned n=0;
 while(state.position<info.ticks){
  if(er_startup_advance(&state)!=1){free(commands);return -3;}
  if(n+11<=cap){
   out[n++]=state.position;out[n++]=state.background;
   out[n++]=(unsigned short)commands[0].x;out[n++]=(unsigned short)commands[0].y;
   out[n++]=commands[0].srca;out[n++]=commands[0].size;
   out[n++]=commands[0].palette;out[n++]=commands[0].flip;out[n++]=lookup[0];
   out[n++]=state.sound_count;
   out[n++]=state.sound_count?((unsigned)state.sounds[0]<<8)|state.sounds[1]:0;
  }
 }
 int ticks=state.position;
 if(er_startup_advance(&state)!=0){free(commands);return -4;}
 free(commands);return ticks;
}
''')
        subprocess.run(['cc','-std=c11','-DER_STARTUP_HOST_TEST','-shared','-fPIC','-O2',
                        '-I'+str(PROJECT),str(PROJECT/'startup.c'),str(p/'probe.c'),'-o',str(p/'probe.so')],
                       check=True,capture_output=True)
        cls.lib=ctypes.CDLL(str(p/'probe.so'))
        cls.lib.timeline_probe.argtypes=[ctypes.c_void_p,ctypes.c_uint,ctypes.POINTER(ctypes.c_uint),ctypes.c_uint]
        cls.lib.er_startup_tick.argtypes=[ctypes.c_uint,ctypes.c_uint]
        cls.lib.er_startup_tick.restype=ctypes.c_uint

    @classmethod
    def tearDownClass(cls):cls.tmp.cleanup()

    @staticmethod
    def fixture():
        # Two hand-authored frames: draw one8x8 pen block with one sound,
        # then clear it. The one lookup table starts32bytes into the atlas.
        first=struct.pack('>4H',0x7fff,1,1,1)+struct.pack('>HhhHHHH',0,32,4,0x2000,0x108,0,0)
        first+=struct.pack('>3H',0,0,0x35)
        second=struct.pack('>4H',0x123,1,0,0)+bytes(14)+bytes(2)
        header=struct.pack('>4s10H10I',b'EIN1',1,64,320,240,2,1,1,1,0,0,
                           64,76,128,64,32,192,1,6000000,103024,128)
        return bytearray(header+struct.pack('>3I',76,104,128)+first+second+bytes([0x11])*32+bytes(32))

    def probe(self,data):
        buffer=ctypes.create_string_buffer(bytes(data));out=(ctypes.c_uint*22)()
        result=self.lib.timeline_probe(buffer,len(data),out,len(out))
        return result,list(out)

    def test_delta_slots_palettes_sound_and_terminal_frame_are_replayed(self):
        result,out=self.probe(self.fixture())
        self.assertEqual(result,2)
        self.assertEqual(out,[1,0x7fff,32,4,0x2000,0x108,0,0,0x2004,1,0x35,
                             2,0x123,0,0,0,0,0,0,0x2004,0,0])

    def test_bad_record_bounds_and_reserved_font_sources_are_rejected(self):
        cases=[(68,struct.pack('>I',0x100000)), # frame end outside prefix
               (90,struct.pack('>H',0x6d00)), # texture source overlaps menu font
               (96,struct.pack('>H',128)), # palette bank out of range
               (100,struct.pack('>H',1)), # nonexistent lookup table
               (102,struct.pack('>H',0x06)), # absent original audio command
               (84,struct.pack('>H',1))] # command slot out of range
        for offset,replacement in cases:
            with self.subTest(offset=offset):
                data=self.fixture();data[offset:offset+len(replacement)]=replacement
                self.assertEqual(self.probe(data)[0],-2)

    def test_wrong_extent_and_oversized_header_do_not_publish_a_timeline(self):
        data=self.fixture();self.assertEqual(self.probe(data[:-4])[0],-1)
        struct.pack_into('>H',data,14,2049)
        self.assertEqual(self.probe(data)[0],-1)

    def test_clock_retains_original_ticks_and_clamps_large_elapsed_values(self):
        for fields,want in [(0,0),(1,0),(2,1),(60,58),(2500,2431),(0xffffffff,2431)]:
            with self.subTest(fields=fields):self.assertEqual(self.lib.er_startup_tick(fields,2431),want)

    def test_generated_original_sequence_validates_without_heap_sized_prefix(self):
        path=PROJECT/'cd/INTRO.BIN'
        if not path.is_file():self.skipTest('Resource generator has not completed')
        result,_=self.probe(path.read_bytes())
        self.assertEqual(result,2431)


class StartupRuntime(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.tmp=tempfile.TemporaryDirectory();p=Path(cls.tmp.name);(p/'jo').mkdir()
        (p/'jo/jo.h').write_text(r'''
#ifndef TEST_JO_H
#define TEST_JO_H
#include <stdbool.h>
#include <string.h>
#define JO_VDP1_VRAM 0x25c00000u
typedef struct {unsigned size,read;} jo_file;
bool jo_fs_open(jo_file *,const char *);
int jo_fs_read_next_bytes(jo_file *,char *,unsigned);
void jo_fs_close(jo_file *);
void jo_dma_copy(const void *,void *,unsigned);
#define jo_memcpy memcpy
#endif
''')
        (p/'runtime.c').write_text(r'''
#define _GNU_SOURCE
#include <jo/jo.h>
#include "startup.h"
#include <sys/mman.h>
#include <stdint.h>
static const unsigned char *source;
static unsigned source_bytes,read_limit,heap_calls,draw_calls,last_effect,last_track;
bool jo_fs_open(jo_file *f,const char *name){
 if(strcmp(name,"INTRO.BIN"))return false;f->size=source_bytes;f->read=0;return true;
}
int jo_fs_read_next_bytes(jo_file *f,char *out,unsigned n){
 if(f->read>read_limit||n>read_limit-f->read)return 0;
 memcpy(out,source+f->read,n);f->read+=n;return n;
}
void jo_fs_close(jo_file *f){(void)f;}
void jo_dma_copy(const void *s,void *d,unsigned n){memcpy(d,s,n);}
void *jo_malloc(unsigned n){(void)n;++heap_calls;return 0;}
void jo_free(void *p){(void)p;++heap_calls;}
void audio_stop(void){}
void audio_start(int track){last_track=track;}
void audio_effect(unsigned raw){last_effect=raw;}
void draw_startup_art(const ErPresentationCommand *slots,unsigned count,
 const unsigned short *lookup,unsigned short background){
 (void)slots;(void)count;(void)lookup;(void)background;++draw_calls;
}
int runtime_probe(const unsigned char *data,unsigned size,unsigned short_read,unsigned *out){
 void *low=mmap((void *)(uintptr_t)ER_STARTUP_SCRATCH,ER_STARTUP_SCRATCH_BYTES,
   PROT_READ|PROT_WRITE,MAP_PRIVATE|MAP_ANONYMOUS|MAP_FIXED,-1,0);
 void *vram=mmap((void *)(uintptr_t)JO_VDP1_VRAM,0x80000,
   PROT_READ|PROT_WRITE,MAP_PRIVATE|MAP_ANONYMOUS|MAP_FIXED,-1,0);
 if(low==MAP_FAILED||vram==MAP_FAILED)return -1;
 memset(low,0xa5,ER_STARTUP_SCRATCH_BYTES);memset(vram,0xa5,0x80000);
 source=data;source_bytes=size;read_limit=short_read?size-4:size;
 heap_calls=draw_calls=last_effect=last_track=0;
 out[0]=load_startup_art();out[1]=heap_calls;
 out[2]=play_startup_art(0);out[3]=draw_calls;out[4]=last_effect;
 out[5]=!memcmp(low,"EIN1",4);out[6]=1;
 for(unsigned i=ER_STARTUP_FONT_FIRST;i<ER_STARTUP_FONT_END;i++)
  if(((unsigned char *)vram)[i]!=0xa5)out[6]=0;
 release_startup_art();memset(low,0x37,ER_STARTUP_SCRATCH_BYTES);
 out[7]=play_startup_art(2);out[8]=heap_calls;
 out[9]=last_track;
 munmap(low,ER_STARTUP_SCRATCH_BYTES);munmap(vram,0x80000);return 0;
}
''')
        subprocess.run(['cc','-std=c11','-shared','-fPIC','-O2','-I'+str(p),'-I'+str(PROJECT),
                        str(PROJECT/'startup.c'),str(PROJECT/'color.c'),str(p/'runtime.c'),
                        '-o',str(p/'runtime.so')],check=True,capture_output=True)
        cls.lib=ctypes.CDLL(str(p/'runtime.so'))
        cls.lib.runtime_probe.argtypes=[ctypes.c_void_p,ctypes.c_uint,ctypes.c_uint,
                                       ctypes.POINTER(ctypes.c_uint)]

    @classmethod
    def tearDownClass(cls):cls.tmp.cleanup()

    def probe(self,data,short_read=0):
        source=ctypes.create_string_buffer(bytes(data));out=(ctypes.c_uint*10)()
        self.assertEqual(self.lib.runtime_probe(source,len(data),short_read,out),0)
        return list(out)

    def test_loading_uses_pregame_low_wram_when_no_general_heap_is_available(self):
        out=self.probe(StartupTimeline.fixture())
        self.assertEqual(out,[1,0,1,1,0x35,1,1,0xffffffff,0,0])

    def test_original_music_command_uses_the_complete_appended_cue(self):
        data=StartupTimeline.fixture();struct.pack_into('>H',data,102,0x0f)
        out=self.probe(data)
        self.assertEqual(out[9],14,'The original entrance needs the complete appended music cue')
        self.assertEqual(out[4],0)

    def test_short_texture_read_revokes_the_partial_timeline(self):
        out=self.probe(StartupTimeline.fixture(),1)
        self.assertEqual(out[:5],[0,0,0xffffffff,0,0])
        self.assertEqual(out[6:],[1,0xffffffff,0,0])

    def test_original_resource_preserves_font_and_releases_all_scratch_pointers(self):
        path=PROJECT/'cd/INTRO.BIN'
        if not path.is_file():self.skipTest('Resource generator has not completed')
        out=self.probe(path.read_bytes())
        self.assertEqual(out[:4],[1,0,1,1])
        self.assertEqual(out[5:],[1,1,0xffffffff,0,0])


class StartupMusic(unittest.TestCase):
    def test_complete_command_interval_preserves_original_pcm_and_only_pads_the_tail(self):
        capture=ROOT/'evidence/r09_startup/original_entrance_audio.wav'
        if not capture.is_file():self.skipTest('Original read-only audio capture is not included')
        spec=importlib.util.spec_from_file_location('build_startup',PROJECT/'tools/presentation/build_startup.py')
        module=importlib.util.module_from_spec(spec);spec.loader.exec_module(module)
        result,meta=module.opening_music(ROOT)
        with wave.open(str(capture),'rb') as f:original=f.readframes(f.getnframes())
        with wave.open(io.BytesIO(result),'rb') as f:
            self.assertEqual((f.getnchannels(),f.getsampwidth(),f.getframerate()),(2,2,44100))
            self.assertEqual(f.getnframes(),1045464)
            pcm=f.readframes(f.getnframes())
        self.assertEqual(pcm[:1044893*4],original[729292*4:1774185*4])
        self.assertEqual(hashlib.sha256(pcm[:1044893*4]).hexdigest(),
                         '27cbbc8e7231bb4b89c0778f662ad67f382cf804a50c392aa454acb5bdce865f')
        self.assertEqual(pcm[1044893*4:],bytes(571*4))
        self.assertEqual(meta['source_start_sample'],729292)
        self.assertEqual(meta['source_end_sample_exclusive'],1774185)
        self.assertEqual(meta['physical_track'],14)
        self.assertFalse(meta['resampled'])
        self.assertEqual(meta['other_commands_in_interval'],[])


if __name__=='__main__':unittest.main()
