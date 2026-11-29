# R06 memory and actor dispatch audit

## Recommendation

Keep the existing 24,576-byte overlay allocation and fixed resident layout. Replace the small actor prefix with shared, chained actor work rather than append a second actor executor. The available package budget above the accepted two-kernel image is **1,164 bytes**, including code, literals, alignment and relocation records. If that is insufficient, an independently measured collision-table compaction can reclaim space without moving code or changing any admission gate.

This audit is read-only. No ROOT source, build, test or native run was changed or executed. The numbers below come from retained R05 maps, ELFs, compiler assembly and profile evidence. Machine-readable arithmetic and input hashes are in `findings.json`; the resident wrapper assembly and linked entry/prologue words are preserved alongside it.

## 1. Exact space constraints

| Item | Bytes / address | Implication |
|---|---:|---|
| R05 actor overlay file / required block | 23,972 | 604 bytes below the unchanged 24,576-byte gate |
| Initialized overlay image / memory | 23,808 | No overlay BSS |
| Executable image | 20,380 | The remaining image is read-only data plus alignment |
| Header + 25 relocation records | 64 + 100 | File size, not just linked image size, is limiting |
| Two-kernel image before actor prefix | 23,412 | A replacement has 1,164 total package bytes above this control |
| Actor prefix addition | 552 text + 8 relocation = 560 | All text growth is in `er567_selected` |
| Resident program end | `0x060E3F90` | 112 bytes before fixed engine work start `0x060E4000` |
| Engine work end | `0x060F39A8` | Aligned auxiliary start `0x060F39B0` |
| Auxiliary span below stack | 33,360 | Existing 27,300-byte snapshot leaves 6,060 by admission accounting |
| F7 diagnostic program gap | 2,368 | This is not the production gap and must not be used as a production allowance |

The loader always requests `jo_malloc(24576)` and the allocator adds an 8-byte header: **24,584 actual reserved bytes**. The manifest's 23,980-byte “required plus header” is the package's minimum cost, not this loader's actual request. Making the package smaller releases code capacity inside that block; it does not release heap storage while the reservation stays fixed. The 6,060 auxiliary bytes and 112-byte middle gap are separate constraints, not extra overlay allowance. The middle gap is below the allocator's 4,096-byte minimum zone admission.

Evidence: `bench/r05_actor_production/{memory_admission.json,game.map,resources/S2CPU.manifest.json}`, `bench/r05_fusion_f7/resources/S2CPU.manifest.json`, `project/logic/{overlay_assets.inc,overlay_loader.inc}`, `sdk/jo_engine/{core.c,malloc.c}`, `build_late_perf.py`.

### Overlay allocation by symbol

| Component | Bytes |
|---|---:|
| New `erov_entry` wrapper | 68 |
| Frozen entry and dispatcher | 56 + 1,132 |
| `er567_col_raw2`, `er567_r4` | 88 + 96 |
| Monolithic `er567_selected` | 7,472 |
| Frozen `68710` and `6B820` regions | 6,232 + 4,860 |
| SH2 shift support | 188 + 188 |
| ABI words | 104 |
| Collision handler table | 1,107 |
| Collision original-word table | 2,214 |

Frozen sections and shift support are not safe space to reclaim merely because their size is large. Keep their established behavior and linkage intact.

## 2. Actual actor dispatch overhead

The successful current route is `er_fast` → overlay `erov_entry` → `er567_selected` → inlined actor prefix. The resident wrapper is **104 bytes**, versus 88 before actor routing. On an actor hit it executes **33 SH2 instructions**, including branch delay slots, excluding the callee. Overlay `erov_entry` adds **22 instructions** on its null-pending success route, also excluding the callee. These are instruction counts, not clock-cycle or time measurements.

`er567_selected` begins by saving r8 through r14 and PR (32 bytes), then reserves 72 local bytes. Thus even the small actor prefix inherits a **104-byte frame** from the inlined collision, map and scroll executors. The three nested frames consume 132 bytes before any helper call. The linked prologue at `0x010005A0–0x010005C2` and the preserved compiler assembly establish this directly.

The actor path traverses four range checks and actor exact-head selection, then the complete ABI/phase/CPU readiness checks, then another range selection before its address and budget checks. Its call to the shared 96-byte `er567_r4` also tests ROM versus RAM despite the actor span already being canonical Work RAM. This is a concrete candidate for a RAM-specific helper after admission; it must retain the existing ordered high/low data events.

The prefix always returns after X at `62B6E` or Y at `62B8E`. A positive budget then returns through the outer wrappers and re-enters the resident frozen dispatcher/generic batch. That generic batch does not stop on the new actor heads; consequently Y at `62B7C` is often consumed generically after an X prefix hit. Adding only further public heads will not capture all their executions.

