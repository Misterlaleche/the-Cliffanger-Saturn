# Full actor executor for R06

## Scope

The new public actor route executes the 77 original instruction heads in
`0x62B56–0x62C66`, including the terminal RTS. It preserves original guest
instruction boundaries and budget debt. No instruction starts with a
nonpositive budget; the last completed instruction may overshoot it.

The normal 68000 core, existing phase executors, direct `er567_selected`
prefix contract, renderer, audio and resource files remain unchanged.
`erov_entry` owns this actor interval before calling the old selector.
A safe actor decline proceeds to the unchanged frozen overlay/generic path,
without retrying the old short prefix. The resident gateway screens the
whole interval through `0x62C66`; exact membership belongs to the actor tags.

The actor uses a separate `noinline,noclone,Os` function. Its 137-byte tag
array marks the original starts and rejects every extension word. Opcode
and extension values come from the original immutable ROM. Every fetch
resolves the current ROM page again, so an indexed ROM operand may evict
a page without invalidating a retained code pointer.

## Admission and precise state

The accepted ABI, phase/order and CPU readiness checks are retained.
The public actor range rejects an ABI/version or context-size mismatch
before either executor can dereference CPU/Board pointers. This also avoids
the legacy fallback's assumption that a context is already valid.

Additional conservative guards require:

- A canonical even A5 with a complete 0x30-byte Work RAM span.
- A6 equal to `0x194000`.
- `operand_program_space` clear.
- Every indexed operand fully inside canonical aligned ROM or Work RAM.
- For RTS, a canonical even four-byte Work RAM stack span containing the
  observed caller target `0xC4EE`.

A decline before progress leaves all CPU, bus and Board state unchanged.
A decline after progress commits only the completed original instructions.
The rejected instruction remains for the generic path. These deliberately
conservative admissions include some fewer edge spans than the R05 prefix;
the generic path retains their behavior.

Every original byte/word data access is retained in order. Long accesses
remain high word first. Actor RAM writes are not reordered around later
A6-relative reads, so A5/A6 aliasing is valid. An indexed source long is
fully read before either destination word is stored. A stack aliased with
actor fields observes the previous stores. Stores of D7 remain live D7
stores even when D7 is nonzero.

At each return the executor commits exact PC/PPC/IR, all affected register
and CCR values, budget debt, and the valid/raw fault-PC latch. An instruction
without a memory EA clears latch validity while retaining its raw value;
LEA sets the latch despite doing no data access. Successful memory-destination
MOVE clears `fault_bus_word_valid`, while memory-source/register MOVEs and
other successful instructions preserve that auxiliary state as the core
does. `target_cycles`, SSP and USP remain unchanged.

## ROM and boundary pin

`fixtures/actor_full_world_v3.json` pins the exact 274 original bytes and all
77 heads against PROGRAM.BIN SHA-256
`899cda0a02f78a2adca384162d868a86c0523e904f99f68b64bcdab308538ffe`.
The routine's SHA-256 is
`fd235707c70357bb9a68314d83df906cabcfb5959268385a5950130021eb1272`.
`actor_full_original_pcs.inc` is the independent original-boundary list used
by the differential driver, not a list generated from runtime dispatch.

The retained F7 trace executed 74 heads; `62C00`, `62C04` and `62C0A` are
valid original heads absent from that particular window. They are included
and tested. The routine has no internal loop. Its 283,866 observed
retirements over 600 jobs are nominal coverage, not a native saving claim.
Address/phase admission must still be checked on the production route.

## Verification

Run the portable host module from the source root:

```sh
python3 -m unittest tests.test_stage567_actor_full tests.test_stage567_actor_prefix
```

The new driver calls actual `erov_entry` and compares against unchanged
`m68k_step`, full CPU serialization, raw auxiliary fault fields, complete
Board/device/dirty state, and ordered data byte/word observations. Its
boundary budgets are derived from the original interpreter's path.

The focused final run records 66,824 differential cases: 66,295 matches,
529 safe declines, 25 readiness guards, all 77 heads, 1,373,299 original
instruction steps and 2,871 completed actor returns. Two additional
malformed-ABI/null-pointer assertions test the public entry before normal
case counting. Coverage includes every initial CCR, every original
budget boundary on eight operand routes, all valid and invalid instruction
addresses, signed endpoints, word/long flags, nonzero D7, internal live
register states, A5/A6/A7 aliasing and both long alignments.

The initial R05 RED was a missing public handler at `62B6E` with budget 1.
The separate ABI regression failed before the public guard fix. The original
R05 prefix oracle remains unchanged and passes 1,364 cases. The original
R04 gateway oracle remains unchanged. The R05 gateway fixture retains its
old cases, moves newly screened `62B7E` into expected routing, adds `62C68`
as the outside boundary, and verifies all 137 screened word positions.

The unchanged scroll/fusion oracle also passes: 45,811 ordinary matches,
15 safe declines, 25 guards, four phase pairs, 243 directed cases, 512
controlled-value cases and 28 callback cases.

## Size and acceptance limits

With the independently compacted collision metadata, the isolated strict
SH2 build uses 24,496 of the existing 24,576 bytes, leaving 80 bytes.
The initialized image is 24,268 bytes; the package includes the unchanged
64-byte header and 41 relocation words. ABI remains 3 and context size 48.
No budget gate or original executor optimization attribute was changed to
make it fit. A wider source integration must rerun the real package gate.

This result establishes focused host correctness and isolated overlay fit.
The complete joined-state routes, normal resident/overlay memory gates,
full project test modules and uninstrumented native F5/F6/F7 A/B remain
separate acceptance requirements. Do not infer native speed from host
runtime, retirements or guest cycle counts.
