# V4: exact common-object entry filter

`er_native_object_heads.inc` contains a 137-byte read-only bitmap and
`static inline int er_native_objects_entry(unsigned pc)`. It recognizes exactly
the 78 `case` heads of the immutable V3 actor-word kernel, SHA-256:

```text
79b6f2e3c352906a31982d231413d5c5574b825a4dcd7f2a2d1e9d230889a852
```

The generated filter SHA-256 is:

```text
2d5c7567279c03d6845d74c40f63df420860c7e3063eb9ea03ec8e2c5bd97776
```

The parent task's host profile counted 29,155 V1 calls in F7, of which 23,607
were PCs without a case. They necessarily return zero after paying the helper
prologue. This filter eliminates those impossible calls before entering V3.
It does not alter the kernel, budget admission, CPU checks, trust policy or
the batch's original retirement tail. Native performance remains the parent's
measurement; this directory makes no V4 speed or adoption claim.

## Integration

Include this header where the resident object kernel is enabled, before
`er09_run`. The intended ordered condition is:

```c
if (er_native_objects_entry(pc) &&
    er_scale_resident_enabled() &&
    er_native_objects(pc))
    goto retired;
```

The parent owns this source change. This task has not edited product source or
any of the three existing body headers.

## Index and safety

The bitmap index is `(pc - 0x60510u) >> 4`. The selected bit is
`1u << ((pc >> 1) & 7u)`. Before any table read the function rejects odd PCs and
unsigned offsets greater than or equal to `0x882u`.

Because the subtraction is unsigned 32-bit and this interval does not cross
zero, an offset below `0x882` implies a raw PC in `[0x60510, 0x60d92)`.
The largest admitted even offset is `0x880`, so its table index is 136. All
other accepted indices are smaller. Thus exactly 137 bytes suffice; odd values,
raw high-address aliases and both range fringes cannot access the table.

The default `ER_NATIVE_OBJECT_HEAD_BYTE` macro is a direct const-byte read. The
standalone test overrides only that read to assert its index, count accesses,
and return the same byte. Production has no test counter or callback.

## Reproduction

The generator extracts `case` addresses from a kernel that must match the V3
hash, asserts 78 unique even heads in the intended interval, and writes the
header plus `er_native_object_heads.manifest.json`.

```sh
python3 make_object_heads.py
python3 run_heads_oracle.py --label heads_green
python3 run_heads_oracle.py --label heads_negative_missing --mutant missing
python3 run_heads_oracle.py --label heads_negative_extra --mutant extra
```

Both tools accept `--kernel`; the generator accepts `--output`, and the test
accepts `--candidate`. Defaults resolve beside the script, with no recovery-tree
path or ROM dependency. Each test copies its candidate and the independent C
oracle before building, records input hashes and exact commands, and verifies
that the copied inputs and V3 kernel remain unchanged.

The independent oracle uses a literal list recorded separately from the
generator, expanded into a switch. It does not derive its expected heads from
the candidate table or reparse the kernel during the test.

## TDD and results

| Run | Exit | Observed result |
| --- | ---: | --- |
| `heads_red_stub` | 1 | An always-false stub compiled, then failed at `60510` |
| `heads_green` | 0 | 2,399,100 exact membership and table-access checks |
| `heads_negative_missing` | 1 | Clearing the `6090a` bit reports valid-head rejection |
| `heads_negative_extra` | 1 | Adding the `60512` bit reports an extra admission |

Coverage includes every PC from zero through `0x1fffff`, explicit unsigned
32-bit extrema and range fringes, all 255 high-byte aliases of every valid head
and their odd neighbors, and four fringe offsets across all 65,536 high words.
There were 1,096 safe table reads. All PCs rejected by range or parity caused
zero table reads. The 85 positive calls include seven repeated probes; the
unique accepted set is exactly 78 heads.

The receipts, private copies, build logs and manifests are retained in the four
run directories. `heads_verification_manifest.json` fixes their hashes together
with the generator, oracle, runner, documentation, kernel and generated header.
