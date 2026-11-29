/* Included after load_exact. The prior worker is joined by every caller of
 * assets_enter_phase/release_phase. No allocation or disc read runs in logic. */
#include "overlay_api.h"
#include "overlay_loader.inc"

typedef struct {
 void *storage;
 unsigned capacity,file_bytes;
 ErOvLoaded loaded;
 unsigned status;
} Er13OverlayResident;
/* Load/release diagnostics only: no counter in the instruction path. */
volatile Er13OverlayResident er13_overlay_resident;

static void er13_release_phase_code(void)
{
 board_overlay_uninstall();
 void *old=er13_overlay_resident.storage;
 er13_overlay_resident.storage=0;
 er13_overlay_resident.status=0;
 if(old)jo_free(old);
}
static bool er13_load_phase_code(void)
{
 enum {capacity=EROV_MAX_BLOCK_BYTES};
 ErOvLoaded loaded;
 if(!rom_extra || rom_cache_slots!=ROM_BASE_PAGES+ROM_EXTRA_PAGES){
  er13_overlay_resident.status=6;return false;
 }
 void *block=jo_malloc(capacity);
 er13_overlay_resident.status=1;
 if(!block)return false;
 unsigned address=(unsigned)block;
 if((address&3u) || address<JO_WORK_RAM_HIGH ||
    address>JO_WORK_RAM_STACK_BOTTOM-capacity){
  jo_free(block);er13_overlay_resident.status=2;return false;
 }
 /* Allocate before opening: the CD sector cache must fit in the remaining
  * tail. Load directly into this block, without a second image-sized buffer. */
 jo_file file;
 if(!jo_fs_open(&file,"S2CPU.BIN")){
  jo_free(block);er13_overlay_resident.status=3;return false;
 }
 unsigned size=file.size;
 bool ok=size>=EROV_HEADER_BYTES && size<=capacity &&
  jo_fs_read_next_bytes(&file,(char *)block,size)==(int)size;
 jo_fs_close(&file);
 if(!ok){jo_free(block);er13_overlay_resident.status=4;return false;}
 int result=er13_overlay_load(block,capacity,size,address+EROV_HEADER_BYTES,
  ER13_OVERLAY_ABI_VERSION,ER13_OVERLAY_CONTEXT_BYTES,&loaded);
 if(result){
  jo_free(block);er13_overlay_resident.status=100u+(unsigned)result;return false;
 }
 er13_overlay_resident.storage=block;
 er13_overlay_resident.capacity=capacity;
 er13_overlay_resident.file_bytes=size;
 er13_overlay_resident.loaded=loaded;
 /* The worker purges before each job. Purge the master as well, including
  * the SDK's synchronous fallback path, before publishing the executable. */
 __asm__ volatile("" ::: "memory");
 jo_cpu_cache_purge();
 board_overlay_install((Er13OverlayEntry)loaded.entry_address);
 er13_overlay_resident.status=5;
 return true;
}
