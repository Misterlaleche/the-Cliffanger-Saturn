# F7 generic actor cost and small-prefix opportunity

## Finding

The largest detailed native category is the actor routine beginning at
`0x62B56`: **10.9329346 ms per measured job**, or **20.0239% of the measured
inner `er_fast` intervals**. These are diagnostic FRT observations from the
pre-fusion, dense-collision overlay. They include observation and cache
perturbation and are not production timings or a predicted saving.

An independent temporary host trace uses the same checkpoint `76201`, 40
warmup jobs and 600 measured jobs. It reproduces the native category's exact
**9,251 entry calls and zero declines**. It establishes that all generic
instructions executed inside this category lie in `0x62B56–0x62C66`:

- 4,470 executions of the terminal `RTS` at `0x62C66` return to `0xC4EE`.
  The generic loop stops at that established legacy candidate before executing
  the caller. Thus the native category does not absorb caller instructions
  in this observed window.
- 4,781 other batch exits stop at intermediate PCs within the routine as the
  guest budget expires. There are 70 observed public entry PCs and 74 actual
  executed instruction PCs.
- The category retires 283,866 generic instructions. It completes 4,470 actor
  updates over 600 jobs, or 7.45 actor updates/job. There is no loop within the
  routine itself; repetition comes from the caller's actor traversal.
- The temporary trace produces the exact same complete 640-state host stream
  as the preserved R04 executable: 36,316,346 bytes, SHA-256
  `3df6fb7a41297b3f0f0248311a8f9f7ce1803b104f4e5e06d67b29b2bc22aebd`.

The host retirement counts and charged guest cycles are coverage evidence.
They do not identify which opcode takes the most native SH2 time.

## What the routine does

The original disassembly is
`source_snapshot/evidence/r04/profile/hotspots/ghidra/range_062b00.asm.txt`.
It updates actor fields relative to A5, applies horizontal and vertical
position corrections using A6 state and an immutable table, chooses a sprite
pointer, advances an animation field, then returns. Semantic labels here are
inferred from those data operations, not original game symbol names.

| Original region | Work | Observed retired instructions | Guest charged cycles |
|---|---|---:|---:|
| `62B56–62B6D` | Set flag and integrate X | 26,820 | 447,000 |
| `62B6E–62B7B` | Decrement X velocity; conditionally clear adjustment | 13,481 | 170,570 |
| `62B7C–62B8D` | Integrate Y | 22,350 | 375,480 |
| `62B8E–62B9B` | Decrement Y velocity; conditionally clear adjustment | 13,481 | 170,570 |
| `62B9C–62BAB` | Test both velocities; conditionally clear actor pointer | 22,421 | 188,450 |
| `62BAC–62BDD` | Table lookup, compare and correct X | 59,685 | 770,914 |
| `62BDE–62C33` | Select vertical target; compare and correct Y | 67,192 | 806,062 |
| `62C34–62C65` | Select sprite pointer and advance animation field | 53,966 | 595,908 |
| `62C66` | Return to `C4EE` | 4,470 | 71,520 |

The preserved generic interpreter decodes effective addresses, sizes and
flags for these instructions. Its `LSL.L #8` path uses arithmetic shifts, not
an eight-iteration loop. Therefore the profile does not support a claim that
an explicit shift loop is the cause of the cost. A pinned prefix can remove
generic decoding and repeated metadata work for its admitted instructions.

## Candidate currently being evaluated separately

The small experiment covers only these heads:

| Entry | Original instructions | Full cost | Minimum initial budget | Observed budget-eligible entries |
|---|---|---:|---:|---:|
| `62B56` | Flag byte store, then the X sequence below | 100 | 81 | 4,013 of 4,470 |
| `62B5C` | Five-instruction X sequence | 84 | 65 | 148 of 148 |
| `62B7C` | Five-instruction Y sequence | 84 | 65 | 68 of 68 |

The five-instruction sequence is:

| X PC | Y PC | Opcode | Operation | Guest cost |
|---|---|---|---|---:|
| `62B5C` | `62B7C` | `302D` | `MOVE.W d16(A5),D0` (`+20` / `+22`) | 12 |
| `62B60` | `62B80` | `48C0` | `EXT.L D0` | 4 |
| `62B62` | `62B82` | `E188` | `LSL.L #8,D0` | 24 |
| `62B64` | `62B84` | `D1AD` | `ADD.L D0,d16(A5)` (`+4` / `+8`) | 24 |
| `62B68` | `62B88` | `026D` | `ANDI.W #01FF,d16(A5)` (`+4` / `+8`) | 20 |

`62B56` is `1B7C 0001 0011`, a 16-cycle flag byte store. The minimum budget
allows the final instruction to overshoot; a nonpositive budget must never
start another original instruction. Lower budgets decline before any write
and use the original path.

