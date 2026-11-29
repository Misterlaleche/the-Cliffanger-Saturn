# R07 overlay memory investigation

## Recommendation

Use the portable selector split in `split_direct/candidate.patch` as the next
reviewable candidate. It reduces the accepted R06 package from **24,496 to
23,948 bytes**, recovering **548 bytes** and leaving **628 bytes** inside the
unchanged 24,576-byte reservation. All **13 original tests** selected for the
affected routes passed. This is a size and semantic result; native timing has
not been measured here.

Only `phase567/cpu/er567_overlay.c` changes. The direct `er567_selected` interface
still executes the accepted prefix at `0x62b56`, `0x62b5c`, and `0x62b7c`. Its
original tests and all kernel bodies are retained. The public entry calls a
shared nonactor selector after its complete-actor route. Ordinary function
section garbage collection can then discard the unused direct prefix wrapper
from the production image.

The parent is investigating any later actor-kernel changes separately. This
candidate contains none of that work.

## Grounded alternatives

All measurements use the original builder, global `-O2` flags, compiler,
frozen objects, linker, packer, ABI checks, and package gate.

| Approach | Package bytes | Saving | Free bytes | Relocations | Tradeoff |
|---|---:|---:|---:|---:|---|
| Accepted R06 reproduction | 24,496 | — | 80 | 41 | Exact accepted package SHA reproduced |
| `optimize("Os")` on `er567_selected` only | 24,292 | 204 | 284 | 43 | One-line change, but outlines collision, both scroll handlers, map, and prefix |
| `noinline` on `er567_collision` only | 24,308 | 188 | 268 | 42 | Narrower compiler intervention; creates one collision call boundary |
| **Portable selector split** | **23,948** | **548** | **628** | **38** | Removes a production-unreachable path from the retained image while keeping the direct interface; code layout still needs native measurement |

The first two alternatives were measured for size only. They were not selected
for semantic/native validation. No combinations or broad compiler-flag search
were attempted.

## Root cause of the pressure

The accepted package decomposes exactly as follows:

| Component | Bytes |
|---|---:|
| Frozen executable code | 12,280 |
| Retained SH shift helpers | 376 |
| `er567_selected`, with collision, scroll, map and old prefix inlined | 6,976 |
| Full actor kernel | 2,112 |
| Late-stage entry and shared helpers/readiness | 740 |
| Read-only data, including ABI, actor tags and compact collision tables | 1,783 |
| Final initialized-image alignment | 1 |
| Package header | 64 |
| 41 relocation records | 164 |
| **Total** | **24,496** |

The selector accounts for much of the late-stage executable allocation because
GCC inlines all of its static handlers under the accepted `-O2` build. The
full-actor public route already intercepts every old prefix head, yet a later
call to the general selector makes those old prefix branches and their body
reachable to the compiler/linker.

The split's linker map explicitly lists `.text.er567_selected` as a discarded
552-byte input section. The retained nonactor selector section is 6,440 bytes
(6,438-byte symbol plus alignment), versus the former 6,976-byte selector.
Executable/image storage therefore falls by 536 bytes. Three fewer relocation
records recover a further 12 bytes, producing the measured 548-byte package
reduction. Read-only tables have the same size and contents.

For comparison, selected-`Os` reduces executable storage by 212 bytes but adds
two relocations, leaving a net saving of 204. Collision-only `noinline` reduces
executable storage by 192 bytes but adds one relocation, leaving a net saving
of 188.

## Routing argument

The nonactor ranges and the three legacy prefix heads are disjoint. The new
direct wrapper first recognizes the same three prefix heads, applies the same
readiness check once, and calls the unchanged prefix. Every other direct call
uses the shared nonactor selector, which checks the same four ranges before
reading context or CPU state and uses the same readiness and handler calls.
After its first three handler branches, the final map call is necessarily in
the fourth admitted range.

For the public entry:

| Entry condition | Retained behavior |
|---|---|
| `pending == NULL`, PC in `0x62b56..0x62c66` | Original ABI check, full actor, then frozen fallback on decline |
| `pending == NULL`, PC outside that range | The same nonactor decisions; none of the three legacy prefix heads can occur here |
| `pending != NULL` | Frozen pending protocol |
| `ER567_DISABLE_CPU` build | Frozen public entry path |

No public decline retries the old prefix. A source search across project,
phase567, tools, and tests found no other production caller of
`er567_selected`; its additional references are the retained direct host
oracles. The linked ABI continues to expose the public entry with ABI version
3 and its 48-byte context.

## Existing differential evidence

The runner invokes the original test modules and their original assertions.
It changes only build-input paths to the independent candidate. For the
collision oracle, its source and boundary include are copied byte-for-byte
into a temporary relative-include layout. All source/oracle hashes are checked
before and after each suite. Original test files are not edited.

