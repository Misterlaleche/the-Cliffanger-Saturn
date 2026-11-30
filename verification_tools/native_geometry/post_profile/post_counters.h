#ifndef CLIFFANGER_POST_COUNTERS_H
#define CLIFFANGER_POST_COUNTERS_H
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

typedef unsigned long long PPCount;
static int pp_active;
static unsigned pp_jobs, pp_first_tick, pp_end_tick;
static PPCount pp_outer, pp_generic_runs, pp_generic_calls, pp_generic_results[4];
static PPCount pp_generic_object_calls, pp_fetch_opcode, pp_fetch_extension;
static PPCount pp_object_fetch_opcode, pp_object_fetch_extension;
static PPCount pp_resolve_calls, pp_resolve_success, pp_resolve_decline;
/* The legacy pp_native variables and JSON names continue to mean objects only. */
static PPCount pp_native_calls, pp_native_declines, pp_native_accepts, pp_native_groups;
static PPCount pp_native_reads, pp_native_writes, pp_native_read_bytes, pp_native_write_bytes;
enum { PP_FIRST=0x60510, PP_SPAN=0x882, PP_GEOMETRY_FIRST=0x2902, PP_GEOMETRY_SPAN=0x618 };
typedef struct { PPCount calls, declines, accepts, groups; } PPObjectPC;
static PPObjectPC pp_object_pc[PP_SPAN];
static unsigned pp_object_pc_other;

typedef struct {
 PPCount outer_calls, generic_runs, generic_instructions, opcode_fetch, extension_fetch;
 PPCount native_calls, native_declines, native_accepts, native_groups;
} PPGeometryPC;
static PPGeometryPC pp_geometry_pc[PP_GEOMETRY_SPAN];
static PPCount pp_geometry_outer, pp_geometry_runs, pp_geometry_generic;
static PPCount pp_geometry_opcode, pp_geometry_extension;
static PPCount pp_geometry_calls, pp_geometry_declines, pp_geometry_accepts, pp_geometry_groups;
static PPCount pp_geometry_reads, pp_geometry_writes, pp_geometry_read_bytes, pp_geometry_write_bytes;
static PPCount pp_geometry_events, pp_geometry_invalid_kinds;
static unsigned pp_geometry_pc_other;
static uint64_t pp_geometry_data_digest=UINT64_C(14695981039346656037);

static int pp_in_objects(unsigned pc) { return pc-PP_FIRST < PP_SPAN; }
static int pp_in_geometry(unsigned pc) { return pc-PP_GEOMETRY_FIRST < PP_GEOMETRY_SPAN; }
static void pp_outer_enter(unsigned pc)
{
 if(!pp_active) return;
 ++pp_outer;
 if(pp_in_geometry(pc)) { ++pp_geometry_outer; ++pp_geometry_pc[pc-PP_GEOMETRY_FIRST].outer_calls; }
}
static void pp_generic_run_enter(unsigned pc)
{
 if(!pp_active) return;
 ++pp_generic_runs;
 if(pp_in_geometry(pc)) { ++pp_geometry_runs; ++pp_geometry_pc[pc-PP_GEOMETRY_FIRST].generic_runs; }
}
static void pp_generic_instruction_enter(unsigned pc)
{
 if(!pp_active) return;
 ++pp_generic_calls;
 if(pp_in_objects(pc)) ++pp_generic_object_calls;
 if(pp_in_geometry(pc)) { ++pp_geometry_generic; ++pp_geometry_pc[pc-PP_GEOMETRY_FIRST].generic_instructions; }
}
static void pp_generic_instruction_leave(int result)
{ if(pp_active && result>=0 && result<4) ++pp_generic_results[result]; }
static void pp_fetch(unsigned pc, unsigned address)
{
 if(!pp_active) return;
 if(address==pc) {
  ++pp_fetch_opcode;
  if(pp_in_objects(pc)) ++pp_object_fetch_opcode;
  if(pp_in_geometry(pc)) { ++pp_geometry_opcode; ++pp_geometry_pc[pc-PP_GEOMETRY_FIRST].opcode_fetch; }
 } else {
  ++pp_fetch_extension;
  if(pp_in_objects(pc)) ++pp_object_fetch_extension;
  if(pp_in_geometry(pc)) { ++pp_geometry_extension; ++pp_geometry_pc[pc-PP_GEOMETRY_FIRST].extension_fetch; }
 }
}
static void pp_resolve(int result)
{ if(pp_active) { ++pp_resolve_calls; if(result) ++pp_resolve_success; else ++pp_resolve_decline; } }
static void pp_native_before(unsigned pc)
{
 if(!pp_active) return;
 ++pp_native_calls;
 if(pp_in_objects(pc)) ++pp_object_pc[pc-PP_FIRST].calls; else ++pp_object_pc_other;
}
static void pp_native_after(unsigned pc, int result)
{
 if(!pp_active) return;
 if(result) { ++pp_native_accepts; if(pp_in_objects(pc)) ++pp_object_pc[pc-PP_FIRST].accepts; }
 else { ++pp_native_declines; if(pp_in_objects(pc)) ++pp_object_pc[pc-PP_FIRST].declines; }
}
static void pp_native_group(unsigned pc)
{
 if(!pp_active) return;
 ++pp_native_groups;
 if(pp_in_objects(pc)) ++pp_object_pc[pc-PP_FIRST].groups; else ++pp_object_pc_other;
}
static void pp_native_data(unsigned write, unsigned width)
{
 if(!pp_active) return;
 if(write) { ++pp_native_writes; pp_native_write_bytes+=width; }
 else { ++pp_native_reads; pp_native_read_bytes+=width; }
}
#define ER_NATIVE_OBJECT_GROUP(id) pp_native_group((id))
#define ER_NATIVE_OBJECT_DATA(w,n,a,v) pp_native_data((w),(n))

