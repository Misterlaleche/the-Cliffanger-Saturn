# Independent review of isolated actor prefix

**No static correctness blocker found** in the three reviewed files. The reviewed SHA-256 identities match the observed GREEN test inputs; `actor_prefix_review.json` records all hashes. Production was not modified by this review.

## Checked behavior

- Exact selection of `62B56`, `62B5C` and `62B7C`, behind unchanged ABI, CPU, phase, interrupt, exception and callback gates.
- Canonical even Work RAM A5 span of 0x24 bytes is established before the first write or read. The shared span is deliberately conservative for X.
- Whole-prefix minimum budgets 81/65, charges 100/84, and final original instruction overshoot are correct. Short budgets decline without mutating state.
- Sign extension is converted to unsigned before `<< 8`, avoiding signed-left-shift undefined behavior.
- Optional byte flag store precedes source/destination reads. The unmasked ADD long store remains visible before the separate ANDI high-word read/write; long bus order is preserved by existing helpers.
- D0 receives the shifted signed velocity. A5 and other data/address registers stay unchanged. Final Z tests only the masked high word, and X comes from the unmasked ADD carry. N/V/C clear while upper SR bits persist.
- End PC/PPC/IR and raw fault latch agree with the original EA rule: X PC=62B6E/PPC=62B68/fault=62B6C; Y PC=62B8E/PPC=62B88/fault=62B8C; IR=026D and fault validity=1.
- The public gateway additionally screens 20 even PCs in `62B56–62B7C`; all have zero membership in the original legacy bitmap. Phase-2, raster and phase-3/4 entry ranges do not overlap. The overlay itself admits only the three exact heads.

## Existing author validation inspected

The GREEN output records 1,364 differential cases: 1,071 hits, 293 safe declines, 25 CPU/phase/ABI guards and three independent interpreter pins. I inspected the oracle and original core paths; I did not rerun those tests. The test compares serialized CPU, Board/device/dirty/raster state, ordered data bus accesses, fault-PC validity/value and exceptions. Its literal checks additionally cover exact debt, target_cycles, high-word Z and bus count.

## Remaining requirements

The implementation still needs the overlay/resident size gates, joined-state routes and uninstrumented native A/B. The native cost of the parent actor routine is not the prefix saving. Budget-only coverage permits at most 25,158 replaced retirements in the measured control window, 8.8626% of that routine, and each early prefix return can add a dispatcher re-entry.

If promoted, include the expanded range in the portable gateway membership test, ship the pinned-ROM fixture and differential driver, and preserve the unmodified two-optimization control.

## Reviewed files

- `er567_actor_prefix.inc` — `7d079f1f8f3214288d4ca3217dc676e6f8a322d8c231307ab218247625902ea8`
- `er567_overlay.c` — `2f41c46e95600c4a71fe14d8531a238e4132bace744e84f55cd20ae8187b3670`
- `er567_board.c` — `8ae189beaba10bc04b19a578cf0ca04bf8058d0ec4c2682cf2256330ca8aa4ed`
