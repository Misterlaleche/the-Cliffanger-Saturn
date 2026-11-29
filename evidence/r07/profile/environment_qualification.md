# Frozen profile command-format qualification

**The profile retains its diagnostic state and counter qualification, but it does not have literal command identity with accepted R06. No original strict-comparator PASS is claimed.**

| Run | Recorded `fast_forward` JSON type | Literal Mednafen option |
|---|---|---|
| Accepted R06 | Integer | `-ffspeed 10` |
| R07 diagnostic of R06 | Float | `-ffspeed 10.0` |

Both command records contain 72 tokens. After replacing only the intended per-run diagnostic-disc path with `<diagnostic-disc>`, the sole difference is token 68: `10` versus `10.0`. Decimal interpretation gives the same numerical value, ten. This numerical equality does not meet the original comparator's literal string-equality requirement and is not a claim of full environment identity.

## Why the spelling differs

The frozen harness copies declare `--fast-forward` with `type=float, default=10`. Leaving the option absent retains the integer default. Supplying `--fast-forward 10` converts the value to the float `10.0`. The frozen route builder calls `str(args.fast_forward)` when constructing `-ffspeed`; the actual command JSON records confirm the resulting spellings.

The runtime launcher, emulator executable, BIOS, observer backend and observer source hashes recorded for these runs match; both runs recorded actual Full cache mode. Those facts remain valid. The frozen decoder's `same_actual_runtime_and_bios` check compares the three runtime/BIOS binary hashes, not command-token spellings.

## Scope of the retained PASS records

`profile_result.json` retains the diagnostic decoder PASS: exact final ERB, CPU/Board/input/sound equality, fixed 600/40 measurement contract, terminal ticks, typed profile payload, expected overlay, Full cache and the listed checks. `native_linkage_check.json` retains the exact exporter-to-ELF/capture/ERB links and the production identity check completed before candidate integration. Neither receipt establishes literal command identity or an original strict-comparator PASS.

The original strict comparator was not invoked for this profile as part of this qualification. Its literal-command requirement is not satisfied by the recorded tokens. The parent observed rejection of the analogous split-only comparison and is rerunning final production comparisons with the default option. No gate or harness is changed to accept this spelling difference.

The measured bucket ranking remains a diagnostic observation. No production speedup, calibrated pure-observer overhead or literal environment identity is inferred from it. The reported 7.115 ms/job difference is simply the difference between the two recorded logic means; it is not a controlled production performance comparison.

## Subsequent comparisons and preservation

For subsequent comparisons requiring the original literal environment, **omit `--fast-forward`**, allowing the unchanged default to emit `-ffspeed 10`. The historical profile command remains recorded as executed.

The qualification adds report notes only. Built scripts, observer, board source, schema, input pins, raw profile result and linkage receipt remain byte-identical. Earlier report versions are preserved under `report_history/before_environment_qualification/`. This work reads only frozen profile and accepted-run artifacts; it does not access or recheck the intentionally changed production ROOT.

`environment_qualification.json` contains the exact token difference, recorded binary-hash comparisons, evidence hashes, preserved-input hashes and the explicit non-PASS status of the original literal-command requirement.
