# R07 final independent evidence review

## Decision

**PASS — the exact integrated A+B source is supported for adoption as the R07 source checkpoint. No unresolved correctness, provenance, package, or comparison blocker was found.**

The decision accepts an explicit bounded performance tradeoff: F7 improves by 2.1898% in newly presented states per emulated second versus accepted R06, F6 improves by 0.0652%, and F5 regresses by 0.0610%. The overlay occupies 24,216 bytes, 280 fewer than R06, leaving 360 bytes under the unchanged 24,576-byte gate. The small F5 regression is retained as measured; this review does not dismiss it as noise or claim all phases improve.

This approval is for the source checkpoint and accurately scoped evidence. It does not approve a playable release or main merge, assert physical Saturn performance, or claim the 53–55 newly presented states/s objective has been reached. No review gate was relaxed.

## Qualified native results

Every row measures the original fixed window of 600 newly presented states after 40 warmup jobs. The original strict comparator was independently reapplied to the retained artifacts, with the same diagnostic source hashes, original board inputs, observer sources, backend, Mednafen runtime, BIOS, Full-cache configuration, and literal normalized command tokens. Final ERB bytes match accepted R06 and R04 exactly in every window.

| Window | R06 mean logic, ms/job | R07 mean logic, ms/job | R06 presented states/s | R07 presented states/s | Presentation change vs R06 | Presentation change vs R04 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| F5 | 44.763333 | 44.783333 | 21.914324 | 21.900954 | **−0.061013%** | +4.820012% |
| F6 | 41.776667 | 41.751667 | 23.400041 | 23.415305 | +0.065232% | +1.043705% |
| F7 | 53.703333 | 52.525000 | 18.314114 | 18.715153 | **+2.189781%** | +15.484880% |

F5 costs an additional 0.020 ms/job in this window. F6 saves 0.025 ms/job; F7 saves 1.178333 ms/job. These are separate observed windows, not a weighted or whole-phase performance estimate. Concurrent logic/master/worker stage timings are not additive.

The qualified split-only F7 retry improves presented throughput by 0.051046% versus R06. Combined A+B improves by 2.137643% versus that split-only retry. These measurements support retaining the pinned instruction table in the fitting combined form; the selector split alone primarily creates capacity. The actor-table-only package remains inadmissible, as the original packer rejects it for exceeding the reservation.

The first split run used `-ffspeed 10.0` while the accepted command uses `-ffspeed 10`; the original strict comparator still rejects that attempt. Its files remain historical evidence. The qualifying retry uses the original default `10`. The instrumented R06 profile has the same disclosed lexical mismatch and remains diagnostic evidence only; no original strict-comparator PASS or production gain is claimed for that profile. Its inclusive entry-PC batches helped choose the actor work, but do not measure exclusive instruction costs or predict the uninstrumented savings.

## Source and correctness evidence

The final integrated six files are byte-identical to the reviewed candidate: two modified CPU files and four additions for the generated words, generator, probe, and tests. The exact original instruction kernel remains unchanged apart from its table include, explanatory comment, and `ACT_EXT` lookup. The earlier review's direct/public routing proof, all 77 head/extension bounds, immutable World-v3 pin, and live indexed operand-read checks continue to apply.

This review independently rehashed the complete 17,598-file integrated tree, totaling 1,556,423,384 bytes, against the retained source manifest. The comparison with the R06 snapshot confirms 17,592 unchanged files, exactly the two reviewed modifications, exactly four additions, and zero removals. In particular, the original interpreter, renderer, audio, resources, SDK inputs, oracles, fixtures, and gates remain unchanged.

The retained complete suite records **197 tests across 43 isolated modules, with zero failures, errors, skips, expected failures, or unexpected successes**. The reviewer rehashed all 43 logs, checked their counts and terminal `OK` results, and rehashed the 153 distinct protected test/source inputs. The suite was not rerun during this evidence review.

