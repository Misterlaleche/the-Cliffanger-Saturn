# Cierre independiente de evidencia — V3 seleccionada

## Dictamen

**PASS. Quedan cerrados los gates que figuraban pendientes en `FINAL_SELECTED.md`: builds F5/F6 y ordinario, comparación nativa F5/F6, suite final de 193 pruebas y contratos finales.** La fuente seleccionada sigue siendo el kernel V3 `actor_words` con el gate por rango original de V1, sin selector exterior de cabezas. No encontré un problema material de identidad, composición o enlace de evidencia en este cierre.

Este informe añade los resultados posteriores al dictamen histórico. `FINAL_SELECTED.md` y los otros 142 archivos del manifiesto anterior permanecen byte a byte intactos. Su SHA-256 continúa siendo `1cbdb93dd6d663250e4b3eb29c29a932959aab7ca4279e1af123217273ac972a`.

La revisión de cierre fue de lectura: comprobé fuentes, recibos, logs y hashes de artefactos existentes y recalculé los comparadores sobre los ERB finales ya capturados. **No ejecuté fuzz, pruebas de proyecto, compiladores, contratos ni un emulador.** Sólo añadí archivos en este directorio de revisión y actualicé su manifiesto. El recibo de esta comprobación es [closure_receipt.json](closure_receipt.json); los documentos de entrada se conservan en [closure/input_index.json](closure/input_index.json), con su ruta original, copia relativa, tamaño y hash.

## Identidad exacta

| Fuente seleccionada | SHA-256 |
|---|---|
| `phase567/cpu/er_local_fast.inc`, gate V1 | `28eb8d8972d288370e2e34a9a394a1696c2919dfeb618a58442f33cb68139ba4` |
| `phase567/cpu/er_native_objects.inc`, kernel V3 | `79b6f2e3c352906a31982d231413d5c5574b825a4dcd7f2a2d1e9d230889a852` |

Comprobé estas dos SHA contra la fuente activa `/workspace/scratch/8193d2d3004a/source`, los snapshots seleccionados del paquete, `FINAL_VALIDATION.json` y los cuatro recibos de build. Las **112 entradas completas de `compiled_source_identity` son idénticas entre F5, F6, F7 V3 y producción**, y sus archivos actuales coinciden con los hashes registrados. El header `er_native_object_heads.inc` está ausente de la fuente seleccionada y de esos inventarios. V4 y V5 continúan siendo variantes históricas descartadas.

| Build | ELF real, SHA-256 | Evidencia copiada |
|---|---|---|
| F5 final | `67a9a407527441707a7ef205df780aade436aef69cf53004076374d8144cc8f3` | [Recibo F5](closure/builds/f5/rebuild_receipt.json) |
| F6 final | `79c30b98f0308a278bcd0b2338493bfd668b5aa145972646f837b4c890bcabc4` | [Recibo F6](closure/builds/f6/rebuild_receipt.json) |
| F7 V3 seleccionado | `d972341f4ef4d3424b1bd94248e4c5aa0fdd98d27fb181a54e905ecbeedd86e9` | [Recibo F7 preservado](selected/build_f7_receipt.json) |
| Disco ordinario final | `c1191fb2fd8bf6b837717607946e9b1c35be6050a07aa2c3d3a635bc7a0a0e07` | [Recibo de producción](closure/builds/production/rebuild_receipt.json) |

Rehasheé los **20 artefactos** `game.elf`, `game.raw`, `game.map`, `game.bin` y `game.cue` de esos cuatro builds, comprobando también sus tamaños. Los inputs registrados por las ejecuciones nativas enlazan con los mismos ELF/BIN/CUE. El F7 utilizado es el V3 anterior; no se sustituye por una medida V4 o V5.

Todos los builds conservan el mismo World-v3 `PROGRAM.BIN`, SHA-256 `899cda0a02f78a2adca384162d868a86c0523e904f99f68b64bcdab308538ffe`. Sus gates de recursos, pack de F5–F7, memoria enlazada, capacidad ISO y CDDA declaran PASS. Los máximos de registros ISO son 63 para los diagnósticos y 62 para producción, dentro de la capacidad 64. El margen enlazado anterior a `engine_work_start` es 9.920 bytes en F5/F7, 9.856 en F6 y 7.744 en producción; el margen auxiliar restante es 22.444 bytes. Son comprobaciones del layout enlazado, no una medición adicional de todas las asignaciones posibles en ejecución.

Los recibos de build conservan su estado histórico `BUILT_REQUIRES_NATIVE_VALIDATION`. Las validaciones posteriores se enlazan mediante sus propios recibos; no se reescribieron los documentos de build para cambiar ese estado.

## Gates host finales

