/* R04 host witness around the additive adapter and byte-identical frozen core.
 * Build both with the frozen R03 translations; define ER567_DISABLE_CPU only
 * for the control. Compare complete joined-frame CPU, Board, device, dirty
 * and raster state through stdout.
 * No guest memory is changed except by native ERB restoration and board_step.
 */
#include "/dev/shm/cliffanger_r08_8193/post_profile/special_objects_v1_build/source/phase567/cpu/er567_board.c"
#include <stddef.h>
#include <stdio.h>
#include <stdlib.h>
static unsigned char rom_data[1048576];
static void emit(const void *p,size_t size){if(fwrite(p,1,size,stdout)!=size)exit(8);}
static void emit_state(void)
{
 unsigned char wire[256];emit(wire,m68k_serialize(&cpu,wire,sizeof wire));
 unsigned extra[]={cpu.exception_thrown,cpu.exception_depth,cpu.in_address_error,
   cpu.memory_callback_state,cpu.in_bus_error,cpu.fault_address,cpu.fault_pc,
   cpu.fault_ir,cpu.fault_ssw,cpu.fault_program_access,cpu.fault_valid,
   cpu.fault_pc_valid,cpu.fault_bus_word,cpu.fault_bus_word_valid,
   cpu.operand_program_space,cpu.group0_fault,cpu.fault_trap_active};
 emit(extra,sizeof extra);emit(&board,sizeof board);emit(banks,sizeof banks);
 unsigned short device[]={bx,bmask,latchaddr,latchdata,bank,latched,region,raster,irqmode,irqv,irqr,vblank};
 emit(device,sizeof device);emit(map_dirty,sizeof map_dirty);emit(er_row_dirty,sizeof er_row_dirty);
 emit(er_pal_dirty,sizeof er_pal_dirty);emit(&pal_generation,sizeof pal_generation);
 emit(&raster_frame,sizeof raster_frame);emit(raster_visible_rows,sizeof raster_visible_rows);
}
int main(int argc,char **argv)
{
 if(argc!=5)return 2;
 FILE*f=fopen("project/cd/PROGRAM.BIN","rb");
 if(!f||fread(rom_data,1,sizeof rom_data,f)!=sizeof rom_data||fgetc(f)!=EOF)return 3;fclose(f);
 f=fopen(argv[1],"rb");if(!f)return 4;unsigned short state[53902/2];
 for(unsigned i=0;i<sizeof state/2;i++){int h=fgetc(f),l=fgetc(f);if(h<0||l<0)return 5;state[i]=(h<<8)|l;}
 if(fgetc(f)!=EOF||state[0]!=0x4552||state[1]!=0x4231)return 5;fclose(f);
 unsigned start=strtoul(argv[2],0,10),end=strtoul(argv[3],0,10);
 board_reset(rom_data,0x7fbf);board_restore_native(state,0x7fbf);board.ticks=start;pp_first_tick=start+40;pp_end_tick=end;
 er_scale_install_trusted(erov_entry);
 unsigned char wire[256];size_t n=m68k_serialize(&cpu,wire,sizeof wire);
 printf("{\"cpu\":%zu,\"cpu_extra\":68,\"board\":%zu,\"ports\":%zu,\"device\":24,\"map_dirty\":%zu,\"row_dirty\":%zu,\"pal_dirty\":%zu,\"pal_generation\":4,\"raster\":%zu,\"visible_rows\":%zu,\"board_ram_offset\":%zu}\n",n,sizeof board,sizeof banks,sizeof map_dirty,sizeof er_row_dirty,sizeof er_pal_dirty,sizeof raster_frame,sizeof raster_visible_rows,offsetof(Board,ram));
 unsigned ending=board.ram[0x106/2]==24&&board.ram[0x11c/2]==28&&board.ram[0x100/2]==0x14;
 for(unsigned t=start+1;t<=end;t++){
  unsigned short p=0xffff,s=0xfff7;
  if(!ending){if(t%12<6)p&=~16;if(t%105<5)p&=~32;if(t%154==0)s&=~1;if(t%146==0)p&=~128;}
  pp_active=(t>start+40u);board_step(p,s);if(pp_active)++pp_jobs;
  if(board.ram[0x106/2]==24&&board.ram[0x11c/2]==28&&board.ram[0x100/2]==0x14)ending=1;
  emit_state();
 }
#ifdef GUEST_PROFILE
 f=fopen(argv[4],"w");if(!f)return 6;
 fputs("pc\tentries\tfallbacks\n",f);
 for(unsigned i=0;i<0x80000;i++)if(entries[i])fprintf(f,"%06x\t%u\t%u\n",i*2,entries[i],fallback[i]);
 fclose(f);
#endif
 char final_path[4096];if(snprintf(final_path,sizeof final_path,"%s.final.erb",argv[4])>=(int)sizeof final_path)return 11;
 board_capture(final_path);
 char info_path[4096];if(snprintf(info_path,sizeof info_path,"%s.info.json",argv[4])>=(int)sizeof info_path)return 12;
 FILE *info=fopen(info_path,"w");if(!info)return 13;
 fprintf(info,"{\"overlay_active_at_end\":%s,\"terminal_tick\":%u}\n",er13_overlay_executor==erov_entry?"true":"false",board.ticks);
 if(fclose(info))return 14;
 pp_dump(argv[4]);
 return ferror(stdout)?8:0;
}
