# Reubicación del perfil explícito

`build_post_profile.py` acepta ahora el argumento opcional `--variant-source-root`.

Para cada entrada de `source_changes`, resuelve el archivo como `ROOT / key_relativa` en vez de usar su campo `path`. Por ejemplo, la key `phase567/cpu/er_native_objects.inc` se lee bajo la raíz indicada. El manifiesto original y todos sus SHA permanecen sin cambios. El recibo conserva el manifiesto original, su hash, la raíz elegida y el mapa real en `resolved_source_changes`.

Si se omite el argumento, se conserva la resolución anterior. Un archivo remapeado debe seguir satisfaciendo su SHA exacto; tampoco puede reemplazar silenciosamente un pin base que espere otro contenido. El perfil requiere una fuente base que satisfaga los pins originales y una fuente de variante identificada por su manifiesto.

## Prueba de reubicación

Se reconstruyó V4 desde el snapshot `/tmp/cliffanger_region_8193/host/objects_v4/source`, después de que la fuente activa ya hubiera cambiado a V5:

- El manifiesto V4 siguió idéntico byte por byte.
- Todos los archivos del snapshot de variante resultaron idénticos al build V4 anterior.
- El binario del perfil fue idéntico al anterior.
- F7 comparó 640 estados completos, con cero diferencias contra los pins originales.
- Todos los contadores y filas por PC fueron idénticos: 5.548 intentos, 1.401 declinaciones y 23.182 grupos.
- Sin remapeo, V4 rechazó correctamente el selector V5 de la fuente activa antes de crear output.
- Remapear sobre un input base con un hash incompatible también se rechazó antes de crear output.

`PORTABILITY_RESULT.json` contiene hashes, comandos de controles negativos y rutas de los recibos. El builder usado para los resultados V1/V4 previos se conserva en `versions/build_post_profile_v1.py`. Los manifiestos de archivos previos a este cambio se archivan en `versions/`; las listas de archivos actuales reflejan la versión actual del builder. Los manifiestos `variant_control.json`, `variant_v1.json` y `variant_v4.json` permanecen intactos.

## Comando utilizado

```bash
python3 -B /workspace/scratch/8193d2d3004a/post_profile/build_post_profile.py \
  --baseline-source /workspace/scratch/5ff592c17efa/performance_recovery/work \
  --portable-tools /workspace/scratch/8193d2d3004a/profile_tools/portable \
  --variant /workspace/scratch/8193d2d3004a/post_profile/variant_v4.json \
  --variant-source-root /tmp/cliffanger_region_8193/host/objects_v4/source \
  --output /tmp/cliffanger_region_8193/final_v4/profile_portable_build
python3 -B /workspace/scratch/8193d2d3004a/post_profile/run_post_profile.py \
  --build /tmp/cliffanger_region_8193/final_v4/profile_portable_build \
  --baseline-replay /tmp/cliffanger_portable_profile_8193/baseline \
  --baseline-receipt /tmp/cliffanger_portable_profile_8193/baseline_receipt.json \
  --output /tmp/cliffanger_region_8193/final_v4/profile_portable_results \
  --phase 7
```

Para repetirlo se deben elegir outputs nuevos. La raíz remapeada puede ser un checkout final o un snapshot experimental siempre que sus archivos coincidan con los SHA del manifiesto elegido. Esta prueba cubre los bytes V4; la identidad final V5 se valida por separado.
