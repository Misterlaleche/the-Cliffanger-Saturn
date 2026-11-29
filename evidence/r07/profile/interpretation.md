# Fresh accepted-R06 F7 profile: findings and limits

> **Command-format qualification:** accepted R06 used literal `-ffspeed 10`; this diagnostic used `-ffspeed 10.0`, produced by explicitly passing `--fast-forward 10` through the float CLI parser. These option values are numerically equal, but the command tokens are not literally identical. The diagnostic state/decoder and export-linkage checks passed; **no original strict-comparator PASS or literal environment identity is claimed**. See `environment_qualification.json` and `environment_qualification.md`. This run remains diagnostic evidence and makes no production speedup claim.

**Native qualification and decoding passed.** The current R06 overlay is `c941847c99624e6b12bcf348cdf26deb12ae6e424e2bd90d22b29cee02e204f2` (24,496 bytes). This profile uses the original `76201_active` checkpoint, 40 warmup jobs and 600 measured jobs, with actual Mednafen cache mode Full. All numbers below come from this new capture.

The final ERB is byte-identical to accepted R06 (`be6248477192e33e35d86ad3f0f943360a26ea9cc4dfe862718dac715731173e`). CPU, Board, input and sound receipts match; joined and displayed terminal tick is 76841; omitted states and invalid whole-logic clocks are zero. The separate linkage receipt verifies the exporter’s ELF, capture and ERB hashes against actual files for both runs.

## Current ranking

The full-actor window and the 60510..60FFF group are almost tied at the top. The adjacent 62C68..62FFF category received no calls during this interval, so it does not contribute to the full-actor window’s measured total. These are inclusive batches classified by their initial PC.

| Entry-PC category | Calls/job | Declines/job | Inner ms/job | Share of measured inner time | Share of instrumented whole logic |
|---|---:|---:|---:|---:|---:|
| actor_full_window_62b56_62c67 | 15.418 | 0.000 | 4.621875 | 9.753% | 7.599% |
| actor_60510_60fff | 7.773 | 0.267 | 4.609851 | 9.727% | 7.580% |
| scroll_long | 20.975 | 0.000 | 4.426845 | 9.341% | 7.279% |
| graphics_b000_bfff | 50.862 | 19.000 | 4.330691 | 9.138% | 7.121% |
| graphics_9000_9fff | 59.000 | 7.000 | 3.782800 | 7.982% | 6.220% |
| geometry_2000_2fff | 5.798 | 0.000 | 3.405496 | 7.186% | 5.599% |
| sprite_c000_cfff | 79.745 | 0.000 | 2.987855 | 6.305% | 4.913% |
| scroll_map_other_5d000_5ffff | 2.548 | 0.000 | 2.335549 | 4.928% | 3.840% |
| actors_57000_58fff | 6.082 | 1.107 | 2.157514 | 4.553% | 3.547% |
| graphics_a000_afff | 32.998 | 1.965 | 1.844565 | 3.892% | 3.033% |

The full-actor window received 9,251 calls and zero outward dispatcher declines. This means the unchanged inner dispatcher returned nonzero for those calls; the observer does not distinguish successful full-actor handling from another accepted inner path. Its maximum observed per-call residue was 0.595367 ms.

The two leading actor categories sum to 9.231726 ms/job. This supports continued targeted measurement of the actor path. The broad 60510..60FFF category warrants finer attribution before assuming that one particular routine or operation owns its entire subtotal. The data do not estimate the savings of a word-table change or a selector split.

## What the totals establish

| Quantity | Measured value |
|---|---:|
| Dispatcher calls | 304,213 (507.021667/job) |
| Dispatcher declines | 34,414 (57.356667/job; 11.312% of calls) |
| Sum of measured inner intervals | 47.391619 ms/job |
| Instrumented whole logic | 60.818333 ms/job |
| Unassigned instrumented time | 13.426715 ms/job |
| Accepted uninstrumented R06 whole logic | 53.703333 ms/job |

The closing remainder is **60.818333 − 47.391619 = 13.426715 ms/job**, or 22.077% of instrumented logic. It contains the generic step after each observed decline, generic paths that bypass `er_fast` because of IRQ/stopped state, Board and core-loop work, and observer overhead. Generic helpers executed inside an accepted batch are already included in that batch’s category. Therefore this remainder is not an exclusive generic-core measurement.

The instrumented whole-logic average exceeds accepted uninstrumented R06 by 7.115000 ms/job (13.249%). This is observed perturbation, not a calibrated pure-observer cost. Category shares must stay attached to the instrumented run; performance decisions require a separate uninstrumented fixed-input comparison with exact state equality.

## Uncertainty and scope

- Entry-PC inclusive batches, not exclusive routine or instruction attribution.
- A range covering the 77 actor heads does not identify the successful execution path. Zero dispatcher declines is not proof that all calls used the new overlay.
- Unassigned instrumented time includes following generic steps, IRQ/stopped paths, Board/core-loop work and observer overhead; it is not a generic-core subtotal.
- Instrumentation changes cache warmth, contention and execution overhead. Diagnostic shares cannot be transferred to the uninstrumented baseline, and the observed 7.115 ms/job increase is not a calibrated pure-observer cost.
- Each inner call uses a 16-bit FRT residue. Maximal observed residue below 78.036 ms cannot independently rule out complete wraps.
- This is one qualified Full-cache Mednafen trace and one interval of F7; no confidence interval, other-phase ranking or physical-Saturn claim is available.
- Old R05 profile timings and count totals are not used in this interpretation.

The largest observed inner residue was 4.011586 ms, in the C000..CFFF sprite category. FRT is /32 with the established 39018/32768 µs conversion and a 78.036 ms full period. The whole-logic invalid-clock check passed; the inner-residue limitation remains distinct.

## Identity and integration boundary

After decoding and native export qualification, `native_linkage_check.json` verified all 17,594 ROOT files against the frozen inventory, confirmed the accepted R06 compiled-source identity, and rechecked all prepared diagnostic inputs and accepted baseline receipts. The parent was notified of that PASS before intentionally integrating the next candidate. Subsequent candidate ROOT changes do not alter this frozen R06 evidence; this report does not recheck the now-integrated candidate tree.

## Evidence

- `profile_result.json`: all 28 category counters and native acceptance checks.
- `profile_report.md`: complete descending category table and measurement limitations.
- `native_linkage_check.json`: exact exporter-to-ELF/capture/ERB links and final pre-integration ROOT identity check.
- `interpretation.json`: machine-readable ranking and derived totals for this report.
- `source_identity.json`, `source_snapshot/phase567/cpu/`: independent current-R06 source pins and CPU copies.
- `static_verification.json`, `build_handoff.json`, `build01/rebuild_receipt.json`: resident footprint, typed ABI and original full-builder gates.
- `build01/generated_media_reclaimed.json`: parent’s later verified cleanup receipt for completed BIN/ISO media; retained ELF, RAW, overlay, source/build and native observations remain the evidence.
