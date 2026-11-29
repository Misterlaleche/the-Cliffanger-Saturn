# Detailed native F7 dispatch profile (diagnostic only)

The profile uses the same dense-dispatch overlay as profile 1 and the captured pre-fusion source tree. The final ERB, CPU/Board/input/sound receipt and exact 600-job terminal match the unchanged R04 benchmark: **PASS**.

| Entry category | Calls | Declines | Legacy candidates | Inner ms/job | Share of measured fast time | Max residue ms |
|---|---:|---:|---:|---:|---:|---:|
| actor_62b56_62fff | 9251 | 0 | 0 | 10.9329 | 20.02% | 1.4336 |
| scroll_long | 12585 | 0 | 0 | 5.4156 | 9.92% | 0.4441 |
| actor_60510_60fff | 4664 | 160 | 0 | 4.6104 | 8.44% | 2.8304 |
| graphics_b000_bfff | 30517 | 11400 | 13355 | 4.2943 | 7.87% | 0.5858 |
| graphics_9000_9fff | 35400 | 4200 | 28800 | 3.7706 | 6.91% | 1.1098 |
| geometry_2000_2fff | 3479 | 0 | 1757 | 3.4305 | 6.28% | 2.9923 |
| sprite_c000_cfff | 47847 | 0 | 47844 | 2.9641 | 5.43% | 4.0187 |
| scroll_map_other_5d000_5ffff | 1529 | 0 | 0 | 2.3326 | 4.27% | 1.9719 |
| actors_57000_58fff | 3649 | 664 | 0 | 2.1610 | 3.96% | 2.4684 |
| map_pairs | 2349 | 0 | 0 | 1.8446 | 3.38% | 2.2493 |
| graphics_a000_afff | 19799 | 1179 | 19166 | 1.8138 | 3.32% | 0.2989 |
| sprite_d000_dfff | 45250 | 685 | 43838 | 1.8016 | 3.30% | 1.7504 |
| actors_61000_61fff | 4311 | 0 | 1212 | 1.6738 | 3.07% | 1.0967 |
| collision | 3290 | 590 | 0 | 1.6293 | 2.98% | 2.1040 |
| loop_9b40 | 16200 | 0 | 16200 | 1.2805 | 2.35% | 0.0976 |
| loop_b0dc | 9600 | 4800 | 0 | 1.1113 | 2.04% | 0.1560 |
| actors_73000_73fff | 7217 | 5400 | 0 | 0.7602 | 1.39% | 2.3850 |
| sprite_e000_efff | 25736 | 60 | 25586 | 0.7046 | 1.29% | 0.1869 |
| low_misc_below_9000 | 7490 | 2696 | 3142 | 0.6386 | 1.17% | 0.1119 |
| actors_1b000_1cfff | 8124 | 2534 | 7452 | 0.5999 | 1.10% | 0.4132 |
| actors_62000_62b55 | 1543 | 6 | 1425 | 0.3929 | 0.72% | 1.6599 |
| other_generic_candidate | 1048 | 40 | 0 | 0.2504 | 0.46% | 1.8504 |
| other_legacy_candidate | 3327 | 0 | 3327 | 0.1690 | 0.31% | 1.4979 |
| scroll_setup_5c000_5cfff | 8 | 0 | 0 | 0.0168 | 0.03% | 1.2705 |
| scroll_word | 0 | 0 | 0 | 0.0000 | 0.00% | 0.0000 |
| actors_60000_6050f | 0 | 0 | 0 | 0.0000 | 0.00% | 0.0000 |
| actors_74000_74fff | 0 | 0 | 0 | 0.0000 | 0.00% | 0.0000 |

Measured fast-dispatch intervals sum to 54.5994 ms/job. The instrumented whole-logic mean is 68.1850 ms/job; their 13.5856 ms/job difference includes original-core fallbacks, Board work and observer overhead.

## Interpretation limits

- Timed regions include timer-call cost and altered cache/contention from instrumentation; no production speedup is claimed.
- The category is the entry PC of a whole er_fast batch; generic execution may run into other address ranges inside it.
- A declined er_fast excludes the subsequent original m68k_step; outside-fast residual also includes Board work and observer overhead.
- Each call uses a 16-bit FRT delta; a complete 65536-tick wrap within one call would undercount. Maximum residues do not independently prove absence of such wraps.
- Conservative legacy membership is counted, not actual successful legacy handling; the bitmap can have false positives.
- The classification reads the existing legacy bitmap before timing and may warm its cache line. Treat profile shares as diagnostic observations.
- Counter writes use uncached aliases; ordinary guest CPU and Board writes occur only inside the unchanged inner dispatcher.
- These measurements run under Mednafen Full cache, not a physical Saturn.

## Evidence

- `profile_inputs.json`: exact source identities, category definitions, timer implementation and unchanged build gates.
- `build01/rebuild_receipt.json`: actual compiler/linker/disc commands.
- `profile_result.json`: decoded counters, all final-state checks and source/capture identities.
- `native01/benchmark_summary.json`, `final.erb`, `final.json`: qualified original fixed-input native harness outputs.
