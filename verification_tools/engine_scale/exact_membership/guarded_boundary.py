"""The selected, previously tested guarded R06 boundary replacement."""
SOURCE_PINS = {'project/logic/fast_cpu.inc': 'ab418ab892402c73ddccc90231efb0981e5da1e5bd8634c3340a0fd43e82ef1c', 'project/logic/board.c': 'f86468822b7035cb5c4dc1475b0819a7f745b49332f3b536ea78e770183ff466', 'phase567/cpu/er567_board.c': '712728fd82f29de2f8ea1abdbd2f9347b787ee13f4dbcbb28b649a3048bca753'}

ORIGINAL_BOUNDARY = '  /* This admitted instruction set changes only CCR, registers and Work RAM.\n   * Device writes, SR writes and exceptions all leave this loop first.\n   * Give both established translators first refusal at every possible entry.\n   * Conservative false positives merely end a batch; they skip no work. */\n  if(cpu.cycles_remaining<=0||(pc&1u)||pc>0xffff6u||\n     er_legacy_candidate(pc)||\n     ((pc>=0x68ff2u&&pc<0x69370u)&&\n      (pc<0x6904eu||(pc>=0x69298u&&pc<0x692c8u)||\n       (pc>=0x692d4u&&pc<0x69304u)||pc>=0x69310u))||\n     (pc>=0xb920u&&pc<0xb94eu)||\n     (pc==0x4d66u&&cpu.ppc==0x4d70u)||(pc==0xb1c4u&&cpu.ppc==0xb1ccu))break;\n'

GUARDED_BOUNDARY = '  /* Preserve every original execution boundary. Exact legacy bits keep\n   * translated first refusal; a nonzero byte is proved equivalent to the\n   * old conservative 16-byte bucket. At its false positives, preserve the\n   * fault latch update but continue without public dispatcher re-entry.\n   * This admitted set changes only CCR, registers and ordinary Work RAM. */\n  if(cpu.cycles_remaining<=0||(pc&1u)||pc>0xffff6u)break;\n  unsigned legacy=pc<0x68400u?er_legacy_buckets_exact[pc>>4]:0;\n  if((legacy&er_legacy_masks[(pc>>1)&7u])||\n     ((pc>=0x68ff2u&&pc<0x69370u)&&\n      (pc<0x6904eu||(pc>=0x69298u&&pc<0x692c8u)||\n       (pc>=0x692d4u&&pc<0x69304u)||pc>=0x69310u))||\n     (pc>=0xb920u&&pc<0xb94eu)||\n     (pc==0x4d66u&&cpu.ppc==0x4d70u)||(pc==0xb1c4u&&cpu.ppc==0xb1ccu))break;\n  if(legacy){\n   /* The final collision bucket also belongs to the earlier public R06\n    * overlay door. Preserve its literal first refusal on all seven PCs. */\n   if(pc-0xdb0u<=0xcu)break;\n   er09_sync_fault(cpu.ppc,cpu.ir);\n  }\n'

def patch_fast(original):
 assert original.count(ORIGINAL_BOUNDARY)==1
 candidate=original.replace(ORIGINAL_BOUNDARY,GUARDED_BOUNDARY,1)
 assert candidate.count(GUARDED_BOUNDARY)==1
 assert candidate.replace(GUARDED_BOUNDARY,ORIGINAL_BOUNDARY,1)==original
 return candidate
