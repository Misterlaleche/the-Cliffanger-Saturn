# Auditoría de base y recuperación del pipeline nativo

## Identidad verificada en esta sesión

- Repositorio: `/workspace/scratch/5ff592c17efa/repository`.
- Rama limpia: `perf/r06-engine-scale`.
- HEAD: `808d2ea8141cf960d965a2dd16e493b5a01f7258`.
- Tree: `b57ec802864421ff16b7a8f9d6e79757ec9714fd`.
- Parent: `307d070a74173736b5c45e327d763ee58ed98537`.
- Base R06: `9d0293255f759e2ef538429827c405714d16f093`.
- Selección: `kernels_contract`.

Se leyeron README_ENGINE_SCALE, ENGINE_SCALE_FILES_SHA256, adoption, native_windows, REVIEW y verification_tools/engine_scale/README completos.

Comprobaciones SHA-256 realizadas de nuevo, leyendo los archivos actuales:

| Comprobación | Resultado |
|---|---|
| `repository/changes` frente a CHANGES_SHA256 | 43/43 |
| `work` frente a CHANGES_SHA256 | 42/42 presentes; faltaba sólo el README corto |
| ENGINE_SCALE frente a `changes` y `work` | 10/10 en ambos |
| 1.131 originales preservados, baseline y candidato | 1.131/1.131 en ambos |
| Dos diferencias previstas, baseline/candidato | constructor y er567_board.c exactos |
| R06_FILES frente a `r06_base` | 14/14 |
| CHANGES del commit base R06 frente a `r06_base` | 33/33 |
| Fuentes compiladas de F7 registradas | baseline 103/103; candidato 111/111 |
| Runtime recovery_manifest | 18/18 |
| Inputs físicos de los seis runs aceptados | 13/13 por run |
| Fuentes del observador archivadas | 8/8 por run; backend .so exacto |
| Artefactos de builds kernels_contract F5/F6/F7/producción | 5/5 por build |
| ZIPs fuente/referencias R04 contra BASE_R04 | ambos exactos |
| Fixtures F5/F6/F7, índice y reglas | todos exactos |

Se volvió a ejecutar únicamente el comparador original de recibos sobre las seis ejecuciones preservadas: F7/F5/F6 PASS, ERB terminal idéntico en cada pareja. No se volvieron a ejecutar esas emulaciones.

## Rutas recuperadas

Prefijo: `/workspace/scratch/5ff592c17efa/performance_recovery`.

- Candidato completo: `work`.
- R06 original completo: `r06_base`.
- Snapshot de los diez archivos seleccionados: `variants/kernels_contract`.
- Paquetes R04: `source_archives`.
- SDK fijado: `work/sdk` o `r06_base/sdk`; GCC 8.2.0, binutils 2.31.
- ISO fijado: `work/tools/iso/usr/bin/genisoimage`.
- Runtime: `runtime/AppDir`; lanzar su `bin/mednafen`, nunca `shared/bin/mednafen` directamente.
- BIOS: `/workspace/scratch/5ff592c17efa/project_sources/04-mpr-17933.bin`.
- Índice: `work/evidence/r03/route/checkpoint_index.json`.
- ERB originales: `work/evidence/r03/route/{54382_active,68400_sample,76201_active}.erb`.
- Reglas: `work/phase567/reference/generic_lockstep.c`.
- Generador: `work/tools/phase567_perf/benchmark.py`.
- Harness: `work/tools/phase567_perf/run_benchmark.py`.
- Transporte/observador: `work/tools/phase567_native`.
- Comparador estricto: `repository/verification_tools/compare_native.py`.

Controles R06: `native/r06_f5`, `native/r06_f6`, `native/r06_f7`.
Candidato aceptado: `native/kernels_contract_f5`, `native/kernels_contract_f6_retry`, `native/kernels_contract_f7`.
El directorio `native/kernels_contract_f6` es el intento interrumpido por ENOSPC y sigue excluido.

## Comandos nativos exactos

Ejemplo F7 desde la copia actual, siempre con output nuevo:

```sh
python3 -B /workspace/scratch/8193d2d3004a/source/build_late_perf.py \
  --output /tmp/cliffanger_region_8193/builds/NUEVO_f7 --disc \
  --diagnostic-checkpoint 76201_active \
  --benchmark-jobs 600 --benchmark-warmup-jobs 40

python3 -B /workspace/scratch/8193d2d3004a/source/tools/phase567_perf/run_benchmark.py \
  --cue /tmp/cliffanger_region_8193/builds/NUEVO_f7/game.cue \
  --elf /tmp/cliffanger_region_8193/builds/NUEVO_f7/game.elf \
  --output /tmp/cliffanger_region_8193/native/NUEVO_f7 \
  --runtime /workspace/scratch/5ff592c17efa/performance_recovery/runtime/AppDir \
  --bios /workspace/scratch/5ff592c17efa/project_sources/04-mpr-17933.bin \
  --maximum-host-seconds 600
```

F5 usa `54382_active`; F6 usa `68400_sample`. Los tres usan 600 jobs y 40 warmup. Mantener el mismo ROOT en cada pareja nueva: el wrapper de render generado incluye la ruta absoluta de su fuente.

