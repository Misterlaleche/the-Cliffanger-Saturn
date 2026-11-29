/* Generated from exact build12 fast_cpu.inc; no ELF absolute imports. */
#include "overlay_api.h"
#ifdef ER_SATURN
typedef u32 ram_long __attribute__((may_alias));
#endif
#define D(n) (ctx->cpu->d_regs[(n)].l)
#define A(n) (ctx->cpu->a_regs[(n)].l)
#define er_pages (ctx->pages)
#define er_rom16(a) (ctx->rom16((a)))
#define ER09_R1(a) (ctx->r1((a)))
#define ER09_R2(a) (ctx->r2((a)))
#define ER09_R4(a) (ctx->r4((a)))
#define ER09_W1(a,v) (ctx->w1((a),(v)))
#define ER09_W2(a,v) (ctx->w2((a),(v)))
#define ER09_W4(a,v) (ctx->w4((a),(v)))
#include "flags12.inc"
#include "partial_fast.inc"
#ifdef ER13_OVERLAY_TEST_TRACE
extern void er13_overlay_test_event(unsigned kind,unsigned pc,unsigned op,unsigned result);
#define OV_EVENT(k,p,o,r) er13_overlay_test_event((k),(p),(o),(r))
#else
#define OV_EVENT(k,p,o,r) ((void)0)
#endif
/* Test events:1 opcode mismatch,2 initial/subsequent admission rejection,
 * 3 retired instruction (result1 or internal DECO3). Never in production. */
