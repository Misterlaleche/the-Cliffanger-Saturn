# Current R06 dispatcher profile: design and handoff

> **Command-format qualification:** accepted R06 used literal `-ffspeed 10`; this diagnostic used `-ffspeed 10.0`, produced by explicitly passing `--fast-forward 10` through the float CLI parser. These option values are numerically equal, but the command tokens are not literally identical. The diagnostic state/decoder and export-linkage checks passed; **no original strict-comparator PASS or literal environment identity is claimed**. See `environment_qualification.json` and `environment_qualification.md`. This run remains diagnostic evidence and makes no production speedup claim.

This directory prepares a fresh diagnostic of the **accepted R06** dispatcher.
It contains no product-code edit. The original production path remains
`/tmp/cliffhanger-r05/work/Edward_Randy_R04_7_Fases_Fuentes`, including when
the original benchmark generator emits renderer source with literal includes.

## Source and build identity

`source_identity.json` pins every file under ROOT except Python bytecode,
including all sources, resources, builders, SDK/toolchain files, bootstrap
objects and evidence. Before preparing, the compiled-source identity must equal
the accepted R06 F7 build receipt. The accepted overlay is 24,496 bytes with
SHA256 `c941847c99624e6b12bcf348cdf26deb12ae6e424e2bd90d22b29cee02e204f2`.

`source_snapshot/phase567/cpu/` contains independent byte copies of every current
CPU file. These are evidence copies, not a relocated build tree. The complete
ROOT identity is checked before and after preparation/build/static verification.
The original builder runs with its original source, resource, renderer, link,
memory and optional disc gates. Only `compile_unit`'s one board-adapter input is
redirected. The diagnostic includes the frozen Board implementation at its
original absolute path and renames only the adapter's public `er_fast` entry to
`er567_profile_inner`, then appends the observer.

No callback, core operation, dispatcher decline contract or input schedule is
changed. In particular, the diagnostic does not execute a declined generic step
itself or convert a decline into success.

## Measurement contract

The original `76201_active` checkpoint, 40 warmup jobs and 600 measured jobs are
retained. The observer is active while `76241 <= board.ticks < 76841`. The parent
runs the original native harness with the actual runtime in Full cache mode,
original BIOS and original typed memory reader. Native acceptance requires the
same final ERB bytes, CPU registers, Board memory, input, sound receipt, completed
job count, joined terminal and displayed terminal as the accepted R06 F7 run.

Schema 3 exports one aligned 576-byte object: four big-endian 32-bit header words
followed by 28 buckets, each containing five unsigned 32-bit words:

| Word | Meaning |
|---|---|
| `calls` | Number of dispatcher calls entering this category |
| `declines` | Calls whose original inner dispatcher returned zero |
| `frt_ticks` | Sum of the per-call 16-bit elapsed FRT residues |
| `max_frt_ticks` | Largest observed elapsed residue |
| `legacy_candidate_calls` | Calls whose entry PC belongs to the conservative legacy bitmap |

The magic is `0x45525037`, version is `3`, and the gate is `[76241, 76841)`.
The first 27 slots preserve the prior observer's category ordering except that
slot 22 is narrowed to `[0x62B56, 0x62C68)`. Slot 27 covers
`[0x62C68, 0x63000)`. The narrowed window contains all 77 R06 full-actor heads;
it is a range bucket, not an assertion that each call was an admitted head or
successfully used the overlay. `categories.json` specifies every category.
The decoder reports calls/job, declines/job, legacy membership, mean time/call,
inclusive ms/job, share of measured inner time and maximum residue.

## Timing and attribution limits

The observer times the original inner dispatcher only. Batches are **inclusive**
and classified by their **entry PC**: a translated batch can execute instructions
or helpers from other ranges. This is not exclusive function or instruction
attribution, and bitmap membership does not establish which translator handled
a call.

The FRT divider is 32. The established conversion is exactly
`39018 / 32768` microseconds per FRT tick (about 839,817.520 Hz), so a full
65,536-tick period is 78.036 ms. Each inner call must finish in less than one
period for `(end-start) & 0xffff` to be an unambiguous elapsed time. A small
maximum residue alone cannot prove that no complete wrap occurred. The original
whole-logic timer uses its existing wrap-extension and invalid-clock gates;
those are not replaced by this observer.

