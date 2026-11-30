# Continuous R06 campaign — current status

The complete cold-boot → F1–F7 → original credits → menu → new F1 gate remains **PENDING**.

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

## Attempt run03: cold run started — RUNNING, final acceptance PENDING

Run03 began as a new cold native process, using the exact same R06 game BIN and ELF as run02. Its entire output and temporary files are on the separate executable `/dev/shm` tmpfs volume. The launch receipt records 5,146,226,688 free bytes before launch. This separates the new run's output from the workspace filesystem that filled during run02.

The frozen level-0 observer changes only the native F5 serialization option from level 1 to level 0 relative to run02. Level 0 retains the gzip container and uses DEFLATE without compression; it does not select raw unwrapped saves (the separate level -1 option). The game, ordinary controller inputs, capture cadence and acceptance gates are unchanged. No performance or identical input-timing claim follows from this change.

The author recorded 32 focused Python tests with no failures, errors or skips. The independent reviewer checked that exact log and its pinned sources, regenerated the six derived sources and verified their inverse transformation; the reviewer did not repeat the test suite. The review approves a new cold attempt, not campaign completion.

The preserved first native F1 capture receipt verifies a fresh title followed by phase 1 at board tick 198 and displayed tick 196. The native gzip file contains 5,002,278 bytes and decodes to 5,001,500 bytes beginning with MDFNSVST; its SHA-256 is a59e82797691b33fb0bebe75af71021afd5b8d852c3f8786cac5c857b3eda154. Only the receipt is published here, not the state file.

See `run03_preflight/README.md`, its plan, native command, source binding, launch record, independent review and first-capture receipt. The immutable observer package is under `tools/r06_continuity_level0/`. Its historical delivery record remains PREPARED_TESTED_NOT_RUN; the later external review and launch record document the subsequent steps without rewriting that frozen record. The detailed run02 storage diagnosis is preserved under `run02_interrupted/RUN02_ENOSPC_DIAGNOSIS.json` and `.md`.

This is a RUNNING preflight checkpoint. The complete single-process cold boot → F1–F7 → original credits including scene 0x78 → FINISHED → SELECT → new active F1 for at least 300 ticks gate remains PENDING. Run01 and run02 remain independent incomplete attempts; their observations are not joined to run03. No physical-Saturn, audiovisual-parity or FPS result is claimed. Game code and main are unchanged by this publication.
