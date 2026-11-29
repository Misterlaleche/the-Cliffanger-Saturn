# R06 baseline audit and reuse plan

**Result: PASS.** The current ROOT is the accepted three-optimization R05 baseline. Existing R05 and R04 native controls remain valid for the same 600 measured jobs after 40 warmup jobs. No unchanged control benchmark needs to be rerun.

Audit timestamp: `2026-11-29T09:56:32.492313+00:00`. This was a file/receipt/hash audit only. No compiler, emulator, gameplay replay, Git write, deletion, source edit, or original-evidence edit was performed.

## 1. Identity checks

| Check | Fresh result | Source receipt |
|---|---|---|
| R05 changed files in active ROOT | 21/21 match | `/tmp/cliffhanger-r05/github_checkpoint_final/CHANGES_SHA256.json` |
| Local final checkpoint | 106/106 manifest members, and 107/107 files against the prior remote-readback receipt | `CHECKPOINT_SHA256.json`; `github_checkpoint_final_receipt.json` |
| R17 package/compiler/SDK inputs at R05 state | 665/665 match, including exactly 18 adapter changes recorded by the R05 build | `FILES_R17_SHA256.json`; R05 F5 rebuild receipt |
| SDK and prebuilt SDK objects | 357/357 match | Same pinned package manifest and recorded adapter changes |
| R05 compiled-source identity | 100/100 match in each F5, F6, F7 and normal-production receipt | `bench/r05_actor_*/rebuild_receipt.json` |
| R04 compiled-source identity | 98/98 recorded pins match the original R04 manifest in each control | `bench/r04_f{5,6,7}/rebuild_receipt.json`; `FILES_R04_SHA256.json` |
| Native inputs | All current R05 input files match; all surviving R04 inputs match | Each `benchmark_summary.json` and `native/command.json` |
| Native observer | All eight copied/current source identities and each backend library match | Each native `sources/` and `native/host_keys.so` |
| Final results | All six final ERB files and retained final native captures match their hashes | Each native summary |
| Build artifacts | Retained ELF/raw/map/CUE and R05 overlay packages match build receipts | Each rebuild receipt |
| Comparison scripts and generation tools | Original baseline tools match; native comparator matches the final checkpoint copy | `tools_vs_r04` and `comparison_tool` in JSON |

R04 diagnostic BIN files were intentionally removed earlier. `/tmp/cliffhanger-r05/bench/r04_media_cleanup.json` records their exact hashes, which agree with the native-input receipts. This does not prevent comparison of the retained terminal states and timing receipts. R05 final diagnostic BINs remain present and were freshly hashed.

### Runtime, BIOS and toolchain

| Role | Existing validated path | SHA256 |
|---|---|---|
| runtime_launcher | `/tmp/cliffhanger-runtime/AppDir/bin/mednafen` | `b943527d09894d9e41da18d5d8b37ed4bdc1379ea1cb7f745853106aa61a3d25` |
| runtime_executable | `/tmp/cliffhanger-runtime/AppDir/shared/bin/mednafen` | `2a2df36c3a4231b0f9d61c8ebf2ea9fe339fe326ab20a67477170fa4ed8b3242` |
| bios | `/workspace/scratch/dc8b8c2799bc/project_sources/04-mpr-17933.bin` | `96e106f740ab448cf89f0dd49dfbac7fe5391cb6bd6e14ad5e3061c13330266f` |
| sh-none-elf-gcc-8.2.0 | `/tmp/cliffhanger-r05/work/Edward_Randy_R04_7_Fases_Fuentes/sdk/Compiler/LINUX/bin/sh-none-elf-gcc-8.2.0` | `02e24e5ebc1bed33b47138f51491812156c4fc66fd10b85ccd37485de48d75f1` |
| sh-none-elf-objcopy | `/tmp/cliffhanger-r05/work/Edward_Randy_R04_7_Fases_Fuentes/sdk/Compiler/LINUX/bin/sh-none-elf-objcopy` | `63856f30ea7fc230f3eda28a71549c460166feecfa87701ce0df9beef1ffe6a9` |
| JoEngineCueMaker | `/tmp/cliffhanger-r05/work/Edward_Randy_R04_7_Fases_Fuentes/sdk/Compiler/LINUX/Other Utilities/JoEngineCueMaker` | `b45095f165db3262421c055d2807965ca991f0070c40de1fc2f39dbd0c100d9f` |
| JoEngineIsoToBin | `/tmp/cliffhanger-r05/work/Edward_Randy_R04_7_Fases_Fuentes/sdk/Compiler/LINUX/Other Utilities/JoEngineIsoToBin` | `1a6633248c4a7fb38b1e3b835b7a8f27ec0faf99a55e4aff8a00e4f7dcda562c` |
| genisoimage | `/tmp/cliffhanger-r05/work/Edward_Randy_R04_7_Fases_Fuentes/tools/iso/usr/bin/genisoimage` | `fd29f111c051f915d74fe3481fc12f3de1fc6ce09c1a6f7ff3e2dad60ffd177a` |