These observed entry counts identify **4,229 budget-eligible prefix entries** and
at most **25,158 original instruction retirements** replaced by the small
candidate: **8.8626% of the actor category's 283,866 retirements**. They do not
support assigning the entire 10.93 ms category to the prefix, or applying that
retirement percentage directly to native time. Address and CPU/phase gates
still determine the actual candidate admissions. Early successful prefix exits
will also add dispatcher re-entry where the original generic batch would have
continued. Native A/B measurement remains necessary.

An internal-head-only optimization would miss most iterations: although each
X and Y sequence executes 4,470 times, public entries at `62B5C` and `62B7C`
occur only 148 and 68 times. The frozen generic loop does not stop at a newly
added overlay head. Including the true function head `62B56` is necessary for
useful coverage without changing the frozen interpreter.

### Exact final state required

With `old` the original 32-bit position and `velocity` the original signed
16-bit field, compute `delta = ((uint32_t)(int32_t)(int16_t)velocity) << 8` and
`sum = old + delta` with unsigned wrap. D0 becomes `delta`. The ANDI affects
only the **high word**: final position is `sum & 0x01FFFFFF`, but the final Z
flag tests `(sum >> 16) & 0x01FF`, not the entire final long value. N, V and C
are zero. X is the carry from the unmasked 32-bit ADD (`sum < old`); the
initial X and the shift's intermediate X do not survive the ADD.

The X completion has PC `62B6E`, PPC `62B68`, IR `026D`, and **fault_pc
`62B6C`, valid=1**. Y has PC `62B8E`, PPC `62B88`, IR `026D`, and **fault_pc
`62B8C`, valid=1**. The fault-PC value is not the final PC: the immediate word
is fetched before mode-5 EA resolution, and that resolver sets the latch
before consuming the displacement. This is supported independently by
`project/logic/fast_fault.inc` and `core/src/m68k/{m68k.c,ops_logic.c}`.

Preserve the optional flag byte store first, then the source word read,
destination long read, unmasked long write, and destination high-word
read/write for ANDI. Preserve the long bus high/low word ordering. Direct
Work RAM admission permits avoiding callback-visible intermediate CPU field
updates; test traces still need the same ordered data access sequence. A
diagnostic hook that inspects intermediate CPU metadata is not admitted as a
production callback. Original hook/interrupt/trace/exception/model gates and
all existing partial-instruction behavior must remain unchanged.

Directed differential cases should cover budget 64/65/84 and 80/81/100,
all initial CCR combinations, signed velocity endpoints, unsigned carry,
high-word-zero with nonzero low word, both long alignments, Work RAM edges,
all three heads, immediate-word/non-head declines, invalid addresses and
nonadmitted CPU/phase states. Include exact CPU auxiliary fault fields and
ordered byte/word bus observations, not only architectural serialization.

## The second actor category is less compact

`0x60510–0x60FFF` costs **4.6104202 diagnostic ms/job** (8.4441% of measured
inner fast time). Its 4,664 calls include 160 declines. The matching host
trace has 1,200 public entries at `60510` and 1,200 at `6058A`; other entries
resume its subroutines or follow unsupported instructions.

This category includes multiple functions and paths: `60520` calls `6083C`,
`6052C` may call `60724`, and `60586` calls `611AE`. It exits 1,200 times at
`611AE` (an established translator entry) and 1,200 times at `C4EE`. The
`60712/60716` unsupported instructions each decline 80 times. The original
device-write prefix at `6071E` completes 80 instructions using the existing
special-prefix return code, so the tracer's `result==1` retired total omits
those 80 prefix completions; the full batch-cycle column retains them. The
native category still correctly times the unchanged whole dispatch calls.

The `62B56` head is the clearer small-kernel experiment because its scope and
RAM behavior are simpler. The second category would require finer design
and multiple admission points to capture a comparable portion; a broad
page-range speedup claim would be unsupported.

## Reproduction and retained evidence

- `profile_report.md` / `profile_result.json`: native categories, exact FRT
  counters, symbol/capture identities and all final-state checks.
- `profile_inputs.json`, `source_snapshot.json`: pinned native source set;
  the immutable pre-fusion snapshot was captured before production adoption.
- `build01/rebuild_receipt.json`: unchanged build recipe and actual commands.
- `trace_host_groups.py`: generates only temporary diagnostic copies, builds
  the host tracer and compares its streamed full states to preserved R04.
- `host_groups/coverage.tsv`: all public entries, generic instruction
  attempts/completions, budget coverage and public exit PCs.
- `host_groups/receipt.json`: exact compiler commands, source hashes,
  unchanged-source check and full-state SHA match.

No project or captured source file was changed by either diagnostic.
