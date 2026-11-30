# Reproducible object-region delivery

This is the location and reproduction index added when packaging the subtask.
The other READMEs, analysis, manifests and historical receipts are copied byte
for byte. Their status statements describe the time they were written; they
have not been rewritten to imply a later native result or adoption decision.

## Locations

| Repository path | Contents |
| --- | --- |
| `verification_tools/native_regions/objects/` | Portable runners, generators, five candidate headers, independent oracles, original READMEs/manifests |
| `verification_tools/native_regions/objects/analysis/` | Original CFG, object tables, disassembly and ROM analysis manifest |
| `verification_tools/native_regions/objects/controls/` | Explicit new always-false stub for the current body oracle |
| `evidence/native_regions/object_oracles/` | Historical receipts, input manifests where originally produced, stdout/stderr, build logs, candidate/mutant and harness sources |

Candidate mapping:

| Variant | Header |
| --- | --- |
| V1 switch body | `er_native_objects.inc` |
| V2 direct-edge body | `er_native_objects_direct.inc` |
| V3 actor-word body | `er_native_objects_actor_words.inc` |
| V4 exact-head selector | `er_native_object_heads.inc` |
| V5 exact-head selector with masks | `er_native_object_heads_masks.inc` |

The packaged V1/V2/V3 headers, V4/V5 selectors, generators, runners and prior
reports retain their original hashes. The supplied mutant and stub snapshots
are under their corresponding evidence case directories. Choose candidate
paths explicitly: the body runner's historical default is V1.

## Verify the delivery without compiling

```sh
repo_root=/absolute/path/to/repository
object_tools="$repo_root/verification_tools/native_regions/objects"
python3 "$object_tools/verify_delivery.py" --repo-root "$repo_root"
```

The verifier checks the delivered file inventory, every supplied hash-reference
target, receipt return codes, raw stdout/stderr and preserved per-run input
hashes. It also checks for unrecorded files in these two delivery directories.
Omitted or unavailable material is identified explicitly in
`evidence/native_regions/object_oracles/DELIVERY_MANIFEST.json`; those entries
are not treated as delivered or verified source bytes.

`build_delivery_manifest.py` is the packaging index builder. It validates the
historical filename/hash associations before writing the new delivery index.
It is not needed to consume or verify the delivery. The manifest and the saved
verification output are excluded from their own inventory to avoid circular
hashes; all other delivered files are covered.

## Reproduce body checks in a new output directory

Requirements: Python 3, a C compiler available as `cc`, an unpacked source tree
with the core, and the World-v3 `project/cd/PROGRAM.BIN`. Supply a separate
control source tree when needed. The runner pins the original decoder body and
ROM and records the exact original input-file hashes in the new run.

```sh
repo_root=/absolute/path/to/repository
object_tools="$repo_root/verification_tools/native_regions/objects"
source_tree=/absolute/path/to/unpacked/source
control_tree=/absolute/path/to/original/control
run_dir=/absolute/path/to/new/object-oracle-runs
mkdir -p "$run_dir"

python3 "$object_tools/run_oracle.py" \
  --source "$source_tree" --original "$control_tree" \
  --candidate "$object_tools/er_native_objects_actor_words.inc" \
  --label "$run_dir/v3-full"

python3 "$object_tools/run_oracle.py" \
  --source "$source_tree" --original "$control_tree" \
  --candidate "$object_tools/er_native_objects_actor_words.inc" \
  --label "$run_dir/v3-boundaries" --boundaries
```

`--original` is an alias of `--control-source`. If omitted, `--source` supplies
the control decoder too. The historically named `--label` accepts an absolute
output-directory path. Use a fresh path outside the delivered evidence tree;
do not overwrite historical results. `--directed` selects only the alias and
interior-entry suite. `--smoke` selects the mandatory budget-145 activation
case.

The body mutations are `--mutant flags`, `--mutant debt`, and `--mutant order`.
Each is expected to exit 1 under `--smoke`. They change only the copied header
inside the chosen new output directory.

