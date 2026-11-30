# Measured capture cost and the narrow level-one change

Two real surviving phase-four F5 files contain 5,001,500 uncompressed bytes each.
Three interleaved repetitions were measured per level and codec, in memory.
The original files were read only and their SHA-256 values stayed unchanged.

| Sample | gzip level 6 median | gzip level 1 median | Host time reduction | File size increase |
|---|---:|---:|---:|---:|
| Latest preserved local F5 | 208.219 ms | 86.195 ms | 58.60% | 5.73% |
| First preserved active F4 | 208.445 ms | 81.320 ms | 60.99% | 5.62% |

Every gzip/zlib round trip at levels one and six preserved all raw bytes.
Level-six gzip additionally reproduced both original Mednafen F5 files byte for
byte. The unchanged original inspector read level-one and level-six files into
identical `state_fields` and RAM.

The saved journal contains 6,009 F5 captures by host second 3,408.24. Their summed
request-through-release windows occupy 2,350.30 seconds, with a 367.65 ms median.
Those windows include dispatch, serialization, file observation, parsing and
release. They are not isolated compression measurements and cannot all be called
emulator pauses. This surviving local journal ends in F4; it does not replace the
later F6 observation reported before loss of the executor session.

The only effective runtime change is `filesys.state_comp_level` from 6 to 1.
The launcher, monitor, controller/input policy, reader, inspector, key backend
and transport are byte-identical to the original frozen observer. The generator
adds this one allowed substitution and verifies an exact inverse; its emitted
runtime differs by that single setting. A test-only source-root override permits
the copied tests to run outside the original directory layout.

All 31 focused Python tests passed; independent review repeated them and found
no material blocker. There was no native run, compiler invocation or game-source
change during preparation. The original interrupted run remains incomplete.

## What these measurements do and do not establish

The observed saving of 122–127 ms per sampled F5 justifies reducing compression
work. The larger files increase transfer and retained-storage costs. Overall
cold-run duration, including whether it falls below 90 minutes, is still
unverified. No lifetime limit, OOM event or other cause of the previous executor
loss is asserted.

No input-control rule or capture interval changed. Separate observed-state-driven
runs can nevertheless produce button edges on different guest ticks. The change
does not alter emulated video settings or establish a new emulated FPS result.

## Reproducible evidence

- `evidence/compression_measurements.json`: all timing samples, sizes, hashes,
  codec versions and exact round-trip checks.
- `evidence/benchmark_compression.py`: in-memory reproducer using the surviving
  original saves; it does not invoke Mednafen.
- `evidence/capture_protocol_summary.json`: original journal hashes, capture
  counts and protocol-duration scope.
- `test_fast_capture.py`: exact effective-runtime difference and original-reader
  compatibility on both compression levels.
