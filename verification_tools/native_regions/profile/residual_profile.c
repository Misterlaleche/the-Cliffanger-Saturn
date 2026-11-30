#include "residual_profile.h"
#include <string.h>
#include <limits.h>

typedef unsigned long long Count;
typedef struct {Count calls,success,charge,exclusive,zero_charge,budget_sum;int min_budget,max_budget;} Stat;
typedef struct {uint64_t key;Stat stat;} Cell;
typedef struct {unsigned route,pc,owner;int budget;long long child_charge;} Scope;
static const char *routes[RP_ROUTES]={"outer_dispatch","legacy_translated","phase2_translated","generic_run","generic_instruction","generic_stream","resident_actor","resident_scroll","overlay_entry","overlay_actor","overlay_collision","overlay_scroll_word","overlay_scroll_long","overlay_map","core_step","raster"};
static const char *regions[RP_REGIONS]={"ROM","work_RAM","sprites","board_RAM","device","other"};
static const char *kinds[RP_ACCESS_KINDS]={"fetch","data_read","data_write"};
static const char *helpers[RP_HELPERS]={"fr1","fr2","fr4","fw1","fw2","fw4","board_read16","board_put","direct_instrumented"};
static const char *extra_names[RP_EXTRAS]={
 "local_form_0","local_form_1","local_form_2","local_form_3","local_form_4","local_form_5",
 "actor_group_0","actor_group_1","actor_group_2","actor_group_3","actor_group_4","actor_group_5","actor_group_6","actor_group_7","actor_group_8",
 "generic_single_retirements","generic_delegated_calls","generic_declines","generic_device_retirements",
 "generic_exit_budget","generic_exit_legacy","generic_exit_phase2","generic_exit_raster","generic_exit_poll","generic_exit_prefix","generic_exit_decline","generic_exit_other",
 "execute_calls","execute_requested_guest_cycles","core_poll_cancellations","core_poll_cancelled_budget","skipped_scanlines","scroll_groups","scope_resets_after_fault"};
