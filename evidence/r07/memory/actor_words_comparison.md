# Actor words with and without selector split

The combined candidate passes the unchanged SH2 overlay/package gates at
**24,216 bytes**, leaving **360 bytes** within the existing 24,576-byte block.
The actor-word candidate alone fails the unchanged packer; no oversized
package was written.

| Candidate | Executable bytes | Image/memory bytes | Relocations | Package requirement | Free bytes | Gate |
|---|---:|---:|---:|---:|---:|---|
| Accepted R06 | 22,484 | 24,268 | 41 | 24,496 | 80 | Pass |
| Selector split only | 21,948 | 23,732 | 38 | 23,948 | 628 | Pass |
| Actor words only | 22,464 | 24,524 | 44 | 24,764, ELF/format-derived | -188 | Fail |
| **Combined** | **21,928** | **23,988** | **41** | **24,216, actual package** | **360** | **Pass** |

Actor words add a net 268 bytes to either source layout: executable code is
20 bytes smaller, read-only data/alignment grows by 276 bytes, and three
additional relocation records cost 12 bytes. The combination retains a net
280-byte saving relative to accepted R06.

## Exact rejection for actor words alone

The linker produced a retained ELF, but the original packer stopped at
`ValueError: allocation budget exceeded`. Its first allocation check sees
24,524 bytes of memory plus the unchanged 64-byte header = **24,588 bytes**,
already 12 bytes above the reservation.

The original `Elf` reader and the retained 44 `R_SH_DIR32` records give the
exact format-derived package requirement of **24,764 bytes**, 188 over the
block. This number describes the rejected ELF's storage requirement; no
package was generated, no package SHA exists, and no gate was relaxed.

Rejected ELF SHA-256:
`839fa13cf706cdee8e39cf92cb5bb66299f4c2a47952eac88ca01e849af4c451`.

## Combined source and build

The independent combined CPU candidate is at:

`/tmp/cliffhanger-r07/memory/combined/phase567/cpu`

It copies the parent's actor-word candidate CPU directory and replaces only
its overlay source with the already validated selector-split overlay. Relative
to R06, its changed/new CPU files are:

- `er567_overlay.c`: portable selector split.
- `er567_actor_full.inc`: parent's actor-word lookup change.
- `er567_actor_words.inc`: parent's generated immutable instruction words.

The parent input, selector-split input, new copies, and ROOT were hashed before
and after each build and remained unchanged. Both frozen object hashes equal
the accepted R06 values. Original global flags, builder, linker, packer, ABI
3/48, and memory limit were used. No emulation or runtime measurement was
performed by this follow-up.

Parent-directed semantic validation is separate from these size measurements.
The 13 original-test results in the earlier memory report apply to the split
alone, not automatically to this combined source.

## SHA-256 pins

| Combined artifact | SHA-256 |
|---|---|
| Actual package | `f36f3efce777ed76b09232146983038b49b1ab71c474d92c401fd023423b27e6` |
| Linked ELF | `da87f7f81203d300c2b94e81bdc2d058df00d8582b7af26d1e58423278e9b5f0` |
| CPU patch against R06 | `e1814dd7a1d39807fab186f3c6dd083c9aba8b63b1bd33647be1317f110e41b1` |
| `er567_overlay.c` | `a14e48170905b7b444ba181f50f8fe350d60140bdc47481b23e91851165c734b` |
| `er567_actor_full.inc` | `5ec0e2cd9f15e2fdcf8503e600adac07f6e21bd25453b19a9833d1164818b2bb` |
| `er567_actor_words.inc` | `16907675b22e66f7149d901bc52355c8c2f2fc35c31a32eea61ed60a8ca58faa` |

## Evidence

- `actor_words_comparison.json`: machine-readable comparison.
- `actor_words_only/size_result.json`: exact gate failure, rejected ELF metrics,
  input hashes, and unchanged frozen hashes.
- `actor_words_only/build/4.stderr.log`: original packer traceback.
- `combined/size_result.json`: passing measurements and source pins.
- `combined/candidate.patch`: three-file CPU patch against accepted R06.
- `combined/build/build.json`: original builder receipt and exact commands.
- `combined/build/S2CPU.manifest.json`: actual package and ABI gate receipt.
- Each candidate's `capture.json`, command logs, ELF, map and symbol listing.
- `measure_actor_words.py`: isolated copying and original-build runner.

All earlier memory candidates, reports and their outputs remain retained.
