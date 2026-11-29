# Native semantic differential fixtures

These actor and geometry tests retain the independently enumerated entry heads,
fixtures, full CPU/Board snapshots, and dual oracles from the previous native
test suites. The generated semantic adapter is included after the accepted
generic CPU and before the native body. Only the candidate uses
`er_aot_instruction`; the dynamic reference continues to use the original
`er09_instruction`.

Run from any directory:

```sh
python tests/native_cpu/run_actor_differential.py --baseline ORIGINAL_SOURCE_ROOT
python tests/native_cpu/run_geometry_differential.py --baseline ORIGINAL_SOURCE_ROOT
```

The default candidate directory is `phase567/cpu` in the test project. Use
`--candidate DIR` to override it, and `--semantics-path FILE` to select a semantic
adapter elsewhere. The baseline defaults to `ER_NATIVE_SOURCE_ROOT` or the test
project root. `--receipt FILE` records source hashes, compiler arguments, and
runtime results. Temporary compilation files are removed automatically.

## Independent checks

- The primary reference fetches opcodes from the pinned real ROM and executes
  the accepted generic primitive until the same instruction boundary. It
  compares the complete raw CPU structure, full Board/device/dirty/raster state,
  result codes, and ordered extension and operand accesses.
- The secondary reference uses the original `m68k_step` for the exact retired
  instruction count. It compares serialized architecture, valid fault PC,
  Board/device state, and ordered operands, including ROM operands. Invalid
  transient fault latches remain covered by the primary raw-state comparison.
- Synthetic initialization writes from the inherited fixture are removed from
  the temporary fixture. The real ROM is hash checked and remains unmodified.
- The single optimized ROM operand site that uses `ER09_FETCH16` is classified
  as an operand in both temporary instrumented semantic implementations. The
  underlying `fr2` read is unchanged. Other extension/fault fetches are logged
  separately. Only pinned opcode-fetch elimination is excluded.
- A normal semantic run requires explicit `er_aot_instruction` calls in the
  native body and rejects any remaining `er09_instruction` calls, preventing a
  false pass from an unused adapter.

`--semantics-noop --smoke` supplies an intentionally empty semantic primitive
while retaining the native body. It must fail on the first actual instruction.
Its macro redirect permits the same negative test with either the previous
body or a body already calling `er_aot_instruction`. This mode does not test a
real semantic adapter. `--noop` and `--oracle-check` retain their previous
fixture meanings and are mutually exclusive with `--semantics-noop`.

These are host correctness checks, not Saturn performance measurements.