__attribute__((used,section(".rodata.erov_abi")))
const u32 erov_abi_words[]={
 ER13_OVERLAY_ABI_VERSION,
 sizeof(Er13OverlayContext),
 sizeof(M68kCpu),
 sizeof(Board),
 offsetof(Er13OverlayContext,abi_version),
 offsetof(Er13OverlayContext,context_bytes),
 offsetof(Er13OverlayContext,cpu),
 offsetof(Er13OverlayContext,board),
 offsetof(Er13OverlayContext,pages),
 offsetof(Er13OverlayContext,rom16),
 offsetof(Er13OverlayContext,r1),
 offsetof(Er13OverlayContext,r2),
 offsetof(Er13OverlayContext,r4),
 offsetof(Er13OverlayContext,w1),
 offsetof(Er13OverlayContext,w2),
 offsetof(Er13OverlayContext,w4),
 offsetof(M68kCpu,d_regs),
 offsetof(M68kCpu,a_regs),
 offsetof(M68kCpu,pc),
 offsetof(M68kCpu,ppc),
 offsetof(M68kCpu,ir),
 offsetof(M68kCpu,sr),
 offsetof(M68kCpu,cycles_remaining),
 offsetof(M68kCpu,fault_pc),
 offsetof(M68kCpu,fault_pc_valid),
 offsetof(Board,ram)
};
__attribute__((noinline,noclone,section(".text.erov_region_68710")))
static int erov_region_68710(const Er13OverlayContext *ctx,u32 initial_opcode,unsigned *pending)
{
 unsigned progressed=0,actual;
 actual=initial_opcode;
 goto execute_068716;
pc_068716:
 actual=ER09_FETCH16(0x68716u);
execute_068716:{
 if(actual!=0x0c52u){OV_EVENT(1,0x68716u,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x68716u,0x0c52u,0);
 if(!result){OV_EVENT(2,0x68716u,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x68716u,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x6871au)goto pc_06871a;
 return 1;
 }
pc_06871a:
 actual=ER09_FETCH16(0x6871au);
execute_06871a:{
 if(actual!=0x6e04u){OV_EVENT(1,0x6871au,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x6871au,0x6e04u,0);
 if(!result){OV_EVENT(2,0x6871au,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x6871au,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x68720u)goto pc_068720;
 return 1;
 }
pc_068720:
 actual=ER09_FETCH16(0x68720u);
execute_068720:{
 if(actual!=0x30aeu){OV_EVENT(1,0x68720u,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x68720u,0x30aeu,0);
 if(!result){OV_EVENT(2,0x68720u,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x68720u,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x68724u)goto pc_068724;
 return 1;
 }
pc_068724:
 actual=ER09_FETCH16(0x68724u);
execute_068724:{
 if(actual!=0x4a2bu){OV_EVENT(1,0x68724u,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x68724u,0x4a2bu,0);
 if(!result){OV_EVENT(2,0x68724u,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x68724u,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x68728u)goto pc_068728;
 return 1;
 }
pc_068728:
 actual=ER09_FETCH16(0x68728u);
execute_068728:{
 if(actual!=0x6704u){OV_EVENT(1,0x68728u,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x68728u,0x6704u,0);
 if(!result){OV_EVENT(2,0x68728u,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x68728u,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x6872eu)goto pc_06872e;
 return 1;
 }
pc_06872e:
 actual=ER09_FETCH16(0x6872eu);
execute_06872e:{
 if(actual!=0x3612u){OV_EVENT(1,0x6872eu,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x6872eu,0x3612u,0);
 if(!result){OV_EVENT(2,0x6872eu,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x6872eu,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x68730u)goto pc_068730;
 return 1;
 }
pc_068730:
 actual=ER09_FETCH16(0x68730u);
execute_068730:{
 if(actual!=0xe94bu){OV_EVENT(1,0x68730u,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x68730u,0xe94bu,0);
 if(!result){OV_EVENT(2,0x68730u,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x68730u,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x68732u)goto pc_068732;
 return 1;
 }
pc_068732:
 actual=ER09_FETCH16(0x68732u);
execute_068732:{
 if(actual!=0x3631u){OV_EVENT(1,0x68732u,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x68732u,0x3631u,0);
 if(!result){OV_EVENT(2,0x68732u,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x68732u,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x68736u)goto pc_068736;
 return 1;
 }
pc_068736:
 actual=ER09_FETCH16(0x68736u);
execute_068736:{
 if(actual!=0x0c43u){OV_EVENT(1,0x68736u,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x68736u,0x0c43u,0);
 if(!result){OV_EVENT(2,0x68736u,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x68736u,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x6873au)goto pc_06873a;
 return 1;
 }
pc_06873a:
 actual=ER09_FETCH16(0x6873au);
execute_06873a:{
 if(actual!=0x6e06u){OV_EVENT(1,0x6873au,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x6873au,0x6e06u,0);
 if(!result){OV_EVENT(2,0x6873au,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x6873au,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x68742u)goto pc_068742;
 return 1;
 }
pc_068742:
 actual=ER09_FETCH16(0x68742u);
execute_068742:{
 if(actual!=0x5448u){OV_EVENT(1,0x68742u,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x68742u,0x5448u,0);
 if(!result){OV_EVENT(2,0x68742u,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x68742u,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x68744u)goto pc_068744;
 return 1;
 }
pc_068744:
 actual=ER09_FETCH16(0x68744u);
execute_068744:{
 if(actual!=0x3803u){OV_EVENT(1,0x68744u,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x68744u,0x3803u,0);
 if(!result){OV_EVENT(2,0x68744u,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x68744u,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x68746u)goto pc_068746;
 return 1;
 }
pc_068746:
 actual=ER09_FETCH16(0x68746u);
execute_068746:{
 if(actual!=0x082eu){OV_EVENT(1,0x68746u,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x68746u,0x082eu,0);
 if(!result){OV_EVENT(2,0x68746u,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x68746u,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x6874cu)goto pc_06874c;
 return 1;
 }
pc_06874c:
 actual=ER09_FETCH16(0x6874cu);
execute_06874c:{
 if(actual!=0x660eu){OV_EVENT(1,0x6874cu,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x6874cu,0x660eu,0);
 if(!result){OV_EVENT(2,0x6874cu,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x6874cu,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x6874eu)goto pc_06874e;
 if(ctx->cpu->pc==0x6875cu)goto pc_06875c;
 return 1;
 }
pc_06874e:
 actual=ER09_FETCH16(0x6874eu);
execute_06874e:{
 if(actual!=0xe24cu){OV_EVENT(1,0x6874eu,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x6874eu,0xe24cu,0);
 if(!result){OV_EVENT(2,0x6874eu,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x6874eu,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x68750u)goto pc_068750;
 return 1;
 }
pc_068750:
 actual=ER09_FETCH16(0x68750u);
execute_068750:{
 if(actual!=0x082eu){OV_EVENT(1,0x68750u,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x68750u,0x082eu,0);
 if(!result){OV_EVENT(2,0x68750u,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x68750u,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x68756u)goto pc_068756;
 return 1;
 }
pc_068756:
 actual=ER09_FETCH16(0x68756u);
execute_068756:{
 if(actual!=0x6612u){OV_EVENT(1,0x68756u,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x68756u,0x6612u,0);
 if(!result){OV_EVENT(2,0x68756u,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x68756u,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x68758u)goto pc_068758;
 if(ctx->cpu->pc==0x6876au)goto pc_06876a;
 return 1;
 }
pc_068758:
 actual=ER09_FETCH16(0x68758u);
execute_068758:{
 if(actual!=0xe24cu){OV_EVENT(1,0x68758u,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x68758u,0xe24cu,0);
 if(!result){OV_EVENT(2,0x68758u,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x68758u,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x6875au)goto pc_06875a;
 return 1;
 }
pc_06875a:
 actual=ER09_FETCH16(0x6875au);
execute_06875a:{
 if(actual!=0x600eu){OV_EVENT(1,0x6875au,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x6875au,0x600eu,0);
 if(!result){OV_EVENT(2,0x6875au,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x6875au,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x6876au)goto pc_06876a;
 return 1;
 }
pc_06875c:
 actual=ER09_FETCH16(0x6875cu);
execute_06875c:{
 if(actual!=0x082eu){OV_EVENT(1,0x6875cu,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x6875cu,0x082eu,0);
 if(!result){OV_EVENT(2,0x6875cu,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x6875cu,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x68762u)goto pc_068762;
 return 1;
 }
pc_068762:
 actual=ER09_FETCH16(0x68762u);
execute_068762:{
 if(actual!=0x6606u){OV_EVENT(1,0x68762u,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x68762u,0x6606u,0);
 if(!result){OV_EVENT(2,0x68762u,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x68762u,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x68764u)goto pc_068764;
 if(ctx->cpu->pc==0x6876au)goto pc_06876a;
 return 1;
 }
pc_068764:
 actual=ER09_FETCH16(0x68764u);
execute_068764:{
 if(actual!=0x3a04u){OV_EVENT(1,0x68764u,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x68764u,0x3a04u,0);
 if(!result){OV_EVENT(2,0x68764u,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x68764u,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x68766u)goto pc_068766;
 return 1;
 }
pc_068766:
 actual=ER09_FETCH16(0x68766u);
execute_068766:{
 if(actual!=0xe24du){OV_EVENT(1,0x68766u,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x68766u,0xe24du,0);
 if(!result){OV_EVENT(2,0x68766u,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x68766u,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x68768u)goto pc_068768;
 return 1;
 }
pc_068768:
 actual=ER09_FETCH16(0x68768u);
execute_068768:{
 if(actual!=0xd845u){OV_EVENT(1,0x68768u,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x68768u,0xd845u,0);
 if(!result){OV_EVENT(2,0x68768u,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x68768u,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x6876au)goto pc_06876a;
 return 1;
 }
pc_06876a:
 actual=ER09_FETCH16(0x6876au);
execute_06876a:{
 if(actual!=0xd444u){OV_EVENT(1,0x6876au,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x6876au,0xd444u,0);
 if(!result){OV_EVENT(2,0x6876au,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x6876au,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x6876cu)goto pc_06876c;
 return 1;
 }
pc_06876c:
 actual=ER09_FETCH16(0x6876cu);
execute_06876c:{
 if(actual!=0x30c2u){OV_EVENT(1,0x6876cu,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x6876cu,0x30c2u,0);
 if(!result){OV_EVENT(2,0x6876cu,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x6876cu,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x6876eu)goto pc_06876e;
 return 1;
 }
pc_06876e:
 actual=ER09_FETCH16(0x6876eu);
execute_06876e:{
 if(actual!=0x9041u){OV_EVENT(1,0x6876eu,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x6876eu,0x9041u,0);
 if(!result){OV_EVENT(2,0x6876eu,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x6876eu,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x68770u)goto pc_068770;
 return 1;
 }
pc_068770:
 actual=ER09_FETCH16(0x68770u);
execute_068770:{
 if(actual!=0x30c0u){OV_EVENT(1,0x68770u,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x68770u,0x30c0u,0);
 if(!result){OV_EVENT(2,0x68770u,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x68770u,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x68772u)goto pc_068772;
 return 1;
 }
pc_068772:
 actual=ER09_FETCH16(0x68772u);
execute_068772:{
 if(actual!=0x3203u){OV_EVENT(1,0x68772u,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x68772u,0x3203u,0);
 if(!result){OV_EVENT(2,0x68772u,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x68772u,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x68774u)goto pc_068774;
 return 1;
 }
pc_068774:
 actual=ER09_FETCH16(0x68774u);
execute_068774:{
 if(actual!=0x4a2eu){OV_EVENT(1,0x68774u,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x68774u,0x4a2eu,0);
 if(!result){OV_EVENT(2,0x68774u,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x68774u,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x68778u)goto pc_068778;
 return 1;
 }
pc_068778:
 actual=ER09_FETCH16(0x68778u);
execute_068778:{
 if(actual!=0x6614u){OV_EVENT(1,0x68778u,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x68778u,0x6614u,0);
 if(!result){OV_EVENT(2,0x68778u,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x68778u,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x6877au)goto pc_06877a;
 return 1;
 }
pc_06877a:
 actual=ER09_FETCH16(0x6877au);
execute_06877a:{
 if(actual!=0x0c2bu){OV_EVENT(1,0x6877au,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x6877au,0x0c2bu,0);
 if(!result){OV_EVENT(2,0x6877au,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x6877au,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 return 1;
 }
}

__attribute__((noinline,noclone,section(".text.erov_region_6b820")))
static int erov_region_6b820(const Er13OverlayContext *ctx,u32 initial_opcode,unsigned *pending)
{
 unsigned progressed=0,actual;
 actual=initial_opcode;
 goto execute_06b82e;
pc_06b82e:
 actual=ER09_FETCH16(0x6b82eu);
execute_06b82e:{
 if(actual!=0x536du){OV_EVENT(1,0x6b82eu,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x6b82eu,0x536du,0);
 if(!result){OV_EVENT(2,0x6b82eu,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x6b82eu,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x6b832u)goto pc_06b832;
 return 1;
 }
pc_06b832:
 actual=ER09_FETCH16(0x6b832u);
execute_06b832:{
 if(actual!=0x266du){OV_EVENT(1,0x6b832u,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x6b832u,0x266du,0);
 if(!result){OV_EVENT(2,0x6b832u,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x6b832u,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x6b836u)goto pc_06b836;
 return 1;
 }
pc_06b836:
 actual=ER09_FETCH16(0x6b836u);
execute_06b836:{
 if(actual!=0x0c6du){OV_EVENT(1,0x6b836u,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x6b836u,0x0c6du,0);
 if(!result){OV_EVENT(2,0x6b836u,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x6b836u,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x6b83cu)goto pc_06b83c;
 return 1;
 }
pc_06b83c:
 actual=ER09_FETCH16(0x6b83cu);
execute_06b83c:{
 if(actual!=0x660au){OV_EVENT(1,0x6b83cu,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x6b83cu,0x660au,0);
 if(!result){OV_EVENT(2,0x6b83cu,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x6b83cu,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x6b848u)goto pc_06b848;
 return 1;
 }
pc_06b848:
 actual=ER09_FETCH16(0x6b848u);
execute_06b848:{
 if(actual!=0x1b7cu){OV_EVENT(1,0x6b848u,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x6b848u,0x1b7cu,0);
 if(!result){OV_EVENT(2,0x6b848u,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x6b848u,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x6b84eu)goto pc_06b84e;
 return 1;
 }
pc_06b84e:
 actual=ER09_FETCH16(0x6b84eu);
execute_06b84e:{
 if(actual!=0x177cu){OV_EVENT(1,0x6b84eu,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x6b84eu,0x177cu,0);
 if(!result){OV_EVENT(2,0x6b84eu,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x6b84eu,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x6b854u)goto pc_06b854;
 return 1;
 }
pc_06b854:
 actual=ER09_FETCH16(0x6b854u);
execute_06b854:{
 if(actual!=0x26bcu){OV_EVENT(1,0x6b854u,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x6b854u,0x26bcu,0);
 if(!result){OV_EVENT(2,0x6b854u,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x6b854u,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x6b85au)goto pc_06b85a;
 return 1;
 }
pc_06b85a:
 actual=ER09_FETCH16(0x6b85au);
execute_06b85a:{
 if(actual!=0x4a6du){OV_EVENT(1,0x6b85au,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x6b85au,0x4a6du,0);
 if(!result){OV_EVENT(2,0x6b85au,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x6b85au,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x6b85eu)goto pc_06b85e;
 return 1;
 }
pc_06b85e:
 actual=ER09_FETCH16(0x6b85eu);
execute_06b85e:{
 if(actual!=0x6612u){OV_EVENT(1,0x6b85eu,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x6b85eu,0x6612u,0);
 if(!result){OV_EVENT(2,0x6b85eu,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x6b85eu,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x6b860u)goto pc_06b860;
 if(ctx->cpu->pc==0x6b872u)goto pc_06b872;
 return 1;
 }
pc_06b860:
 actual=ER09_FETCH16(0x6b860u);
execute_06b860:{
 if(actual!=0x2b47u){OV_EVENT(1,0x6b860u,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x6b860u,0x2b47u,0);
 if(!result){OV_EVENT(2,0x6b860u,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x6b860u,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x6b864u)goto pc_06b864;
 return 1;
 }
pc_06b864:
 actual=ER09_FETCH16(0x6b864u);
execute_06b864:{
 if(actual!=0x1b47u){OV_EVENT(1,0x6b864u,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x6b864u,0x1b47u,0);
 if(!result){OV_EVENT(2,0x6b864u,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x6b864u,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x6b868u)goto pc_06b868;
 return 1;
 }
pc_06b868:
 actual=ER09_FETCH16(0x6b868u);
execute_06b868:{
 if(actual!=0x2747u){OV_EVENT(1,0x6b868u,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x6b868u,0x2747u,0);
 if(!result){OV_EVENT(2,0x6b868u,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x6b868u,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x6b86cu)goto pc_06b86c;
 return 1;
 }
pc_06b86c:
 actual=ER09_FETCH16(0x6b86cu);
execute_06b86c:{
 if(actual!=0x1747u){OV_EVENT(1,0x6b86cu,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x6b86cu,0x1747u,0);
 if(!result){OV_EVENT(2,0x6b86cu,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x6b86cu,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 return 1;
 }
pc_06b872:
 actual=ER09_FETCH16(0x6b872u);
execute_06b872:{
 if(actual!=0x4a2du){OV_EVENT(1,0x6b872u,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x6b872u,0x4a2du,0);
 if(!result){OV_EVENT(2,0x6b872u,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x6b872u,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x6b876u)goto pc_06b876;
 return 1;
 }
pc_06b876:
 actual=ER09_FETCH16(0x6b876u);
execute_06b876:{
 if(actual!=0x6706u){OV_EVENT(1,0x6b876u,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x6b876u,0x6706u,0);
 if(!result){OV_EVENT(2,0x6b876u,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x6b876u,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x6b87eu)goto pc_06b87e;
 return 1;
 }
pc_06b87e:
 actual=ER09_FETCH16(0x6b87eu);
execute_06b87e:{
 if(actual!=0x4aadu){OV_EVENT(1,0x6b87eu,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x6b87eu,0x4aadu,0);
 if(!result){OV_EVENT(2,0x6b87eu,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x6b87eu,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x6b882u)goto pc_06b882;
 return 1;
 }
pc_06b882:
 actual=ER09_FETCH16(0x6b882u);
execute_06b882:{
 if(actual!=0x6722u){OV_EVENT(1,0x6b882u,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x6b882u,0x6722u,0);
 if(!result){OV_EVENT(2,0x6b882u,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x6b882u,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x6b884u)goto pc_06b884;
 return 1;
 }
pc_06b884:
 actual=ER09_FETCH16(0x6b884u);
execute_06b884:{
 if(actual!=0x286du){OV_EVENT(1,0x6b884u,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x6b884u,0x286du,0);
 if(!result){OV_EVENT(2,0x6b884u,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x6b884u,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x6b888u)goto pc_06b888;
 return 1;
 }
pc_06b888:
 actual=ER09_FETCH16(0x6b888u);
execute_06b888:{
 if(actual!=0x396du){OV_EVENT(1,0x6b888u,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x6b888u,0x396du,0);
 if(!result){OV_EVENT(2,0x6b888u,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x6b888u,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 if(ctx->cpu->pc==0x6b88eu)goto pc_06b88e;
 return 1;
 }
pc_06b88e:
 actual=ER09_FETCH16(0x6b88eu);
execute_06b88e:{
 if(actual!=0x396du){OV_EVENT(1,0x6b88eu,actual,0);if(!progressed)return 0;*pending=actual;return 2;}
 int result=ov_er09_instruction(ctx,0x6b88eu,0x396du,0);
 if(!result){OV_EVENT(2,0x6b88eu,actual,0);return progressed?ER11_PREFIX_REJECT:0;}
 progressed=1;OV_EVENT(3,0x6b88eu,actual,result);
 if(result==ER11_PREFIX_REJECT)return ER11_PREFIX_REJECT;
 if(ctx->cpu->cycles_remaining<=0)return 1;
 return 1;
 }
}

__attribute__((used,section(".text.erov_entry")))
int erov_entry(u32 pc,const Er13OverlayContext *ctx,u32 initial_opcode,unsigned *pending)
{
 if(pc==0x68716u)return erov_region_68710(ctx,initial_opcode,pending);
 if(pc==0x6b82eu)return erov_region_6b820(ctx,initial_opcode,pending);
 return 0;
}
