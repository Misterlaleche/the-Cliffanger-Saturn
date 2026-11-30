# Object-region oracle evidence

This directory preserves 28 run receipts with their stdout/stderr, compile
logs, input manifests where originally produced, and available candidate and
harness sources. It intentionally excludes compiled executables, generated
private core/board copies, full core source trees and ROM bytes.

Start with
`verification_tools/native_regions/objects/README_DELIVERY.md` at the repository
root for the candidate map, portable reproduction commands and verification
instructions. The original tool READMEs and earlier manifests are preserved
unchanged; their status prose remains historical.

## New packaging records

| File or directory | Purpose |
| --- | --- |
| `COPY_PROVENANCE.json` | Copy origins, exact-hash source recoveries and explicit omissions |
| `DELIVERY_MANIFEST.json` | Delivered file inventory, resolved hash references, omission classifications and receipt checks |
| `DELIVERY_VERIFY.json` | Output of the independent delivered-inventory verifier |
| `current_oracle_red_stub/` | A new RED with the current oracle and a supplied always-false stub |

The new RED compiled and exited 1 with
`coverage missing pc=06090a budget=145 scenario=0`. It does not replace or revise
the original `red_stub` run. No positive matrix was rerun during packaging.

## Historical provenance limits

The original candidate headers for `red_stub`, `first_kernel`, and
`commit_fixed` are unavailable. Their early runner did not freeze per-run
inputs. Keep those receipts as diagnostic history, not complete reproduction
archives. The old oracle source was found in a later negative-test snapshot
with the exact recorded hash and is copied into those directories with that
provenance. The V1 source and old oracle for `sine_x_charge` were likewise
recovered by exact hash match.

No missing historical `inputs.json` has been synthesized. Original receipts,
commands and logs retain their bytes and original absolute paths. New runs
should use explicit source, control, candidate and output paths outside this
evidence directory. Generated wrapper hashes can differ when include paths
change; that is why each new run records its own inputs and receipt.
