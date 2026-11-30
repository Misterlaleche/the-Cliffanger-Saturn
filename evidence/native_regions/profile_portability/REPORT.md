# Perfil residual del checkpoint 808d2ea

Observación host reproducible de las ventanas F5, F6 y F7: 40 estados de calentamiento y 600 medidos. Los 640 estados completos de cada ventana coinciden byte a byte con un control recién compilado y sus hashes coinciden con los del checkpoint aceptado. Los ERB finales y las once tablas por fase conservan sus expectativas fijadas. Los diez archivos seleccionados del motor y todos los inputs utilizados se fijan por SHA256 antes de compilar.

## Regiones completas: retiros genéricos efectivos

La tabla cuenta todos los PCs interiores observados. Movimiento es un subconjunto de objetos; no se suma otra vez. Los porcentajes son de instrucciones genéricas individuales, no de tiempo nativo.

| Región | F5 retiros | F6 retiros | F7 retiros | F7 % genérico | F7 ciclos guest |
|---|---:|---:|---:|---:|---:|
| objects | 112,191 | 100,607 | 116,416 | 21.58% | 1,531,296 |
| movement_subset | 56,164 | 45,931 | 56,583 | 10.49% | 784,508 |
| graphics | 0 | 0 | 50,400 | 9.34% | 484,800 |
| geometry | 0 | 81,854 | 92,298 | 17.11% | 869,492 |

## Decode y accesos dentro de cada región de F7

| Región | Fetch opcode | Fetch extensiones | Resoluciones EA | Rechazos EA | Lecturas datos | Escrituras datos |
|---|---:|---:|---:|---:|---:|---:|
| objects | 116,653 | 99,592 | 48,334 | 317 | 57,368 | 30,632 |
| movement_subset | 56,583 | 46,040 | 13,435 | 0 | 29,332 | 15,546 |
| graphics | 57,000 | 28,800 | 27,000 | 1,200 | 9,600 | 14,400 |
| geometry | 92,298 | 54,594 | 43,493 | 0 | 27,652 | 9,280 |

## Separación del trabajo observado

| Evento de los 600 estados | F5 | F6 | F7 |
|---|---:|---:|---:|
| Entradas al dispatcher exterior | 272,365 | 205,153 | 280,446 |
| Intentos genéricos | 515,531 | 652,980 | 591,122 |
| Retiros genéricos individuales | 488,350 | 634,671 | 539,492 |
| Lotes genéricos | 65,645 | 50,935 | 80,074 |
| Fetch de palabras observado | 1,041,509 | 1,211,517 | 1,390,629 |
| Resoluciones de EA | 260,935 | 329,967 | 314,458 |
| Rechazos de EA | 19,972 | 14,498 | 43,367 |
| Ciclos guest cargados, incl. polling | 46,933,072 | 33,494,080 | 49,680,880 |
| Presupuesto guest cancelado por polling | 746,052 | 756,352 | 1,061,784 |

## Alcance y límites

- Los ciclos guest son la deuda temporal del 68000 emulado. Las cancelaciones de polling consumen presupuesto sin ejecutar ese número de ciclos físicos de SH-2. No se convierten en porcentajes de milisegundos.
- Las rutas tienen cargos inclusivos y exclusivos. Se usa la columna exclusiva para evitar sumar dos veces un kernel llamado dentro del dispatcher. Las llamadas a funciones y los éxitos de lotes no equivalen a instrucciones retiradas.
- Los contadores de helpers reflejan el camino host: en Saturn hay RAM directa, lectura ROM residente y resolución de página diferentes. No son tiempos ni números de fallos de caché de Saturn.
- Los accesos de todo el motor son los observados en helpers y hooks. Algunas rutas legacy y del overlay acceden directamente a memoria sin pasar por esos puntos; por tanto no son un censo arquitectónico completo. La tabla de las regiones candidatas mide el camino genérico instrumentado y separa fetch de datos.
- Las ventanas son las mismas 600+40 de los controles; no son medias de una fase completa ni prueba de continuidad nativa. El perfil no modifica las entradas, las expectativas de estado ni la publicación privada del callback.
- La cadena de objetos tiene la mayor cobertura genérica común entre los tres candidatos. Su selección para optimizar necesita además la atribución y la medición nativa; estos contadores no predicen por sí solos la mejora de tiempo.

## Reproducción

Usar `build_profile.py --source /ruta/checkpoint-completo --output /ruta/nueva/build`, seguido de `run_profile.py --profile /ruta/nueva/build/profile --output /ruta/nueva/results` y `analyze_profile.py --results /ruta/nueva/results`. El constructor genera frozen.o, un control nuevo y el perfil. El runner también admite el par explícito `--baseline-replay` / `--baseline-receipt` generado por native_regions/build_replay.py. Las salidas deben ser nuevas y quedar fuera del árbol de fuentes. ROM, fixtures y fuentes originales se leen en su ubicación. El README del bundle detalla la reconstrucción desde los dos ZIP R04 y el changes del checkpoint.
