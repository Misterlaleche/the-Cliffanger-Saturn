# R06 continuous campaign: intermediate checkpoint

Captured UTC: 2026-11-29T23:26:30.712749+00:00

**Campaign status: RUNNING. Campaign acceptance: PENDING.**

The same run01 has observed and qualified F1, F2, F3 and F4 in order. At the
captured progress observation, the game was in phase 4,
Board tick 41080, displayed tick 41080,
after 3171.912 host seconds. The monitor was
PLAY, completed=false and failed=false. These are snapshot values,
not a statement about the process after the capture time.

F5-F7, original credits, final return and a new F1 game remain unverified in
this checkpoint. No full-campaign success is claimed. The original preflight
checkpoint remains intact at commit cc387ce14d7bfc93cface2d92aef9922b9f7cc3d.

## Added textual evidence

- ../run01/continuity_milestones.jsonl: complete recorded milestone lines,
  including qualified active phases 1, 2, 3 and 4 with source/display ticks.
- ../run01/progress.json and continuity_progress.json: valid JSON snapshots
  of the ordinary controller and independent continuity monitor.
- ../ops/: two storage-operation helpers, their two focused test files and
  the immutable-milestone offload receipt captured at this checkpoint.
- CONTENTS_SHA256.json: exact byte counts, SHA-256, Git blob identities and
  per-file capture timestamps, excluding this manifest itself.

The operator reported eight focused storage-helper tests passing, followed by
offload of 23 already completed milestone files and a successful evidence
mirror. The captured offload receipt reports 1
files moved in that invocation, 0 issues and
42889216 bytes of original
inode allocation unlinked. Its filesystem free-space delta is separately
reported because other processes can affect that number. Completion of a
storage operation does not mean completion of the game.

The operation copies only completed files enumerated in milestone JSONL records,
verifies exact bytes and hashes, records authorization, then atomically replaces
their old names with links to the owned /dev/shm directory. The mirror admits
only individually authorized links with matching target, ownership, bytes and
hash. It does not alter active checkpoints, emulator state or game inputs.

Only the listed UTF-8 text files were read for publication. A JSONL snapshot is
limited to complete lines present in its bounded read; any omitted partial tail
is recorded in the manifest. Files are individually consistent snapshots, not
an atomic snapshot of the whole running process. No symlink targets, savestates,
BIN, ELF, BIOS or ROM payloads are included. No frozen source or active output
was modified by the publisher. This commit adds only new validation files.