The extracted runtime and SDK are already usable dependencies by identity. An unavailable original attachment does not require downloading or extracting another copy before R06 work. This audit checked files and hashes, not process startup.

## 2. Reusable native controls

Use these exact directories as the controls. Each contains the summary, manifest, command receipt, final ERB, source copies and retained native checkpoints.

| Stage | Checkpoint | R05 control | R04 control |
|---|---|---|---|
| F5 | `54382_active` | `/tmp/cliffhanger-r05/bench/r05_actor_f5_native` | `/tmp/cliffhanger-r05/bench/r04_f5_native` |
| F6 | `68400_sample` | `/tmp/cliffhanger-r05/bench/r05_actor_f6_native` | `/tmp/cliffhanger-r05/bench/r04_f6_native` |
| F7 | `76201_active` | `/tmp/cliffhanger-r05/bench/r05_actor_f7_native` | `/tmp/cliffhanger-r05/bench/r04_f7_native` |

The corresponding R05 build directories are `/tmp/cliffhanger-r05/bench/r05_actor_f5`, `r05_actor_f6`, and `r05_actor_f7`. The normal build is `/tmp/cliffhanger-r05/bench/r05_actor_production`.

Fresh read-only calls of the unmodified native comparator reproduce the existing R04-to-R05 comparisons:

| Stage | R04 logic ms | R05 logic ms | R05 logic reduction | R05 presented states/s | Exact final ERB SHA256 |
|---|---:|---:|---:|---:|---|
| F5 | 46.975000 | 44.531667 | 5.201348% | 22.021879 | `46d88a1b4fdf2f7e4a44e0649d0d69bb2321edab4d067dd11de632134e0c55c5` |
| F6 | 42.205000 | 41.495000 | 1.682265% | 23.553585 | `becf2ee59b1eee25013e45dbab4625224e3073dd6ae839617ccbdbaa690eb2ff` |
| F7 | 60.786667 | 59.545000 | 2.042663% | 16.541780 | `be6248477192e33e35d86ad3f0f943360a26ea9cc4dfe862718dac715731173e` |

These are bounded native-emulator windows measured by Saturn FRT/VBlank, not new executions, whole-phase averages, or physical-Saturn measurements.

## 3. Preserve literal diagnostic hashes

All six diagnostic renderer wrappers have SHA256 `f1d5006b74a90af11c75ae783ca8067d0f615c011bee135987e47e4b778f7b2a`. The unchanged generator embeds this literal include:

```c
#include "/tmp/cliffhanger-r05/work/Edward_Randy_R04_7_Fases_Fuentes/project/render.c"
```

`build_late_perf.py` and `benchmark.py` derive ROOT from their resolved file locations. Generate R06 diagnostic source through the existing real ROOT. A relocated complete source snapshot changes the wrapper hash; a symlink resolves to its actual destination. The exploratory `/tmp/cliffhanger-r05/actor_native/native_f7` is not the accepted final R05 native control.

Keep `compare_native.py` unchanged. It requires literal BENCH, diagnostic main and renderer hashes, exact final ERB bytes and semantic/workload fields, valid terminal/timing counts, and matching runtime/BIOS/observer/configuration identities. Its role-based environment comparison already permits benign path relocation of inputs without weakening the literal diagnostic checks.

## 4. Reversible candidate integration and host controls

All nine files in `phase567/cpu` were copied independently into `/tmp/cliffhanger-r06/baseline_audit/r05_cpu_originals`. Every copy has a distinct inode and matching SHA256; `r05_cpu_originals/SHA256.json` records the pins. These are exact rollback data. To compile from them, preserve the original `phase567/cpu` relative hierarchy and access to unchanged `project/logic`; place path-adapting test harnesses separately.

An already-built R05 host replay can also be reused:

