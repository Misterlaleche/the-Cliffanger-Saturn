/* Diagnostic-only wrapper: include the unchanged production renderer.
   The getter observes its committed View; terminal hold never returns to the
   SDK frame loop. VBlank/SCSP/SMPC interrupts remain enabled while holding. */
#include "/tmp/cliffhanger-r05/work/Edward_Randy_R04_7_Fases_Fuentes/project/render.c"

unsigned er567_bench_displayed_tick(void)
{
 return *(volatile unsigned int *)&displayed_tick;
}

__attribute__((noreturn,noinline,noclone,optimize("Os")))
void er567_bench_freeze(void)
{
 for(;;)__asm__ volatile("nop");
}
