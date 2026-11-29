# R07 — current profiling and smaller actor dispatch

Intent: continue the authorized performance work from accepted R06, preserving
the seven-phase R04 gameplay, original 68000 core and exact state equivalence.
The 53–55 newly presented states/s target is still a goal, not a current result.

Accepted baseline: Git 9d0293255f759e2ef538429827c405714d16f093. R06 uses a
24,496-byte overlay inside the original 24,576-byte gate (80 bytes free), ABI3
and a 48-byte context. F5/F6/F7 current means are 44.763333,41.776667,53.703333ms.

## Approaches and choices

1. Add a new translated routine immediately. Rejected for now: the old profile
   predates the full actor and the current block has only80 bytes free.
2. Profile current R06 and remove duplicate dispatch code from the shipped
   call graph while retaining the direct prefix test interface. Selected as
   the first bounded change: it is independently checkable and can recover
   room without changing instruction kernels.
3. Change overlay allocation/ABI or game cadence. Not selected: it broadens
   the integration and memory contract without evidence that it is needed.

These are implementation judgments under the user's existing authorization,
not new user requirements. No further permission question is needed.

The observed fullactor ACT_EXT repeatedly resolves immutable instruction ROM
words. A second bounded candidate will replace only those opcode/extension
lookups with a137-word table pinned to the complete World-v3 program and the
existing independent274-byte routine fixture. All indexed operand ROM reads,
RAM/bus operations, guards, retirements and faults remain unchanged. Adopt
only after the current profile confirms material actor cost and native A/B
measurements show an acceptable result. No saving is predicted from a profile.

## Constraints

- ROOT is /tmp/cliffhanger-r05/work/Edward_Randy_R04_7_Fases_Fuentes, an isolated
  extracted tree, not a Git checkout. Root alone integrates by atomic replace.
- All candidate copies are independent files under /tmp/cliffhanger-r07;
  original R05/R06 evidence and the R05 exploratory actor tree are immutable.
- Keep original build/oracle gates, resources, renderer, audio, SDK and core.
- Build final paired diagnostics from the original absolute ROOT; relocating
  it changes the literal renderer wrapper hash and is not an allowed waiver.
- Only parent runs native emulation; no two emulator sessions concurrently.
- Profile inclusive er_fast batches with the original observer semantics.
  Declines exclude the following generic step; report the remaining whole-
  logic time as unassigned, with overhead/cache/FRT limitations.
- Use the active SDK already extracted and verified. Current JoEngine ZIP
  attachment is unavailable; do not claim it has been opened this turn.
- No new playable release disc; internal diagnostic discs may be regenerated
  and reclaimed only after retained evidence checks. No Dropbox.
- Preserve code, docs and receipts in the authorized GitHub checkpoint, and
  report any failure to persist the separate evidence archive accurately.
