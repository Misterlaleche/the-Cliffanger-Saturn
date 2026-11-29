# Independent R07 review: selector split and pinned actor words

## Decision

**Safe to proceed to native evaluation of candidate A or the exact combined A+B candidate. No blocking correctness defect was found in the reviewed changes.** This is code-review clearance for evaluation, not a speed claim, adoption decision, playable-release approval, or permission to change the existing gates.

**Candidate B alone must not proceed to native evaluation as a production overlay:** the unchanged packer rejects it for exceeding the existing allocation budget. The measured combined package fits the unchanged 24,576-byte reservation and retains ABI3, the 48-byte context, and entry offset zero.

| Configuration | Original gate | Required block | Margin |
| --- | --- | ---: | ---: |
| Accepted R06 baseline | Pass, retained receipt | 24,496 bytes | 80 bytes |
| A: split direct selector | Pass, retained package and hashes verified | 23,948 bytes | 628 bytes |
| B: actor instruction table alone | **Rejected**; no package written | 24,764 bytes, derived from unadmitted ELF | -188 bytes |
| A+B: exact combination | Pass, retained package and hashes verified | 24,216 bytes | 360 bytes |

The B-alone size is explicitly an unadmitted format-derived number, not the size of an accepted package. The actual rejection occurs first at header plus memory: 24,588 bytes exceeds 24,576. Adding relocations would require 24,764 bytes. No gate was relaxed.

## Scope and findings

No new P0/P1/P2 correctness findings. The B-alone capacity failure is a concrete configuration restriction already enforced by the original gate; it does not invalidate the fitting A+B configuration.

The review used the accepted local extracted tree and independently frozen R06 CPU files, not an assumed Git checkout. It inspected actual A, B, and combined sources, the existing original oracle, new generator/probe/tests, ABI definitions, ROM helpers, linker/build inputs, and retained results. No source outside `/tmp/cliffhanger-r07/review` was edited. No emulator, target build, full integration suite, or web lookup was run by this reviewer.

### A — public dispatch and retained direct API

Files: `memory/split_direct/phase567/cpu/er567_overlay.c`, especially lines 30–66, versus `baseline_audit/r06_cpu_originals/er567_overlay.c`.

Only `er567_overlay.c` differs among the twelve original CPU files. The four nonactor intervals are identical. Their readiness call and collision, scroll-word, scroll-long, and map-pair routing are unchanged; the final unconditional map-pair call is safe because the earlier range screen leaves precisely that fourth interval after the first three checks fail.

The direct `er567_selected(pc, ctx)` symbol continues to admit the same three prefix PCs (`0x62b56`, `0x62b5c`, `0x62b7c`) through the same readiness and original prefix implementation. Other PCs receive the same nonactor routing or an early no-op decline. Direct prefix budgets, flags, and bus effects therefore remain governed by byte-identical code.

The original public entry already handled the whole inclusive `0x62b56..0x62c66` interval before the selector, and already returned directly to frozen fallback when fullactor declined. All three direct-prefix PCs lie in that interval. Removing the prefix branch from the later public nonactor selector cannot remove a reachable public operation. Pending calls skip both new paths exactly as before. The actor ABI check still occurs before CPU/Board access, and malformed-ABI/nonactor behavior has not been altered.

The independent predicate check covered all PCs through `0x100000` plus selected 32-bit unsigned edge values (1,048,582 values total). This supplements the code proof; it does not claim to exercise all CPU states. It confirmed identical direct support and that every removed public membership was already consumed by the earlier actor branch.

The retained SH2 map and symbol table show the separate direct `er567_selected` section discarded while `er567_selected_nonactor` and `er567_actor_full` remain. The production ABI still exports the same entry offset zero; the test-facing direct symbol remains compilable from source. The 13 retained original targeted tests have unchanged assertions and pinned inputs, with zero recorded failures/errors.

### B — immutable words, bounds, and actual operand reads

Files: `actor_words/candidate/phase567/cpu/er567_actor_full.inc`, `er567_actor_words.inc`, and the unchanged `er567_actor_full_data.inc`.

An exact normalization check confirms the existing fullactor kernel has only three changes: the added table include, replacement explanatory comment, and `ACT_EXT(n)` replacement. All guards, address calculations, handler decisions, register/RAM writes, flags, budget costs, retirement paths, and auxiliary/fault-latch updates remain byte-identical after those three edits are normalized.

The original routine's 274 bytes are the 137 generated words. The full 1 MiB program SHA-256 is `899cda0a02f78a2adca384162d868a86c0523e904f99f68b64bcdab308538ffe`; the actor body SHA-256 is `fd235707c70357bb9a68314d83df906cabcfb5959268385a5950130021eb1272`. The generated words round-trip exactly to the actual original ROM and the independently retained fixture. Literal C values avoid host/target byte-order ambiguity; the existing SH2 build remains big-endian.