In the existing pre-prefix F7 coverage, the X/Y sequences each executed 4,470 times, but public entries were only 148 at `62B5C` and 68 at `62B7C`. A wider executor should enter at the real function head and continue internally across admitted actor blocks while the guest budget remains positive. Publish exact state and fall back at the first unhandled or inadmissible instruction; preserve original instruction overshoot rules. Do not return a successful short block solely to make the outer dispatcher enter the next actor block.

Evidence: retained production `tmp/ccF5EkDA.ltrans1.ltrans.s`; production overlay ELF; `phase567/cpu/{er567_board.c,er567_overlay.c,er567_actor_prefix.inc,er567_scroll.inc}`; `project/logic/fast_cpu.inc`; `native_profile/profile02/{actor_groups_review.md,host_groups/coverage.tsv}`.

## 3. The broader range can use the same gateway boundary

A static evaluation of the actual legacy bitmap finds **zero candidate bits in all 137 even word slots from `62B56` through `62C66`**. This entire range is disjoint from the phase-2, raster and phase-3/4 selectors. It is therefore a good candidate to widen the existing actor range check, with the portable gateway test extended to every slot and both outside boundaries. The widened interval is `pc - 0x62B56 <= 0x110`; final resident size still needs its own production link gate.

The actual actor kernel should admit only original heads and any deliberately defined whole-group heads; range membership alone is insufficient. The current native/host trace has 74 executed instruction PCs, 70 public entry PCs and no instruction outside `62B56–62C66` in this category. A dense jump table for all 137 slots would itself cost 274 bytes at 16-bit entries or 548 at 32-bit entries, so prefer shared X/Y logic, branch fallthrough and a small number of grouped resumption heads where coverage supports them.

The best structural experiment after chaining is to make selection/readiness a thin dispatcher and outline the larger kernels, avoiding the monolithic 104-byte actor frame. It is not a proven saving: additional calls, literal pools and relocation records can offset reduced spills. Merely marking the actor helper `noinline` while leaving all other kernels in `er567_selected` does not by itself remove that parent frame.

## 4. Collision tables provide a concrete space-recovery candidate

The exact 2,214-byte collision word array equals pinned `PROGRAM.BIN[0x518:0xDBE]`. Its 1,107 words contain **144 distinct values**. The 1,107 `(handler, word)` pairs also contain **144 distinct pairs**. The existing handler table has 693 admitted slots and 414 zero/declined slots, using handler IDs 1–37.

| Representation | Raw array bytes | Raw saving |
|---|---:|---:|
| Existing word and handler tables | 3,321 | — |
| Preserve handler table; byte indexes + 144-word dictionary | 2,502 | 819 |
| Joint byte indexes + 144 words + 144 handler bytes | 1,539 | **1,782** |
| Joint byte indexes + 144 packed 32-bit records | 1,683 | 1,638 |

These are exact array arithmetic, not compiled package savings. The joint representation uses one slot index for both instruction admission and original opcode, and the same word dictionary for extension words. Generate it from the pinned ROM and independent original boundary fixture; round-trip every one of the 1,107 slots against both unchanged old tables. A repeated opcode in an extension slot must retain its zero admission—key by `(handler,word)`, not word alone, even though the current corpus happens to have identical distinct counts.

This changes table lookup cost. The three-array version adds a dependent lookup; the packed-record variant trades 144 bytes for a combined word/handler load but still needs extension decoding. Keep this as its own compact-only A/B, retaining the accepted actor prefix, before combining it with a broader actor kernel. No speedup is inferred from smaller data or cache footprint.

The 1,782-byte raw saving plus the existing replacement budget is 2,946 bytes before any accessor/dispatch code growth, relocation and alignment changes. The final package gate remains authoritative.

## 5. Validation needed for any implementation

1. Preserve all current ABI, phase, CPU, exception, callback, interrupt, address and budget guards. Keep original data access order and fault metadata.
2. For table compaction, preserve old generated arrays as independent fixtures; prove every slot's handler and word, include wrong-table/ROM/boundary negative cases, and run the complete original collision CPU/bus differential oracle.
3. For a wider actor kernel, use the original interpreter as oracle across partial budgets and branch cases, not a copied formula. Test the entire widened gateway interval and fallback/pending protocols.
4. Link the actual normal production executable as well as the overlay. Check `max(file_bytes, 64 + memory_bytes) <= 24576`, relocation validity, all resident/allocator gates and frozen input identities.
5. Use full-state route comparisons, then compact-only and actor native A/B with identical fixed inputs. The profile's 10.9329 diagnostic ms/job describes the whole old actor category, not a proposed saving.

No estimated FPS or unmeasured performance benefit is claimed.
