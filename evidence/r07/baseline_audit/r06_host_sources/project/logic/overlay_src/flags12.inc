#define MAKE_FLAGS(n,type,sign) \
static __attribute__((always_inline)) inline unsigned fnz##n(unsigned sr,unsigned z){return (sr&~15u)|(!(type)z?4:0)|((z&sign)?8:0);} \
static __attribute__((always_inline)) inline unsigned fadd##n(unsigned sr,unsigned y,unsigned x,unsigned z){unsigned c=(type)z<(type)y;return (fnz##n(sr,z)&~16u)|(c*17)|((~(y^x)&(y^z)&sign)?2:0);} \
static __attribute__((always_inline)) inline unsigned fcmp##n(unsigned sr,unsigned y,unsigned x,unsigned z){return fnz##n(sr,z)|((type)y<(type)x)|(((y^x)&(y^z)&sign)?2:0);} \
static __attribute__((always_inline)) inline unsigned fsub##n(unsigned sr,unsigned y,unsigned x,unsigned z){unsigned f=fcmp##n(sr,y,x,z);return (f&~16u)|((f&1)<<4);}
MAKE_FLAGS(1,u8,128u)
MAKE_FLAGS(2,u16,32768u)
MAKE_FLAGS(4,u32,0x80000000u)
