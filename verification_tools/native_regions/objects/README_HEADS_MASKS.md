# V5: constant masks for the exact entry selector

V5 is `er_native_object_heads_masks.inc`, SHA-256:

```text
0b2810c7b51e5a7c665988a154fa60fc908ae9fd4d686ba9aae182c21379e4f3
```

It derives from the immutable V4 selector, SHA-256
`2d5c7567279c03d6845d74c40f63df420860c7e3063eb9ea03ec8e2c5bd97776`.
The only executable change is replacement of the variable mask shift with a
constant eight-byte table:

```c
static const unsigned char er_native_object_head_masks[8] = {
    0x01, 0x02, 0x04, 0x08, 0x10, 0x20, 0x40, 0x80
};

return !!(ER_NATIVE_OBJECT_HEAD_BYTE(offset >> 4) &
          er_native_object_head_masks[(pc >> 1) & 7u]);
```

The 137-byte bitmap, the 78 accepted heads, unsigned range check, parity check,
function name and caller contract are unchanged. The remaining shifts have
constant counts. The mask index is always in 0..7. V4 and the V3 body header
remain unchanged, and this task made no product-source edits.

## Reason for this isolated variant

The parent reported F7 means of 48.066667 ms for V3 and 48.198333 ms for V4.
Assembly review found a SH-2 `___lshrsi3_r0` helper associated with V4's variable
bit selection. V5 isolates the constant-mask representation already used by
the legacy membership filter. These are parent-reported measurements, not new
measurements from this task.

The header is prepared for integration after the parent's gate 193. The parent
owns target assembly inspection and native timing. This host test does not
claim that the target compiler eliminates the helper or that V5 is faster.
If V5 does not improve V3, the stated decision is to retain V3.

## Reproduction and results

The generator validates the immutable V4 hash, adds the eight literal mask
bytes, and replaces precisely the one mask-shift expression. It writes a
generation manifest alongside the header.

```sh
python3 make_object_heads_masks.py
python3 run_heads_oracle.py --candidate er_native_object_heads_masks.inc --label heads_masks_green
python3 run_heads_oracle.py --candidate er_native_object_heads_masks.inc --label heads_masks_negative_missing --mutant missing
python3 run_heads_oracle.py --candidate er_native_object_heads_masks.inc --label heads_masks_negative_extra --mutant extra
```

`make_object_heads_masks.py` accepts `--base` and `--output`; the existing
portable runner is unchanged. The same independent oracle and literal list of
78 heads are used without edits.

| Run | Exit | Observed result |
| --- | ---: | --- |
| `heads_masks_green` | 0 | 2,399,100 exact membership/access checks; 1,096 safe bitmap reads |
| `heads_masks_negative_missing` | 1 | `6090a` rejected after its bit was cleared |
| `heads_masks_negative_extra` | 1 | `60512` admitted after its bit was added |

The exhaustive PC sweep, 32-bit aliases/extrema and guarded-read requirements
are identical to V4, documented in `README_HEADS.md`. The 85 positive calls
include repeated probes; there are exactly 78 unique accepted PCs. Each run
checks that the copied inputs and V3 kernel remain unchanged and stores its
input manifest, command, stdout/stderr, build log and receipt.

`heads_masks_verification_manifest.json` pins the new header and generator,
unchanged reference/runner and base headers, documentation and the three
receipts. Previous verification manifests are preserved.
