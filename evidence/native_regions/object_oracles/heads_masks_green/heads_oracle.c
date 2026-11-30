/* This literal list is the independently recorded group interface, not output
 * from the bitmap generator. It is deliberately evaluated as a switch. */
#include <limits.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

#define OBJECT_HEADS(X) \
 X(0x60510) X(0x60520) X(0x60524) X(0x6052c) X(0x60530) X(0x60532) \
 X(0x60544) X(0x6055a) X(0x60576) X(0x60586) X(0x6058a) X(0x60596) \
 X(0x605ac) X(0x605c0) X(0x605c6) X(0x605d8) X(0x605e0) X(0x605e6) \
 X(0x605ee) X(0x60602) X(0x60606) X(0x6083c) X(0x60844) X(0x6084e) \
 X(0x60854) X(0x6086a) X(0x6087e) X(0x60886) X(0x6089c) X(0x608a6) \
 X(0x608ae) X(0x608b0) X(0x608b8) X(0x608c2) X(0x608ca) X(0x608cc) \
 X(0x608d4) X(0x608de) X(0x608e6) X(0x608e8) X(0x608f0) X(0x608fa) \
 X(0x60908) X(0x6090a) X(0x6092c) X(0x6093e) X(0x60968) X(0x6098c) \
 X(0x6099a) X(0x6099c) X(0x609a6) X(0x60a3a) X(0x60a64) X(0x60a8c) \
 X(0x60aa0) X(0x60aaa) X(0x60b30) X(0x60b64) X(0x60b6e) X(0x60b80) \
 X(0x60b86) X(0x60ba8) X(0x60bc6) X(0x60bd4) X(0x60bec) X(0x60bfc) \
 X(0x60c04) X(0x60c1c) X(0x60cbe) X(0x60ce8) X(0x60d06) X(0x60d28) \
 X(0x60d2e) X(0x60d62) X(0x60d74) X(0x60d76) X(0x60d86) X(0x60d90)
#define AS_VALUE(pc) pc,
static const unsigned independent_heads[]={OBJECT_HEADS(AS_VALUE)};
#undef AS_VALUE
_Static_assert(UINT_MAX==UINT32_MAX,"the target PC type is unsigned 32-bit");
_Static_assert(sizeof independent_heads/sizeof *independent_heads==78,"78 independent heads");

static unsigned checked_byte(unsigned);
#define ER_NATIVE_OBJECT_HEAD_BYTE(index) checked_byte(index)
#include "er_native_object_heads.inc"
_Static_assert(sizeof er_native_object_head_bits==137,"the exact table is 137 bytes");

static unsigned long long cases,accepts,reads;
static unsigned checked_byte(unsigned index)
{
 if(index>=sizeof er_native_object_head_bits){
  fprintf(stderr,"unsafe table index %u\n",index);exit(3);
 }
 reads++;return er_native_object_head_bits[index];
}
static int independent_entry(unsigned pc)
{
 switch(pc){
#define AS_CASE(head) case head:
 OBJECT_HEADS(AS_CASE)
#undef AS_CASE
  return 1;
 default:return 0;
 }
}
static int check(unsigned pc)
{
 unsigned long long before=reads;
 int expected=independent_entry(pc),got=er_native_objects_entry(pc);
 if(got!=expected){
  fprintf(stderr,"membership mismatch pc=%08x got=%d expected=%d\n",pc,got,expected);return 0;
 }
 /* Independent inequalities avoid reusing the unsigned-subtraction guard. */
 unsigned expected_reads=!(pc&1u)&&pc>=0x60510u&&pc<0x60d92u;
 if(reads-before!=expected_reads){
  fprintf(stderr,"table-access guard mismatch pc=%08x reads=%llu expected=%u\n",pc,reads-before,expected_reads);return 0;
 }
 cases++;accepts+=got!=0;return 1;
}
int main(void)
{
 /* Behavior, rather than compilation, must make an always-false stub RED. */
 if(!check(0x60510u)||!check(0x6090au)||!check(0x60d90u))return 1;
 for(unsigned pc=0;pc<=0x1fffffu;pc++)if(!check(pc))return 1;
 const unsigned edges[]={0,1,0x6050e,0x6050f,0x60510,0x60511,0x60d90,0x60d91,
  0x60d92,0x60d93,0x60d9e,0x60d9f,0x60da0,0x7fffffff,0x80000000,
  0x80060510,0x8006090a,0x80060d90,0xfff60510,0xfffffffe,0xffffffff};
 for(unsigned i=0;i<sizeof edges/sizeof *edges;i++)if(!check(edges[i]))return 1;
 /* All high-byte aliases of every admitted PC, plus their odd neighbors. */
 for(unsigned high=1;high<=255;high++)for(unsigned i=0;i<78;i++){
  unsigned pc=(high<<24)|independent_heads[i];
  if(!check(pc)||!check(pc+1))return 1;
 }
 /* Range fringes across all high 16-bit values also stress subtraction wrap. */
 for(unsigned high=0;high<=65535;high++){
  unsigned a=high<<16;
  if(!check(a|0x050f)||!check(a|0x0510)||!check(a|0x0d90)||!check(a|0x0d92))return 1;
 }
 printf("{\"cases\":%llu,\"accepts\":%llu,\"safe_table_reads\":%llu,\"table_bytes\":%zu,\"reference_heads\":78}\n",cases,accepts,reads,sizeof er_native_object_head_bits);
 return 0;
}
