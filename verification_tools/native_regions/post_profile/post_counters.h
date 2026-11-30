#ifndef CLIFFANGER_POST_COUNTERS_H
#define CLIFFANGER_POST_COUNTERS_H
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
typedef unsigned long long PPCount;
static int pp_active;
static unsigned pp_jobs,pp_first_tick,pp_end_tick;
static PPCount pp_outer,pp_generic_runs,pp_generic_calls,pp_generic_results[4];
static PPCount pp_generic_object_calls,pp_fetch_opcode,pp_fetch_extension;
static PPCount pp_object_fetch_opcode,pp_object_fetch_extension;
static PPCount pp_resolve_calls,pp_resolve_success,pp_resolve_decline;
static PPCount pp_native_calls,pp_native_declines,pp_native_accepts,pp_native_groups;
static PPCount pp_native_reads,pp_native_writes,pp_native_read_bytes,pp_native_write_bytes;
enum {PP_FIRST=0x60510,PP_SPAN=0x882};
typedef struct {PPCount calls,declines,accepts,groups;} PPObjectPC;
static PPObjectPC pp_object_pc[PP_SPAN];
static unsigned pp_object_pc_other;
static int pp_in_objects(unsigned pc){return pc-PP_FIRST<PP_SPAN;}
static void pp_outer_enter(void){if(pp_active)++pp_outer;}
static void pp_generic_run_enter(void){if(pp_active)++pp_generic_runs;}
static void pp_generic_instruction_enter(unsigned pc)
{if(pp_active){++pp_generic_calls;if(pp_in_objects(pc))++pp_generic_object_calls;}}
static void pp_generic_instruction_leave(int result)
{if(pp_active&&result>=0&&result<4)++pp_generic_results[result];}
static void pp_fetch(unsigned pc,unsigned address)
{
 if(!pp_active)return;
 if(address==pc){++pp_fetch_opcode;if(pp_in_objects(pc))++pp_object_fetch_opcode;}
 else{++pp_fetch_extension;if(pp_in_objects(pc))++pp_object_fetch_extension;}
}
static void pp_resolve(int result)
{if(pp_active){++pp_resolve_calls;if(result)++pp_resolve_success;else ++pp_resolve_decline;}}
static void pp_native_before(unsigned pc)
{if(pp_active){++pp_native_calls;if(pp_in_objects(pc))++pp_object_pc[pc-PP_FIRST].calls;else ++pp_object_pc_other;}}
static void pp_native_after(unsigned pc,int result)
{
 if(!pp_active)return;
 if(result){++pp_native_accepts;if(pp_in_objects(pc))++pp_object_pc[pc-PP_FIRST].accepts;}
 else{++pp_native_declines;if(pp_in_objects(pc))++pp_object_pc[pc-PP_FIRST].declines;}
}
static void pp_native_group(unsigned pc)
{if(pp_active){++pp_native_groups;if(pp_in_objects(pc))++pp_object_pc[pc-PP_FIRST].groups;else ++pp_object_pc_other;}}
static void pp_native_data(unsigned write,unsigned width)
{if(pp_active){if(write){++pp_native_writes;pp_native_write_bytes+=width;}else{++pp_native_reads;pp_native_read_bytes+=width;}}}
#define ER_NATIVE_OBJECT_GROUP(id) pp_native_group((id))
#define ER_NATIVE_OBJECT_DATA(w,n,a,v) pp_native_data((w),(n))
static FILE *pp_file(const char *prefix,const char *suffix)
{
 char path[4096];if(snprintf(path,sizeof path,"%s%s",prefix,suffix)>=(int)sizeof path)exit(81);
 FILE*f=fopen(path,"w");if(!f)exit(82);return f;
}
static void pp_dump(const char *prefix)
{
 FILE*f=pp_file(prefix,".post_counts.json");
 fprintf(f,"{\"format\":\"cliffanger-explicit-post-profile-counts-v1\","
  "\"measured_jobs\":%u,\"first_pre_step_tick\":%u,\"end_pre_step_tick_exclusive\":%u,"
  "\"outer_dispatch_calls\":%llu,\"generic_run_calls\":%llu,"
  "\"generic_instruction_calls\":%llu,\"generic_instruction_object_region_calls\":%llu,"
  "\"generic_instruction_return_0\":%llu,\"generic_instruction_return_1\":%llu,"
  "\"generic_instruction_return_2\":%llu,\"generic_instruction_return_3\":%llu,"
  "\"generic_opcode_fetch_words\":%llu,\"generic_extension_fetch_words\":%llu,"
  "\"object_region_opcode_fetch_words\":%llu,\"object_region_extension_fetch_words\":%llu,"
  "\"ea_resolution_calls\":%llu,\"ea_resolution_success\":%llu,\"ea_resolution_decline\":%llu,"
  "\"native_kernel_calls\":%llu,\"native_kernel_declines\":%llu,\"native_kernel_accepts\":%llu,"
  "\"native_object_groups\":%llu,\"native_data_read_requests\":%llu,\"native_data_write_requests\":%llu,"
  "\"native_data_read_bytes\":%llu,\"native_data_write_bytes\":%llu,\"native_pc_outside_region\":%u}\n",
  pp_jobs,pp_first_tick,pp_end_tick,pp_outer,pp_generic_runs,
  pp_generic_calls,pp_generic_object_calls,pp_generic_results[0],pp_generic_results[1],
  pp_generic_results[2],pp_generic_results[3],pp_fetch_opcode,pp_fetch_extension,
  pp_object_fetch_opcode,pp_object_fetch_extension,pp_resolve_calls,pp_resolve_success,pp_resolve_decline,
  pp_native_calls,pp_native_declines,pp_native_accepts,pp_native_groups,
  pp_native_reads,pp_native_writes,pp_native_read_bytes,pp_native_write_bytes,pp_object_pc_other);
 if(fclose(f))exit(83);
 f=pp_file(prefix,".native_pcs.tsv");fputs("pc\tcalls\tdeclines\taccepts\tgroups\n",f);
 for(unsigned i=0;i<PP_SPAN;++i){PPObjectPC*p=&pp_object_pc[i];
  if(p->calls||p->groups)fprintf(f,"%06x\t%llu\t%llu\t%llu\t%llu\n",PP_FIRST+i,p->calls,p->declines,p->accepts,p->groups);
 }
 if(fclose(f))exit(84);
}
#endif