/* Wrapped at function entry, before the geometry helper's admission guard. */
static void pp_geometry_before(unsigned pc)
{
 if(!pp_active) return;
 ++pp_geometry_calls;
 if(pp_in_geometry(pc)) ++pp_geometry_pc[pc-PP_GEOMETRY_FIRST].native_calls; else ++pp_geometry_pc_other;
}
static void pp_geometry_after(unsigned pc, int result)
{
 if(!pp_active) return;
 if(result) { ++pp_geometry_accepts; if(pp_in_geometry(pc)) ++pp_geometry_pc[pc-PP_GEOMETRY_FIRST].native_accepts; }
 else { ++pp_geometry_declines; if(pp_in_geometry(pc)) ++pp_geometry_pc[pc-PP_GEOMETRY_FIRST].native_declines; }
}
static void pp_geometry_group(unsigned pc)
{
 if(!pp_active) return;
 ++pp_geometry_groups;
 if(pp_in_geometry(pc)) ++pp_geometry_pc[pc-PP_GEOMETRY_FIRST].native_groups; else ++pp_geometry_pc_other;
}
static void pp_geometry_hash_u32(unsigned value)
{
 for(unsigned byte=0; byte<4; ++byte) {
  pp_geometry_data_digest^=(value>>(8*byte))&255u;
  pp_geometry_data_digest*=UINT64_C(1099511628211);
 }
}
static void pp_geometry_data(unsigned kind, unsigned address, unsigned value)
{
 if(!pp_active) return;
 /* Agreed interface: 1/2 read8/read16, 257/258 write8/write16.
    Long accesses emit two word events, high then low; fetch and probes emit none. */
 if(kind!=1 && kind!=2 && kind!=257 && kind!=258) { ++pp_geometry_invalid_kinds; return; }
 ++pp_geometry_events;
 if(kind&256u) { ++pp_geometry_writes; pp_geometry_write_bytes+=kind&255u; }
 else { ++pp_geometry_reads; pp_geometry_read_bytes+=kind&255u; }
 pp_geometry_hash_u32(kind); pp_geometry_hash_u32(address); pp_geometry_hash_u32(value);
}
#define ER_NATIVE_GEOMETRY_GROUP(id) pp_geometry_group((id))
#define ER_NATIVE_GEOMETRY_DATA(kind,address,value) pp_geometry_data((kind),(address),(value))