The existing loop rejects an odd or out-of-range offset before indexing. The unchanged 137-entry tag table admits exactly the 77 original heads and rejects every extension word. An independent per-handler check enumerated every actual `ACT_EXT` access for all 77 heads and verified that each index stays both within its original instruction and within the 137-word table. Maximum read index is 136, the final RTS opcode. The final multiword instruction needs no access beyond the table.

Only instruction fetches change. The indexed word/long cases retain `er567_read_span`, `er567_col_r2`, and `er567_col_r4`. Those helpers still call the live ROM resolver or current page pointer and still preserve the actual data-read order. The newly added probe intentionally uses operand addresses inside the actor instruction interval (`0x62b56` and `0x62b58`); its expected live resolver calls prevent an address-based optimization from replacing those data accesses with the instruction table. A5/A6 and stack aliases remain governed by the unchanged live helpers and original oracle coverage.

The immutable World-v3 assumption is an existing integration constraint, explicitly documented in `phase567/cpu/INTEGRACION_R04.md`, and the actual program bytes match it. R06 already specializes handlers, boundaries, constants, and other instruction words to this ROM. This review does not extend compatibility to modified ROMs, arbitrary custom ROM callbacks, different revisions, or self-modifying program space. Any such support would require a different design and renewed instruction/fixture identification.

### Generator and new test integrity

Files: `actor_words/candidate/tools/phase567_perf/gen_actor_words.py`, `actor_words_probe.c`, and `tests/test_stage567_actor_words.py`.

`build_words` checks both complete length and full-program SHA before slicing, then checks the body hash. Words are decoded big-endian. The CLI renders completely before opening the output file, so invalid ROM inputs cannot truncate an existing output. The reviewer independently ran four failures—empty, truncated, a changed byte outside the actor interval, and a changed byte inside it—and verified exit status 2 plus exact preservation of a sentinel output. Repeated valid generation was deterministic and byte-identical to the stored candidate include.

The CLI uses an ordinary final file write; it does not claim transactional recovery from an I/O failure during that write. This is not a blocker for the requested invalid-ROM protection or candidate evaluation, and the root integration is separately required to use atomic replacement.

The new C probe calls the real public entry, wraps the real `rom16` resolver rather than substituting values, and asserts literal CPU state, cycle debt, opcode, flags, addresses, values, and bus counts. Case 0 demonstrates removed instruction resolution; cases 1/2 require actual word/long operand resolution inside the instruction interval. The round-trip test compiles the actual candidate include and compares its emitted bytes against the existing independent ROM fixture. The original fixtures and kernels were not rewritten to make the new tests pass.

The retained RED is meaningful: accepted R06 keeps correct state but fails the new instruction-resolution expectation with the two original opcode/extension resolver calls. The retained GREEN records all four tests passing. The retained unchanged original fullactor oracle records 66,824 cases, 66,295 matches, 529 safe declines, 25 guard cases, 77 heads, 1,373,299 original steps, and 2,871 complete returns. Those are retained run results inspected by this reviewer; they were not rerun here. The test code independently checks full state, actual bus order, all admitted heads, extension/odd-PC declines, exact interpreter-derived budget boundaries, fault auxiliaries, aliases, and literal complete return behavior.

## Verification performed by this reviewer

- Ran `python3 /tmp/cliffhanger-r07/review/independent_checks.py` successfully. Its output is `independent_checks.json`; it includes all 77 per-head bound records and exact reviewed-source hashes.
- Matched the twelve frozen CPU files against the pre-change snapshot and checked the exact A/B difference sets.
- Independently checked immutable program/body hashes, word round-trip, tag/head identity, actual extension bounds, routing predicates, and generator failure preservation/determinism.
- Rehashed every before/after pinned input referenced by A's six retained original test suites, totaling 13 tests, and checked recorded zero failures/errors.
- Rehashed A's build inputs and actual package; checked ABI3/context48, entry offset zero, the 23,948-byte package, and linker garbage collection of the direct selector.
- Verified every combined CPU file is exactly A's overlay plus B's other CPU files. Rehashed all 22 combined build inputs and its actual package, verified ABI/context/entry and the 24,216-byte gate result, and confirmed the frozen original object matches A. Details: `combined_verification.json`.

## Remaining acceptance work

The exact fitting combined candidate is clear for native evaluation. Root still owns native performance runs, normal integration at the original ROOT path, the final original host/full-route checks against the final integrated source, and the final acceptance/checkpoint decision. A+B's packaging result is not evidence of runtime gain. Native timing and exact state receipts must decide whether the table change is retained.

No playable release or main merge is justified by this review.
