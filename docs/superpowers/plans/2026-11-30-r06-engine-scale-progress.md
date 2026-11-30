# Execution ledger — R06 engine scale

## Baseline and environment

- Exact R04 source archives recovered and all 17,564 manifest entries verified before the cumulative R06 overlay. Frozen `r06_base` and separate mutable `work` created.
- Git branch `perf/r06-engine-scale`, based on accepted R06 continuous-campaign validation `307d070a74173736b5c45e327d763ee58ed98537`; product reference R06 `9d0293255f759e2ef538429827c405714d16f093`.
- Original pinned GCC8.2 SDK, Mednafen1.32.1 runtime/backend, BIOS, harness, comparator and memory gates recovered and used unchanged.
- Same work ROOT for all performance A/B builds; diagnostic main/render/BENCH hashes and full runtime commands must match.

## Native observations, 600 jobs after 40 warmup

| Variant | F7 logic ms/job | New states/s | Exact state and strict comparison |
|---|---:|---:|---|
| R06 | 53.703333 | 18.314114 | Control PASS |
| Deduplicated pages | 53.563333 | 18.360953 | PASS |
| Dedup + grouped actor | 53.570000 | 18.360953 | PASS, no incremental benefit |
| Dedup + actor + bulk scroll | 53.715000 | 18.314114 | PASS, no speed improvement |
| Dedup + six-form generic tier | 54.250000 | 18.129123 | PASS, 1.02% logic regression |

F5 R06:44.763333ms /21.914324states/s. F6 R06:41.775000ms /23.400041states/s. Every F7 final ERB is `be6248477192e33e35d86ad3f0f943360a26ea9cc4dfe862718dac715731173e`.

## Correctness and capacity

- Reversible generated page dedup frees64,768bytes of resident memory with original release memory gates. Overlay is unchanged24,496bytes, SHA`c941847c99624e6b12bcf348cdf26deb12ae6e424e2bd90d22b29cee02e204f2`.
- Actor groups pass66,824 original-harness cases plus45,693 independent cases and225 direct-entry guard rejections. Existing host game profile proves19,425 groups are executed in600 F7 jobs; no native speed claim follows from these counts.
- Bulk scroll passes29,726 differential cases plus24,576 independent cases. Root suite144cases passed in isolated scroll source, but the full original project suite is193tests across four directories; final combined acceptance must execute all four.
- Generic tier passes113,952 direct cases,190,408 original-core cases, two mutations, and1,920 whole-state replay comparisons. Despite correctness, global gate regresses on SH2 and is not accepted as an optimization.
- Independent reviewer found and closed a real disabled-control integration bug: propagate ER567_DISABLE_CPU to resident cc and guard resident actor/scroll routes. Enabled/disabled behavioral reproduction now passes. The common generic interpreter retains the original meaning of this late-phase flag.

## Earlier investigation (completed, retained as history)

- Root: test cache replacement policy around unchanged board_step, preserving caller CCR and following SH7604manual8.2/8.5.5 (disable cache before policy changes). Experimental, no speed claim.
- Runtime agent: native admission counters in isolated candidate, including live CCR. Existing states prove overlay executor installed before measured jobs and both SH2 CCR=0x01.
- Assembly reviewer: reduce actual SH2 call/spill/RAM costs in actor helper. Current actor has a60byte frame,86 stack references and13 static call sites; long RAM helpers are outlined. These are observed costs, not proof of the whole bottleneck.
- Generic author: move gates into corresponding original decode branches so unrelated opcodes do not pay a global mask chain.

## Scope and authorization

- User explicitly requests aggressive engine optimization; reversible isolated implementation and diagnostic discs are authorized. No new approval pause needed.
- No original source, gameplay cadence, memory gate, native observer, comparison requirement or accepted R06 proof is loosened.
- Prior full continuous campaign proves R06 only. No new candidate is a final release, no physical Saturn run exists, and current measured gain is insufficient for the requested scale.

## Integrated native candidates

- Cache OD/ID and on-chip CPU experiments preserved state but regressed markedly; rejected. Their reproducible disc images were pruned with a SHA256 manifest while retaining ELF/raw/maps, source snapshots and measured receipts.
- Actor pointer layout:52.381667ms,18.773882states/s (+2.51046%). ROM-to-RAM scroll:52.421667ms,18.764069states/s (+2.45687%). Local generic forms:52.736667ms,18.647098states/s (+1.81818%). These independent measurements are not additive.
- Combined dedup, three helpers and raster caller screen:50.225ms,19.572335states/s (+6.870229%), strict native comparator PASS. Still below requested arcade-like speed.
- Exact membership has exhaustive selector proof, directed virtual-fault and public collision priority checks, and integrated 1,920-state host equality. Native measurement subsequently completed; see the final acceptance section below. The table-only variant was rejected despite passing fixed replays because directed raw fault latches differed.
- Canonical resident overlay binding now has direct CPU/Board/page/bus references in SH2 assembly, unchanged original ABI image, isolated enabled/disabled host proofs. Integration and native measurement subsequently completed and rejected; see below. Earlier automatic LTO-only copies were rejected for no useful specialization.


## Final checkpoint acceptance

- Selected `kernels_contract`: compact shared pages, actor pointer groups, ROM scroll page access, local generic forms, exact membership with virtual synchronization, raster caller screening, and private trusted publication of resident kernels. Two original source files changed; eight new files. The original public overlay contract is preserved.
- Superseded `kernels_exact` measured +9.2531% in F7 but failed a public-callback contract case. The corrected selected build measures +8.8284%. No superseded gain is attributed to the delivery.
- Canonical resident copies measured 49.3667 ms in F7 and also caused two original gateway link failures; no canonical copy is included.
- Final matched native results: F5 43.7400 ms /22.4208 states/s (+2.3111%); F6 41.2767 ms /23.6935 states/s (+1.2541%); F7 49.2983 ms /19.9310 states/s (+8.8284%). All three original strict comparators pass, including identical terminal ERB. Each is 600 states after 40 warmup, not a whole-phase mean.
- The first final F6 observer run stopped on ENOSPC and is explicitly excluded. Its fresh retry with the same disc, ELF and configuration completed and supplies the accepted F6 result.
- All 193 original tests across 42 modules pass. Full-state host comparison passes 11,720 enabled states (1,920 late plus 9,800 intro/early/transitions/credits) and a separate 1,920 with late kernels disabled.
- The ordinary production disc passes original memory, resource and capacity gates. Cold boot reaches title/menu and active F1 after tick 300, without savestate loading or emulated-memory writes. Program end is 36,752 bytes earlier than ordinary R06.
- Independent final review found no material correctness blockers and independently reran all seven contract builds and probes. Portable component proofs retain their original fixtures and expectations.
- No physical Saturn result and no new complete native continuous campaign are claimed. Historical campaign evidence remains attached to R06 only. The remaining speed gap is substantial: F7 needs about another 2.7 times the measured throughput to reach the historical 53–55 states/s target.
- Sources, receipts and reproduction tools are prepared on the isolated branch. Packaging and publication complete this checkpoint; they do not close the arcade-speed objective.

## Delivery

The ordinary playable disc and binary verification archive have been packaged, read back and checked against every payload hash, and saved successfully. `evidence/engine_scale/delivery_artifacts.json` identifies both ZIPs and their contents. This isolated-branch commit contains the selected code, reproduction tools and textual evidence. The speed target remains open.