int rp_active;
unsigned rp_intent=RP_DATA_READ,rp_access_depth,rp_owner=RP_OUTER;
unsigned rp_first_tick,rp_end_tick,rp_jobs,rp_last_generic_result;
unsigned rp_region_pc;
static Scope scopes[64];static unsigned depth;
static Stat totals[RP_ROUTES];static Cell cells[65536];
static Count extras[RP_EXTRAS],budgets[RP_ROUTES][1026];
static Count accesses[RP_ROUTES][RP_ACCESS_KINDS][3][RP_REGIONS];
static Count raw_helpers[RP_ROUTES][RP_HELPERS][RP_ACCESS_KINDS][RP_REGIONS];
static Count fetches[RP_ROUTES][3][2],decodes[64][3][3][2];
static Count region_accesses[4][RP_ACCESS_KINDS][3][RP_REGIONS];
static Count region_fetches[4][2],region_decodes[4][2];
static const char *region_names[]={"objects","movement_subset","graphics","geometry"};
static unsigned code_regions(unsigned pc){
 unsigned bits=0;
 if((pc>=0x60510u&&pc<0x60608u)||(pc>=0x60640u&&pc<0x60736u)||(pc>=0x6074au&&pc<0x60940u)||(pc>=0x60968u&&pc<0x60aacu)||(pc>=0x60aecu&&pc<0x60b88u)||(pc>=0x60ba8u&&pc<0x60d92u))bits|=1;
 if((pc>=0x6090au&&pc<0x60940u)||(pc>=0x60968u&&pc<0x60aacu)||(pc>=0x60aecu&&pc<0x60b88u)||(pc>=0x60ba8u&&pc<0x60d92u))bits|=2;
 if(pc>=0x9ae6u&&pc<0x9b48u)bits|=4;
 if(pc>=0x2902u&&pc<0x2f1au)bits|=8;
 return bits;
}
typedef struct {Count calls,single,declined,delegated,charge;unsigned opcode;} OpStat;
static OpStat opcodes[65536],pcs[0x80000];
static unsigned bucket(int n){return n<0?0u:n>1023?1025u:(unsigned)n+1;}
static unsigned width_id(unsigned n){return n==1?0:n==2?1:2;}
static unsigned region(unsigned a){a&=0xffffffu;if(a<0x100000u)return RP_ROM;if(a>=0x194000u&&a<0x198000u)return RP_WORK_RAM;if(a>=0x1bc000u&&a<0x1bc800u)return RP_SPRITE;if(a>=0x140000u&&a<0x198000u)return RP_BOARD_RAM;if((a>=0x198000u&&a<0x19c000u)||(a>=0x1a0000u&&a<0x1b0000u))return RP_DEVICE;return RP_OTHER;}
static void add(Stat *s,int budget,int result,long long charge,long long exclusive){
 if(charge<0||exclusive<0){fprintf(stderr,"negative profile guest charge %lld/%lld\n",charge,exclusive);exit(71);}
 if(!s->calls){s->min_budget=budget;s->max_budget=budget;}
 if(budget<s->min_budget)s->min_budget=budget;if(budget>s->max_budget)s->max_budget=budget;
 ++s->calls;if(result)++s->success;s->charge+=charge;s->exclusive+=exclusive;if(!charge)++s->zero_charge;if(budget>0)s->budget_sum+=budget;
}
static Stat *cell(unsigned route,unsigned pc){
 uint64_t key=(((uint64_t)route<<32)|pc)+1;unsigned i=(unsigned)((key*11400714819323198485ull)>>48);
 for(unsigned p=0;p<65536;p++,i=(i+1)&65535u){if(!cells[i].key)cells[i].key=key;if(cells[i].key==key)return &cells[i].stat;}
 fputs("profile table overflow\n",stderr);exit(72);
}
unsigned rp_enter(unsigned route,unsigned pc,int budget){
 if(!rp_active)return 0;if(depth>=64)exit(73);
 scopes[depth]=(Scope){route,pc,rp_owner,budget,0};rp_owner=route;++depth;return depth;
}
void rp_leave(unsigned token,int budget,int result,unsigned next){
 (void)next;if(!token)return;if(token!=depth)exit(74);Scope s=scopes[--depth];rp_owner=s.owner;
 long long charge=(long long)s.budget-budget,exclusive=charge-s.child_charge;
 add(&totals[s.route],s.budget,result,charge,exclusive);add(cell(s.route,s.pc),s.budget,result,charge,exclusive);
 ++budgets[s.route][bucket(s.budget)];if(depth)scopes[depth-1].child_charge+=charge;
}
void rp_extra(unsigned id,Count n){if(rp_active){if(id>=RP_EXTRAS)exit(75);extras[id]+=n;}}
void rp_access_begin(unsigned helper,unsigned write,unsigned width,unsigned address){
 if(rp_active){unsigned k=write?RP_DATA_WRITE:rp_intent,r=region(address);++raw_helpers[rp_owner][helper][k][r];if(!rp_access_depth){++accesses[rp_owner][k][width_id(width)][r];if(rp_owner==RP_GENERIC_INSTRUCTION||rp_owner==RP_GENERIC_RUN||rp_owner==RP_GENERIC_STREAM){unsigned bits=code_regions(rp_region_pc);for(unsigned i=0;i<4;i++)if(bits&(1u<<i))++region_accesses[i][k][width_id(width)][r];}}}
 ++rp_access_depth;
}
void rp_access_end(void){if(!rp_access_depth)exit(76);--rp_access_depth;}
void rp_direct(unsigned write,unsigned width,unsigned address){
 if(!rp_active)return;unsigned k=write?RP_DATA_WRITE:RP_DATA_READ,r=region(address);
 ++raw_helpers[rp_owner][RP_H_DIRECT][k][r];++accesses[rp_owner][k][width_id(width)][r];
}
void rp_fetch(unsigned origin,unsigned opcode){if(rp_active){++fetches[rp_owner][origin][!!opcode];if(!origin){unsigned bits=code_regions(rp_region_pc);for(unsigned i=0;i<4;i++)if(bits&(1u<<i))++region_fetches[i][!!opcode];}}}
void rp_decode(unsigned code,unsigned size,unsigned access,int result){if(rp_active&&code<64&&access<3){++decodes[code][width_id(size)][access][!!result];unsigned bits=code_regions(rp_region_pc);for(unsigned i=0;i<4;i++)if(bits&(1u<<i))++region_decodes[i][!!result];}}
void rp_instruction(unsigned pc,unsigned op,int result,int delegated,int charge){
 if(!rp_active)return;rp_last_generic_result=result;
 if((pc&1)||pc>=0x100000u||op>=65536u||charge<0)exit(77);
 OpStat *o=&opcodes[op],*p=&pcs[pc>>1];
 if(p->calls&&p->opcode!=op)exit(78);p->opcode=op;++o->calls;++p->calls;
 if(delegated){++o->delegated;++p->delegated;rp_extra(RP_X_GENERIC_DELEGATED,1);}
 else if(!result){++o->declined;++p->declined;rp_extra(RP_X_GENERIC_DECLINED,1);}
 else{++o->single;++p->single;o->charge+=charge;p->charge+=charge;rp_extra(RP_X_GENERIC_SINGLE,1);if(result==3)rp_extra(RP_X_GENERIC_DEVICE,1);}
}
void rp_end_job(void){if(rp_active)++rp_jobs;if(depth)exit(79);if(rp_access_depth){rp_extra(RP_X_SCOPE_RESETS,1);rp_access_depth=0;rp_intent=RP_DATA_READ;}}
static FILE *open_out(const char *prefix,const char *suffix){char p[4096];if(snprintf(p,sizeof p,"%s%s",prefix,suffix)>=(int)sizeof p)exit(80);FILE*f=fopen(p,"w");if(!f){perror(p);exit(81);}return f;}
static void print_stat(FILE*f,Stat*s){fprintf(f,"%llu\t%llu\t%llu\t%llu\t%llu\t%d\t%d\t%llu\n",s->calls,s->success,s->charge,s->exclusive,s->zero_charge,s->min_budget,s->max_budget,s->budget_sum);}
void rp_dump(const char *prefix){
 FILE*f=open_out(prefix,".summary.json");
 fprintf(f,"{\"format\":\"cliffanger-current-host-residual-v1\",\"measured_jobs\":%u,\"first_pre_step_tick\":%u,\"end_pre_step_tick_exclusive\":%u,\"extras\":{",rp_jobs,rp_first_tick,rp_end_tick);
 for(unsigned i=0;i<RP_EXTRAS;i++)fprintf(f,"%s\"%s\":%llu",i?",":"",extra_names[i],extras[i]);fputs("}}\n",f);fclose(f);
 f=open_out(prefix,".routes.tsv");fputs("route\tcalls\tnonzero_results\tguest_charge_inclusive\tguest_charge_exclusive\tzero_charge_calls\tmin_entry_budget\tmax_entry_budget\tpositive_entry_budget_sum\n",f);
 for(unsigned r=0;r<RP_ROUTES;r++){fprintf(f,"%s\t",routes[r]);print_stat(f,&totals[r]);}fclose(f);
 f=open_out(prefix,".route_pcs.tsv");fputs("route\tpc\tcalls\tnonzero_results\tguest_charge_inclusive\tguest_charge_exclusive\tzero_charge_calls\tmin_entry_budget\tmax_entry_budget\tpositive_entry_budget_sum\n",f);
 for(unsigned i=0;i<65536;i++)if(cells[i].key){uint64_t k=cells[i].key-1;fprintf(f,"%s\t%06x\t",routes[k>>32],(unsigned)k);print_stat(f,&cells[i].stat);}fclose(f);
 f=open_out(prefix,".accesses.tsv");fputs("owner\tintent\twidth\tregion\trequests\n",f);
 for(unsigned o=0;o<RP_ROUTES;o++)for(unsigned k=0;k<RP_ACCESS_KINDS;k++)for(unsigned w=0;w<3;w++)for(unsigned r=0;r<RP_REGIONS;r++)if(accesses[o][k][w][r])fprintf(f,"%s\t%s\t%u\t%s\t%llu\n",routes[o],kinds[k],1u<<w,regions[r],accesses[o][k][w][r]);fclose(f);
 f=open_out(prefix,".helper_calls.tsv");fputs("owner\thelper\tintent\tregion\tcalls\n",f);
 for(unsigned o=0;o<RP_ROUTES;o++)for(unsigned h=0;h<RP_HELPERS;h++)for(unsigned k=0;k<RP_ACCESS_KINDS;k++)for(unsigned r=0;r<RP_REGIONS;r++)if(raw_helpers[o][h][k][r])fprintf(f,"%s\t%s\t%s\t%s\t%llu\n",routes[o],helpers[h],kinds[k],regions[r],raw_helpers[o][h][k][r]);fclose(f);
 f=open_out(prefix,".fetches.tsv");fputs("owner\torigin\tword_role\trequests\n",f);const char*origins[]={"generic","overlay","core"};
 for(unsigned o=0;o<RP_ROUTES;o++)for(unsigned a=0;a<3;a++)for(unsigned b=0;b<2;b++)if(fetches[o][a][b])fprintf(f,"%s\t%s\t%s\t%llu\n",routes[o],origins[a],b?"opcode":"extension_or_unspecified",fetches[o][a][b]);fclose(f);
 f=open_out(prefix,".decode.tsv");fputs("ea_code\twidth\taccess\tsucceeded\tcalls\n",f);
 for(unsigned c=0;c<64;c++)for(unsigned w=0;w<3;w++)for(unsigned a=0;a<3;a++)for(unsigned b=0;b<2;b++)if(decodes[c][w][a][b])fprintf(f,"%u\t%u\t%u\t%u\t%llu\n",c,1u<<w,a,b,decodes[c][w][a][b]);fclose(f);
 f=open_out(prefix,".budgets.tsv");fputs("route\tentry_budget_bucket\tcalls\n",f);
 for(unsigned r=0;r<RP_ROUTES;r++)for(unsigned b=0;b<1026;b++)if(budgets[r][b])fprintf(f,"%s\t%d\t%llu\n",routes[r],(int)b-1,budgets[r][b]);fclose(f);
 f=open_out(prefix,".generic_pcs.tsv");fputs("pc\topcode\tcalls\tsingle_retired\tdeclined\tdelegated\tsingle_guest_cycles\n",f);
 for(unsigned p=0;p<0x80000;p++)if(pcs[p].calls){OpStat*s=&pcs[p];fprintf(f,"%06x\t%04x\t%llu\t%llu\t%llu\t%llu\t%llu\n",p*2,s->opcode,s->calls,s->single,s->declined,s->delegated,s->charge);}fclose(f);
 f=open_out(prefix,".region_accesses.tsv");fputs("code_region\tintent\twidth\taddress_region\trequests\n",f);
 for(unsigned o=0;o<4;o++)for(unsigned k=0;k<RP_ACCESS_KINDS;k++)for(unsigned w=0;w<3;w++)for(unsigned r=0;r<RP_REGIONS;r++)if(region_accesses[o][k][w][r])fprintf(f,"%s\t%s\t%u\t%s\t%llu\n",region_names[o],kinds[k],1u<<w,regions[r],region_accesses[o][k][w][r]);fclose(f);
 f=open_out(prefix,".region_decode.tsv");fputs("code_region\topcode_fetch_words\textension_fetch_words\tea_resolution_success\tea_resolution_decline\n",f);
 for(unsigned o=0;o<4;o++)fprintf(f,"%s\t%llu\t%llu\t%llu\t%llu\n",region_names[o],region_fetches[o][1],region_fetches[o][0],region_decodes[o][1],region_decodes[o][0]);fclose(f);
}
