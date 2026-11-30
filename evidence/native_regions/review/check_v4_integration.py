#!/usr/bin/env python3
"""Read-only independent V4 membership, integration and build-identity check."""
from pathlib import Path
import hashlib,json,re,shutil,subprocess
ROOT=Path('/workspace/scratch/8193d2d3004a')
HERE=Path(__file__).resolve().parent
SOURCE=ROOT/'source/phase567/cpu'
CONTROL=Path('/workspace/scratch/5ff592c17efa/performance_recovery/work/phase567/cpu')
BUILD=Path('/tmp/cliffanger_region_8193/builds/objects_v4_f7')
EXPECTED={
 'er_native_objects.inc':'79b6f2e3c352906a31982d231413d5c5574b825a4dcd7f2a2d1e9d230889a852',
 'er_native_object_heads.inc':'2d5c7567279c03d6845d74c40f63df420860c7e3063eb9ea03ec8e2c5bd97776',
 'er_local_fast.inc':'951d8a544fa0c704bbd10e53cc8c6784d8afafd796b279028450b95d30526e9c',
}
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
for name,wanted in EXPECTED.items():assert sha(SOURCE/name)==wanted
headers=(SOURCE/'er_native_object_heads.inc').read_text()
kernel=(SOURCE/'er_native_objects.inc').read_text()
body=headers.split('er_native_object_head_bits[137]={',1)[1].split('};',1)[0]
bits=[int(n,16) for n in re.findall(r'0x([0-9a-f]+)',body)]
assert len(bits)==137
heads=set(int(n,16) for n in re.findall(r'case (0x[0-9a-f]+)u:',kernel))
frozen_heads=set(int(n,16) for n in re.findall(r'0x([0-9a-f]+)',(HERE/'heads.h').read_text()))
assert heads==frozen_heads and len(heads)==78
bitmap_heads={0x60510+i*16+j*2 for i,v in enumerate(bits) for j in range(8) if v&(1<<j)}
assert bitmap_heads==heads
assert max((p-0x60510)>>4 for p in range(0x60510,0x60d92,2))==136
assert not(bits[-1]&0xfe)

fast=(SOURCE/'er_local_fast.inc').read_text()
new_include='''#if (defined(ER_SATURN) || defined(ER13_OVERLAY_HOST_TEST)) && defined(ER_SCALE_RESIDENT_KERNELS) && !defined(ER567_DISABLE_CPU)
#define ER_HAVE_NATIVE_OBJECTS 1
#include "er_native_objects.inc"
#include "er_native_object_heads.inc"
#endif
'''
assert fast.count(new_include)==1
restored=fast.replace(new_include,'',1)
restored,n=re.subn(r'^#ifdef ER_HAVE_NATIVE_OBJECTS\n.*?^#endif\n','',restored,flags=re.M|re.S)
assert n==2
assert restored==(CONTROL/'er_local_fast.inc').read_text()
start=fast.index('static __attribute__((always_inline)) inline int er09_instruction(')
end=fast.index('\n}\n',start)+3
decoder_sha=hashlib.sha256(fast[start:end].encode()).hexdigest()
assert decoder_sha=='72c2c28092728e049f242e4afbcdf1065b048fa723cbb7eeaf9d1f42cf3b4ca1'
assert (SOURCE/'er_scale_overlay_context.inc').read_bytes()==(CONTROL/'er_scale_overlay_context.inc').read_bytes()

build=json.loads((BUILD/'rebuild_receipt.json').read_text())
for name,wanted in EXPECTED.items():assert build['compiled_source_identity']['phase567/cpu/'+name]==wanted
snapshot=HERE/'v4';snapshot.mkdir(exist_ok=True)
for name in EXPECTED:shutil.copy2(SOURCE/name,snapshot/name)
shutil.copy2(ROOT/'object_native/make_object_heads.py',snapshot/'make_object_heads.py')
generated=snapshot/'generated_heads.inc'
command=['python3',str(snapshot/'make_object_heads.py'),'--kernel',str(snapshot/'er_native_objects.inc'),'--output',str(generated)]
g=subprocess.run(command,text=True,capture_output=True)
assert g.returncode==0 and generated.read_bytes()==(SOURCE/'er_native_object_heads.inc').read_bytes()
report={
 'scope':'Independent static review only; no emulator and no repeated whole-state matrix.',
 'production_sources':{str(SOURCE/name):wanted for name,wanted in EXPECTED.items()},
 'compiled_source_identity_matches':True,
 'compiled_build_receipt_sha256':sha(BUILD/'rebuild_receipt.json'),
 'elf_sha256':sha(BUILD/'game.elf'),
 'kernel_case_count':len(heads),'bitmap_bytes':len(bits),
 'bitmap_set_equals_current_and_preexisting_frozen_heads':bitmap_heads==heads==frozen_heads,
 'table_maximum_admitted_index':136,'last_byte_padding_zero':True,
 'strip_only_new_hook_and_includes_recovers_full_control_fast_source':True,
 'original_decoder_sha256':decoder_sha,
 'private_publication_source_identical_to_control':True,
 'generator_reproduction_matches':True,'generator_command':command,
 'memory_admission':build['memory_admission'],
 'review_result':'No semantic or identity blocker found. Native performance remains a separate gate.',
}
(HERE/'v4_integration_receipt.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps(report,indent=2))
