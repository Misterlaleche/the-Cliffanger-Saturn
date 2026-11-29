# Native actor, geometry, and semantic source recovery

This directory reconstructs the latest 32-head chunked native candidate after the execution environment lost its temporary files. Recovery writes stayed in this directory. The restored R06 control source was only read, and no C compiler, emulator, or native benchmark was run during this recovery.

## Identity verified after recovery

All three generators ran against the restored, pinned R06 inputs, wrote their outputs here, and passed their non-writing check modes. **All five generated C includes match their recorded pre-restart SHA-256 hashes exactly**: actor body/declaration, geometry body/declaration, and the semantic adapter. The receipt is `regeneration_verified.json`.

The original actor and geometry generators were reconstructed from complete tool history and match their independently recorded hashes. Their semantic-binding versions also match historical hashes. The latest versions replay the exact recorded chunking edits on those verified sources. See `actor_generator_recovery.json` and `geometry_generator_recovery.json`. The old versions retained in `recovery_originals/` are recovery evidence, not the active generators.

`native_chunks.py`, `gen_aot_semantics.py`, and the Python proof tests were restored from their complete recorded patches. Regenerated include identity confirms the native output of these recovered generators. The four runtime C fixture/runner files were separately verified against their hashes from the last passing execution receipts. Their detailed recovery record is `tests/native_cpu/recovery_manifest.json`.

## Fresh checks and historical results

Fifteen **Python-only** generator and proof tests were rerun successfully after recovery. They cover source and output mutation rejection, exact inverse semantic proof, bounded chunk inventories, programmatic imports, deterministic output, and non-writing check mode. `recovery_python_checks.json` and its log record that fresh run. The tests that invoke C compilers were deliberately not called during recovery.

The pre-restart chunked execution results were 251,322 exact original-primitive comparisons, 222,406 original-core comparisons, 665,286 retired instructions, and zero failures, including 20 explicit chunk-boundary cases. The restored historical receipts are explicitly labeled as historical and not rerun. They must not be described as a new execution after recovery.

The implemented private-result-4 leak probe still lacks a behavioral RED result: compilation was killed before the environment disconnected. The historical status record preserves that limitation. The chunked candidate also still requires a successful production SH-2 LTO link, final linked-size check, native route-state parity, and paired Saturn timing measurement. The earlier 45,220-byte object measurement belonged to the unchunked semantic candidate and is not a measurement of this chunked version.

## Integration handoff

The active generator API remains `generate(root, output, check=False)`. Actor and geometry generators load `native_chunks.py` by a path relative to their own file; they require no `sys.path` modification. Source pins remain enforced.

Include native declarations before the integrated original fast CPU, the unchanged `er_native_semantics.inc` immediately after it, and the native bodies afterward. Private chunks return internal code 4 only for a verified normal transition with positive budget. The public dispatchers consume that code, preserve prior progress, and expose only the existing 0/1/3 protocol. The enclosing generic batch retains its sole final fault synchronization.

`tools/native_cpu/apply_native_aot.recovered_fragment.txt` contains the first 180 lines observed in the earlier integration generator. It preserves the complete merged membership and generic batch routing functions, but it is **a pre-semantic incomplete fragment**: the publication/CLI tail and semantic-component include/check additions are owned by the root integration recovery. It is not a complete production script.

`delivery.json` freezes the recovered files and their current hashes, separating product sources from recovery evidence. It excludes itself from the hashed file inventory.
