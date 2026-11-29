# R06 continuous native campaign: preflight checkpoint

**Status at this checkpoint: RUNNING. Campaign acceptance: PENDING.**

This text-only checkpoint preserves the frozen observer and preflight evidence
for one ordinary Mednafen boot of exact R06 commit
9d0293255f759e2ef538429827c405714d16f093. It does not claim that the continuous
campaign has passed. The parent operator has launched run01; the final combined
continuity_result.json is not part of this checkpoint.

## Preserved evidence

- continuity_tools/: frozen launcher, monitor, tests, inherited runtime sources,
  exact derivation receipt, author delivery manifest and usage notes.
- REVIEW.md: independent preparation review and 29 passing focused Python tests.
- environment.json and source_receipt/: exact R06 reconstruction and environment
  identity receipts. Source reconstruction PASS is distinct from native success.
- build_evidence/: ordinary production build, memory and resource receipts.
  Build success is distinct from a completed campaign.
- run01/: launch plan, source binding and exact emulator command captured after
  launch. Their local absolute paths identify this execution environment.
- CONTENTS_SHA256.json: byte counts, SHA-256 and Git blob identities for this
  folder, excluding the manifest itself to avoid a recursive digest.

The monitored endpoint is title, menu, F1 through F7, original credits including
presented scene 0x78, original final reset and FINISHED, menu, and a new F1 game
with at least 300 ticks and advancing presentation. Game over is not completion.
The launcher permits neither savestate loads nor diagnostic or partial starts.
Sound remains enabled with SDL dummy output, without a full-length WAV.

This folder contains no game BIN/ELF, BIOS, ROM, emulator executable, savestate or
full original source dump. The compressed whole-tree inventory remains local;
its exact hash and 17,594-file reconstruction are identified by the receipt.
Reproduction requires the separately held original source/assets, SDK, runtime,
BIOS and inventory. This is a provenance checkpoint, not a standalone disc kit.

Published only under validation/r06_continuous on branch
validation/r06-continuous-campaign. Existing R06 repository files are preserved.
The checkpoint does not change main or any running input.
