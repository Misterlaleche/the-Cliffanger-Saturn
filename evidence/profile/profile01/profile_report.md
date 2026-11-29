# Native F7 dispatch profile (diagnostic only)

The final ERB, CPU/Board/input/sound receipt and exact 600-job terminal match the unchanged R04 benchmark: **PASS**.

| Entry category | Calls | Declines | Inner ms/job | Share of measured fast time | Max residue ms |
|---|---:|---:|---:|---:|---:|
| other_fast_dispatch | 216456 | 29024 | 41.8791 | 77.39% | 3.9866 |
| scroll_long | 12585 | 0 | 5.3305 | 9.85% | 0.4358 |
| map_pairs | 2349 | 0 | 1.6430 | 3.04% | 2.1124 |
| collision | 3290 | 590 | 1.6205 | 2.99% | 2.0921 |
| loop_9b40 | 16200 | 0 | 1.2930 | 2.39% | 0.0976 |
| sprite_ce68_d152 | 43733 | 0 | 1.2263 | 2.27% | 1.5170 |
| loop_b0dc | 9600 | 4800 | 1.1189 | 2.07% | 0.1548 |
| scroll_word | 0 | 0 | 0.0000 | 0.00% | 0.0000 |

Measured fast-dispatch intervals sum to 54.1112 ms/job. The instrumented whole-logic mean is 66.4550 ms/job; their 12.3438 ms/job difference includes original-core fallbacks, Board work and observer overhead.

## Interpretation limits

- Timed regions include timer-call cost and altered cache/contention from instrumentation; no production speedup is claimed.
- The category is the entry PC of a whole er_fast batch; generic execution may run into other address ranges inside it.
- A declined er_fast excludes the subsequent original m68k_step; outside-fast residual also includes Board work and observer overhead.
- Each call uses a 16-bit FRT delta; a complete 65536-tick wrap within one call would undercount. Maximum residues do not independently prove absence of such wraps.
- Counter writes use uncached aliases; ordinary guest CPU and Board writes occur only inside the unchanged inner dispatcher.
- These measurements run under Mednafen Full cache, not a physical Saturn.

## Evidence

- `profile_inputs.json`: exact source identities, category definitions, timer implementation and unchanged build gates.
- `build01/rebuild_receipt.json`: actual compiler/linker/disc commands.
- `profile_result.json`: decoded counters, all final-state checks and source/capture identities.
- `native01/benchmark_summary.json`, `final.erb`, `final.json`: qualified original fixed-input native harness outputs.
