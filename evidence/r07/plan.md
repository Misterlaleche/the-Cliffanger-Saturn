# R07 performance implementation plan

> For agentic workers: use executing-plans for coordinated integration and test-driven implementation; independent agents own isolated investigation and review.

**Goal:** improve measured late-phase performance beyond R06 while preserving original game state and creating room for subsequent optimization.

**Architecture:** current R06 native profile; equivalent separation of nonactor dispatch from the retained direct-prefix interface; optionally pinned actor instruction words. Production gates and ABI stay unchanged.

**Tech Stack:** existing C99 host/SH2 compilers, original68000 interpreter, Python unittest, Mednafen1.32.1 Full.

**Spec:** /tmp/cliffhanger-r07/design.md.

## Global constraints

The design constraints apply to every task. Root is sole ROOT writer; use
atomic integration and the original ROOT path. ABI3/context48; block24576.
Existing R06 sources, tests and receipts are frozen independently first.

## Review focus

1. Direct old-prefix calls must keep their original exact semantics even when
   their wrapper is garbage-collected from the production public call graph.
2. Actor, nonactor, pending, malformed-ABI and decline routing must stay exact.
3. A constant instruction table must not replace actual indexed data reads,
   including data addresses that happen to lie inside the actor code range.
4. Table words/endian/bounds must match the independent ROM and77-head fixture;
   reject a wrong ROM and preserve original fixtures and tests.
5. Instrumented categories are inclusive entry-PC batches, not exclusive
   instruction costs or production speedups; final A/B must be uninstrumented.

## Task1: baseline and capacity

Owner: r07_baseline_audit. Outputs under baseline_audit/.
- [x] Verify33 cumulative changes,14 R06 integrated files,4build source pins,
  active compiler/runtime/BIOS and final tests' protected identities.
- [x] Freeze independent R06 CPU/host sources and replay control with receipts.
- [x] Verify only four reproducible R06 F5/F6 diagnostic discs for reclamation;
  root has deleted those exact four after another hash check (632802848bytes).

## Task2: current native profile

Owner: r07_profile, parent runs native. Files profile/build_profile.py,
profile/decode_profile.py, profile_inputs.json and source snapshot receipts.
- [x] Prepare28 buckets by splitting actor routine from the rest of its page;
  keep the original observer's execution contract and original inner code.
- [x] Check unchanged inputs and resident memory with actual compiler/linker.
- [x] Build and run600jobs after40warmup at76201_active on unchanged R06.
- [x] Verify final state and input/environment against R06; decode counters
  and record unassigned time and attribution limitations.

## Task3: separate public nonactor selector

Owner: r07_memory. Only candidate er567_overlay.c changes under memory/.
Interfaces: er567_selected(pc,ctx) retains direct contract; erov_entry retains
actor/pending/frozen semantics and calls the smaller nonactor helper.
- [x] Record baseline actual24496-byte package and compare limited alternatives.
- [x] Verify direct-prefix, fullactor, collision, scroll and gateway oracles.
- [x] Independent review of public/direct contracts, malformed/pending paths,
  linker garbage collection and unchanged frozen objects; return portable diff.
- [x] Root integrates only after R06 profile is complete; build normal gate.

## Task4: pinned actor words candidate

Owner: root; isolated actor_words/candidate CPU directory.
Create tools/phase567_perf/gen_actor_words.py, actor_words_probe.c,
tests/test_stage567_actor_words.py and phase567/cpu/er567_actor_words.inc.
Modify only ACT_EXT lookup and explanatory comment in er567_actor_full.inc.
- [x] Add behavior test measuring code-word resolution through actual public
  entry: current R06 must make instruction lookups; new path must make none,
  while actual operand ROM accesses still happen with correct values.
- [x] Observe meaningful RED before changing production code. Add deterministic
  full-ROM pin and compiled137-word round-trip/negative-ROM tests.
- [x] Generate table, replace only ACT_EXT, run tests and unchanged66824-case
  fullactor oracle; measure package size alone and combined with selector split.
- [x] Independent review of data/code aliasing, instruction bounds, ROM pin,
  unchanged bus/auxiliary semantics and source diff before integration.

## Task5: final candidate acceptance and checkpoint

Owner: root with independent review.
- [x] Measure uninstrumented split-only F7 if material to attributing its cost,
  then final candidate in all three original600/40 windows vs R06 and R04.
- [x] Run complete isolated-module suite and46770 full-state route comparisons
  after final integration; record final source pins and normal memory gate.
- [x] Retain only evidence-supported changes; report regressions explicitly.
- [ ] Preserve code/docs/receipts on a new R07 GitHub checkpoint; package
  source union and selected native evidence, verify archive and comparisons.

No CPU source is integrated until the profile has captured the unchanged R06
baseline. The actors table and selector change are separate candidates and
will be attributed separately when measurement is needed to decide adoption.

Final performance verification complete: F5−0.061013%, F6+0.065232%, F7+2.189781% newlypresentedstates/s versusR06; allstrictcomparisons pass. Independent review PASS. Final persistence/delivery is recorded separately by github_final_receipt.json and package_receipt.json after this prepared snapshot.
