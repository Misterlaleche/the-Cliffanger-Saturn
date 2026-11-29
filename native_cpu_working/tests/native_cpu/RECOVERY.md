# Runtime test recovery after environment restart

The temporary execution environment was lost after the chunked native runtime
tests had completed. These files were reconstructed from retained session tool
inputs and outputs into the surviving workspace on 2026-11-29.

**Both C fixtures and both Python runners are byte-for-byte identical to their
last passing versions.** Their freshly calculated SHA-256 values match the
values recorded in the pre-restart GREEN receipts. See
`recovery_manifest.json` for the exact values. The two README files were restored
from the retained write operations; no historical file hashes were available for
them.

No compiler or differential test was run during recovery. Files named
`historical_*` preserve pre-restart results and evidence from retained tool
outputs. They are explicitly historical records, not new test executions.
Paths under `/tmp/cliffhanger-architecture` in those records refer to the lost
environment and are retained only for provenance.

## Historical results

The final chunked actor run passed 86,295 exact primitive comparisons and 83,387
original-core comparisons, retiring 251,758 instructions. The final geometry run
passed 165,027 exact primitive comparisons and 139,019 original-core comparisons,
retiring 413,528 instructions. Both had zero failures. Each suite included ten
explicit chunk-boundary cases.

The internal-return leak probe was implemented but did not obtain a runtime RED
result before the environment loss: its compiler processes were killed, and the
last attempt failed before process creation. The historical negative-test record
states this limitation. Earlier no-op actor and semantic actor/geometry tests had
genuine runtime RED results, but they must not be substituted for the uncompleted
chunk-leak test.

## Inputs still required to rerun

The runners require the original Board/core/fast CPU and inherited
`tests/cpu/fast_cpu_differential.c` fixture in a baseline source root, the pinned
`project/cd/PROGRAM.BIN`, and the generated native declarations, chunked bodies,
and semantic adapter in a candidate directory. Those production inputs are being
recovered separately. This directory contains only runtime test recovery.

Use explicit `--baseline`, `--candidate`, and optionally `--semantics-path`
arguments after those inputs are restored. New runs should write new receipts,
keeping the historical records unchanged.