FRT reads mask interrupts briefly and read high byte before low byte, matching
the SDK. The measured interval includes partial read/call overhead. Category
classification, the extra conservative-bitmap lookup and the uncached counter
updates are outside each interval, but change cache warmth and contention.
Every call is observed; there is no sampling interval. Counters are accumulated
over all 600 jobs, not extrapolated from the old R05 profile.

`m68k_execute` calls `er_fast` only when the CPU is not stopped and no higher
unmasked interrupt is pending. An inner decline is followed by the original
separate `m68k_step`; that generic cost is outside the interval. Stopped and
interrupt paths can bypass the observer. Therefore whole-logic time minus the
sum of inner intervals is **unassigned instrumented time**, including generic
core, core-loop and Board work plus observer overhead. It must never be labeled
as a measured generic-core subtotal.

An outer `m68k_execute` wrapper could narrow the unassigned region, but would
still include loop and observer overhead. A generic-step wrapper would require
careful handling of same-translation-unit calls/LTO and nested steps inside
accelerated batches. Moving a declined step into `er_fast` would alter the
dispatcher contract and require new host-stream and exception/stopped-path
proofs. None of these optional mechanisms is part of this primary diagnostic.

The accepted uninstrumented R06 run measures 53.703333 ms/logic job and
18.314114 new states/emulated second. Its timing remains separate from this
instrumented diagnostic. The older R05 `profile02` numbers (including its actor
subtotal) are historical evidence only; they are neither reused as current R06
residuals nor used as count-equality gates. The copied `prior_tools/` files
preserve the observer's provenance without relying on their relocated source
snapshot.

## Static verification and native acceptance

`verify_prepared.py` compiles the diagnostic adapter with the exact accepted R06
SH-2 compiler command, then links it against pinned read-only accepted R06
objects. It invokes the original memory gate, verifies the ELF's typed object
size and initialized schema, exercises malformed binary-payload rejection, and
checks all production files and link inputs again. It creates no disc and runs
no emulator. Its memory result estimates the diagnostic resident footprint;
the later full original build must independently pass all original gates.

The native decoder requires a successful full build receipt and compares only
against `/tmp/cliffhanger-r06/bench/actor_f7_native`. It also verifies actual
runtime and BIOS hashes, Full cache mode, ELF/capture identity, loaded code,
joined/displayed terminal, accepted overlay identity, zero invalid clocks and
zero omitted states. No native result exists until the parent performs the
commands below and decoding passes.

## Commands

Preparation, already within the assigned scope:

```sh
python -B /tmp/cliffhanger-r07/profile/build_profile.py --prepare-only
python -B /tmp/cliffhanger-r07/profile/verify_prepared.py --output /tmp/cliffhanger-r07/profile/static01
```

After the parent has finished space cleanup, use a fresh output directory for
the original full build and disc. The builder refuses input drift or an existing
output directory; it does not silently refresh the frozen input receipt.

```sh
python -B /tmp/cliffhanger-r07/profile/build_profile.py --output /tmp/cliffhanger-r07/profile/build01 --disc
python -B /tmp/cliffhanger-r05/work/Edward_Randy_R04_7_Fases_Fuentes/tools/phase567_perf/run_benchmark.py --cue /tmp/cliffhanger-r07/profile/build01/game.cue --elf /tmp/cliffhanger-r07/profile/build01/game.elf --output /tmp/cliffhanger-r07/profile/native01 --runtime /tmp/cliffhanger-runtime/AppDir --bios /workspace/scratch/dc8b8c2799bc/project_sources/04-mpr-17933.bin --maximum-host-seconds 900 --fast-forward 10
python -B /tmp/cliffhanger-r07/profile/decode_profile.py --build /tmp/cliffhanger-r07/profile/build01 --native /tmp/cliffhanger-r07/profile/native01 --baseline /tmp/cliffhanger-r06/bench/actor_f7_native
```

The generated `profile_result.json` and `profile_report.md` must be read together
with the native benchmark summary. A static pass does not establish native
correctness, and a native diagnostic profile does not establish a production
speedup or physical-Saturn timing.

## Qualification of the historical native command

The native command above is preserved as actually executed. Its explicit `--fast-forward 10` produced the lexical token `10.0`. For subsequent comparisons requiring the original literal environment, omit `--fast-forward` and retain the untouched integer default `10`. The frozen decoder and original comparator/harness are unchanged.
