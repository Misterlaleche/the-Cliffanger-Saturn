# Atribución residual del control 808d2ea

Control de rendimiento: `808d2ea8141cf960d965a2dd16e493b5a01f7258`. Oráculo semántico independiente: R06 `9d0293255f759e2ef538429827c405714d16f093`.

Las tres ventanas contienen 600 estados medidos después de 40 de calentamiento. Los controles recién construidos reproducen exactamente los tiempos de lógica y la cadencia publicados; sus `game.raw` son idénticos a los publicados. No se extrapolan medias de fase.

## Qué se puede atribuir

| Componente | Evidencia disponible | Límite |
|---|---|---|
| Tiempo total de lógica | FRT de Saturn emulada en el diagnóstico original | Incluye todas las rutas de ejecución; no es una partición exclusiva por función |
| Estados nuevos presentados | 600 estados y VBlank del mismo diagnóstico | Ventana acotada; no media de fase ni Saturn física |
| Despacho y decodificación | Entradas, retiros, palabras de opcode/extensión, resoluciones EA | Recuentos host, no porcentajes de milisegundos SH-2 |
| Trabajo del juego y presupuestos | Cargos de ciclos 68000 exclusivos por ruta, deuda y cancelaciones de polling | Un ciclo guest no equivale a un ciclo SH-2; cancelar presupuesto no ejecuta ese trabajo |
| Datos | Lecturas/escrituras ordenadas del camino genérico de cada región | Algunos accesos directos legacy/overlay no pasan por estos hooks |
| Resolución ROM | Solicitudes de fetch y accesos ROM observados | El camino host no reproduce el coste de acierto/fallo del caché ROM de Saturn |
| Localización SH-2 | PCs leídos de savestates nativos sin instrumentar producto | Muestreo sesgado por límites de frame del emulador; no estimador de tiempo exclusivo |

No se dispone de una partición exacta de milisegundos SH-2 entre trabajo útil, despacho, decodificación y caché ROM. La selección combina recuentos actuales con sustituciones medidas por el diagnóstico nativo, sin convertir los ciclos guest en tiempo físico.

## Comparación de las regiones candidatas

| Región de código | Retiros genéricos F5 | F6 | F7 | Fracción genérica F7 |
|---|---:|---:|---:|---:|
| Objetos comunes, seis intervalos de código | 112,191 | 100,607 | 116,416 | 21.58% |
| Movimiento, subconjunto de objetos | 56,164 | 45,931 | 56,583 | 10.49% |
| Geometría 0x2902–0x2f1a | 0 | 81,854 | 92,298 | 17.11% |
| Preparación gráfica 0x9ae6–0x9b48 | 0 | 0 | 50,400 | 9.34% |

Los intervalos de objetos excluyen los datos incrustados entre rutinas. Movimiento ya está incluido en objetos. La preparación gráfica pertenece a la CPU del juego; este recuento no identifica un defecto del renderizador Saturn. Geometría es un candidato común a las ventanas F6/F7; su ausencia en esta F5 no prueba ausencia durante toda la fase.

## Trabajo y costes de ejecución en F7

| Evento | Cantidad en 600 estados |
|---|---:|
| Entradas al despachador exterior | 280,446 |
| Intentos del intérprete genérico | 591,122 |
| Instrucciones genéricas individuales retiradas | 539,492 |
| Entradas al lote genérico | 80,074 |
| Resoluciones de dirección efectiva | 314,458 |
| Rechazos de dirección efectiva | 43,367 |
| Cortes por presupuesto del lote genérico | 8,287 |
| Presupuesto guest cancelado por polling | 1,061,784 |

El balance de cargos exclusivos coincide con los 49.680.880 ciclos guest solicitados. No hay doble suma de un kernel incluido dentro de su llamador.

| Ruta | Cargo guest exclusivo F7 |
|---|---:|
| `legacy_translated` | 27,253,804 |
| `generic_instruction` | 6,127,350 |
| `generic_stream` | 55,200 |
| `resident_actor` | 1,612,928 |
| `resident_scroll` | 4,136,740 |
| `overlay_actor` | 1,983,546 |
| `overlay_collision` | 643,104 |
| `overlay_scroll_long` | 5,003,764 |
| `overlay_map` | 1,037,048 |
| `core_step` | 1,589,796 |
| `raster` | 237,600 |

## Elección y comprobación del prototipo

Objetos es la mayor región genérica común a las tres ventanas entre los candidatos iniciales. Se sustituye el camino normal, la animación y cinco cuerpos completos de movimiento; los casos no admitidos mantienen la continuación original. El actor 0x62b56–0x62c66 ya optimizado es una región distinta.

V1 elimina en F7 91.645 entradas genéricas, 91.645 fetches de opcode, 81.085 palabras de extensión y 38.814 resoluciones EA. No reduce las entradas al despachador exterior ni al lote genérico: se conserva el trabajo condicionado por los presupuestos y las fronteras originales. Este resultado demuestra sustitución de trabajo dentro del lote, no una supuesta reducción del número de estados de juego.

La primera implementación empeora F7 pese a esos ahorros. La revisión del SH-2 ligado encuentra 421 instrucciones de preparación de direcciones antes de seleccionar el grupo y 248 bytes de locales. De 29.155 intentos del helper, 23.607 llegan a PCs sin cuerpo implementado. El tramo especial 0x60640–0x60722 aporta 15.167 de esos intentos y sigue ejecutándose por su continuación genérica.

La variante con saltos directos no resuelve esa preparación y también se descarta. Una base de RAM canónica del actor con offsets literales reduce la preparación a 11 instrucciones y los locales a 20 bytes, sin adelantar datos ni cambiar aliases. Su medición F7 baja a 48,0667 ms y sube a 20,4301 estados/s. La evaluación de un selector exacto exterior se registra por separado; no se suma su efecto a los porcentajes de otras variantes.

## Fuentes y reproducción

- [Tablas y estado completo del perfil](profile/results/analysis.json).
- [Informe del perfil](profile/results/REPORT.md).
- [Prueba de portabilidad](profile_portability/portability_receipt.json).
- [Herramientas fijadas a 808d2ea](../../verification_tools/native_regions/profile/README.md).
- [Muestras SH-2 del control F7](native_profile_f7/native_pc_profile.json).
- [Muestras SH-2 de V1](native_profile_objects_v1_f7/native_pc_profile.json).

Los perfiles posteriores usan manifiestos propios. No se relajan los pins del perfil del control ni las expectativas de estado para aceptar un candidato nuevo.

## Confirmación de la composición seleccionada

El perfil final de V3 sin filtro exterior conserva exactamente los contadores de trabajo de V1. En F5/F6/F7 las entradas genéricas pasan, respectivamente, de 515.531 a 411.431, de 652.980 a 560.802 y de 591.122 a 499.477. Las resoluciones EA pasan de 260.935 a 218.372, de 329.967 a 288.305 y de 314.458 a 275.644. Las entradas al despachador exterior y al lote genérico no cambian.

La composición final pasa las tres ventanas nativas: F5 41,5200 ms / 23,6000 estados nuevos/s; F6 39,4133 ms / 24,7727; F7 48,0667 ms / 20,4301. El selector exterior V4/V5 reduce intentos rechazados pero no mejora la mejor ventana V3 y no se integra. Los resultados completos están en [native_windows.json](native_windows.json), [experiments.json](experiments.json) y [el perfil final](post_profile/final/FINAL_RESULTS.md).