El consolidado revisado es [FINAL_VALIDATION.json](closure/FINAL_VALIDATION.json), procedente de `/workspace/scratch/8193d2d3004a/audit_base/final_selected_v3/FINAL_VALIDATION.json`. Verifiqué sus siete referencias de evidencia por SHA-256, las identidades seleccionadas y las siguientes comprobaciones subyacentes.

| Gate | Resultado de cierre | Comprobación realizada sobre la evidencia |
|---|---|---|
| Suite original del proyecto | **193/193 PASS**, 42 módulos | Suma de pruebas, resultados y códigos de salida; hashes de los 42 logs; 308 fuentes congeladas todavía idénticas. |
| Contrato original | **7/7 configuraciones PASS** | Resultados de compilación/ejecución y hashes de los siete ejecutables; los 30 inputs registrados siguen idénticos. Expectativas originales conservadas. |
| Contrato de objetos | **3/3 configuraciones PASS** | Resultados y hashes de los tres ejecutables; 56 inputs registrados idénticos; probes original y ampliado fijados por hash. |
| Replay con CPU nativa deshabilitada | **1.920 estados**, cero diferencias, cero grupos de objetos | Recibo de build, hash real del ejecutable y resumen por fases; `ER567_DISABLE_CPU` conserva el camino deshabilitado. |
| Perfil final de la variante exacta | **1.920 estados PASS** | Recibos de build y replay, hash real del ejecutable y hash del informe comparativo. El informe conserva los mismos contadores y filas de PC que V1. |

En el contrato de objetos, `default` y `disabled` registran cero admisiones; `trusted` registra dos. Cada configuración conserva 21 casos de prioridad de callbacks. El probe compara CPU y Board crudos con su referencia e incluye publicación privada, instalación pública del mismo puntero, otro puntero, nulo, desinstalación, rutas pending y republicación privada. El probe original incluido no fue modificado para el cierre.

Los detalles están en [original_tests.json](closure/host/original_tests.json), [original_contract.json](closure/host/original_contract.json), [object_contract.json](closure/host/object_contract.json), [disabled_replay.json](closure/host/disabled_replay.json) y [profile_comparison.json](closure/host/profile_comparison.json). Los logs de las pruebas están bajo `closure/host/logs/`.

Los oráculos de presupuestos, alias, flags, deuda y orden de accesos, así como la inversión exacta de `actor_words`, mantienen las identidades ya revisadas en [FINAL_SELECTED.md](FINAL_SELECTED.md). No se repitieron ni se sumaron otra vez sus casos en este cierre. El trabajo de perfil host acredita estructura y equivalencia de trabajo; no es una medida de rendimiento Saturn.

## Medidas nativas de la fuente seleccionada

Las tres ventanas usan **40 jobs de calentamiento y 600 estados presentados nuevos**, con caché Full. Recalculé el comparador conservado en `closure/tools/compare_native.py` sobre los directorios originales y los ERB reales; sus tres resultados son exactamente iguales a los JSON archivados. Esa operación sólo leyó evidencia existente.

El comparador comprueba estado arquitectónico CPU/Board, inputs, tick terminal y tick mostrado, los bytes finales ERB, fuentes de diagnóstico, runtime, BIOS, fuentes del observador, backend y opciones normalizadas. También exige cero estados omitidos, cero cache drops, ausencia de cargas de estado o escrituras de memoria emulada, finalización reconocida y conteos de presentación válidos. Comprobé los hashes reales de los 57 archivos de input distintos registrados por controles, candidatas y arranque frío.

| Fase | Lógica control, ms | Lógica V3, ms | Reducción de lógica | Estados/s control | Estados/s V3 | Aumento de presentación |
|---|---:|---:|---:|---:|---:|---:|
| F5 | 43,740000 | **41,520000** | **5,0754 %** | 22,420777 | **23,600042** | **5,2597 %** |
| F6 | 41,276667 | **39,413333** | **4,5143 %** | 23,693507 | **24,772714** | **4,5549 %** |
| F7 | 49,298333 | **48,066667** | **2,4984 %** | 19,930962 | **20,430087** | **2,5043 %** |

Fuentes de cada fila: [comparador F5](closure/native/f5/comparison.json), [comparador F6](closure/native/f6/comparison.json) y [comparador F7](closure/native/f7/comparison.json). Cada directorio incluye resúmenes de control/candidata, manifiestos, comandos nativos, planes, resultados del controlador y recibos de exportación. No se promedian las tres fases.

| Fase | SHA-256 del ERB final idéntico entre control y candidata |
|---|---|
| F5 | `46d88a1b4fdf2f7e4a44e0649d0d69bb2321edab4d067dd11de632134e0c55c5` |
| F6 | `becf2ee59b1eee25013e45dbab4625224e3073dd6ae839617ccbdbaa690eb2ff` |
| F7 | `be6248477192e33e35d86ad3f0f943360a26ea9cc4dfe862718dac715731173e` |

