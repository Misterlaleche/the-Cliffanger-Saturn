# R06 actor routine: exact optimization contract

## Recommendation

The strongest target is a **resumable executor covering all 77 exact instruction heads in `0x62B56–0x62C66`**, ending after its `RTS`. It removes repeated general instruction and effective-address decoding across the complete actor routine while retaining every original execution boundary. It can reuse the existing word/long flag and ordered RAM helpers. The dispatch should retain the frozen generic path for any unadmitted entry, address or CPU state.

This recommendation depends on recovering sufficient overlay space. The current 604-byte margin does not establish that the whole routine fits. No SH2 object size or native speedup was measured in this read-only task. The first useful smaller alternative is a shared X/Y update executor through `0x62BAC`, replacing or superseding the small prefix; it covers 25 static heads and 34.718% of the measured actor retirements before address/phase gates. A full actor executor that stops before `RTS` covers 98.425% and avoids stack/target handling, at the cost of one additional dispatcher return per actor completion.

An upfront worst-case budget gate for the complete function would be ineffective. The syntactic control-flow bounds are 614–910 guest cycles and 49–75 original instructions. These are conservative bounds that ignore correlations among branch conditions. Observed function-head budgets are at most 752 cycles, while the measured mean cost is 804.58 guest cycles per actor update. A whole-function gate based on the 910-cycle bound would reject every observed function-head entry. The intended executor must retire the instructions it can start, stop immediately after the first instruction that exhausts the budget, and resume at that original next PC on a later call.

## Evidence and ROM identity

All opcode bytes were checked against the actual 1,048,576-byte `project/cd/PROGRAM.BIN`, not inferred from mnemonic text alone.

| Pin | Value |
|---|---|
| Whole PROGRAM.BIN SHA-256 | `899cda0a02f78a2adca384162d868a86c0523e904f99f68b64bcdab308538ffe` |
| Routine byte range | `[0x62B56, 0x62C68)`, 274 bytes |
| Routine SHA-256 | `fd235707c70357bb9a68314d83df906cabcfb5959268385a5950130021eb1272` |
| Static instruction boundaries | 77 |
| Boundaries executed in the retained profile | 74 |
| Unobserved valid instructions | `0x62C00`, `0x62C04`, `0x62C0A` |
| Retained coverage SHA-256 | `8738ececf179fc1da9249a25f1ff73e5c40c5d385d541052218b3c7a39b49165` |

`actor_contract.json` contains the complete bytes, all exact instruction heads, per-instruction successor/cycle rules, raw fault-latch rules, ordered data accesses, dynamic retirements and public entry counts. `actor_listing.tsv` is a compact readable version. The fixture also pins the reachable sprite pointer table `[0x62C68,0x62CE8)` and the larger immutable window reachable by the canonical X-table base plus an arbitrary even signed word index.

The original listing is `evidence/r04/profile/hotspots/ghidra/range_062b00.asm.txt`. The unchanged original core was compiled alone into an offline one-instruction probe; no board, overlay or full project build was performed. The probe executes each of the 77 heads with all 32 initial CCR combinations and two operand patterns: **4,928 successful instruction cases**. It directly observes opcode, next PC, PPC, cycles, fault-PC value/validity, SR, relevant registers, ordered byte/word data accesses and unchanged `target_cycles`. It covers both outcomes of every conditional branch. This validates the decoded contract; it is not a correctness test of a proposed optimized implementation.

The retained host trace covers checkpoint 76201, 40 warmup jobs and 600 measured F7 jobs. It contains 9,251 public entries across 70 heads, 283,866 actor instruction retirements and 3,596,474 charged guest cycles. The complete trace matched the preserved R04 state stream. The category ends at the actor's `RTS` and does not include caller instructions: all 4,470 returns go to `0xC4EE`. The routine itself has no backward edge; repetition comes from the caller's actor traversal.

## Work and coverage by region

