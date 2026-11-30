# Run02 preflight — RUNNING, complete acceptance PENDING

Snapshot prepared at `2026-11-30T00:26:08.489678+00:00`. This checkpoint preserves the tools, reviewed capture change, exact launch records and build identities for **a new, separate cold attempt, run02**. The complete cold boot → F1–F7 → original credits → FINISHED → menu → new F1 gate remains **PENDING**.

Run01 was interrupted by replacement of the execution environment. Its interruption report and earlier partial evidence remain in this branch. No evidence from the two attempts is combined to claim continuity.

## Game and media identity

The game source baseline is R06 `9d0293255f759e2ef538429827c405714d16f093`. Run02's source binding reports all 17,594 source files matching before launch. The current and previous original build receipts have equal identities for all 103 compiled-source entries.

The rebuilt ELF is byte-identical by SHA-256 to the ELF recorded for run01: `c1b3628492ea217d7492116c9bd8d3c1f7c12e1bead0709e6a9b5ab54334b914` (551,896 bytes). The raw game program and CUE identities also agree. Run02 uses a newly built BIN identified as `b096f515d76fe3f140b7515e0e104e91cce6ae9ad4fe2563fc9ab6641332b07d` (280,774,704 bytes), distinct from run01's BIN. Its original build receipt, persistent-copy receipt and launch input binding identify it. The cause of the BIN difference has not been established; a timestamp-only explanation is not asserted.

`production_run02/identity_comparison.json` links those claims to the two receipts and states which artifacts this publisher rehashed. Linked memory, ISO capacity, disc payload and CDDA checks belong to build validation; they do not establish completed native gameplay.

## Capture and storage settings

The only effective code difference from the previous frozen observer is Mednafen `filesys.state_comp_level` **6 → 1**. The monitor, launcher, controller/input policy, reader, inspector, key backend and transport are byte-identical. The generator records its exact inverse. Capture cadence is unchanged; separate observed-state-driven attempts need not produce input edges on identical guest ticks.

The operator also selected the existing **32 MiB auxiliary-checkpoint budget** for this attempt, instead of run01's 128 MiB. This is a launch/storage choice, not another code edit. `run02/launch_command.json` records the exact submitted launcher argv and explicitly identifies that the record was written after launch. `run02/native/command.json` records the actual Mednafen argument list, including compression level 1 and the unbound load-state command.

The production media and run02 output live in the persistent workspace. A separately verified MAME tool extraction was removed to recover space while retaining its original AppImage. The compact storage receipts are included; their full 3.9 MB reconstruction manifest remains local, identified by its SHA-256. No original game sources, SDK, ROM, BIOS or unique delivered BIN were removed by that operation.

## Review and measurement scope

All 31 focused Python tests passed in preparation and in independent review. The original state inspector returns equal fields and RAM from a real prior F5 recompressed at levels 1 and 6. The two F4 host/Python compression measurements found 58.60–60.99% lower compression time and 5.62–5.73% larger files. Those are host compression measurements, not measured native FPS or a campaign-duration guarantee.

`fast_capture_tools/delivery.json` preserves the author's preparation-time status; it is not a final run result. The current campaign status in this checkpoint is **RUNNING/PENDING**. Sound is enabled with SDL dummy output, without a complete WAV recording. Acoustic equivalence is not established by this run.

## Payload

This checkpoint contains complete frozen fast-capture tools and tests, their derivation and measurement reports, independent review, production receipts, plan and source binding, launcher/native command records, and compact storage receipts. It includes no game BIN/ELF, BIOS/ROM, savestate bytes or large observation streams. `CONTENTS_SHA256.json` identifies every included file except itself.