Current-harness RED reproduction:

```sh
python3 "$object_tools/run_oracle.py" \
  --source "$source_tree" --original "$control_tree" \
  --candidate "$object_tools/controls/current_object_stub.inc" \
  --label "$run_dir/current-red" --smoke
```

Expected: exit 1 with `coverage missing pc=06090a budget=145 scenario=0`.
The packaging-time run is retained separately as `current_oracle_red_stub`.
No positive execution matrix was rerun during packaging.

## Reproduce selector checks without a ROM

The standalone selector test needs Python 3 and `cc`, and uses its independent
literal 78-head reference. It does not load the ROM or compile the emulator.

```sh
python3 "$object_tools/run_heads_oracle.py" \
  --candidate "$object_tools/er_native_object_heads_masks.inc" \
  --kernel "$object_tools/er_native_objects_actor_words.inc" \
  --label "$run_dir/v5-heads"

python3 "$object_tools/run_heads_oracle.py" \
  --candidate "$object_tools/er_native_object_heads_masks.inc" \
  --kernel "$object_tools/er_native_objects_actor_words.inc" \
  --label "$run_dir/v5-missing" --mutant missing

python3 "$object_tools/run_heads_oracle.py" \
  --candidate "$object_tools/er_native_object_heads_masks.inc" \
  --kernel "$object_tools/er_native_objects_actor_words.inc" \
  --label "$run_dir/v5-extra" --mutant extra
```

The first command is expected to exit 0 after 2,399,100 checks. The two mutants
are expected to exit 1 at `6090a` and `60512`, respectively. Substitute the V4
header to test its variable-mask selector.

## Regenerate candidates without overwriting delivered bytes

The selector generators accept explicit output paths:

```sh
python3 "$object_tools/make_object_heads.py" \
  --kernel "$object_tools/er_native_objects_actor_words.inc" \
  --output "$run_dir/er_native_object_heads.inc"

python3 "$object_tools/make_object_heads_masks.py" \
  --base "$object_tools/er_native_object_heads.inc" \
  --output "$run_dir/er_native_object_heads_masks.inc"
```

The older V2/V3 generators resolve their input/output beside the script. Run
them from a disposable copy of the tool directory:

```sh
cp -R "$object_tools" "$run_dir/generator-copy"
python3 "$run_dir/generator-copy/make_direct.py"
python3 "$run_dir/generator-copy/make_actor_words.py"
```

They validate the pinned V1 input. Compare their output hashes with the
immutable headers and generation manifests delivered here.

## Historical limits and omissions

- Compiled host executables are omitted. Rebuild them with the supplied runner.
- Generated private `oracle_fast.inc` and `oracle_board.inc` copies are omitted.
  They are reconstructed from explicit control inputs. Their embedded absolute
  include paths mean a new directory can produce different wrapper hashes;
  the new run must keep its own receipt.
- Full core source trees and ROM bytes are external inputs. Their historical
  hashes remain in the input manifests. ROM region digests in the analysis do
  not mean the underlying ROM bytes are included.
- The original `red_stub`, `first_kernel`, and `commit_fixed` candidate headers
  were not preserved. These early runs predate private input snapshotting, so
  their receipts remain diagnostic history rather than complete build archives.
- The old oracle source was recovered from a later V1 negative-test snapshot
  with the exact recorded hash. The V1 header for `sine_x_charge` was recovered
  from the immutable V1 with its exact recorded hash. These are documented as
  recoveries, not original per-run snapshots.
- Early runs did not produce `inputs.json`; none has been invented for them.
  The new `current_oracle_red_stub` uses the current frozen oracle and an
  explicitly supplied new stub, without replacing the old RED evidence.

`COPY_PROVENANCE.json` records copy origins, exact-hash recoveries and omitted
artifacts. Historical commands retain their original scratch paths as evidence;
use the parameterized commands above for a new checkout. Current native
performance and adoption belong to the parent project's reports, not this
packaging index.
