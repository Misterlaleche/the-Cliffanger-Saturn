/* R04 host witness around the additive adapter and byte-identical frozen core.
 * Build both with the frozen R03 translations; define ER567_DISABLE_CPU only
 * for the control. Compare complete joined-frame CPU, Board, device, dirty
 * and raster state through stdout.
 * No guest memory is changed except by native ERB restoration and board_step.
 */
static void native_group_record(unsigned id);
static void geometry_group_record(unsigned id);
#define ER_NATIVE_OBJECT_GROUP(id) native_group_record(id)
#define ER_NATIVE_GEOMETRY_GROUP(id) geometry_group_record(id)
#include "/dev/shm/cliffanger_r08_8193/host/geometry_v1_only/source/phase567/cpu/er567_board.c"
#include <stddef.h>
#include <stdio.h>
#include <stdlib.h>

static unsigned char rom_data[1048576];
static unsigned native_group_ids[256],native_group_counts[256],native_group_count;
static unsigned geometry_group_ids[256],geometry_group_counts[256],geometry_group_count;
static unsigned native_measuring;
static void geometry_group_record(unsigned id)
{
 if(!native_measuring)return;
 unsigned i=0;while(i<geometry_group_count&&geometry_group_ids[i]!=id)++i;
 if(i==256)exit(22);
 if(i==geometry_group_count){geometry_group_ids[i]=id;++geometry_group_count;}
 ++geometry_group_counts[i];
}
static void native_group_record(unsigned id)
{
 if(!native_measuring)return;
 unsigned i=0;while(i<native_group_count&&native_group_ids[i]!=id)++i;
 if(i==256)exit(21);
 if(i==native_group_count){native_group_ids[i]=id;++native_group_count;}
 ++native_group_counts[i];
}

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
 board_reset(rom_data,0x7fbf);board_restore_native(state,0x7fbf);board.ticks=start;
 er_scale_install_trusted(erov_entry);
 unsigned char wire[256];size_t n=m68k_serialize(&cpu,wire,sizeof wire);
 printf("{\"cpu\":%zu,\"cpu_extra\":68,\"board\":%zu,\"ports\":%zu,\"device\":24,\"map_dirty\":%zu,\"row_dirty\":%zu,\"pal_dirty\":%zu,\"pal_generation\":4,\"raster\":%zu,\"visible_rows\":%zu,\"board_ram_offset\":%zu}\n",n,sizeof board,sizeof banks,sizeof map_dirty,sizeof er_row_dirty,sizeof er_pal_dirty,sizeof raster_frame,sizeof raster_visible_rows,offsetof(Board,ram));
 unsigned ending=board.ram[0x106/2]==24&&board.ram[0x11c/2]==28&&board.ram[0x100/2]==0x14;
 for(unsigned t=start+1;t<=end;t++){
  unsigned short p=0xffff,s=0xfff7;
  if(t>=90u && t<96u)s&=~1u;
  if(t>=150u && t<156u)p&=~128u;
  if(t>165u){
   if(t%12u<6u)p&=~16u;
   if(t>500u && t%105u<5u)p&=~32u;
   if(t>430u){if(t%154u==0u)s&=~1u;if(t%146u==0u)p&=~128u;}
  }
  native_measuring=(t>start+40);
  board_step(p,s);
  if(board.ram[0x106/2]==24&&board.ram[0x11c/2]==28&&board.ram[0x100/2]==0x14)ending=1;
  emit_state();
 }
#ifdef GUEST_PROFILE
 f=fopen(argv[4],"w");if(!f)return 6;
 fputs("pc\tentries\tfallbacks\n",f);
 for(unsigned i=0;i<0x80000;i++)if(entries[i])fprintf(f,"%06x\t%u\t%u\n",i*2,entries[i],fallback[i]);
 fclose(f);
#endif

 char final_path[4096];
 if(snprintf(final_path,sizeof final_path,"%s.final.erb",argv[4])>=(int)sizeof final_path)return 11;
 board_capture(final_path);
 char info_path[4096];
 if(snprintf(info_path,sizeof info_path,"%s.info.json",argv[4])>=(int)sizeof info_path)return 12;
 FILE *info=fopen(info_path,"w");if(!info)return 13;
 fprintf(info,"{\"overlay_active_at_end\":%s,\"terminal_tick\":%u,\"native_object_groups\":{",
   er13_overlay_executor==erov_entry?"true":"false",board.ticks);
 for(unsigned i=0;i<native_group_count;++i)
  fprintf(info,"%s\"%u\":%u",i?",":"",native_group_ids[i],native_group_counts[i]);
 fputs("},\"native_geometry_groups\":{",info);
 for(unsigned i=0;i<geometry_group_count;++i)
  fprintf(info,"%s\"%u\":%u",i?",":"",geometry_group_ids[i],geometry_group_counts[i]);
 fputs("}}\n",info);
 if(fclose(info))return 14;
 return ferror(stdout)?8:0;
}
