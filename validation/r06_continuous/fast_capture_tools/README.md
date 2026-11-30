# R06 observer with level-one F5 compression

This separate candidate changes only the effective Mednafen setting
`-filesys.state_comp_level 6` to `-filesys.state_comp_level 1`.
The game, input policy, capture cadence, reader, transport and continuity rules
remain unchanged. Invoke **this directory's** `run_continuity.py` with a new
normal R06 build/output and the same explicit source/build/runtime arguments.
Do not use the original observer path in the preserved guide below to select
this candidate.

Measured on two real surviving F4 saves, level-one gzip took 81–86 ms instead of
208 ms per F5, with 5.6–5.7% larger files. These are host compression measurements,
not emulated FPS or a promise of a full run under 90 minutes. No emulator was run
while preparing this candidate. See `FAST_CAPTURE_REPORT.md` and `evidence/`.

All 31 focused tests passed and were repeated independently. Run them from this
directory with `ER_CONTINUITY_SOURCE_ROOT` pointing to the complete immutable R06
source tree:

```sh
ER_CONTINUITY_SOURCE_ROOT=/workspace/scratch/5ff592c17efa/native_recovery/continuous_r06/work \
python3 -B -m unittest -v test_driver test_continuity test_fast_capture
```

`ER_CONTINUITY_SOURCE_ROOT`, `ER_CONTINUITY_BASE_TOOLS` and `ER_CAPTURE_SAMPLE`
are test-only location overrides. The original delivery manifest is retained as
`base_delivery.json`; this candidate has its own `delivery.json`.

## Preserved original observer guide

This directory contains a host observer for one uninterrupted Mednafen process:
ordinary disc boot, title and menu, F1 through F7 in order, original credits,
completion screen, menu, and a new phase-one game reaching at least 300 ticks.
It changes no game source or executable. Native acceptance requires a completed
run; the Python tests alone do not establish that the campaign works.

## Start the verified normal R06 build

```sh
python3 -B /workspace/scratch/5ff592c17efa/native_recovery/continuity_tools/run_continuity.py \
  --source-root /workspace/scratch/5ff592c17efa/native_recovery/continuous_r06/work \
  --source-receipt /workspace/scratch/5ff592c17efa/native_recovery/continuous_r06/source_receipt/r06_reconstruction_receipt.json \
  --build-receipt /tmp/cliffhanger-continuity/production_r06/rebuild_receipt.json \
  --cue /tmp/cliffhanger-continuity/production_r06/game.cue \
  --elf /tmp/cliffhanger-continuity/production_r06/game.elf \
  --runtime /workspace/scratch/d265bae3c191/runtime_mednafen/AppDir \
  --bios /workspace/scratch/5ff592c17efa/project_sources/04-mpr-17933.bin \
  --output /tmp/cliffhanger-continuity/run01 \
  --maximum-host-seconds 14400 --fast-forward 10 --checkpoint-budget-mib 128
```

The output directory must be new. The source receipt identifies the complete
R06 manifest. Before launch and after exit, its file bytes are checked. The
build receipt binds the ELF, CUE and every BIN referenced by the CUE, compiled
source identities and the original R06 overlay. The native harness additionally
checks the exact loaded-code marker and records runtime, BIOS and media hashes.

There are no state-load, diagnostic, interrupted-run or partial-endpoint options.
F5 saves are read only observations; F9 produces native screenshots. The FIFO
transport logs every intended, submitted and acknowledged ordinary button edge.
The emulator uses Full cache mode. Sound stays enabled with SDL dummy output;
there is no full-length WAV and this run cannot establish acoustic equivalence.

## Evidence and acceptance

- `continuity_progress.json`: current monitor state and last observation.
- `observations.jsonl`, `live_events.jsonl`: inherited F5 and input delivery logs.
- `continuity_milestones.jsonl`, `native/milestones/`: exact milestone F5 bytes,
  their hashes and original/completed scene fields.
- `visual_captures.jsonl`, `visual_brackets.jsonl`, `native/snaps/`: native PNGs
  associated with milestones and nearby F5 observations. This is visual evidence
  of the route, not a pixel comparison with MAME.
- `controller_result.json`: unchanged result schema from the inherited runner.
- **`continuity_result.json`: authoritative combined result** requiring both the
  native runner and the stricter complete-route monitor, plus source binding.

Every phase needs a correctly selected active completed scene and presentation
advancement. The presented tick must reach the Board tick observed on entry to
that scene; it need not equal the current Board tick. F1-to-F2's original renderer
reset is allowed without allowing a guest or video clock reset. Original credits
must be observed with mode `0x14`, selector 24, ordinal 28, including presented
scene `0x78`. FINISHED must retain the original zero mode/selector/ordinal reset.
Game over returning to TITLE is not success. A new game requires the selection
menu, a genuine guest tick restart and advancing phase-one presentation.

Primary milestone and image-bracket saves are preserved. Parsed auxiliary F5
copies alone may be pruned when their configured budget is exceeded or free
space falls below 32 MiB. Each deletion records the exact owned path, byte count
and SHA-256 in `checkpoint_cleanup.jsonl`; observations and primary hardlinks
remain. The inherited latest-verified copy is replaced with each nonretained
observation. The driver never removes production media, inputs or other runs.

## Inherited infrastructure and narrow host changes

`infrastructure.py` pins all six supplied files under `tools/phase567_native`.
Its `derive()` checks each exact SHA-256 and reverses every allowed edit back
to the original bytes. `runtime/derivation.json` records that proof.

The reader, inspector and ACK transport are byte-identical to the supplied
versions. Host-only changes remove the backend's fixed 3665-second quit, allow
the Python timeout up to four hours, keep sound on without WAV recording, move
controller IDs to one billion to avoid overlap in a long run, and add milestone
screenshot notifications. The normal inherited cleanup still releases keys and
requests SDL_QUIT on failure; it never restarts or loads the game.

## Focused tests

```sh
cd /workspace/scratch/5ff592c17efa/native_recovery/continuity_tools
python3 -B -m unittest -v test_driver test_continuity
```

The frozen revision passes 29 Python tests: 23 continuity-monitor cases and six
driver cases. Negative cases cover missing phases, false completion, unpresented
credits, unauthorized resets, diagnostic starts, altered disc bytes, unsafe
checkpoint ownership and repeated screenshots. They use controlled observations
and temporary host files. No emulator, SH2 compiler or game build was run by the
author of these tools during preparation. Independent review also ran all 29
tests and found no remaining material blocker before handing the tools to the
parent operator for the actual continuous run.
