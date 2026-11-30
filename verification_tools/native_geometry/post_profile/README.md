# R08 — perfil diagnóstico separado de objetos y geometría

Herramientas nuevas derivadas de R07. No se modifican los scripts históricos, sus manifests, sus expectativas de estado ni los pins del control808d. El stdout conserva el esquema completo de estado de 56744 bytes por job; los recuentos se escriben en sidecars. El formato nuevo de build, manifest, counters, validation y summary es explícitamente `v2`.

## Evidencia ejecutada

Cada variante incluye 40 jobs de warmup y 600 medidos por fase. Los cuatro recorridos de 1920 estados pasan el oráculo completo: stream total, stream medido, estado final y ERB fijados. No se ejecutó ningún emulador desde estas herramientas.

| Variante | Manifest | Build | Resultados |
|---|---|---|---|
| Calibración R07 exacta, sin geometría | `variant_r07_calibration.json` | `calibration_build_02/` | `calibration_results/` |
| Objetos especiales V1, sin geometría | `variant_special_objects_v1.json` | `special_objects_v1_build/` | `special_objects_v1_results/` |
| Geometría V1 con objetos R07 | `variant_geometry_only_v1.json` | `geometry_only_v1_build/` | `geometry_only_v1_results/` |
| Composición V1 | `variant_combined_v1.json` | `combined_v1_build/` | `combined_v1_results/` |

`CALIBRATION.json` demuestra igualdad de todos los recuentos históricos y de las tablas de objetos, byte por byte. Sus cifras de geometría se midieron de nuevo sobre R07; no se dedujeron del perfil808d. Todos los contadores nativos geométricos son cero en esa calibración. La primera preparación `calibration_build/` se interrumpió antes de compilar porque copy2 preservó el modo readonly de los deltas; el constructor sólo habilita escritura en sus copias independientes y la ejecución válida está en `calibration_build_02/`.

`SPECIAL_OBJECTS_V1_COMPARISON.json`, `GEOMETRY_ONLY_V1_COMPARISON.json` y `COMBINED_V1_COMPARISON.json` conservan diferencias por contador y hashes de las validaciones. La composición conserva la tabla de objetos del candidato especial, la tabla geométrica y el checksum ordenado de datos del candidato geométrico. La aditividad observada de los recuentos no implica aditividad de tiempos nativos.

| Fase | Genéricas R07 | Genéricas composición | Geométricas genéricas R07 | Geométricas genéricas composición | Grupos geométricos composición |
|---|---:|---:|---:|---:|---:|
| F5 | 411431 | 411431 | 0 | 0 | 0 |
| F6 | 560802 | 486921 | 81854 | 7973 | 12452 |
| F7 | 499477 | 401906 | 92298 | 9301 | 13819 |

## Qué mide cada salida

- `profile.post_counts.json`: contadores medidos, ventanas y checksum de datos geométricos.
- `profile.native_pcs.tsv`: misma tabla de objetos R07; `calls`, `declines`, `accepts`, `groups` por PC.
- `profile.geometry_pcs.tsv`: por PC en `[0x2902,0x2f1a)`, entradas outer y generic_run, instrucciones genéricas, opcode/extension fetches, intentos/declines/accepts/grupos geométricos.
- `validation.json`: contabilidad de ambas tablas, activación exigida por variante, identidades y todos los checks de estado.
- `build_receipt.json`: inputs verificados antes/después, fuente y deltas explícitos, comandos, snapshot y SHA del ejecutable.

Los nombres heredados `native_kernel_*`, `native_object_groups` y `native_data_*` siguen contando **sólo objetos**. Los nuevos `native_geometry_*` cuentan **sólo geometría**. Un intento se observa al entrar en el helper, antes de su guard global; un grupo se observa únicamente cuando el helper admite y retira ese grupo. Un helper puede retirar varios grupos en una sola aceptación.