- Binary: `/tmp/cliffhanger-r05/routes_actor/candidate`.
- SHA256: `4e738bc2107bfbf1b8b39c04632570906c75734ec1b302e64c0129d8881d7d58`.
- Original receipt: `/tmp/cliffhanger-r05/routes_actor/source_receipt.json`; all recorded sources match current ROOT.
- Derived role receipt for R06: `/tmp/cliffhanger-r06/baseline_audit/r05_host_control_receipt.json`. It names R05 explicitly, pins the same binary, and records its original receipt and source provenance.
- Original R04 host control: `/tmp/cliffhanger-r05/current_profile/replay` with `/tmp/cliffhanger-r05/current_profile/receipt.json`.

`verify_routes_r05.py` expects `binary_sha256` and hardcodes “Original R04” into output scopes and labels. The R05 route source receipt uses `candidate_binary_sha256`. An R06 driver must name the actual control correctly; changing only the supplied binary would generate false R04 labels.

Integrate only the selected CPU files after isolated development. Use atomic replacement or unlink-then-copy if a destination has hardlinks; never truncate a shared source inode. Record exact before/after hashes. Rejecting a candidate should restore the independent R05 copies and remove only the newly added candidate files. Keep the renderer, benchmark tools, observer, resources, original manifests and existing evidence unchanged.

### Exact native workflow

Use F5=`54382_active`, F6=`68400_sample`, F7=`76201_active`; replace `{stage}` and `{checkpoint}` below with those values. These commands were inspected and are recommendations, not commands executed by this audit.

```sh
python3 -B /tmp/cliffhanger-r05/work/Edward_Randy_R04_7_Fases_Fuentes/build_late_perf.py --output /tmp/cliffhanger-r06/bench/r06_f{stage} --diagnostic-checkpoint {checkpoint} --benchmark-jobs 600 --benchmark-warmup-jobs 40 --disc
python3 -B /tmp/cliffhanger-r05/work/Edward_Randy_R04_7_Fases_Fuentes/tools/phase567_perf/run_benchmark.py --cue /tmp/cliffhanger-r06/bench/r06_f{stage}/game.cue --elf /tmp/cliffhanger-r06/bench/r06_f{stage}/game.elf --output /tmp/cliffhanger-r06/bench/r06_f{stage}_native --runtime /tmp/cliffhanger-runtime/AppDir --bios /workspace/scratch/dc8b8c2799bc/project_sources/04-mpr-17933.bin --maximum-host-seconds 600 --fast-forward 10
python3 -B /tmp/cliffhanger-r05/compare_native.py /tmp/cliffhanger-r05/bench/r05_actor_f{stage}_native /tmp/cliffhanger-r06/bench/r06_f{stage}_native --output /tmp/cliffhanger-r06/bench/r06_f{stage}_native/paired_r05_comparison.json
python3 -B /tmp/cliffhanger-r05/compare_native.py /tmp/cliffhanger-r05/bench/r04_f{stage}_native /tmp/cliffhanger-r06/bench/r06_f{stage}_native --output /tmp/cliffhanger-r06/bench/r06_f{stage}_native/paired_r04_comparison.json
```

Process one candidate stage at a time to bound space. Validate terminal equality and configuration before interpreting timing. R05 and R04 controls do not need to be rebuilt or rerun for the unchanged workload. If benchmark inputs, diagnostic source, runtime, BIOS, observer or native configuration change, the existing comparator should reject the pairing; resolve that change explicitly rather than waive the check.

For the normal build after candidate selection:

```sh
python3 -B /tmp/cliffhanger-r05/work/Edward_Randy_R04_7_Fases_Fuentes/build_late_perf.py --output /tmp/cliffhanger-r06/bench/r06_production
```

The R05 normal overlay requires 23,972/24,576 bytes, leaving 604 block bytes. Its retained linked-WRAM admission passes with 6,060 auxiliary bytes after the required snapshot. R06 must meet the existing capacity/admission gates; this audit does not establish R06 capacity.

## 5. Space and restricted generated-disc cleanup candidates

Available space at the final baseline audit: `/tmp` 1,280,929,792 bytes; workspace 90,963,968 user-available bytes. Keep new work in `/tmp`.

**Scope updated by the root coordinator:** preserve `/tmp/cliffhanger-r05/actor_native` in its entirety because the previous checkpoint promised its exploratory evidence immutable. Only the six final R05 diagnostic BIN/ISO files below are eligible cleanup candidates. Staging trees and compiler temporary directories remain preserved. No deletion was performed.