Omitir `--fast-forward`: el default entero genera el valor textual `10` registrado. Pasarlo explícitamente produce `10.0` y el comparador original rechaza esa diferencia textual. Omitir `--record-audio`. El harness conserva SDL dummy, softfb, frameskip 0, sonido 0 y cache mode full.

`--frozen-baseline` selecciona la ruta R03; **no** construye el control R06. Los controles R06 históricos se construyeron desde `work` cuando contenía la fuente R06 original, con el flag ausente.

## Disco y reproducibilidad

Un build completo F5/F6/F7 en otro filesystem requiere aproximadamente 600,9 MB decimales / 573,1 MiB: BIN 280,8 MB, ISO 35,5 MB, pistas 240,0 MB, CD staged 35,1 MB y objetos/temporales/recibos. El staging intenta hardlinks y copia si hay EXDEV, por lo que `/tmp` sí recibe las pistas completas.

Los runs nativos aceptados ocupan 14,5–19,8 MB decimales y retienen 6–9 checkpoints. Reservar al menos 700 MiB por build+run deja margen sobre el footprint observado; no es una medición instrumentada del máximo transitorio. El builder conserva sus temporales en `<output>/tmp`.

Los artefactos preservados se verificaron por hash. Una construcción nueva regenera los artefactos, pero los recibos/map contienen rutas, el wrapper de render contiene ROOT, el ELF puede cambiar metadatos/símbolos y ISO/BIN incluyen fechas de volumen. La equivalencia del programa se verifica con `game.raw`, recursos y nueva validación nativa; no exigir igualdad indiscriminada de todo el directorio.

## Builds F5/F6 autorizados posteriormente

Se compilaron en paralelo, sin cambiar fuentes ni ejecutar emuladores:

- `/tmp/cliffanger_region_8193/builds/control_f5`, checkpoint 54382_active.
- `/tmp/cliffanger_region_8193/builds/control_f6`, checkpoint 68400_sample.
- Logs en `/tmp/cliffanger_region_8193/logs/control_f5.log` y `control_f6.log`.

Ambos terminaron con exit 0 y `BUILT_REQUIRES_NATIVE_VALIDATION`. Gates originales de memoria, recursos y capacidad ISO aprobados. CHANGES final 43/43 en la copia nueva y fuentes compiladas intactas.

| Salida | SHA-256 de game.raw, idéntico al publicado | Bytes |
|---|---|---:|
| F5 | `6e669263b2c878cc8268cd6a15bea81ddf8d49168274603939e7e039b3bc4c7b` | 435256 |
| F6 | `204cffa7e4e290f09c1525573ec53e6dafd3ac10c402e301582b8b6bb8bc4fd7` | 435320 |

S2CPU.BIN conserva `c941847c99624e6b12bcf348cdf26deb12ae6e424e2bd90d22b29cee02e204f2` (24496 bytes). BENCH.BIN, inputs.tsv, main_diagnostic.c y game.cue también coinciden. La comparación detallada está en `control_builds.json`.

## Nuevos controles nativos F5/F6 autorizados después de los builds

Se ejecutaron secuencialmente, sin otro emulador de esta tarea en paralelo, con el harness original de la copia nueva. Se conservaron todos los snapshots y recibos en `/tmp/cliffanger_region_8193/native/control_f5` y `control_f6`. Logs: `/tmp/cliffanger_region_8193/logs/native_control_f5.log` y `native_control_f6.log`.

| Ventana | Resultado | Lógica ms | Estados/s | ERB terminal |
|---|---|---:|---:|---|
| F5 | PASS | 43.74000000 | 22.42077656 | `46d88a1b4fdf2f7e4a44e0649d0d69bb2321edab4d067dd11de632134e0c55c5` |
| F6 | PASS | 41.27666667 | 23.69350711 | `becf2ee59b1eee25013e45dbab4625224e3073dd6ae839617ccbdbaa690eb2ff` |

Ambos terminaron con exit 0 y reproducen exactamente lógica FRT, presentaciones/VBlank, CPU, Board, input, estado terminal y ERB del checkpoint publicado; 600 jobs después de 40 warmup, sin estados omitidos, descartes de caché, escrituras externas ni cargas de savestate. Los fingerprints originales del entorno también son idénticos.

No se afirma que todos los subtimers repitan sus valores: F5 maps suma 114 ms frente a 115 ms publicado. F6 slave suma 1948 frente a 1949 ms, sound 70 frente a 73 ms, sprites 1629 frente a 1630 ms. El resto de timing/perf coincide.

El comparador original, intacto, rechaza antiguo→nuevo por `diagnostic_renderer_sha256`. Se verificó aparte que el wrapper sólo cambia la línea `#include` con ROOT, que el renderer de producción sigue fijado al mismo hash, y que game.raw y todos los campos semánticos siguen idénticos. No se falseó un PASS del comparador ni se modificaron manifiestos. Las parejas futuras control→candidato con ROOT nuevo común pueden utilizar el comparador estricto sin esa diferencia de ruta.

La prueba detallada está en `native_controls.json`. Los tiempos host fueron 54,82 s (F5) y 57,13 s (F6); no son medidas de velocidad de Saturn. No se ejecutó una campaña continua completa ni Saturn física.
