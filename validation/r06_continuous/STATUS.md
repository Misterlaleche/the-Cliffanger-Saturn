# Continuous R06 campaign — current status

The complete cold-boot → F1–F7 → original credits → menu → new F1 gate remains **PENDING**.

## Attempt run01: interrupted environment

The observer qualified F1 through F6 in one ordinary native Mednafen process. The last live progress returned by the tool reported phase 6, tick 70,489, after 5,434.898535057 host seconds. That final progress value is a tool observation, not a recovered native state file. The last independently preserved Git snapshot is commit `9129d041d8bb6871206ab9515d57e09e4939a6f1`, at tick 63,510.

At 2026-11-30 00:05:36 UTC the execution environment was found missing, and attempting to resume session 11919 returned an executor-key-change error. Both temporary output areas were lost. The sources, frozen harness and earlier durable checkpoints survived. There is no evidence that run01 reached F7, credits or a new game, and it is **not a passing campaign result**.

The cause of the environment replacement has not been established. No game defect, fixed host lifetime, or out-of-memory cause is asserted.

## Attempt run02: RUNNING / final acceptance PENDING

Preflight snapshot: `2026-11-30T00:26:08.489678+00:00`. Run02 is a new ordinary cold boot in one native Mednafen process on the exact R06 game source baseline. Its ELF SHA-256 `c1b3628492ea217d7492116c9bd8d3c1f7c12e1bead0709e6a9b5ab54334b914` matches the ELF recorded for run01. It uses a newly built, separately identified BIN (`b096f515d76fe3f140b7515e0e104e91cce6ae9ad4fe2563fc9ab6641332b07d`); no timestamp-only explanation for the BIN difference is claimed.

The frozen observer's only effective code change is the native F5 compression level from 6 to 1. The operator selected the existing 32 MiB auxiliary-checkpoint budget. The production disc and outputs now reside in the persistent workspace. The unchanged controller, monitor and reader remain subject to the full continuous-route gate.

Preparation and independent review passed 31 Python tests. Host compression measurements on two prior F4 saves are documented separately; they do not establish native FPS, a completed campaign or the cause of the earlier environment replacement.

Any acceptance must come entirely from run02's new process. Run01 and run02 will not be stitched into a continuity claim. F7, presented original credits, FINISHED/menu and a new active F1 must all be verified before marking the campaign complete.

See `run02_preflight/README.md`, `run02/plan.json`, `run02/native/command.json` and `production_run02/identity_comparison.json` for the preserved preflight. The original run01 interruption report remains at `run01_interrupted/interruption_receipt.json`.

The original R06 game code and `main` are unchanged by this checkpoint.
