# Continuous R06 campaign — current status

Run03 completed the cold-boot → F1–F7 → original credits → FINISHED → menu → new F1 gate. The native result and independent final audit are **ACCEPTED**.

## Attempt run01: interrupted environment

The observer qualified F1 through F6 in one ordinary native Mednafen process. The last live progress returned by the tool reported phase 6, tick 70,489, after 5,434.898535057 host seconds. That final progress value is a tool observation, not a recovered native state file. The last independently preserved Git snapshot is commit `9129d041d8bb6871206ab9515d57e09e4939a6f1`, at tick 63,510.

At 2026-11-30 00:05:36 UTC the execution environment was found missing, and attempting to resume session 11919 returned an executor-key-change error. Both temporary output areas were lost. The sources, frozen harness and earlier durable checkpoints survived. There is no evidence that run01 reached F7, credits or a new game, and it is **not a passing campaign result**.

The cause of the environment replacement has not been established. No game defect, fixed host lifetime, or out-of-memory cause is asserted.

## Attempt run02: interrupted by storage exhaustion — NOT PASSED

Run02 qualified F1 through F7 and the start of the original ending/credits in one ordinary cold native process. Its last completed observation was tick 87,752 (displayed 87,750), at 4,500.296 host seconds, original ending scene 0x6c. The final credits scene 0x78, FINISHED, menu return and new F1 were not verified.

Mednafen reported ENOSPC while writing the next original F5 capture. The observer then sent ordinary control releases and SDL_QUIT. Writing controller_result.json also failed with ENOSPC, leaving an empty file; no continuity_result.json exists. This is not a passing campaign result and no later state is inferred from an uncompleted capture.

The disk shared by workspaces was full. The observed growth of this run's journals does not account for the hundreds of MiB of lost free capacity. The evidence supports a host storage failure; no game defect or complete native-cycle success is asserted.

The frozen game was exact R06. BIN SHA-256: b096f515d76fe3f140b7515e0e104e91cce6ae9ad4fe2563fc9ab6641332b07d. ELF SHA-256: c1b3628492ea217d7492116c9bd8d3c1f7c12e1bead0709e6a9b5ab54334b914. The level-1 capture observer and existing 32 MiB auxiliary budget were unchanged during the run.

See run02_interrupted/interruption_receipt.json and the preserved terminal progress and milestone journal. The earlier preflight remains under run02_preflight and run02. Run01 and run02 remain independent incomplete attempts.

## Attempt run03: complete continuous campaign — ACCEPTED

Run03 completed in one ordinary native Mednafen process using the same exact R06 BIN and ELF as run02. It observed all seven phases, the original credits and presented scene 0x78, FINISHED, SELECT, STARTING and a new active F1 beyond the 300-tick gate. Both original terminal results passed; the independent final audit accepted this exact run and their hashes. Native exit code was 0 after 3650.4621558250074 host seconds.

There were 12,013 observations, 34,899 complete input triplets and ACKs through 34900. No pending input or held key remained before SDL_QUIT. New F1 qualified at Board 318 / display 315 and continued to the last observation at Board 341 / display 338. The audit explicitly distinguishes the in-progress producer snapshots at 318/341 from the valid displayed Views 315/338, anchored by a valid new-F1 snapshot at 160.

The frozen observer used level 0 gzip/DEFLATE without compression, retaining the wrapper. Its complete output used the separate executable /dev/shm volume. The game, controller, capture cadence and native acceptance gates were unchanged. Source checks before and after matched 17,594 files. No state loads, diagnostic initialization, RAM writes by the observer, or joining of earlier attempts occurred.

Read the Spanish [final report](run03_final/REPORT.md), [independent audit](run03_final/audit/FINAL_AUDIT_RECEIPT.json), native screenshots and [payload manifest](run03_final/CONTENTS_SHA256.json). The public controller_summary.json is an explicitly derived compact record; the complete original controller_result.json remains preserved for audit/private evidence. The preflight and its frozen package remain under run03_preflight and tools/r06_continuity_level0.

Run01 and run02 remain independent incomplete attempts, unchanged above. Acceptance covers this Mednafen route, not physical Saturn, target FPS or exhaustive arcade audiovisual parity. This closure adds verification evidence and harness materials; no game-source change was required.
