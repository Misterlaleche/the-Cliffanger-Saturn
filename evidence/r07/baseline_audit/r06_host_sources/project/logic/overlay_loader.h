#ifndef ER13_OVERLAY_LOADER_H
#define ER13_OVERLAY_LOADER_H

/* No Jo/game dependencies. All package integers and patched words are big endian. */
typedef unsigned char ErOvU8;
typedef unsigned int ErOvU32;
typedef char ErOvU32MustBe32Bits[sizeof(ErOvU32) == 4 ? 1 : -1];

#define EROV_HEADER_BYTES 64u
#define EROV_MAX_BLOCK_BYTES 24576u
#define EROV_FORMAT_VERSION 1u
#define EROV_FLAG_SH2_BIG_ENDIAN 1u

enum ErOvStatus {
    EROV_OK = 0,
    EROV_ARGUMENT = 1,
    EROV_HEADER = 2,
    EROV_BOUNDS = 3,
    EROV_ABI = 4,
    EROV_CRC = 5,
    EROV_RELOCATION = 6
};

typedef struct {
    ErOvU32 entry_address;
    ErOvU32 image_offset;
    ErOvU32 image_bytes;
    ErOvU32 memory_bytes;
    ErOvU32 required_block_bytes;
    ErOvU32 relocation_count;
} ErOvLoaded;

/*
 * block contains exactly file_bytes package bytes, with capacity bytes allocated.
 * image_base is the 32-bit runtime address of block + EROV_HEADER_BYTES.
 * The separate value permits the exact loader to be tested at synthetic bases on
 * a 64-bit host. On Saturn pass (ErOvU32)((ErOvU8 *)block + EROV_HEADER_BYTES).
 * Both addresses must be 4-byte aligned. All validation finishes before block is
 * mutated. On success, relocation is in place and the trailing BSS/padding is
 * zeroed; that may consume the now-unused relocation list. Do not load it twice.
 * Cache maintenance, publication and allocation/free belong to the caller.
 */
int er13_overlay_load(void *block, ErOvU32 capacity, ErOvU32 file_bytes,
                     ErOvU32 image_base, ErOvU32 expected_abi_version,
                     ErOvU32 expected_context_bytes, ErOvLoaded *loaded);

#endif
