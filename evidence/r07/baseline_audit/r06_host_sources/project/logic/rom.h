#ifndef ER_ROM_H
#define ER_ROM_H
/* Page pointers for the immutable original program. Hot pages stay resident.
   Every cold page also has its backing store in work RAM, including during music. */
extern const unsigned char *er_pages[512];
const unsigned char *er_unpack_page(unsigned page);
static inline const unsigned char *er_rom_pointer(unsigned a)
{
    unsigned page=a>>11;
    const unsigned char *ptr=er_pages[page];
    if(!ptr)ptr=er_unpack_page(page);
    return ptr+(a&2047);
}
static inline unsigned short er_rom16(unsigned a)
{
    return *(const unsigned short *)er_rom_pointer(a&0xffffe);
}
#endif