static FILE *pp_file(const char *prefix, const char *suffix)
{
 char path[4096];
 if(snprintf(path,sizeof path,"%s%s",prefix,suffix)>=(int)sizeof path) exit(81);
 FILE *f=fopen(path,"w"); if(!f) exit(82); return f;
}
static void pp_dump(const char *prefix)
{
 FILE *f=pp_file(prefix,".post_counts.json");
 fprintf(f,"{\"format\":\"cliffanger-explicit-post-profile-counts-v2\","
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
  "\"native_data_read_bytes\":%llu,\"native_data_write_bytes\":%llu,\"native_pc_outside_region\":%u,",
  pp_jobs,pp_first_tick,pp_end_tick,pp_outer,pp_generic_runs,
  pp_generic_calls,pp_generic_object_calls,pp_generic_results[0],pp_generic_results[1],
  pp_generic_results[2],pp_generic_results[3],pp_fetch_opcode,pp_fetch_extension,
  pp_object_fetch_opcode,pp_object_fetch_extension,pp_resolve_calls,pp_resolve_success,pp_resolve_decline,
  pp_native_calls,pp_native_declines,pp_native_accepts,pp_native_groups,
  pp_native_reads,pp_native_writes,pp_native_read_bytes,pp_native_write_bytes,pp_object_pc_other);
 fprintf(f,"\"geometry_region_outer_dispatch_calls\":%llu,\"geometry_region_generic_run_calls\":%llu,"
  "\"generic_instruction_geometry_region_calls\":%llu,"
  "\"geometry_region_opcode_fetch_words\":%llu,\"geometry_region_extension_fetch_words\":%llu,"
  "\"native_geometry_kernel_calls\":%llu,\"native_geometry_kernel_declines\":%llu,"
  "\"native_geometry_kernel_accepts\":%llu,\"native_geometry_groups\":%llu,"
  "\"native_geometry_data_read_requests\":%llu,\"native_geometry_data_write_requests\":%llu,"
  "\"native_geometry_data_read_bytes\":%llu,\"native_geometry_data_write_bytes\":%llu,"
  "\"native_geometry_data_events\":%llu,\"native_geometry_data_invalid_kinds\":%llu,"
  "\"native_geometry_pc_outside_region\":%u,\"native_geometry_data_order_fnv1a64\":\"%016llx\"}\n",
  pp_geometry_outer,pp_geometry_runs,pp_geometry_generic,pp_geometry_opcode,pp_geometry_extension,
  pp_geometry_calls,pp_geometry_declines,pp_geometry_accepts,pp_geometry_groups,
  pp_geometry_reads,pp_geometry_writes,pp_geometry_read_bytes,pp_geometry_write_bytes,
  pp_geometry_events,pp_geometry_invalid_kinds,pp_geometry_pc_other,(unsigned long long)pp_geometry_data_digest);
 if(fclose(f)) exit(83);
 /* Preserve the original object table byte for byte for R07 calibration. */
 f=pp_file(prefix,".native_pcs.tsv"); fputs("pc\tcalls\tdeclines\taccepts\tgroups\n",f);
 for(unsigned i=0; i<PP_SPAN; ++i) {
  PPObjectPC *p=&pp_object_pc[i];
  if(p->calls || p->groups) fprintf(f,"%06x\t%llu\t%llu\t%llu\t%llu\n",PP_FIRST+i,p->calls,p->declines,p->accepts,p->groups);
 }
 if(fclose(f)) exit(84);
 f=pp_file(prefix,".geometry_pcs.tsv");
 fputs("pc\touter_calls\tgeneric_run_calls\tgeneric_instructions\topcode_fetch_words\textension_fetch_words\tnative_calls\tnative_declines\tnative_accepts\tnative_groups\n",f);
 for(unsigned i=0; i<PP_GEOMETRY_SPAN; ++i) {
  PPGeometryPC *p=&pp_geometry_pc[i];
  if(p->outer_calls || p->generic_runs || p->generic_instructions || p->opcode_fetch || p->extension_fetch || p->native_calls || p->native_groups)
   fprintf(f,"%06x\t%llu\t%llu\t%llu\t%llu\t%llu\t%llu\t%llu\t%llu\t%llu\n",PP_GEOMETRY_FIRST+i,
    p->outer_calls,p->generic_runs,p->generic_instructions,p->opcode_fetch,p->extension_fetch,
    p->native_calls,p->native_declines,p->native_accepts,p->native_groups);
 }
 if(fclose(f)) exit(85);
}
#endif