| Exact path | Logical bytes | Allocated bytes | SHA256 |
|---|---:|---:|---|
| `/tmp/cliffhanger-r05/bench/r05_actor_f5/game.bin` | 280,835,856 | 280,838,144 | `5b2a777ba0e47c0259a76988b78a4fe0a3788a494daa9a953ee7c8b4933fd773` |
| `/tmp/cliffhanger-r05/bench/r05_actor_f5/game.iso` | 35,565,568 | 35,565,568 | `cdf2c4a61d0441dae6d9a307d61a962886a727d0ed14ec5d92fcda38819cc06c` |
| `/tmp/cliffhanger-r05/bench/r05_actor_f6/game.bin` | 280,835,856 | 280,838,144 | `14b9badeb9719361a4e08bea5ee50f339b6f59da268898b0532a58ca574fbc99` |
| `/tmp/cliffhanger-r05/bench/r05_actor_f6/game.iso` | 35,565,568 | 35,565,568 | `d761fa33b7c284da373c35458d6cfc82f87beda85ae71fc4be20b0d36cb6e298` |
| `/tmp/cliffhanger-r05/bench/r05_actor_f7/game.bin` | 280,835,856 | 280,838,144 | `db79e8b357693906bf02aa7976ca22b2f7951238b46b2754bd8b914eb5603600` |
| `/tmp/cliffhanger-r05/bench/r05_actor_f7/game.iso` | 35,565,568 | 35,565,568 | `5ea85c52c6ea687baffd7386ceb8501be85b791a6dba09da6a9cc5e0f146efc8` |

Total: **949,204,272 logical bytes; 949,211,136 reclaimable allocated bytes (905.24 MiB)**. All six files have one link. The machine-readable candidate list is `/tmp/cliffhanger-r06/baseline_audit/generated_media_cleanup_candidates.json`.

Retention is freshly confirmed. Both `/workspace/scratch/dc8b8c2799bc/deliverables/Edward_Randy_R05_Rendimiento_Incremental.zip` and `/tmp/cliffhanger-r05/Edward_Randy_R05_Rendimiento_Incremental.zip` are 42,388,691 bytes and match SHA256 `ce308248b9c69c3138bd46a5f8487f883ed2879ca2ff946b7d24627ebdeb0c24`. The package receipt records 1144 members. The audit directly compared 51 critical archived evidence files against the retained local files: all match, including every final R05 native summary, manifest, command, final ERB, final capture, build receipt, diagnostics, ELF, map and overlay. The six generated RAW/CUE files were intentionally absent from the original incremental ZIP; they match their build receipts, remain retained locally, and are outside the eligible cleanup paths.

The cleanup manifest lists exact preserved receipt paths, hashes and archive members. Preserve all native trees, original receipts, retained checkpoints, diagnostic folders, ELF/raw/map/CUE, overlay files, capacity reports, source snapshots, ZIPs and the GitHub checkpoint. If the root proceeds with cleanup, use only the six enumerated file paths and record their deletion in a new receipt; do not delete directories.

## 6. GitHub continuity

The prior remote readback receipt records `9c562f32795bc307633048497ab1714c04797efb` on `checkpoint/r05-rendimiento-20261129` in `Misterlaleche/the-Cliffanger-Saturn`, verified at `2026-11-29T07:07:46.129579+00:00`. All 107 local checkpoint files were freshly compared with the remote SHA256 values recorded by that receipt and match. The manifest has 106 members because it does not list itself.

This audit performed no remote branch read and no Git writes. Preserve the existing checkpoint and original receipts; publish eventual R06 source changes and compact verification evidence as a subsequent durable checkpoint. Do not imply this preparation has been pushed.

## Audit artifacts

- `report.json`: complete machine-readable hashes, paths, native comparisons, source checks and cleanup size accounting.
- `report.md`: this reviewable workflow and findings.
- `r05_cpu_originals/`: nine independent exact CPU copies plus `SHA256.json`.
- `r05_host_control_receipt.json`: explicit R05 host-control identity derived from the preserved original receipt.
- `audit.py`: read-only verification routine; its only writes are under this audit directory.
- `generated_media_cleanup_candidates.json`: the six eligible final-R05 disc paths, exact sizes/hashes, and verified retained ZIP/evidence identities.

No further full baseline audit is needed before R06 unless an input changes. The next meaningful validation is the specific candidate’s semantic/capacity gates and new native measurements against these retained controls.
