# R06 complete actor: independent review

**Result: PASS for the reviewed actor semantics and integration identity.** No unresolved blocking finding remains in the final source snapshot. The malformed-ABI defect discovered during review is fixed and covered through the real public entry. This conclusion does not substitute for the normal production, complete regression, route-comparison, or native performance gates being run by the parent task.

Reviewed on 2026-11-29. Project root: `/tmp/cliffhanger-r05/work/Edward_Randy_R04_7_Fases_Fuentes`. Review evidence: `/tmp/cliffhanger-r06/actor_review`. Implementation/handoff evidence: `/tmp/cliffhanger-r06/actor_full`.

## Final source and integration identity

The reviewed snapshot is `actor_review/abi_final_snapshot`, with all 16 source/test hashes in `abi_final_snapshot_sha256.json`. All 10 portable actor handoff files now match the integrated ROOT files. The eight explicitly preserved old interfaces and oracle files also match their handoff hashes. The complete actor source, metadata, and public entry used by the final SH-2 size receipt match this reviewed snapshot.

| Integrated source | SHA-256 |
| --- | --- |
| `phase567/cpu/er567_actor_full.inc` | `fe902f64d96eb5649979f20af7e2713a44f8bf75cba84889bcf8b3a8dcb77b8f` |
| `phase567/cpu/er567_actor_full_data.inc` | `f470cf8b12ac13994bc135dedb67414ac7f4de9ab92eccadaf9ba3b7a5b2928f` |
| `phase567/cpu/er567_overlay.c` | `f3dd16c2df9a1ed526dad3a21effc44480736a6f9bc28e233f2f2487e7d42185` |
| `phase567/cpu/er567_board.c` | `712728fd82f29de2f8ea1abdbd2f9347b787ee13f4dbcbb28b649a3048bca753` |

Evidence: `integrated_actor_pins.json`, `abi_final_snapshot_sha256.json`, and `abi_final_static_receipt.json` in the review directory. The actor candidate contains the old collision implementation; the parent correctly integrated only the ten portable files onto the compact collision baseline. This review does not recommend replacing ROOT with the whole actor candidate tree.

## Resolved ABI finding

The implementation author found that the initial complete actor kernel loaded A5 through `ctx->cpu` before calling `er567_ready`. A malformed ABI context with null CPU/Board pointers therefore crashed instead of declining. The author recorded that public-entry failure in `actor_full/abi_red/result.json` with return code -11.

Moving the A5 load after readiness was necessary but insufficient. Independent inspection identified that the new public actor branch then called `er567_frozen_overlay` on the decline. Its older `er34_selected` reads the CPU before its PC switch. The kernel-only attempt therefore still crashed, recorded in `actor_full/green03/result.json` with return code -11. This is a pre-existing assumption of the frozen fallback, made relevant to the expanded public actor route; the original frozen core was not edited.

The final change rejects a mismatching ABI version or non-exact context size inside the new public actor range before either executor can run. The kernel also performs readiness before the A5 load. Valid-context declines retain the frozen fallback. Pending calls and unrelated PC routes retain their existing dispatch.

Verification covers the actual `erov_entry`, not only the static kernel:

- The author's final test includes malformed-version and malformed-size calls with both pointers null, then passes its complete 66,824-case differential in `actor_full/green04/result.json`.
- The independent final probe passes 693 malformed-context calls: all 77 admitted heads, three invalid metadata patterns, and CPU-null, Board-null, or both-null variants. It checks a zero return, no CPU/Board mutation, and no guest data accesses.
- `abi_final_delta.json` records the precise kernel, public-entry, and regression changes. No unrelated semantic change appears in this final delta.

The previously passing `green02` and earlier independent probes predate this fix and are retained as historical evidence. The final approval is tied to `green04`, the final snapshot, and the final independent probe.

## Original instruction and state contract

The original ROM and decoded control flow were checked independently before implementation review. The routine occupies `[0x62B56, 0x62C68)`: 274 bytes and 77 real instruction heads. All heads, including the three not observed by the earlier profiler, are represented. The 137-byte tag table admits exactly those 77 boundaries; every extension word has a zero tag. The immutable original ROM hash and pinned table ranges match the contract fixture.

