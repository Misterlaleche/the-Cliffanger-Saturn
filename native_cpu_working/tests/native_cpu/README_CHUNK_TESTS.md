# Bounded native chunk differential tests

The actor and geometry fixtures retain the original whole-region dynamic
primitive oracle, original-core oracle, independent head inventories, immutable
ROM setup, and complete state/access comparisons. The candidate is the new
public dispatcher plus its private chunks; the semantic adapter is unchanged.
See `README_SEMANTIC_TESTS.md` for the shared observation and fault-latch contract.

The fixtures independently assign sorted heads to groups of at most 32, resetting
at the original region split. Actor groups contain 32, 30, and 16 heads; geometry
groups contain 32, 25, 32, 32, and 29 heads. Every observed public return must be
0, 1, or 3.

## Deterministic boundary coverage

Geometry explicitly tests these ordinary continuation edges:

| Last instruction in chunk | First instruction in next chunk | Exact starting budget |
|---|---|---:|
| `0x23da` | `0x23de` | 14 |
| `0x2a7c` | `0x2a80` | 8 |
| `0x2b0c` | `0x2b0e` | 4 |

Each edge is exercised at the exact budget and one cycle above it. Complete
state and ordered traces establish the stopped or continued instruction prefix.
The latter two edges additionally reject the first instruction in the next chunk
using a device operand base: public result 3 must preserve the completed prefix
without retrying the declined instruction. Entering either declined head directly
must return 0 without retiring anything.

The actor partition has no ordinary continuation edge between chunks: its first
32-head group ends in a JSR. The actor fixture checks all three immutable JSR
targets, RTS from `0x60606` into each other chunk, JMP from `0x6093e` into each
manager chunk, and exact-budget control exits. The immutable JSR targets are
outside the selected inventory; ROM is not changed to manufacture another path.

Run complete suites with the existing runners, passing `--baseline` as needed.
`--boundaries-only` selects the initial coverage probe and ten deterministic
boundary cases. `--oracle-check --boundaries-only` validates those fixtures
against the original core without compiling a candidate.

## Internal-return negative test

Run the geometry suite with `--chunk-leak --boundaries-only`. A test-only probe
returns the first actual private chunk's result directly, modeling a public
dispatcher that fails to consume internal continuation code 4. The ordinary
`0x23da` to `0x23de` edge must produce a runtime failure with result 4. The
candidate source and semantic adapter are not modified. Geometry is the required
negative-test target because actor's actual partition has no reachable ordinary
cross-chunk continuation.

Receipts bind candidate, semantic, runner, original and instrumented source
hashes, compiler arguments, and runtime results. Compiler resource failures are
retained separately from runtime assertion results. Run these host compilers
sequentially when a production or SH2 build shares the workspace.
