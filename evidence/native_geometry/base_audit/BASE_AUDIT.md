# R08 — auditoría de la base R07

Verificación de lectura de la base R07 `d15d754d6fb802a9703c6a3c571736f228ae7560`, de sus seis diagnósticos nativos conservados (tres R07 y tres controles 808d), y del SDK/runtime recuperados. No se ejecutó emulador, build ni prueba del producto; no se eliminó ni modificó fuente. Esta auditoría es una captura de identidad anterior a la integración R08.

## Identidad y procedencia

- Fuente activa: `/workspace/scratch/8193d2d3004a/source`.
- `NATIVE_REGIONS_FILES_SHA256.json`: 2/2 exactos; `CHANGES_SHA256.json`: 45/45 tanto en fuente como en `repository/changes`.
- `er_local_fast.inc`: `28eb8d8972d288370e2e34a9a394a1696c2919dfeb618a58442f33cb68139ba4`.
- `er_native_objects.inc`: `79b6f2e3c352906a31982d231413d5c5574b825a4dcd7f2a2d1e9d230889a852`.
- Selector `er_native_object_heads.inc` ausente: R07 seleccionado es actor_words sin filtro.
- Control808d intacto en `/workspace/scratch/5ff592c17efa/performance_recovery/work`; sus diez pins ENGINE_SCALE coinciden. La fuente R07 coincide en nueve de diez, con el único cambio esperado en `er_local_fast.inc`.
- Repo anterior en `808d2ea8141cf960d965a2dd16e493b5a01f7258`; se conserva la base semántica R06 `9d0293255f759e2ef538429827c405714d16f093`.

El adjunto JoEngine nuevo figura **unavailable y no se utilizó**. La verificación corresponde al `source/sdk` existente: 322 archivos exactos frente al manifiesto R17 y sus tres overrides R07 (`audio.c`, `fs.c`, `jo_options.txt`). Los 18 pins del runtime recuperado coinciden. El archivo `SDK_RUNTIME_AUDIT.json` conserva cada ruta, hash esperado y hash observado.

## Controles reutilizables

Cada uno de los seis pares conserva los cinco artefactos del build, los trece inputs del plan nativo, las ocho fuentes capturadas del observador y los tres payloads finales. Se comprobaron 112 fuentes compiladas por R07 y 111 por control808d contra sus respectivas raíces. Las copias de los recibos nativos en Git coinciden. Los tres comparadores R07 publicados siguen en PASS. También se verificaron las fuentes y los cinco artefactos del build ordinario.

| Identidad | Fase | Media de lógica histórica, ms | Fuentes compiladas | Margen antes de engine_work, bytes |
|---|---|---:|---:|---:|
| R07 | F5 | 41.520000000 | 112 | 9920 |
| R07 | F6 | 39.413333333 | 112 | 9856 |
| R07 | F7 | 48.066666667 | 112 | 9920 |
| 808d | F5 | 43.740000000 | 111 | 6016 |
| 808d | F6 | 41.276666667 | 111 | 5952 |
| 808d | F7 | 49.298333333 | 111 | 6016 |

Estos resultados se pueden reutilizar como controles históricos por identidad exacta. No constituyen una nueva medida R08. Las rutas completas, SHA256, comandos nativos, ventanas y tiempos se conservan en `BUILD_NATIVE_AUDIT.json`. Padre ejecutó posteriormente un control R07 repetido; su recibo independiente está en `repository/evidence/native_geometry/controls/r07_repeat_comparison.json` y no se incorpora como ejecución de esta auditoría.

El próximo candidato requiere nueva identidad, link y admisión de memoria; equivalencia del estado y contratos de confianza de las rutas cambiadas; y medición nativa F5/F6/F7. Los checkpoints, 40 jobs de warmup, 600 medidos, inputs, observador, runtime, BIOS y caché `full` deben conservarse. El comando original contiene `-ffspeed 10`: usar el valor por defecto del harness conserva esa representación. Mantener ROOT de fuente evita cambios espurios del wrapper de render que forma parte de la comparación estricta.