The retained route comparison records **46,770 full joined host states across six routes with zero differing states or components**, against the exact previously built and pinned original R04 control. All six complete-stream hashes also match accepted R06. The reviewer checked the actual control/candidate binaries, unchanged comparison driver and control receipt, 54 compiled-source pins, 43 retained evidence files, per-route reports, bounds, and stream hashes. The full streams were compared in RAM by the original run and retained as hashes/receipts; this review does not claim to have replayed them. The inherited R05 wording in the unchanged per-route driver is explicitly qualified by the R07 identity receipts.

## Actual build, memory, and execution linkage

The normal production build and all three diagnostic builds reference the exact integrated CPU source and package SHA-256:

`f36f3efce777ed76b09232146983038b49b1ab71c474d92c401fd023423b27e6`

The reviewer reapplied the unchanged original packer to the actual retained overlay ELF and reproduced the 24,216-byte package exactly. ABI3, the 48-byte context, entry offset zero, all 41 relocations, and the original reservation remain intact. The normal production ELF, raw image, map, and 104 compiled-source identities were rehashed.

The normal resident ELF symbols independently confirm program end `0x060e3f90`, engine work start `0x060e4000`, and engine work end `0x060f39a8`. The original memory admission passes: the middle gap is 112 bytes, and the recorded remaining space after the planned allocations is **0 middle / 6,060 auxiliary bytes**. The 112-byte middle gap must not be presented as additional unallocated headroom. The normal build is a link/admission result; the native executions use the separately initialized diagnostics.

For **each of F5, F6, and F7**, the reviewer decoded the actual retained final native capture with its exact ELF and independently established:

- The resident code marker matches the actual ELF.
- Overlay status is 5; allocated capacity is 24,576 bytes; loaded file and required block are 24,216 bytes.
- The installed executor equals the package's relocated entry.
- The **entire 23,988-byte relocated overlay image** in native memory matches the reviewed package after applying all 41 original relocations, including code and data.
- Re-exporting the actual CPU/Board/device memory produces the retained final ERB bytes exactly.
- Raw benchmark status is committed, flags are zero, there are 600 measured jobs and 600 newly presented states, and final joined/displayed ticks coincide.
- Raw FRT/VBlank counters reproduce the reported logic means and presented-state rates; invalid timing, timer wraps, omitted states, and cache drops are zero.

The loaded block is at `0x060892b0` for F5/F7 and `0x060892f0` for F6; entry is each block plus 64 bytes. These distinct actual placements were handled by relocation verification rather than assuming a fixed address.

The only removed build artifacts are the named completed internal diagnostic BIN/ISO files listed in their reclamation receipts. The final ELF, map/raw image, overlay, diagnostic inputs, hashes, original command records, captures, ERB exports, and comparisons remain available. This review does not claim the reclaimed disc images are still present.

## Remaining limits and recommendations

1. **Adopt the exact reviewed A+B source as the R07 checkpoint**, and retain the F5 regression alongside the F6/F7 results and the increase from 80 to 360 overlay bytes of margin.
2. Describe results as qualified bounded Mednafen Full-cache measurements. There is no physical Saturn test, full-phase performance coverage, repeated-run confidence interval, or new release-continuity evidence here. The 53–55 presented-states/s goal remains unmet.
3. Preserve the rejected first split attempt and the profile's environment qualification as historical evidence. Use only the qualified retry and final comparisons for production performance claims.
4. Keep the original memory, ABI, fixture, oracle, and comparator gates unchanged. B alone still fails the original size gate; the adopted unit is A+B.

The source checkpoint's eventual Git publication and any separate evidence-archive delivery are root-owned follow-up operations and are not asserted complete by this review. No new hardware or testing requirement is introduced as a condition of this scoped checkpoint approval.

## Audit artifacts and method

Machine-readable decision: `final_review.json`.

Detailed evidence: `final_audit.json`; reproducible read-only audit helper: `final_audit.py`; original code review: `review.md` and `independent_checks.json`.

The final audit completed with all three native phases present and every audit assertion satisfied. It performed source/artifact hashing, original packer/comparator calls over retained data, ELF symbol inspection, and native snapshot decoding. It ran no test suite, compiler, full build, emulator, or production mutation. Writes were limited to `/tmp/cliffhanger-r07/review/final*`.