`generic_instruction_geometry_region_calls` cuenta entradas reales del decoder con PC guest en la región. Los fetches op/ext pertenecen exclusivamente al decoder genérico. Las lecturas ROM realizadas como datos por un helper nativo no se clasifican como fetch.

Contrato DATA geométrico confirmado por el implementador: kinds1/2 son lectura byte/word y257/258 escritura byte/word. Una operación long produce dos words en orden high→low. No hay eventos de fetch ni de sondeos puros de admisión. El checksum `native_geometry_data_order_fnv1a64` aplica FNV1a64 a `kind,address,value`, cada uno u32 little endian, en orden de eventos; es una comprobación diagnóstica de orden, no una prueba criptográfica. Los archivos tienen SHA256 separados. Los kinds inválidos hacen fallar la validación.

## Reproducción portable

Se requiere una fuente completa del control808d que satisfaga los pins originales, un origen con los deltas exactos de la variante, los tools originales y el oráculo compacto. El origen de variante puede ser un árbol completo o contener sólo las keys CPU del manifest. Los paths históricos pueden permanecer en el manifest; `--variant-source-root` los remapea por key sin cambiar ningún SHA.

```bash
profile_tools=/ruta/a/post_profile
compact_source=/ruta/a/control_completo_808d
repo_root=/ruta/al/repositorio
variant_source=/ruta/a/snapshot_de_variante
profile_output=/ruta/a/salida_nueva
portable_control=/ruta/al/oraculo_compacto

python3 -B "$profile_tools/build_post_profile.py" \
  --baseline-source "$compact_source" \
  --portable-tools "$repo_root/verification_tools/native_regions/profile" \
  --variant "$profile_tools/variant_combined_v1.json" \
  --variant-source-root "$variant_source" \
  --output "$profile_output/build"
python3 -B "$profile_tools/run_post_profile.py" \
  --build "$profile_output/build" \
  --baseline-replay "$portable_control" \
  --baseline-receipt "$repo_root/evidence/native_regions/post_profile/oracle/portable_control_receipt.json" \
  --output "$profile_output/results"
```

Para reproducir la calibración, elegir `variant_r07_calibration.json` y la fuente R07 fija. Para otras variantes, elegir su manifest y su snapshot exacto. Cada output debe ser nuevo. El runner acepta `--phase 5`, `--phase 6`, `--phase 7`; sin esa opción ejecuta las tres.

Rutas usadas en esta máquina:

- Control: `/workspace/scratch/5ff592c17efa/performance_recovery/work`.
- Tools originales: `/workspace/scratch/8193d2d3004a/repository/verification_tools/native_regions/profile`.
- Oracle: `/tmp/cliffanger_portable_profile_8193/baseline`, SHA `4f425560ccc6f97b98972c27e136d7dd8829d87a68fd4917b4e3faebafb375df`.
- R07 readonly: `/dev/shm/cliffanger_r08_8193/r07_source`.
- Variantes capturadas: `variant_sources/{special_objects_v1,geometry_only_v1,combined_v1}`. Sólo contienen los deltas CPU originales; no contienen instrumentación. Se verificaron los hashes antes y después de cada captura y no se usó active durante los perfiles.

El manifest de geometría contiene la lista explícita de84 cabezas del `FROZEN_V1.json` del implementador, ligada al SHA del header. El constructor no adivina esa lista a partir de semántica o de grupos observados.

## Alcance y límites

Los recuentos cuantifican trabajo del intérprete y de los helpers. No se convierten en porcentajes de rendimiento SH-2 ni en tiempos Saturn. Los perfiles no sustituyen los contratos de autorización/revocación, los193 tests originales, la admisión de memoria ni la medición nativa. Los gates finales se ejecutarán sólo sobre la selección congelada.

El margen R07 de7744 bytes describe la distancia hasta su JO_WORK actual. El linker puede desplazar esa zona al siguiente alineamiento; cualquier candidato requiere volver a comprobar el mapa y la asignación de snapshot con el linker y asignador originales.