## Runtime reproducible

- Wrapper: `/workspace/scratch/5ff592c17efa/performance_recovery/runtime/AppDir/bin/mednafen`, SHA `b943527d09894d9e41da18d5d8b37ed4bdc1379ea1cb7f745853106aa61a3d25`.
- Backend: `AppDir/shared/bin/mednafen`, SHA `2a2df36c3a4231b0f9d61c8ebf2ea9fe339fe326ab20a67477170fa4ed8b3242`.
- BIOS: `/workspace/scratch/8193d2d3004a/project_sources/04-mpr-17933.bin`, SHA `96e106f740ab448cf89f0dd49dfbac7fe5391cb6bd6e14ad5e3061c13330266f`.
- Compilador: `source/sdk/Compiler/LINUX/bin/sh-none-elf-gcc-8.2.0`, SHA `02e24e5ebc1bed33b47138f51491812156c4fc66fd10b85ccd37485de48d75f1`.
- Objcopy: SHA `63856f30ea7fc230f3eda28a71549c460166feecfa87701ce0df9beef1ffe6a9`.
- Genisoimage: SHA `fd29f111c051f915d74fe3481fc12f3de1fc6ce09c1a6f7ff3e2dad60ffd177a`.

## Memoria y espacio

El build ordinario R07 termina en `0x060de1c0`; `engine_work` comienza en `0x060e0000`: quedan **7744 bytes (~7,56 KiB)** de margen para crecimiento de código/rodata/BSS. Esta cifra es más restrictiva que los 9856–9920 bytes de los diagnósticos. Los 22444 bytes auxiliares restantes tras el snapshot son otra zona; no se suman al margen de código. Cada enlace R08 debe volver a comprobar el mapa y las asignaciones.

La captura de espacio está en `SPACE_AUDIT.json`; memoria de host actual en `SUMMARY.json`. Un build completo de disco necesita aproximadamente 573 MiB temporales; reservar alrededor de 700 MiB. `/dev/shm` ofrece espacio viable para builds secuenciales; comparte RAM real con `/tmp`, por lo que sus capacidades no son presupuestos de RAM independientes.

Los ZIP R07 ya guardados según el recibo local `deliverables/library_upload_result.json` **ya no están en disco**: borrarlos no recuperaría espacio. Sólo se proponen para limpieza, por el padre, los siete paths de staging del build `objects_final_production` listados en `SPACE_AUDIT.json`: `cd`, `tracks`, `game.iso`, `tmp`, `app_objects`, `phase34_objects`, `sdk_objects`. Recuperables calculados atendiendo a hardlinks: **318783488 bytes (~304 MiB)**. Conservar BIN/CUE/ELF/raw/map, recibos, estados nativos, SDK, fuente y controles 808d/R06. No se ha borrado nada.

## Índice de evidencia

- `SUMMARY.json`: resumen, memoria del host y hashes de los recibos.
- `NATIVE_REGIONS_FILES_SHA256_AUDIT.json`: los dos cambios R07.
- `CHANGES_SHA256_AUDIT.json`: los 45 archivos de changes.
- `ENGINE_SCALE_FILES_SHA256_AUDIT.json`: base808d preservada y delta esperado R07.
- `SDK_RUNTIME_AUDIT.json`: SDK, toolchain, runtime y BIOS.
- `BUILD_NATIVE_AUDIT.json`: los seis pares nativos y producción ordinaria.
- `SPACE_AUDIT.json`: espacio y candidatos de limpieza, sin ejecución.
- `geometry_preserved_counts.json`: distribución histórica del control808d en `[0x2902,0x2f1a)`. Estas cifras no son medidas nuevas de R07. La instrumentación R08 medirá el residual directamente.
