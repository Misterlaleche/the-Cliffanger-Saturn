# R06 compact collision metadata — implementation handoff

**Task 1 is complete.** The isolated candidate preserves the decoded collision
corpus and passes the existing semantic checks while reducing the linked SH2
package by **1,792 bytes**. Native performance is pending separate measurement;
this report makes no speed or adoption claim.

## Delivered changes

The four code/test files are stable under `portable/`; their exact before/after
hashes are in `integration_manifest.json` and `portable_sources.json`.

- `phase567/cpu/er567_collision.inc`: replace table reads with joint-token
  handler/opcode reads and dictionary access for every extension word.
- `phase567/cpu/er567_collision_compact.inc`: generated 1,107 byte tokens,
  144 handler bytes and 144 16-bit original words, with one word accessor.
- `tools/phase567_perf/gen_collision_compact.py`: use the unchanged independent
  dispatch generator's pinned ROM and boundary contract; intern `(handler,word)`
  pairs deterministically by first occurrence.
- `tests/test_stage567_collision_compact.py`: execute compiled C metadata,
  reconstruct all slots, enforce the smaller storage budget and reject altered
  inputs before replacing output.

Optional project documentation is at
`portable/docs/r06_collision_compact.md` (SHA-256
`d5048234cc6a031926d57e501e46d8691b106f4bb6808746a8426f79f5378968`).

The old word/handler includes, old generator, original boundary fixture and
original collision oracle remain byte-for-byte unchanged. The original
operation bodies, state publication, address validation, cycle accounting and
bus helpers are unchanged. The generated key includes the handler, so an
opcode value appearing in an extension slot cannot acquire instruction
admission through interning.

## Verification evidence

| Check | Observed result | Evidence |
|---|---|---|
| Meaningful RED | Real R05 data decodes all 1,107 slots exactly, then fails storage at 3,321 > 1,600 bytes | `red/{receipt.json,stderr.log}` |
| Baseline semantic oracle | Two original tests passed, including all four collision route windows | `baseline_oracle/{receipt.json,stderr.log}` |
| New metadata contract | Five tests passed; 144 pairs, 693 admitted heads, 414 declined slots, 1,539 raw array bytes | `green/data_receipt.json`, `green/data_1.stderr.log` |
| Candidate regression modules | **22/22 tests passed** in seven modules; no CPU source changed during the run | `green/{module_receipt.json,modules.stderr.log,module_input_sha256.json}` |
| Isolated SH2 build | Original compiler flags, linker script, packer and 24,576-byte gate passed | `green/overlay/build.json`, `green/overlay/S2CPU.manifest.json` |
| Frozen object identities | Original and renamed frozen objects equal retained R05 hashes | Build receipts |

The seven modules are the six unchanged R05 actor-prefix/gateway, collision
CPU, collision dispatch, original CPU, map CPU and scroll-fusion modules plus
the new compact module. The collision test retains its F5 `54382–55282`, F6
`68400–69300`, F7 `79200–80100` and cold-F6 `70500–70618` windows. Its CPU,
Board/device, ordered data-access, cycle-debt and raw fault-latch comparisons
run against the original interpreter. The repository-wide final suite is
owned by root after integration; this agent did not claim to run it.

## Exact linked result

| Metric | Accepted R05 | Compact candidate | Difference |
|---|---:|---:|---:|
| Required package bytes | 23,972 | **22,180** | **−1,792** |
| Memory image bytes | 23,808 | 22,016 | −1,792 |
| Executable bytes | 20,380 | 20,372 | −8 |
| Relocation records | 25 | 25 | 0 |
| Margin within existing block | 604 | **2,396** | +1,792 |

The data reduction is 1,782 bytes; generated code is 8 bytes smaller, and
alignment accounts for another 2 bytes. This is a measured artifact-size
result, not an inference from source length. The package SHA-256 is
`4722805ea592dd669a054238c638106b025a47b4172169d8831420c53ef1c079`.

## Scope and next gate

The implementation was prepared in the independent candidate tree, with
`candidate/project` used only as a read-only dependency. Root subsequently
announced and performed its own atomic four-file integration; its receipt is
`/tmp/cliffhanger-r06/compact_integration.json`. The final observation of ROOT
matches that expected collision source change, while all other protected
pre-existing inputs remain unchanged. This agent performed no ROOT mutation,
resident build or native run.

The compact lookup introduces an additional dependency in metadata reads.
Smaller data and slightly smaller code do not establish its native cost.
Root's next gate is the compact-only normal memory/build validation and
F5/F7 native comparison before combination with the broader actor executor.
