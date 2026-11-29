# Actor routine performance implementation plan

> **For agentic workers:** use test-driven implementation with independent review; root coordinates integration and native measurements.

**Goal:** reduce late-stage native CPU cost beyond accepted R05 while retaining original game semantics.

**Architecture:** compact collision metadata without changing decoded pairs, then add an exact-head resumable actor executor to the ABI3 extension. Preserve the original build location for comparable diagnostics.

**Tech Stack:** existing C99 host/SH2 toolchain, original 68000 interpreter, Python unittest, Mednafen 1.32.1 Full.

**Spec:** `/tmp/cliffhanger-r06/design.md`.

## Global constraints

- ROOT `/tmp/cliffhanger-r05/work/Edward_Randy_R04_7_Fases_Fuentes` is the isolated working source extraction, not a local Git checkout.
- All exploratory edits occur in independent CPU copies under `/tmp/cliffhanger-r06`.
- R05 original CPU copies and receipt hashes are immutable. Use atomic replacement on integration to avoid changing hardlinked historical snapshots.
- Only root mutates ROOT; no agent runs native measurements concurrently.
- Gates, original oracle inputs, game resources and runtime remain unchanged.
- New assertions must catch incorrect state, bus access, fallbacks or decode data; no source-text-only implementation tests.

## Review focus

1. Internal heads with arbitrary live register values and A5/A6 aliases.
2. Budget exhaustion at every boundary, negative debt and final raw fault latch.
3. Short/odd/out-of-range memory spans and zero-effect declines.
4. Table compression preserving extension words as well as 693 admitted heads.
5. Real production memory and native source/environment identity.

## Task 1 — compact collision metadata

Owner: r06_memory_plan, files under `/tmp/cliffhanger-r06/collision_compact`.
Create deterministic compact generator/include and data-contract tests; modify
only the candidate collision executor to read joint token/word/handler data.
Keep the existing dense generator and word/handler fixtures unchanged.

- [ ] Add independent round-trip, boundary and ROM-identity tests; observe a meaningful RED before implementing the generator/kernel use.
- [ ] Generate 1.107 token slots and dictionaries; verify all decoded pairs, 693 heads/414 declines and deterministic output.
- [ ] Run the original collision differential oracle and relevant R05 tests on the candidate.
- [ ] Supply exact changed files, source hashes, logs and measured SH2 package size for integration.

## Task 2 — actor executor

Owner: actor_routine_analysis, files under `/tmp/cliffhanger-r06/actor_full`.
Create actor include, pinned ROM/boundary fixture, differential probe and test.
Candidate overlay calls it through actual erov_entry with original readiness,
before the old selected executor. Keep old prefix function/direct contract.
Candidate board gateway extends actor range through 0x62C66. Adjust only the
R05 gateway fixture's now-internal boundary case and add new boundary/priority
assertions; retain all previous pending/fallback/uninstall behavior checks.

- [ ] Complete independent 77-head ROM, cycles and fault-latch contract.
- [ ] Differential tests call actual public entry, compare original core and bus traces; first run against R05 must fail due to missing actor execution.
- [ ] Implement exact-head execution with partial retirement and immutable RAM guards; no dynamic allocations or approximate game rules.
- [ ] Verify branches, all CCR/budget boundaries, A5/A6 aliases, actual A0/index state, D7 nonzero and memory-span edges.
- [ ] Return portable changes, RED/GREEN evidence and coverage, without touching ROOT.

## Task 3 — integration, measurement, checkpoint

Owner: root, with fresh independent review after implementation.

- [x] Validate R05 source/runtime/BIOS/diagnostics and preserve independent originals.
- [ ] Integrate compact-only candidate atomically, pass build gates and measure native impact.
- [ ] Integrate actor candidate, pass original/new differential tests and production memory gate.
- [ ] Review exact semantics and source diff independently; fix demonstrated defects with regression tests.
- [ ] Compare full selected host routes with R04; run final complete module suite with source pins.
- [ ] Measure F5/F6/F7 using original ROOT against recorded R05 and R04; select only an evidence-supported final candidate.
- [ ] Save incremental code/docs/receipts to the authorized GitHub checkpoint and deliver verified archive/report with factual scope.

Execution is already authorized by the user's repeated request to continue;
implementation choices above are recorded judgments, not additional user requirements.
