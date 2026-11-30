# Native regions on the published engine checkpoint

> **For agentic workers:** Execute the authorized investigation and implementation continuously. Use independent analysis and a final independent code review; retain the published checkpoint and original R06 as separate controls.

**Goal:** Replace a complete hot region of residual guest execution with a verified native implementation and measure its effect on Saturn-emulated F7, F5 and F6.

**Architecture:** Profile the published `808d2ea8141cf960d965a2dd16e493b5a01f7258` tree before selecting a region. Add a bounded native region in the existing execution path, keeping the original interpreter as the exact continuation for every rejected case. Public callback installation must continue revoking private trust.

**Tech Stack:** C, SH-2 GCC from the supplied JoEngine SDK, Python host oracles, the existing Mednafen 1.32.1 diagnostic and read-only observer.

**Spec:** The user's detailed continuation request in this session; `README_ENGINE_SCALE.md` and the six required starting documents provide the pinned baseline and validation contract.

## Global constraints

- Performance control: commit `808d2ea8141cf960d965a2dd16e493b5a01f7258`; semantic oracle: original R06 `9d0293255f759e2ef538429827c405714d16f093`.
- Preserve budgets and cycle debt, CPU flags and raw fault latches, interior entries, interrupt boundaries, access order, RAM aliases, devices and public callback priority.
- Same 600 measured states after 40 warmup, checkpoint fixtures, inputs, runtime, BIOS, observer and emulator configuration for each before/after pair.
- Host counts and host timing guide selection; only native FRT/VBlank measures establish Saturn-emulated performance.
- Do not reopen discarded cache, on-chip CPU, global specialization, general inlining or resident-overlay proposals without a new measured hypothesis.
- No change to the two-SH-2 ownership/synchronization arrangement.

## Review focus

- A public install of the same callback pointer must revoke native-region authorization.
- A budget allowing the last instruction to start must preserve the original negative debt; smaller budgets must resume correctly.
- Interior PCs, odd or aliased addresses and unexpected stage/state must preserve the original continuation without partial unreported mutation.
- Source/destination overlap and data-dependent reads must retain original observable ordering.
- Full-state host equality and terminal native ERB equality must not be reported as physical-hardware or continuous-campaign validation.

## Task 1: Establish the actual baseline and cost attribution

- [x] Read the required starting documentation and rejected experiments.
- [x] Verify recovered source, original R06, runtime and fixtures against published manifests.
- [x] Create isolated code workspace; use separate temporary storage for reproducible build output.
- [x] Rebuild control diagnostics from the unchanged published sources and run fresh native windows.
- [x] Profile the current engine on F7, then F5/F6, with host counters and full-state equivalence checks.
- [x] Record which cost categories are measured, estimated or not separable; select a complete region from the evidence.

## Task 2: Implement and prove the selected region

- [x] Write an independent differential/oracle test before implementation, including access order, budgets, flags, aliases and rejected cases; demonstrate a failing control.
- [x] Implement the smallest complete native region, using the unchanged path for rejected cases.
- [x] Verify full host-state windows, private publication/public revocation, disable mode and the relevant original oracle.
- [x] Compile and evaluate F7 with the original diagnostic and strict comparator.
- [x] Retain only a measured improvement, and contrast F5/F6 before adoption.

## Task 3: Integrate, validate and preserve

- [x] Run the 193 original tests and the relevant early/full-state host regression without changing expectations.
- [x] Build an ordinary disc and pass original resource and memory gates.
- [x] Obtain independent review of code, admission conditions and evidence.
- [x] Update cumulative changes, hashes, reproduction tools and the progress/evidence record.
- [x] Report exact before/after numbers and limits. A new continuous campaign and physical Saturn remain unverified unless actually run.

## Working decisions

- The explicit user request already authorizes profiling, a native prototype and its evaluation; no additional design approval is needed.
- Reconstructed code is separate from immutable historical sources. Large immutable assets are hard-linked to avoid duplicating them; edited source files have independent inodes.
- New controls and candidates use one relocated source root, because the diagnostic renderer wrapper embeds an absolute include path. The compiled control payload is also compared with the published payload.


## Completed selection

V1 and V2 passed semantic checks but regressed native F7. V3 preserves their grouped work while replacing repeated actor-address setup with a validated canonical WorkRAM base. It is selected without the exterior filters tried in V4/V5, which did not improve the best measured result.

Final native logic: F5 41.5200 ms, F6 39.4133 ms, F7 48.0667 ms. Final cadence: 23.6000, 24.7727, 20.4301 newly presented states/s. All strict comparisons pass. The exact final source passes 193 original tests, contracts, active/disabled full-state host checks, independent review, ordinary resource/memory gates and fresh ordinary boot through active F1.

The performance target remains open. Full native continuous campaign and physical Saturn validation are not claimed. The final adoption record and README link the exact selected source, measured binaries and receipts. Historical evidence is preserved.
