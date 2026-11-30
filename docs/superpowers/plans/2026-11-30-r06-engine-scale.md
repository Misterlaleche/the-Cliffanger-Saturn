# R06 Engine Scale Implementation Plan

> For agentic workers: use the existing parallel tasks with root integration and a fresh final reviewer. Preserve the ledger and evidence across interruptions.

**Goal:** Reduce the measured cost of R06 logic through compact semantic blocks while retaining exact behavior.

**Architecture:** Reconstruct a frozen source control, free resident space through reversible page deduplication, and add compact kernels selected by actual execution. Keep the preserved executor as fallback and the original interpreter as oracle.

**Tech Stack:** C, SH2 GCC 8.2, Python, Mednafen 1.32.1, original Jo Engine SDK.

**Spec:** `docs/superpowers/specs/2026-11-30-r06-engine-scale-design.md`.

## Global Constraints

The source, memory, cycle, state, input and measurement requirements of the spec apply to every task. Only root integrates source changes and starts native comparisons. Agents work in independent directories. Do not modify the verified R06 source control.

## Review Focus

- Partial cycle budgets and final-instruction overshoot preserve the exact boundary.
- Aliased actor/source/destination RAM retains original read/write ordering.
- Rejected addresses, odd addresses, high aliases and callback contexts do not retire speculative work.
- ABI, exception latches and IRQ/raster behavior remain observable at boundaries.
- Ordinary release fits memory; diagnostic-only space is not a production allowance.

## Task 1: Frozen controls and targeted attribution

- [x] Restore the two R04 archives by SHA256, validate all 17,564 base files and apply the cumulative R06 changes.
- [x] Create independent `r06_base` and `work` source trees; retain a Git branch based on the accepted validation commit.
- [x] Build and run F7 with the original 600-job/40-warmup harness. Require matching historical time and ERB.
- [x] Build and run the same F5/F6 controls.
- [x] Profile host generic instruction admissions separately from delegation and rejection, and verify final state against an uninstrumented host control.

## Task 2: Reversible space recovery

Files: new generator/tests under `tools/engine_scale/`, generated `phase567/cpu/er_native_pages.inc` and `er_native_board.inc`, and adapter `er567_board.c`.

- [x] Assert the expected 28 exact page pairs and 1,122 normalized access sites before generation.
- [x] Generate one shared body per pair with nullable RAM-base helpers; inverse-normalize to the original body and reject any unexpected source variation.
- [x] Differentially compare original/candidate heads, address guards, budgets and event ordering. Confirm negative mutations are caught.
- [x] Integrate through the adapter, retaining original protected files. Build the ordinary executable and original memory gates.

## Task 3: Compact actor/scroll execution

Files: isolated new semantic includes and their differential runners; integration only after their original-oracle checks pass.

- [x] Write admission/coverage assertions and run them against R06 before adding each kernel.
- [x] Implement grouped operations with exact partial-budget fallback, live aliases and final architectural state.
- [x] Exercise all affected entry boundaries, relevant branches, flags, ordered data events and invalid contexts against the original executor.
- [x] Benchmark each candidate separately before combining it; discard regressions and preserve their receipts.

## Task 4: Acceptance and delivery

- [x] Compare F5/F6/F7 candidate windows with fixed controls, exact full state and original timing/observer gates.
- [x] Run the relevant full project test modules in isolated processes plus broad host route comparisons.
- [x] Build the ordinary production executable and verify resources and memory admission.
- [x] Obtain an independent code/evidence review, address material findings, and record the actual gain and remaining gap.
- [x] Commit recoverable sources, generation/tests and evidence on the isolated branch; deliver a usable result with its scope clearly stated.

The verified checkpoint improves the three bounded windows but does not meet the arcade-speed goal. Delivery records distinguish completed implementation/verification from that remaining performance objective.
