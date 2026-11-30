#!/usr/bin/env python3
"""Generate a pinned flat bitmap of every original translated selector head."""
import difflib,hashlib,json
from pathlib import Path
from audit_selectors import audit,LIMIT,TRANSLATED_SHA,MEMBERSHIP_SHA

def sha(data):return hashlib.sha256(data).hexdigest()
def generate(source_root):
 proof,heads,witness=audit(source_root)
 table=bytearray(LIMIT//16)
 for pc in heads:table[pc>>4]|=1<<((pc>>1)&7)
 rows=[' '+','.join(f'0x{value:02x}' for value in table[i:i+32])+',' for i in range(0,len(table),32)]
 source='''/* Exact legacy selector membership, generated from frozen R06.
 * R06 commit: 9d0293255f759e2ef538429827c405714d16f093
 * translated.inc SHA256: '''+TRANSLATED_SHA+'''
 * Every reachable page selector and RAM/generic fallback is proved by
 * audit_selectors.py. 2141 real even entry PCs; no approximate buckets.
 * As in the original filter, bit zero is ignored. Callers route instruction
 * PCs; odd-PC rejection remains owned by the CPU/translator contracts.
 * The eight masks avoid variable shifts on SH-2.
 */
#ifndef ER09_LEGACY_MEMBERSHIP_INCLUDED
#define ER09_LEGACY_MEMBERSHIP_INCLUDED
static const unsigned char er_legacy_masks[8]={1,2,4,8,16,32,64,128};
static const unsigned char er_legacy_buckets_exact['''+str(len(table))+''']={
'''+ '\n'.join(rows)+'''
};
static inline int er_legacy_candidate(unsigned pc)
{
 if(pc>=0x68400u)return 0;
 return er_legacy_buckets_exact[pc>>4]&er_legacy_masks[(pc>>1)&7u];
}
#endif
'''
 original=(Path(source_root)/'project/logic/legacy_membership.inc').read_text()
 manifest={'format':'r06-exact-legacy-flat-generation-v1','base_commit':proof['base_commit'],
  'original_translated_sha256':TRANSLATED_SHA,'original_membership_sha256':MEMBERSHIP_SHA,
  'real_even_entry_heads':len(heads),'old_bitmap_bytes':3336,'bitmap_bytes':len(table),'mask_bytes':8,
  'data_delta_bytes':len(table)-3336,'logical_max_pc_exclusive':LIMIT,
  'proof_schema':proof['format'],'exact_even_pc_membership':True,
  'odd_pc_policy':'Bit zero ignored, matching the original filter; exactness proof concerns even instruction PCs.',
  'unresolved_conservative_pages':proof['unresolved_conservative_pages']}
 artifacts={'er_exact_legacy_membership.inc':source.encode(),
  'selector_proof.json':(json.dumps(proof,indent=2)+'\n').encode(),
  'original_selector_witness.inc':witness.encode(),
  'real_even_heads.tsv':('pc_hex\tpc_decimal\n'+''.join(f'{pc:06x}\t{pc}\n' for pc in sorted(heads))).encode(),
  'membership.diff':''.join(difflib.unified_diff(original.splitlines(True),source.splitlines(True),fromfile='R06/project/logic/legacy_membership.inc',tofile='exact/er_exact_legacy_membership.inc')).encode()}
 manifest['outputs']={name:{'bytes':len(data),'sha256':sha(data)} for name,data in artifacts.items()}
 artifacts['generation.json']=(json.dumps(manifest,indent=2)+'\n').encode()
 return artifacts