The decoded control flow is acyclic until RTS returns to `0xC4EE`. Its static whole-entry path bounds are 49–75 instructions and 614–910 original CPU cycles. These are contract bounds, not measured native performance. The candidate permits an original instruction to overshoot a positive remaining budget, then stops at its exact boundary. It declines without effects if nothing has retired; after partial progress, it returns the exact committed prefix and leaves the next unsupported instruction for the original interpreter.

The unchanged `er567_ready` and direct `er567_selected` bodies were compared against the accepted R05 backup. Readiness still enforces the four accepted phase/order pairs, matching even PC, positive budget, 68000 model, interrupt/trace conditions, and the existing callback/fault guards. The old `er567_actor_prefix.inc` is byte-identical. The board gateway's only actor change is the range extension from `0x26` to `0x110` bytes after `0x62B56`.

The complete actor adds its own canonical A5 span and A6 checks, plus a conservative `operand_program_space` decline. Its public range is handled before the old selected-prefix route, so a declined full actor cannot accidentally execute a shorter prefix at one of the three old heads. Current A0 and D0.W determine indexed addresses. Signed indexes, odd addresses, full-width span limits, and noncanonical addresses are checked before the guarded operand has effects.

### Auxiliary state, flags, and callbacks

The review compared the implementation against the unchanged original `m68k.c`, `ops_move.c`, `ops_control.c`, arithmetic/logic code, and accepted overlay helpers. The differential compares serialized architectural CPU state, 17 additional auxiliary fields, full captured Board/device/dirty/raster state, and ordered guest data accesses. Decline assertions also compare the raw CPU and Board snapshots. The host's private inactive `jmp_buf` storage and the deliberate oracle instrumentation callback are not architectural equality claims.

Successful memory-destination MOVEs clear `fault_bus_word_valid` only at `0x62B56`, `0x62B78`, `0x62B98`, `0x62BAA`, and `0x62C4E`. Memory-source MOVEs to registers preserve that latch. The raw `fault_bus_word` is preserved. Tests seed the latch independently rather than assuming zero.

The implementation maintains `fault_pc` and its validity at each retired original boundary. Resolved memory effective addresses, including LEA, update the raw field; instructions that invalidate it preserve the raw value. In particular, RTS leaves the raw value intact and clears validity. Tests seed raw fault values and `exception_depth`, and use distinct SSP/USP values so a wrong shadow-stack update is observable.

The final shared byte/word/long flag tails were inspected after the size reduction. ADD, SUB, NEG, and LSL clear and recompute X; CMP preserves X. Carry and overflow expressions match the original-width operations. Fixed LSL counts use the correct outgoing carry bits and costs. Logical/MOVE flags clear V/C while preserving X. MOVE.B into D0 preserves all upper 24 bits; the directed test uses `D0 = 0x1234ABCD`.

The readiness restrictions preserve the existing assumptions about observable callbacks. Tests exercise rejection of wait-bus, function-code, instruction-hook, PC-change, and pending/fault states. The actor does not claim to emulate unsupported callback contexts.

### RAM aliasing and return guard

The implementation keeps each RAM read after all preceding original writes. Directed cases cover A5/A6 overlap and actor stores aliasing the later X index, Y-world value, target gate, or boost byte. An animation value of `0x0080` makes the first increment change the later boost test, detecting a stale prefetched value.

The long indexed read at `0x62C4E` reads both source words before writing either destination word. Tests include source equal to destination and two-byte overlap in either direction. Current A0/D0 is exercised at ROM/RAM boundaries with positive and negative signed indexes.

A7 can alias actor fields modified earlier in the same route. The RTS guard reads the current stack after those writes, rejects unsupported targets without an extra guest bus read, and performs the two actual pop reads exactly once only when the full canonical target equals `0xC4EE`. It advances A7 alone and preserves SSP/USP shadows. Independent coverage also rejects `0x0100C4EE`, preventing accidental 24-bit normalization of the guard.

Coherent whole-routine cases use equal velocity/decay values of 1, `0x8000`, and `0xFFFF`, with nonzero `D7 = 0xA5A58001`. They exercise the reachable zero-velocity branches and both D7.W and D7.L stores, which the original default variants did not cover.

## Final ROM-fetch lifetime and size

The final kernel fetches each opcode/extension word through a fresh `er567_col_raw2(ctx, address)` call. No instruction-page pointer is retained across an indexed ROM data read. Inspection of the actual ROM-page helpers and cache ownership confirms that a data-page fetch may evict a code page, so this scalar-fetch approach avoids a stale pointer. The 274-byte duplicate instruction table was removed; only the 137-byte boundary/handler tags remain.

