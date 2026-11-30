# Native geometry and special objects implementation plan

> **For agentic workers:** Execute the already authorized continuation. Independent agents own the geometry prototype, the special-object prototype and base verification; the coordinator owns integration and native measurement. Preserve immutable controls and review the final composition independently.

**Goal:** Replace the next complete residual bodies and retain only a verified native improvement over R07, while also comparing with the published 808d2ea control.

**Architecture:** A compact shared geometry helper joins the existing bounded execution path; a separate candidate extends V3 objects. Original continuation handles every unsupported memory/device/call case. Native windows decide adoption.

**Tech Stack:** C, SH-2 GCC from the pinned JoEngine SDK, original Python/host oracles, Mednafen 1.32.1 diagnostics.

**Spec:** `docs/superpowers/specs/2026-11-30-native-geometry-design.md` and the user's original performance/validation contract.

## Global constraints

- R07 `d15d754d6fb802a9703c6a3c571736f228ae7560`; global performance control `808d2ea8141cf960d965a2dd16e493b5a01f7258`; original R06 semantic reference `9d0293255f759e2ef538429827c405714d16f093`.
- Native windows: 600 measured states after 40 warmup; unchanged inputs, diagnostics, runtime, BIOS, observer and configuration.
- Preserve debt, flags, alias/access ordering, interior continuations, IRQ boundaries and raw fault synchronization.
- Public callback install, including the same pointer, revokes private permission.
- No new cache policy, global specialization chain, CPU internal-RAM move, blanket inlining or resident-overlay change.
- Keep code below original memory gate; R07 ordinary margin is 7.744 bytes.

## Review focus

- Geometry false-positive legacy buckets at `0x2f10` must preserve raw-latch boundaries.
- Geometry tables may alias actor/global RAM; do not hoist reads across stores.
- A final instruction can create negative debt; interior entry resumes exactly.
- Object MMIO/external calls fall back at the original point with correct prior effects.
- Disabled/untrusted/publicly reinstalled callbacks cannot admit either helper.

## Task 1: Verify and preserve the current control

- [x] Verify the current published R07 worktree and selected source hashes.
- [x] Create a separate R08 branch; keep R07 and 808d2ea refs intact.
- [x] Verify recovered SDK/runtime/BIOS and existing native controls by their receipts.
- [x] Save an immutable R07 CPU snapshot before changing active source.
- [x] Record current residual counts and decide which candidates merit integration.

## Task 2: Geometry body and oracle

Files: candidate `phase567/cpu/er_native_geometry.inc`; integration in `phase567/cpu/er_local_fast.inc`; independent tools/evidence under `verification_tools/native_geometry/` and `evidence/native_geometry/`.

Interface: `static ... int er_native_geometry(unsigned pc)` returns progress according to the existing helper contract. `ER_NATIVE_GEOMETRY_GROUP(id)` defaults to no-op and is observed only by test/diagnostic code.

- [x] Derive CFG/entries, ordered accesses, original cycles and exact run boundaries.
- [x] Write and run a failing differential activation test before the candidate.
- [x] Implement the shared body, preserving original continuation.
- [x] Run state/access/budget/alias matrices and raw-latch integration cases.
- [x] Integrate temporarily, run full-state host F5/F6/F7, and measure native F7.

## Task 3: Special-object body and oracle

Files: candidate extension of `phase567/cpu/er_native_objects.inc`; independent tooling/evidence alongside the geometry project, with separate candidate identity.

Interface: preserves `er_native_objects(unsigned pc)` and `ER_NATIVE_OBJECT_GROUP(id)`; no new dispatch policy.

- [x] Derive `0x60640` paths, MMIO/call exits and observed windows.
- [x] Demonstrate RED; implement the supported complete body paths.
- [x] Run the original V3 matrices plus new special-body state/access/budget/alias and integration checks.
- [x] Evaluate native F7 separately or as an explicit incremental composition after geometry.

## Task 4: Select, validate and publish

- [x] Retain only a composition with a measured improvement; record rejected experiments.
- [x] Contrast native F5/F6/F7 with R07 and the unchanged global control.
- [x] Run all 193 original tests, relevant early/intro/late host regression and disabled mode.
- [x] Verify original and extended private-public callback contracts.
- [x] Obtain independent review of final code and source/binary identity.
- [x] Build ordinary disc; pass original memory/ISO/resource/CDDA gates and bounded cold start.
- [x] Update cumulative source hashes, portable reproduction and exact adoption scope.
- [ ] Publish the prepared separate branch and deliver the verified binary artifacts; the publication/upload receipts are kept outside the commit to avoid self-referential hashes. The speed target and unrun campaign/hardware checks remain explicit.

## Selected result

Geometry V1 alone is selected. The special-object extension is verified and measured but rejected from the product because the combined image regresses F5 and underperforms geometry alone in F6. Native windows, host gates and ordinary cold start are complete; `evidence/native_geometry/adoption.json` is the authoritative scope.
