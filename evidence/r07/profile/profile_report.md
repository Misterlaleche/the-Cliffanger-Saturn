# Current R06 native F7 dispatcher profile — diagnostic only

> **Command-format qualification:** accepted R06 used literal `-ffspeed 10`; this diagnostic used `-ffspeed 10.0`, produced by explicitly passing `--fast-forward 10` through the float CLI parser. These option values are numerically equal, but the command tokens are not literally identical. The diagnostic state/decoder and export-linkage checks passed; **no original strict-comparator PASS or literal environment identity is claimed**. See `environment_qualification.json` and `environment_qualification.md`. This run remains diagnostic evidence and makes no production speedup claim.

Accepted R06 source and overlay identity, exact 600-job terminal, final ERB and CPU/Board/input/sound equality against accepted R06: **PASS**.

The original checkpoint is `76201_active`; 40 warmup jobs precede 600 measured jobs. The gate is `[76241, 76841)`, actual runtime cache mode is Full, and profile schema 3 has 28 entry-PC categories.

| Entry category | Calls/job | Declines/job | Legacy candidates | Inner ms/job | Share of measured inner time | Max residue ms |
|---|---:|---:|---:|---:|---:|---:|
| actor_full_window_62b56_62c67 | 15.418 | 0.000 | 0 | 4.6219 | 9.75% | 0.5954 |
| actor_60510_60fff | 7.773 | 0.267 | 0 | 4.6099 | 9.73% | 2.8292 |
| scroll_long | 20.975 | 0.000 | 0 | 4.4268 | 9.34% | 0.3846 |
| graphics_b000_bfff | 50.862 | 19.000 | 13355 | 4.3307 | 9.14% | 0.5894 |
| graphics_9000_9fff | 59.000 | 7.000 | 28800 | 3.7828 | 7.98% | 1.1181 |
| geometry_2000_2fff | 5.798 | 0.000 | 1757 | 3.4055 | 7.19% | 2.9804 |
| sprite_c000_cfff | 79.745 | 0.000 | 47844 | 2.9879 | 6.30% | 4.0116 |
| scroll_map_other_5d000_5ffff | 2.548 | 0.000 | 0 | 2.3355 | 4.93% | 1.9778 |
| actors_57000_58fff | 6.082 | 1.107 | 0 | 2.1575 | 4.55% | 2.4708 |
| graphics_a000_afff | 32.998 | 1.965 | 19166 | 1.8446 | 3.89% | 0.3013 |
| sprite_d000_dfff | 75.417 | 1.142 | 43838 | 1.8311 | 3.86% | 1.7528 |
| map_pairs | 3.915 | 0.000 | 0 | 1.7658 | 3.73% | 2.1576 |
| collision | 5.483 | 0.983 | 0 | 1.6794 | 3.54% | 2.0993 |
| actors_61000_61fff | 7.185 | 0.000 | 1212 | 1.6652 | 3.51% | 1.0860 |
| loop_9b40 | 27.000 | 0.000 | 16200 | 1.2706 | 2.68% | 0.0976 |
| loop_b0dc | 16.000 | 8.000 | 0 | 1.1106 | 2.34% | 0.1536 |
| actors_73000_73fff | 12.028 | 9.000 | 0 | 0.7595 | 1.60% | 2.3898 |
| sprite_e000_efff | 42.893 | 0.100 | 25586 | 0.7114 | 1.50% | 0.1917 |
| low_misc_below_9000 | 12.483 | 4.493 | 3142 | 0.6462 | 1.36% | 0.1119 |
| actors_1b000_1cfff | 13.540 | 4.223 | 7452 | 0.6015 | 1.27% | 0.4132 |
| actors_62000_62b55 | 2.572 | 0.010 | 1425 | 0.4025 | 0.85% | 1.6908 |
| other_generic_candidate | 1.747 | 0.067 | 0 | 0.2533 | 0.53% | 1.8456 |
| other_legacy_candidate | 5.545 | 0.000 | 3327 | 0.1747 | 0.37% | 1.4991 |
| scroll_setup_5c000_5cfff | 0.013 | 0.000 | 0 | 0.0168 | 0.04% | 1.2705 |
| scroll_word | 0.000 | 0.000 | 0 | 0.0000 | 0.00% | 0.0000 |
| actors_60000_6050f | 0.000 | 0.000 | 0 | 0.0000 | 0.00% | 0.0000 |
| actors_74000_74fff | 0.000 | 0.000 | 0 | 0.0000 | 0.00% | 0.0000 |
| actor_other_62c68_62fff | 0.000 | 0.000 | 0 | 0.0000 | 0.00% | 0.0000 |

Measured inner dispatch intervals total 47.3916 ms/job. Instrumented whole logic averages 60.8183 ms/job. The unassigned remainder is 13.4267 ms/job and includes generic/core/Board work and observer overhead.

The accepted uninstrumented R06 logic measurement is 53.703333 ms/job. It is a separate production-performance baseline; diagnostic category shares are not assumed to apply to it.

## Interpretation limits

- Timed regions include partial FRT read overhead and altered cache/contention caused by instrumentation. No production speedup is inferred.
- Each category is the entry PC of an inclusive er_fast batch; execution inside the batch can reach other PC ranges and generic helpers.
- The full-actor bucket covers 62B56..62C67, which contains 77 admitted heads. It does not by itself prove successful overlay admission and would include any non-head entries in that range.
- Declined er_fast calls exclude the following original m68k_step. IRQ/stopped paths can bypass er_fast entirely. Unassigned time includes those paths, Board/core-loop work and observer overhead; it is not a measured generic-core subtotal.
- The 16-bit FRT delta requires every individual inner call to finish in less than 78.036 ms. Maximum residues cannot prove the absence of a complete wrap. The original whole-logic wrap extension is unchanged.
- Conservative legacy bitmap membership is counted, not actual successful legacy handling. False positives are possible.
- Classification reads the existing legacy bitmap before timing and can warm its cache line. Classification and uncached counter updates remain outside the measured intervals.
- All five bucket counters are unsigned 32-bit totals. The observation ABI is explicit; no sampled stack attribution or instruction-exclusive timing is claimed.
- Counter writes use uncached aliases. Board, core, callbacks, generic scheduling, input schedule and overlay code retain original implementations.
- These are Mednafen Full-cache observations, not physical-Saturn measurements.
- The old R05 profile is retained only as tool provenance. Its timings and counts are neither reused as R06 residuals nor required to match this profile.

## Evidence

- `source_identity.json` and `source_snapshot/phase567/cpu/`: complete input identities and independent accepted R06 CPU source copies.
- `profile_inputs.json`: schema, frequencies, exact source pins, timer policy and original build gates.
- `build01/rebuild_receipt.json`: actual original-builder compiler/linker/resource/disc commands.
- `profile_result.json`: typed counters, exact-state checks and source/capture identities.
- `native01/benchmark_summary.json`, `final.erb`, `final.json`: original fixed-input native harness outputs.