| Original region | Work | Static heads | Retired instructions | Guest cycles | Public entries |
|---|---|---:|---:|---:|---:|
| `62B56–62B6D` | Flag store and X integration | 6 | 26,820 | 447,000 | 4,927 |
| `62B6E–62B7B` | X velocity decrement | 4 | 13,481 | 170,570 | 362 |
| `62B7C–62B8D` | Y integration | 5 | 22,350 | 375,480 | 353 |
| `62B8E–62B9B` | Y velocity decrement | 4 | 13,481 | 170,570 | 503 |
| `62B9C–62BAB` | Velocity test and actor pointer store | 6 | 22,421 | 188,450 | 195 |
| `62BAC–62BDD` | ROM table lookup and X correction | 15 | 59,685 | 770,914 | 1,119 |
| `62BDE–62C33` | Y target choice and correction | 23 | 67,192 | 806,062 | 885 |
| `62C34–62C65` | Sprite pointer lookup and animation | 13 | 53,966 | 595,908 | 830 |
| `62C66` | Return | 1 | 4,470 | 71,520 | 77 |

The full executor has nominal coverage of 283,866 retirements, compared with the existing prefix's budget-only maximum of 25,158 (8.863%). The small 25-head alternative has nominal coverage of 98,553 (34.718%), and the executor excluding `RTS` has 279,396 (98.425%). Nominal coverage assumes each original entry and address is admitted. The retained trace does not contain sufficient address-state detail to count actual admissions for new guards, and aggregate counters cannot reconstruct an arbitrary newly proposed bulk budget threshold. Retirements and guest cycles do not predict SH2 native time. The measured 10.9329 diagnostic ms/job belongs to the complete original actor category, not to a specific proposed kernel.

## Functional contract and aliasing

### Integration and velocity decay: `62B56–62BAB`

The first instruction writes byte 1 to `A5+0x11`. X then loads the signed word at `A5+0x20`, sign extends it to a long, shifts it left eight bits and adds the result to the long at `A5+4`. Y performs the same sequence with source `A5+0x22` and destination `A5+8`. Each add writes the **unmasked full long**, then the following ANDI separately rereads and rewrites its high word with mask `0x01FF`. Both word phases of each long access remain ordered high word first.

Each velocity update loads D1.W from `A5+0x2C` or `A5+0x2E` and subtracts it from the corresponding velocity word. If that subtraction is zero, it stores **D7.W** back to the decrement field. The routine later assembles the two updated velocity words in D0 via `MOVE.W`, `SWAP`, `MOVE.W`, then tests the complete long. If both are zero, it stores **D7.L** to `(A5)`. These are stores of the live D7 value, not unconditional literal-zero clears. An implementation and oracle must support nonzero D7 even though normal game paths may use D7 as zero.

For the five-instruction integration sequence, the final D0 is `((uint32_t)(int32_t)(int16_t)velocity)<<8`. The ADD is unsigned 32-bit wrapping arithmetic. The ANDI affects only the high word and therefore its Z flag tests the masked high word, not the full position. X comes from the unmasked ADD's unsigned carry; N/V/C are zero at that ANDI boundary. Internal entry or budget stops need all intermediate flags, not only this fused final state.

### X target lookup and correction: `62BAC–62BDD`

The PC-relative LEA sets A0 to **`0x628EE`**, preserving CCR but setting a valid fault-PC latch. `MOVE.W (A6+0x1AC),D0` preserves D0's high half. The first indexed word read is at `A0+sign_extend16(D0.W)+2` and becomes D1.W. D1 is sign extended and shifted left seven bits. The second indexed word read is at `A0+sign_extend16(D0.W)` and replaces D0.W. The index for this second read is the word value that existed before the read replaces it.

The correction compares D0.W minus the position high word. Equal skips the correction. Otherwise unsigned carry determines whether D1 is first negated; another unsigned comparison of the position against `0x180` can negate D1 again. The final long add and high-word ANDI follow the same ordered bus contract as integration.

An internal entry at `62BB4` or `62BBC` may contain an arbitrary A0 or D0. It must use those current register values or safely decline. The canonical table base is justified only after its LEA has actually executed, or after an explicit equality guard. An even signed 16-bit index with canonical A0 stays inside immutable ROM, but an odd index must fall back before any operand access.

