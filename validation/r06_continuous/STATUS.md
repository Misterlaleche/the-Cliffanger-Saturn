# Continuous R06 campaign — current status

The complete cold-boot → F1–F7 → original credits → menu → new F1 gate remains **PENDING**.

## Attempt run01: interrupted environment

The observer qualified F1 through F6 in one ordinary native Mednafen process. The last live progress returned by the tool reported phase 6, tick 70,489, after 5,434.898535057 host seconds. That final progress value is a tool observation, not a recovered native state file. The last independently preserved Git snapshot is commit `9129d041d8bb6871206ab9515d57e09e4939a6f1`, at tick 63,510.

At 2026-11-30 00:05:36 UTC the execution environment was found missing, and attempting to resume session 11919 returned an executor-key-change error. Both temporary output areas were lost. The sources, frozen harness and earlier durable checkpoints survived. There is no evidence that run01 reached F7, credits or a new game, and it is **not a passing campaign result**.

The cause of the environment replacement has not been established. No game defect, fixed host lifetime, or out-of-memory cause is asserted.

## Next attempt

Prepare another ordinary cold boot on the same R06 game sources. Recover persistent disk space from a separately verified reproducible tool extraction, preserve the production disc and outputs there, and measure a lower-cost native F5 compression setting. Any complete acceptance must come from that new single process; run01 and later sessions will not be joined into a continuity claim.

The original R06 game code and `main` are unchanged by this status checkpoint. See `run01_interrupted/interruption_receipt.json` for the explicit interruption record.