| Original suite | Tests | Observed result |
|---|---:|---|
| Full actor | 2 | 66,824 cases: 66,295 matches, 529 safe declines, all 77 heads, 25 guards, 1,373,299 original steps, 2,871 complete returns |
| Direct actor prefix and gateway | 3 | 1,364 cases: 1,071 matches and 293 safe declines; 25 guards, three core pins; gateway actor-range/frozen/pending checks passed |
| Scroll fusion | 2 | 45,811 matches, 15 safe declines; 243 directed, 512 controlled-value and 28 callback cases; 10,964 fused groups |
| Original late-stage CPU | 2 | 45,811 matches, 15 safe declines, 25 guards, all four positive phase pairs |
| Map continuation | 2 | 39,695 matches, 39 safe declines, 805,701 reference instructions |
| Collision CPU | 2 | All four original windows passed: 2,305,520 matches, 68,370 declines, 14,758,728 original steps |
| **Total original tests** | **13** | **0 failures, 0 errors** |

The scroll and original late-stage CPU reports overlap in their baseline
corpus; their counts are not added together as independent coverage.

Collision per-window reports:

| Window | Matched | Declined | Original steps | Observed dispatch sites |
|---|---:|---:|---:|---:|
| F5, 54,382–55,282 | 593,414 | 17,594 | 3,849,319 | 326 |
| F6, 68,400–69,300 | 574,884 | 17,016 | 3,674,630 | 133 |
| F7, 79,200–80,100 | 574,578 | 16,982 | 3,672,060 | 126 |
| Cold F6, 70,500–70,618 | 562,644 | 16,778 | 3,562,719 | 0 |

## Machine-code inspection

The SDK exposes the compiler and assembler but no SH objdump. The retained
GNU assembler listings include instruction bytes and assembly for each option.
Each listing was produced by compiling with the original flags plus the
listing option; each output object was byte-identical to its original measured
build object. Thus the listing did not introduce another code-generation
variant.

The separate raw object sections for the full actor, readiness, all retained
shared helpers, actor tags, and all compact collision tables are byte-identical
between accepted R06 and the split. The entry's raw 132-byte section is also
identical before relocation; its intentional relocation target changes from
the direct selector to the nonactor selector. `section_comparison.json` records
the exact sizes and hashes. The selector's own register allocation and layout
change, so byte savings alone do not imply a runtime gain.

## Isolation, review and reproduction

The source snapshot copied all 12 CPU files independently, verified all nine
CPU files present in the accepted R06 prepared tree, and preserved the accepted
R06 copy and outputs. The final source check found ROOT unchanged from capture.
Both frozen object hashes match across all four measured builds. No production
integration, disc build, or native emulator run was performed by this task.

Useful evidence, relative to this report:

- `capture.json`: accepted source pins and independent-copy receipt.
- `summary.json`: all measured metrics and the 13-test summary.
- `split_direct/candidate.patch`: portable one-file patch for parent review.
- `split_direct/phase567/cpu/er567_overlay.c`: complete candidate input.
- `split_direct/build/build.json`: exact original build commands and source pins.
- `split_direct/build/S2CPU.manifest.json`: original package and ABI gate receipt.
- `split_direct/build/phase567_overlay.map`: discarded and retained sections.
- `split_direct/tests/*/result.json`, `commands.json`, and logs: original tests.
- `*/build/symbols.txt` and `er567_overlay.lst`: symbol and machine-code evidence.
- `run_size.py` and `run_differentials.py`: isolated measurement runners.

To rebuild the portable candidate, call the unchanged
`tools/phase567_perf/build_overlay.py` Python API with a fresh output directory
and `overlay_source` pointing at the candidate overlay. Its complete commands
are also retained in `split_direct/build/build.json`.

## SHA-256 pins

| Artifact | SHA-256 |
|---|---|
| Accepted R06 reproduced package | `c941847c99624e6b12bcf348cdf26deb12ae6e424e2bd90d22b29cee02e204f2` |
| Split candidate overlay source | `a14e48170905b7b444ba181f50f8fe350d60140bdc47481b23e91851165c734b` |
| Split portable patch | `e224e7cefeec821ca8dbd243775d1ea63e3033c02886a882d7e1b568792dca81` |
| Split candidate package | `cce738de1e7e4ba12ba0a99b4c80aa58a5e3d95c19e348ed2372ef4bd114d979` |
| Frozen original object, every build | `3216de6dbd6a89bf6849308564c7b3c090f7c5eea10720170ba3ff85e45d2eca` |
| Frozen renamed object, every build | `0534ffca0f039ccc58e8d5da2e8ca134c719646ac4db424bfb9e52002fdc3924` |