Estas cifras proceden de FRT/VBlank de Saturn emulada. Los tiempos transcurridos del host en los controladores no se usan como rendimiento Saturn. Son ventanas acotadas con inicialización diagnóstica separada; no establecen una media de fase completa, continuidad de una partida ordinaria ni un intervalo de confianza por repeticiones.

## Disco ordinario y arranque frío

La producción final declara `diagnostic_initialization: null` y no incluye `BENCH.BIN` en el inventario de payloads. Su imagen tiene 280.746.480 bytes; los hashes comprobados son:

| Artefacto ordinario | SHA-256 |
|---|---|
| `game.bin` | `14bbecdaa0e9f4733ecefedc4805710a655da0e63e2f79873e0d10cf128574fc` |
| `game.cue` | `e635b40be1acf374c6226d1c7bb1f750452a2e0f1ca11b35bd981d38f573992f` |

El [controlador de arranque frío](closure/native/cold_start/controller_result.json), su [plan](closure/native/cold_start/plan.json) y el comando nativo registran esos mismos BIN/CUE y el ELF ordinario `c1191fb2…0a0e07`. El resultado es PASS, con código de salida del backend 0, inputs sin cambios y salida reconocida.

El terminal acotado es **F1, `board_ticks = 305`, `displayed_tick = 302`, pantalla `play` y código cargado**, con estado de aplicación válido. Se observaron título, selección, preparación y juego. El controlador usó pulsaciones ordinarias de START y juego; constan 12 eventos, incluidas las liberaciones finales. No hubo inicialización diagnóstica, carga de savestate, modificación de bytes de estado ni escrituras externas de memoria emulada.

El límite solicitado era tick 300 y la observación terminal quedó en 305. Se observó únicamente F1. Este gate acredita el arranque frío acotado del disco ordinario seleccionado; no acredita recorrido de F1 a F7, reinicio ni finalización de una partida. `restart_verified` permanece falso.

## Invariantes de integración

La comprobación estática se repitió contra la fuente activa sin cambiar el checker histórico. Permanecen las conclusiones de identidad y composición del dictamen anterior:

- `er09_ready(pc)` precede al loop y mantiene los guards originales de CPU, IRQ/NMI, trace, parada, bus y callbacks.
- El hook exige el rango original y `er_scale_resident_enabled()` antes de ejecutar el kernel. La fuente de publicación y revocación privada es idéntica al control; una instalación pública del mismo puntero revoca igualmente el permiso.
- El kernel V3 no retiene punteros entre llamadas. La base local `actor_words` se construye tras validar el actor y su span; se conserva la revisión previa de alias y orden de acceso.
- Retirar sólo el include nativo y los dos bloques del hook recupera todo `er_local_fast.inc` del control byte a byte, incluido el decodificador, prioridad legacy, pending/reject, salidas y tail de sincronización de fault latches.
- No hay buckets legacy no nulos en `0x60510..0x60d91`. Las continuaciones internas conservan esa frontera y los destinos exteriores vuelven al tail original. La restauración V3 no reincorpora el filtro V4/V5.

La comparación estática y los contratos finales refuerzan estos puntos; no convierten el conjunto de casos revisados en una demostración para todo estado concebible del programa. La igualdad ERB se limita a su exportación arquitectónica y de Board: no contiene todo el estado SH2, voces SCSP vivas ni historia de raster anterior.

## Reproducción y preservación

El checker nuevo verifica la coherencia de las copias, las identidades seleccionadas, los gates, los enlaces entre builds y ejecuciones y la conservación de todos los archivos históricos. Su modo normal funciona con este paquete de texto:

```sh
python3 -B verify_review_package.py
python3 -B check_closure.py
```

Si siguen disponibles las rutas originales, el modo de lectura externa vuelve a verificar fuentes, binarios y ERB reales:

```sh
python3 -B check_closure.py --live
```

El recibo de esta ejecución se creó con:

```sh
python3 -B check_closure.py --live --output closure_receipt.json
```

El script rechaza reemplazar un recibo existente. No ejecuta los binarios que verifica. Las copias de entrada son sólo texto; no se añadieron ELF, ROM, discos, savestates ni core dumps al paquete. [closure/manifest_before.json](closure/manifest_before.json) preserva el inventario anterior. `PACKAGE_SHA256.json` mantiene su formato `independent-review-relative-sha256-v1`, actualiza el inventario relativo y señala este cierre como punto de entrada.

`check_selected.py`, su recibo y `FINAL_SELECTED.md` conservan la lista de pendientes que era correcta cuando se emitieron. **Este cierre posterior resuelve esos pendientes mediante evidencia de la composición exacta seleccionada, sin reescribir la historia.** No queda un gate solicitado pendiente en esta revisión. La prueba en Saturn física, la continuidad ordinaria completa y los demás límites descritos arriba siguen fuera del alcance acreditado.
