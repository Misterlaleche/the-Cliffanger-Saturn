# Herramientas portables de perfil postoptimización

La selección final es V3 actor_words sin filtro de cabezas. `variant_final.json` declara exactamente dos deltas con SHA fijos. Los manifiestos control/V1/V4 se conservan para reproducir los antecedentes; sus paths históricos pueden remapearse con `--variant-source-root` sin cambiar ninguno de sus hashes.

```bash
python3 -B "$repo_root/verification_tools/native_regions/post_profile/build_post_profile.py" \
  --baseline-source "$compact_source" \
  --portable-tools "$repo_root/verification_tools/native_regions/profile" \
  --variant "$repo_root/verification_tools/native_regions/post_profile/variant_final.json" \
  --variant-source-root "$selected_source" \
  --output "$validation_out/profile_build"
python3 -B "$repo_root/verification_tools/native_regions/post_profile/run_post_profile.py" \
  --build "$validation_out/profile_build" \
  --baseline-replay "$verification_root/verification_binaries/oracles/portable_control" \
  --baseline-receipt "$repo_root/evidence/native_regions/post_profile/oracle/portable_control_receipt.json" \
  --output "$validation_out/profile_results"
```

El índice [de validación final](../../../evidence/native_regions/final_validation/README.md) define las variables, árboles completos, rutas exactas y binarios externos. Los outputs deben ser nuevos. El builder verifica los inputs originales, copia sólo el código CPU de trabajo en el output y registra las rutas resueltas. El runner conserva el esquema y hashes del oráculo completo, con contadores en sidecars.

`versions/build_post_profile_v1.py` conserva el builder anterior como evidencia de los recibos históricos; el comando reproducible actual utiliza el builder de este directorio. Los informes originales están en `evidence/native_regions/post_profile/history/` y el resultado seleccionado en `evidence/native_regions/post_profile/final/`.