The final `size07` ELF was independently read and passed through the unchanged strict packer's inspection/package functions in memory. No SH-2 build or package file was produced by this review. The recomputed package matches every recorded manifest field, all build inputs, and the recorded ELF hash.

| Final combined overlay measure | Bytes |
| --- | ---: |
| Linked image and memory | 24,268 |
| Packaged file / required block | 24,496 |
| Fixed block limit | 24,576 |
| Remaining margin | 80 |

Package SHA-256: `c941847c99624e6b12bcf348cdf26deb12ae6e424e2bd90d22b29cee02e204f2`. There are 41 relocations. The recorded package is an ELF-only size inspection; the parent owns the final normal packaged build. The ABI public guard adds 28 bytes compared with the pre-fix 24,468-byte version. The narrow 80-byte margin makes the final production packer gate material.

## Test evidence and its limits

| Evidence | Result | Performed by |
| --- | --- | --- |
| Final full public-entry oracle (`green04`) | 66,824 cases; 66,295 matched; 529 safe declines; 25 guards; 77 heads; 1,373,299 original steps; 2,871 complete returns | Implementation author; logs and harness independently reviewed |
| Final independent differential probe | 1,626 cases; 1,388 matched; 238 safe declines; 1,389 original steps | Independent reviewer |
| Final independent malformed-ABI probe | 693 calls across all 77 heads | Independent reviewer |
| Explicit partial-progress assertions | Both passed at `0x62BB4` and `0x62C4E` with exact debt/state/access count | Independent reviewer |
| Old direct prefix differential | 1,364 cases; 3 literal original-core pins preserved | Implementation author; source and logs independently reviewed |
| Expanded gateway | 17 entry cases; outside boundaries, uninstalled executor, fallback precedence, and pending calls preserved | Implementation author; source and logs independently reviewed |
| Original R04 gateway | PASS, unchanged test | Implementation author; receipt independently reviewed |
| Original scroll fusion | 45,811 matches; 15 declines; 25 guards, plus directed/callback coverage | Implementation author; logs independently reviewed |

The independent probe additionally varies all four phase/order pairs and four upper-SR patterns, tests masked interrupts, zero/negative/INT_MIN budgets, both fault-bus-valid values at every head, and unsupported full-actor states at the three old prefix heads. These checks supplement the author's budget boundaries, all 32 CCR states, non-head entry rejection, aliases, indexed spans, and full-return assertion.

The reviewer ran no full suite, native emulator session, replay benchmark, or SH-2 build. New execution was confined to a focused host probe built from the copied snapshot. No original core, ROOT source, implementer file, or earlier evidence was modified by this review. Native A/B equality and performance are not inferred from host instruction equivalence.

## Complete R04 identity audit

After integration, the independent audit read every file listed in ROOT's unchanged `FILES_R04_SHA256.json`, whose SHA-256 is `0a43addbc58f7d01a99fd936db3f28377cae108af03a65ab194bbf633e420f16`.

All **17,564 files** were read, totaling **1,552,417,668 bytes**. **17,560 files are identical to R04**. Exactly four expected files differ: `phase567/cpu/er567_board.c`, `er567_collision.inc`, `er567_overlay.c`, and `er567_scroll.inc`. Their observed hashes match the expected integrated R06 source hashes. There are no missing files, read errors, unexpected changes, or files changed during the audit. The manifest itself stayed unchanged and matches the accepted R05 audit's manifest hash.

Receipt: `/tmp/cliffhanger-r06/r06_identity_audit.json`. Reproducible read-only audit script: `/tmp/cliffhanger-r06/actor_review/audit_r06_identity.py`. New R05/R06 files outside the original R04 manifest are accounted for by the separate handoff/pin checks; they are not counted as modifications of original R04 files.

## Review disposition

The final actor source preserves the reviewed original instruction behavior within its admitted context and declines conservatively outside it. The auxiliary-state, aliasing, internal-entry, budget, return-guard, and ABI findings raised during review are resolved in the pinned final source or its directed regression coverage. This report supersedes the provisional status notes in `contract_review.json`.

The parent can continue its already authorized integration acceptance gates using the pinned final source and the validated R05 controls. The remaining production memory/package gate, complete module results, native route equality, and measured performance decide release acceptance.
