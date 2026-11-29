#include "overlay_loader.h"
#include <stdint.h>

static ErOvU32 erov_be32(const ErOvU8 *p)
{
    return ((ErOvU32)p[0] << 24) | ((ErOvU32)p[1] << 16) |
           ((ErOvU32)p[2] << 8) | (ErOvU32)p[3];
}

static void erov_put_be32(ErOvU8 *p, ErOvU32 value)
{
    p[0] = (ErOvU8)(value >> 24);
    p[1] = (ErOvU8)(value >> 16);
    p[2] = (ErOvU8)(value >> 8);
    p[3] = (ErOvU8)value;
}

/* IEEE CRC-32, compatible with zlib.crc32; no table or heap allocation. */
static ErOvU32 erov_crc32(const ErOvU8 *p, ErOvU32 bytes, int blank_package_crc)
{
    ErOvU32 value = 0xffffffffu, i, bit;
    for (i = 0; i < bytes; ++i) {
        ErOvU32 byte = (blank_package_crc && i >= 44u && i < 48u) ? 0u : p[i];
        value ^= byte;
        for (bit = 0; bit < 8; ++bit)
            value = (value >> 1) ^ ((0u - (value & 1u)) & 0xedb88320u);
    }
    return value ^ 0xffffffffu;
}

int er13_overlay_load(void *block, ErOvU32 capacity, ErOvU32 file_bytes,
                     ErOvU32 image_base, ErOvU32 expected_abi_version,
                     ErOvU32 expected_context_bytes, ErOvLoaded *loaded)
{
    ErOvU8 *p = (ErOvU8 *)block;
    ErOvU32 link_base, image_bytes, memory_bytes, entry, count, reloc_offset;
    ErOvU32 exec_bytes, required, i, previous = 0;
    if (!p || !loaded || ((uintptr_t)p & 3u) || (image_base & 3u))
        return EROV_ARGUMENT;
    if (capacity > EROV_MAX_BLOCK_BYTES || file_bytes > capacity ||
        file_bytes < EROV_HEADER_BYTES)
        return EROV_BOUNDS;
    if (erov_be32(p) != 0x45523133u || erov_be32(p + 4) != EROV_FORMAT_VERSION ||
        erov_be32(p + 8) != EROV_HEADER_BYTES ||
        erov_be32(p + 12) != EROV_FLAG_SH2_BIG_ENDIAN || erov_be32(p + 60) != 0u)
        return EROV_HEADER;
    link_base = erov_be32(p + 16);
    image_bytes = erov_be32(p + 20);
    memory_bytes = erov_be32(p + 24);
    entry = erov_be32(p + 28);
    count = erov_be32(p + 32);
    reloc_offset = erov_be32(p + 36);
    exec_bytes = erov_be32(p + 56);
    if ((link_base & 3u) || !image_bytes || (image_bytes & 3u) ||
        memory_bytes < image_bytes || (memory_bytes & 3u) ||
        memory_bytes > EROV_MAX_BLOCK_BYTES - EROV_HEADER_BYTES ||
        exec_bytes > image_bytes || exec_bytes < 2u || (exec_bytes & 1u) ||
        entry > exec_bytes - 2u || (entry & 1u) ||
        count > image_bytes / 4u || reloc_offset != EROV_HEADER_BYTES + image_bytes ||
        count > (file_bytes - EROV_HEADER_BYTES) / 4u ||
        reloc_offset > file_bytes || count * 4u != file_bytes - reloc_offset ||
        memory_bytes - 1u > 0xffffffffu - link_base ||
        memory_bytes - 1u > 0xffffffffu - image_base)
        return EROV_BOUNDS;
    required = EROV_HEADER_BYTES + memory_bytes;
    if (file_bytes > required) required = file_bytes;
    if (required > capacity) return EROV_BOUNDS;
    if (erov_be32(p + 48) != expected_abi_version ||
        erov_be32(p + 52) != expected_context_bytes || !expected_context_bytes)
        return EROV_ABI;
    if (erov_crc32(p + EROV_HEADER_BYTES, file_bytes - EROV_HEADER_BYTES, 0) != erov_be32(p + 40) ||
        erov_crc32(p, file_bytes, 1) != erov_be32(p + 44))
        return EROV_CRC;
    for (i = 0; i < count; ++i) {
        ErOvU32 offset = erov_be32(p + reloc_offset + i * 4u), target;
        if ((offset & 3u) || offset > image_bytes - 4u ||
            (i && offset <= previous))
            return EROV_RELOCATION;
        target = erov_be32(p + EROV_HEADER_BYTES + offset);
        if (target < link_base || target - link_base >= memory_bytes)
            return EROV_RELOCATION;
        previous = offset;
    }
    /* No package or target validation remains after the first store. */
    for (i = 0; i < count; ++i) {
        ErOvU32 offset = erov_be32(p + reloc_offset + i * 4u);
        ErOvU8 *site = p + EROV_HEADER_BYTES + offset;
        erov_put_be32(site, image_base + (erov_be32(site) - link_base));
    }
    for (i = image_bytes; i < memory_bytes; ++i)
        p[EROV_HEADER_BYTES + i] = 0;
    loaded->entry_address = image_base + entry;
    loaded->image_offset = EROV_HEADER_BYTES;
    loaded->image_bytes = image_bytes;
    loaded->memory_bytes = memory_bytes;
    loaded->required_block_bytes = required;
    loaded->relocation_count = count;
    return EROV_OK;
}