### Y target selection and correction: `62BDE–62C33`

The default target is D0.W=`0x80` with D1.L=`0x8000`. A long TST of `A6+0x1E2E` chooses the route. Zero retains that default. Negative selects D0.W=`0xE0`, D1.L=`0x8000`. Positive initially selects D0.W=`0x20`, D1.L=`0x10000`; if byte `A6+0x1E55` is nonzero, the valid but unobserved `62C00/62C04/62C0A` path selects D0.W=0, D1.L=`0x40000` and branches to the common correction.

The correction at `62C16` mirrors the X correction but uses the position at `A5+8`. The two negations are full signed-wrap long operations with exact NEG flags. Every target `MOVE.W` preserves D0's current high half. Do not replace it with a long assignment when admitting internal heads or exposing budget boundaries.

### Sprite pointer and animation: `62C34–62C65`

`MOVEQ #0,D0` clears all 32 bits. LEA sets A0 to **`0x62C68`**; NOP remains a real four-cycle boundary. The code reads the byte at `A5+0x24` into D0.B, masks D0.W with `0x1C`, loads D1.W from `A5+0x26`, masks it with `0x60`, and adds the two words. It then reads the indexed long sprite pointer and writes it to `A5+0x0C`, preserving source-high/source-low/destination-high/destination-low bus order. On complete execution from MOVEQ the index is one of 0,4,...,124. Internal entry must still honor live A0 and D0.

The word at `A5+0x24` is incremented by `0x80`. A byte TST at `A6+0x1E70` decides whether a second identical word increment occurs. The field byte used for the sprite index is its **pre-increment high byte** in the big-endian 68000 layout. D1's high word survives its final `MOVE.W`/ANDI.W operations and must not be discarded.

### A5/A6/A7 may overlap

A simple conservative entry guard is canonical even A5 with a complete 0x30-byte Work RAM span, plus A6=`0x194000`. This admits A5 anywhere in `[0x194000,0x197FD0]`. It deliberately does not require the actor to be disjoint from the A6-relative fields. Actor stores may change an A6 field read later, so those reads cannot be hoisted before the stores or cached at entry. A stack admitted for RTS may likewise overlap actor fields; its return words must be obtained after all earlier stores. The source long of the indexed MOVE may point into permitted RAM and overlap its destination, so read the entire source before writing either destination word.

Canonical address guards should be explicit. Do not silently mask a noncanonical A5 to 24 bits unless that admission rule is deliberately included in the oracle. The older generic path may accept mirrored addresses, but a conservative rejection is safe.

## Budget, CPU metadata and precise fallback

The common readiness gate must preserve all existing ABI/version, stage/order, even-PC, exact-current-PC, positive-budget, CPU-model, interrupt, trace, stopped-state, exception, fault and callback restrictions. Exactly the 77 original instruction starts belong to the new selector. No extension word or unaligned address belongs to it. A new public gateway range alone does not force the frozen generic loop to return at internal heads; the kernel must start at the true function head and continue itself.

Each admitted original instruction starts only when the remaining budget is positive. It may complete even if its cost leaves negative debt. No next instruction may start after that. Every branch costs 10 cycles when taken and 8 when not taken; BRA costs 10. The machine-readable listing gives the remaining exact costs. `target_cycles` is never altered.

At every kernel return, PPC is the last completed original instruction address, IR is its original opcode, and PC is its exact sequential or branch successor. SR must include that instruction's real CCR, preserving upper SR bits. A failed address check before any progress must return zero without bus access or CPU/board mutation. A failure after progress returns one after committing only the already completed instructions; the rejected instruction is wholly left for the generic path.

