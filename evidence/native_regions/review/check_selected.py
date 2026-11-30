#!/usr/bin/env python3
"""Portable static identity check for the selected V3 + V1-hook composition."""
import argparse,hashlib,json,re
from pathlib import Path
HERE=Path(__file__).resolve().parent
EXPECTED={
 'er_local_fast.inc':'28eb8d8972d288370e2e34a9a394a1696c2919dfeb618a58442f33cb68139ba4',
 'er_native_objects.inc':'79b6f2e3c352906a31982d231413d5c5574b825a4dcd7f2a2d1e9d230889a852',
}
ELF_SHA='d972341f4ef4d3424b1bd94248e4c5aa0fdd98d27fb181a54e905ecbeedd86e9'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
p=argparse.ArgumentParser()
p.add_argument('--source',type=Path,help='Optional complete product source tree; otherwise verify packaged selected snapshots.')
p.add_argument('--elf',type=Path,help='Optional real selected F7 ELF, excluded from this text-only evidence package.')
p.add_argument('--output',type=Path,help='Optional receipt output; omitted means read-only verification.')
a=p.parse_args()
selected=HERE/'selected';source=a.source/'phase567/cpu' if a.source else selected
for name,wanted in EXPECTED.items():assert sha(source/name)==wanted
assert not (source/'er_native_object_heads.inc').exists()
fast=(source/'er_local_fast.inc').read_text()
assert 'er_native_objects_entry' not in fast
assert 'if(pc-0x60510u<0x882u && er_scale_resident_enabled() &&\n     er_native_objects(pc))goto retired;' in fast
includes='''#if (defined(ER_SATURN) || defined(ER13_OVERLAY_HOST_TEST)) && defined(ER_SCALE_RESIDENT_KERNELS) && !defined(ER567_DISABLE_CPU)
#define ER_HAVE_NATIVE_OBJECTS 1
#include "er_native_objects.inc"
#endif
'''
assert fast.count(includes)==1
restored=fast.replace(includes,'',1)
restored,n=re.subn(r'^#ifdef ER_HAVE_NATIVE_OBJECTS\n.*?^#endif\n','',restored,flags=re.M|re.S)
assert n==2 and restored==(selected/'control_er_local_fast.inc').read_text()
start=fast.index('static __attribute__((always_inline)) inline int er09_instruction(')
end=fast.index('\n}\n',start)+3
decoder_sha=hashlib.sha256(fast[start:end].encode()).hexdigest()
assert decoder_sha=='72c2c28092728e049f242e4afbcdf1065b048fa723cbb7eeaf9d1f42cf3b4ca1'
assert (source/'er_scale_overlay_context.inc').read_bytes()==(selected/'control_er_scale_overlay_context.inc').read_bytes()
table=(source/'er_exact_legacy_membership.inc').read_text()
values=[int(x,16) for x in re.findall(r'0x([0-9a-f]+)',table.split('er_legacy_buckets_exact[26688]={',1)[1].split('}',1)[0])]
assert len(values)==26688 and not any(values[0x60510//16:(0x60d92-1)//16+1])
build=json.loads((selected/'build_f7_receipt.json').read_text())
for name,wanted in EXPECTED.items():assert build['compiled_source_identity']['phase567/cpu/'+name]==wanted
assert 'phase567/cpu/er_native_object_heads.inc' not in build['compiled_source_identity']
assert build['artifacts']['game.elf']['sha256']==ELF_SHA
if a.elf:assert sha(a.elf)==ELF_SHA
f7=json.loads((selected/'f7_selection/objects_actor_words_v3_f7_comparison.json').read_text())
assert f7['passed'] and f7['exact_final_cpu_board_inputs_match'] and f7['same_diagnostic_sources'] and f7['same_runtime_and_bios'] and f7['same_native_observer_and_configuration']
summary=json.loads((selected/'f7_selection/objects_actor_words_v3_f7_benchmark_summary.json').read_text())
assert ELF_SHA in [v for k,v in summary['input_sha256'].items() if k.endswith('/game.elf')]
report={
 'format':'selected-native-objects-independent-review-v1',
 'selection':'V3 actor_words kernel with the original V1 range hook; no external head selector.',
 'expected_sources':EXPECTED,'sources_checked':str(source),
 'selected_source_and_kernel_match':True,'head_selector_absent':True,
 'strip_only_native_hook_recovers_whole_control_fast_source':True,
 'original_decoder_sha256':decoder_sha,
 'private_publication_and_revocation_source_unchanged':True,
 'no_legacy_bucket_inside_native_interval':True,
 'selected_build_source_identity_matches':True,
 'selected_build_receipt_sha256':sha(selected/'build_f7_receipt.json'),
 'selected_f7_elf_sha256':ELF_SHA,'real_elf_checked_this_run':bool(a.elf),
 'selected_f7_comparison_passed':True,
 'kernel_representation_receipt':'v3_representation_receipt.json',
 'kernel_assembly_receipt':'sh2_v3/receipt.json',
 'pending_not_assumed_complete':['F5/F6 and ordinary selected builds and their gates','Final 193-test selected-source suite and final contracts'],
 'scope':'No new fuzz or emulator run. Static identity/composition checked; copied prior F7 native receipts reviewed. This receipt does not certify pending gates.',
}
if a.output:a.output.write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps(report,indent=2))
