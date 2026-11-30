# Índice de validación final: V3 actor_words sin filtro

**Selección final validada:** gate `28eb8d8972d288370e2e34a9a394a1696c2919dfeb618a58442f33cb68139ba4`, kernel `79b6f2e3c352906a31982d231413d5c5574b825a4dcd7f2a2d1e9d230889a852`, selector `er_native_object_heads.inc` ausente.

`FINAL_VALIDATION.json` conserva exactamente el recibo global final, SHA256 **`fe31d6c96717d91ac3dfef2f155ba31625783e30f27315f612a6ce5207713cd2`**. Sus rutas históricas no se reescribieron. Los resultados de V1, V4 y reubicación están separados de la selección final.

## Rutas desde la raíz del repositorio

| Contenido | Ruta | Resultado final |
|---|---|---|
| Recibo global intacto | `evidence/native_regions/final_validation/FINAL_VALIDATION.json` | PASS |
| Informe y manifiesto originales del cierre | `evidence/native_regions/final_validation/selected_v3/` | Copia exacta |
| 193 tests: resumen, hashes fuente y 42 logs | `evidence/native_regions/original_tests/final/` | 193/193, 42/42 módulos |
| Contrato original: recibo y logs | `evidence/native_regions/contracts/final/original/` | 7/7 configuraciones |
| Contrato nuevo: recibo y logs | `evidence/native_regions/contracts/final/objects/` | 3/3 configuraciones |
| Replay disabled: build y ventanas | `evidence/native_regions/disabled_host/final/` | 1.920 estados exactos, cero grupos |
| Perfil final: comparación, build y ventanas | `evidence/native_regions/post_profile/final/` | 1.920 estados exactos; contadores idénticos a V1 |
| Herramientas de perfil y manifiestos explícitos | `verification_tools/native_regions/post_profile/` | Incluye `--variant-source-root` |
| Probe y runner de contrato nuevo | `verification_tools/native_regions/contract/` | Usar `--original-probe` explícito |
| Perfil original y pins fijos | `verification_tools/native_regions/profile/` | Paquete original sin cambios |

Los archivos `summary.json` de los tests tienen a su lado **todos** los logs y `source_before.json` que los acompañan, también en `original_tests/history/v1` y `original_tests/history/v4`. Los contratos históricos preservan RED, GREEN V1 y V4. `post_profile/history/` conserva control, V1, V4, remapeo y manifiestos anteriores sin alterar sus bytes. `final_validation/history/v4/` conserva su cierre previo.

`COPY_PROVENANCE.json` relaciona cada artefacto copiado con su ruta de origen, ruta nueva, bytes y SHA256. Este mapa aplica a los artefactos copiados; los inputs de código/ROM/fixtures de los recibos pertenecen a los árboles completos indicados abajo. Los manifiestos y recibos históricos mantienen sus paths originales para preservar su identidad.

## Árboles y variables de reproducción

Se necesitan el repositorio textual, un árbol **completo del control compacto 808d2ea**, un árbol **completo de la selección V3**, los fixtures/PROGRAM.BIN fijados y el paquete externo de binarios. Los scripts host utilizan Python 3, `cc` y `objcopy`; estos comandos no lanzan un emulador.

```bash
repo_root=/ruta/al/repositorio
compact_source=/ruta/al/control_completo_808d2ea
selected_source=/ruta/a/la/fuente_completa_v3
original_r06_source=/ruta/a/la/fuente_completa_r06
verification_root=/ruta/al/paquete_de_verificacion
validation_out=/ruta/a/salidas_nuevas
```

Los subdirectorios de salida de cada comando deben ser nuevos. La fuente de control debe satisfacer los pins originales. La fuente de variante se remapea por las keys relativas de `source_changes`; sus SHA deben seguir coincidiendo. El remapeo no modifica el manifiesto ni permite reemplazar un pin base incompatible.

### Perfil final portable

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

El constructor copiado usa la ruta real de sus herramientas y escribe un recibo nuevo. El oracle control valida su recibo histórico normalizando los paths léxicamente; no necesita que existan los directorios históricos de esa máquina. Para reproducir V1/V4, elegir su manifiesto y una raíz de snapshot que contenga sus deltas exactos. Para el control, elegir `variant_control.json`.

### Contrato nuevo: probe original explícito

```bash
python3 -B "$repo_root/verification_tools/native_regions/contract/run_object_contract.py" \
  --source "$selected_source" \
  --original-probe "$repo_root/verification_tools/engine_scale/kernel_contract/contract_probe.c" \
  --output "$validation_out/object_contract"
```

En este layout, pasar siempre `--original-probe` explícito. El runner conserva el SHA del probe original y del fixture de instrucciones. El probe nuevo conserva sus expectativas de RED/GREEN y se compila en default, trusted y disabled.

### Contrato original y 193 tests

```bash
python3 -B "$repo_root/verification_tools/engine_scale/kernel_contract/run_tests.py" \
  --source "$selected_source" \
  --original "$selected_source" \
  --output "$validation_out/original_contract"
python3 -B "$repo_root/verification_tools/run_engine_scale_tests.py" \
  --source "$selected_source" \
  --inventory "$repo_root/verification_tools/engine_scale_test_inventory.json" \
  --output "$validation_out/original_tests"
```

### Replay disabled y 1.920 estados

```bash
python3 -B "$repo_root/verification_tools/native_regions/build_replay.py" \
  --source "$selected_source" \
  --disable-stage567-cpu \
  --output "$validation_out/disabled_build"
python3 -B "$repo_root/verification_tools/native_regions/compare_host.py" \
  --original "$original_r06_source" \
  --baseline "$verification_root/verification_binaries/oracles/r06_original" \
  --candidate "$validation_out/disabled_build/replay" \
  --expect-disabled \
  --output "$validation_out/disabled_windows"
```

## Binarios del paquete de verificación

Los ejecutables, objetos intermedios y estados binarios quedan fuera de Git. `BINARY_ARTIFACTS.json` define sus rutas relativas **dentro del paquete externo**, rutas de origen para el empaquetador, tamaño y SHA. Los dos oráculos requeridos por los comandos anteriores son:

| Ruta dentro del paquete | SHA256 |
|---|---|
| `verification_binaries/oracles/portable_control` | `4f425560ccc6f97b98972c27e136d7dd8829d87a68fd4917b4e3faebafb375df` |
| `verification_binaries/oracles/r06_original` | `f876cb04aef977b277231f659571b38f08b5976a632bc2d25b142ca3d15853e5` |

El índice incluye además `verification_binaries/post_profile/final/build/profile`, `verification_binaries/disabled_host/final/build/replay`, las diez variantes de contratos finales, sus estados finales/ERB y los binarios históricos de los informes conservados. Son 147 artefactos indexados. 32.911.022 bytes sin deduplicación y 44 contenidos SHA distintos. Ninguno de esos payloads se copia en estos subdirectorios del repositorio.

## Alcance

Estos gates verifican identidad, activación/revocación, estado host y trabajo ejecutado. No convierten contadores host en tiempo SH-2. Las medidas nativas, selección, cold start, ventanas early/intro y discos están documentados en las otras secciones de `evidence/native_regions/` y en el informe principal.

## Comandos ejecutados desde la copia entregada

`packaged_commands/SMOKE_RESULT.json` registra una ejecución nueva usando estas herramientas ya copiadas: perfil completo de 1.920 estados exactos y contrato de tres configuraciones PASS, con `--variant-source-root` y `--original-probe` explícitos. Todos los contadores y PCs coinciden con el cierre seleccionado. Los recibos/logs del smoke están junto al resultado y sus binarios quedan en el índice externo.