Every original step resets `fault_pc_valid`. An instruction resolving a memory EA sets the latch before fetching the relevant extension. **LEA also sets it despite having no data bus access.** Instructions that do not resolve a memory EA clear validity while retaining the previous raw `fault_pc`. The raw latch therefore cannot be replaced by the last PC or arbitrarily cleared on a register instruction, branch, NOP or RTS. Immediate memory ALU fault PCs are normally `PC+4`; ordinary d16/indexed memory sources are `PC+2`; memory MOVE destinations override the source latch. Examples:

| Instruction | Successful raw fault PC | Valid |
|---|---:|---:|
| `62B56 MOVE.B #1,(0x11,A5)` | `62B5C` | 1 |
| `62BAC LEA (-0x2C0,PC),A0` | `62BAE` | 1 |
| `62BB4 MOVE.W (2,A0,D0.W),D1.W` | `62BB6` | 1 |
| `62C4E MOVE.L (0,A0,D0.W),(0xC,A5)` | `62C54` | 1 |
| `62C54 ADDI.W #0x80,(0x24,A5)` | `62C58` | 1 |
| `62C5A TST.B (0x1E70,A6)` | `62C5C` | 1 |
| `62C60 ADDI.W #0x80,(0x24,A5)` | `62C64` | 1 |
| `62C66 RTS` | preserve preceding raw latch | 0 |

At a successful complete return reached from the normal routine flow, PC is the stack target, PPC=`62C66`, IR=`4E75`, `fault_pc_valid=0`, and raw `fault_pc` is `62C5C` when no second increment occurred or `62C64` when it did. The final flags are the byte TST's flags on the no-second-increment route, or the second ADDI.W's arithmetic flags otherwise. A7 advances by four and other unaffected registers remain unchanged.

For RTS, the smallest conservative contract validates its complete even canonical RAM stack span and accepts only a return value of `0xC4EE`; that target is observed on all 4,470 retained returns. Other targets safely fall back. A guard may inspect ordinary RAM without a guest bus event, but the actual successful RTS must emit exactly its original two word reads, not duplicate them. A general even mapped target contract is possible but unnecessary for the observed path. Stopping before RTS is also correct and simpler.

Successful memory MOVE clears `fault_bus_word_valid` in the original core. Other auxiliary fault fields should be compared explicitly in tests; architectural serialization does not contain every latch. Existing production invariants normally leave `operand_program_space` and transient bus-word state clear, but a new executor should either honor their original successful-instruction behavior or conservatively reject unsupported transient states.

## Required implementation oracle

The first implementation test must exercise actual `erov_entry` or the public board gateway, then compare to the unchanged `m68k_step` core. Existing R05 tests call `er567_selected` and intentionally expect the short prefix and declines at other nearby heads; keep that contract intact if a separate whole-actor selector is added before it in production dispatch. Do not weaken the old oracle merely because production now runs farther.

Test every one of the 77 static heads, including the three unobserved instructions. Test budgets 0, 1 and every original cost boundary across both branch routes, with the final original instruction allowed to overshoot. Compare full CPU serialization plus raw fault value/validity, auxiliary exception/fault fields, all Board/device/dirty state and ordered byte/word accesses. Both long alignments are valid on 68000 and must preserve high/low ordering.

Directed values must cover all 32 initial CCRs; velocity 0,1,-1,32767,-32768; 32-bit carry; high-word-zero/low-word-nonzero; word borrow/overflow; D0/D1 high-half preservation; nonzero D7; two negations and `0x80000000` NEG; every Y target route; both animation increments; odd and signed extreme indexes; RAM endpoints; A5/A6/A7 aliasing; source/destination overlap for the indexed MOVE; and safe mid-run fallback. A declined instruction must be untouched even when earlier instructions in the same call have retired.

After correctness, run the public gateway membership proof, exact overlay/resident memory gates, complete joined-state route comparisons and uninstrumented native A/B. No native saving is claimed by this analysis.

## Produced files and unchanged-source check

All output is confined to `/tmp/cliffhanger-r06/actor_analysis`. `read_only_receipt.json` rehashes every inspected production source and retained trace input recorded in `source_hashes_before.json`; all are unchanged. The standalone probe source, binary, compile/run commands and raw TSV observations are retained alongside the report for reproduction.
