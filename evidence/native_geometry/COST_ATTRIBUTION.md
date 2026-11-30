# R08 — coste residual y selección de geometría

El control global sigue siendo `808d2ea8141cf960d965a2dd16e493b5a01f7258`. La comparación incremental usa R07 `d15d754d6fb802a9703c6a3c571736f228ae7560`; los replays completos siguen contrastándose con R06 original `9d0293255f759e2ef538429827c405714d16f093`. No se sustituyeron controles ni expectativas.

## Medida actual, empezando por F7

La instrumentación R08 se calibró sobre una copia inmutable de R07. Reproduce exactamente los contadores históricos y las tablas de objetos; los 1.920 estados completos de F5/F6/F7 coinciden con los pins del oráculo. Las nuevas columnas de geometría son medidas directas, no una clasificación reutilizada de un perfil antiguo.

| Evento de la región `[0x2902,0x2f1a)` en R07 | F7 | F5 | F6 |
|---|---:|---:|---:|
| Llamadas al decodificador genérico | 92.298 | 0 | 81.854 |
| Fetches de opcode, palabras | 92.298 | 0 | 81.854 |
| Fetches de extensión, palabras | 54.594 | 0 | 47.477 |
| Entradas al lote genérico desde la región | 1.731 | 0 | 1.562 |
| Entradas por el preámbulo principal | 595 en `2902` | 0 | 553 en `2994` |
| Otras entradas, interiores | 1.136 | 0 | 1.009 |

La ausencia en F5 corresponde a esta ventana, no a toda la fase. El cuerpo tiene dos preparaciones y seis consultas de terreno encadenadas, sin llamadas internas. Eso permite ejecutar recorridos completos por entrada nativa y aprovechar una implementación compartida entre F6 y F7.

Fuentes: [calibración R07](post_profile/CALIBRATION.json), [análisis del cuerpo](../../verification_tools/native_geometry/geometry/ANALYSIS.md) y [revisión independiente del perfil](review/profile/REVIEW.md).

## Trabajo retirado por la selección

| Evento de la CPU del juego | R07 F7 | R08 F7 | Cambio |
|---|---:|---:|---:|
| Despacho exterior | 280.446 | 280.446 | 0 |
| Entradas a `er09_run` | 80.074 | 80.074 | 0 |
| Llamadas al decodificador genérico | 499.477 | 416.480 | −82.997 |
| Retornos genéricos de tipo 1 | 446.115 | 363.118 | −82.997 |
| Fetches genéricos de opcode | 504.277 | 421.280 | −82.997 |
| Fetches genéricos de extensión | 357.518 | 309.782 | −47.736 |
| Resoluciones de dirección efectiva | 275.644 | 237.063 | −38.581 |
| Llamadas genéricas dentro de geometría | 92.298 | 9.301 | −82.997 |

El ahorro ocurre dentro del lote residente. **No se reducen los despachos exteriores**, cuyas fronteras originales permanecen. Los intentos del decodificador no se presentan como instrucciones retiradas sin clasificar su retorno.

En F7 hay 10.901 intentos del helper, 1.600 aceptaciones y 13.819 grupos ejecutados. Las aceptaciones pueden recorrer varios grupos y sondas. De los 9.301 rechazos, 8.309 corresponden a PCs sin cabeza nativa implementada. Los contadores no distinguen la causa exacta de los otros 992: no se etiquetan todos como cortes por presupuesto.

En F6 se eliminan 73.881 llamadas al decodificador, 41.725 fetches de extensión y 34.108 resoluciones EA. Quedan 7.973 llamadas genéricas en la región; el helper acepta 1.429 entradas y ejecuta 12.452 grupos. En F5 todos los contadores son idénticos a R07 y no se intenta geometría.

Fuentes: [comparación de geometría](post_profile/GEOMETRY_ONLY_V1_COMPARISON.json) y [reproducción portable independiente](review/profile/portable_cli_receipt.json).

## Qué significan los accesos y los presupuestos

En F7 el helper registra 27.598 solicitudes de lectura y 8.999 de escritura, equivalentes a 50.918 y 14.592 bytes respectivamente. Son accesos de datos ejecutados por el cuerpo nativo. **No representan una reducción de tráfico guest total**: los oráculos exigen los mismos datos, efectos y orden que la ruta original. Las lecturas ROM efectivas conservan `fr1/fr2`, sin retener punteros a páginas ni modificar políticas de caché.

Los límites por grupo admiten una ruta sólo si puede empezar su última instrucción. Esa instrucción puede dejar deuda; una ruta no admitida continúa por el decodificador original. Se probaron todos los bytes de entrada de la región y presupuestos de −1 a 216 en las 84 cabezas, además de rutas largas, flags, alias y guardas. La integración conserva las sincronizaciones virtuales de los falsos positivos del bucket `2f10`, así como el tail original del lote.

| Componente | Evidencia disponible | Límite de atribución |
|---|---|---|
| Trabajo del juego | CPU/Board completos, cargos guest, accesos ordenados y oráculos de cuerpos | No es una partición de milisegundos SH-2. |
| Despacho/decodificación/EA | Contadores del perfil y tablas por PC | Los contadores no acreditan velocidad Saturn. |
| Resolución de instrucciones ROM | Palabras de opcode/extensión evitadas | No separa el coste de hit/miss del caché ROM nativo. |
| Datos | Eventos byte/word ordenados del helper | No cubre por sí solo todo el tráfico de todas las rutas. |
| Presupuestos, deuda e interrupciones | Oráculos, estado crudo, guards y contratos reales | No hay una medida nueva de tiempo SH-2 exclusivo de los cortes. |
| Rendimiento | FRT y VBlank del diagnóstico nativo original | Ventanas acotadas; no medias de fase ni Saturn física. |

## Evaluación nativa y descarte de la combinación

Todos los resultados válidos usan 40 estados de calentamiento y 600 medidos, con el mismo diagnóstico, entradas, runtime, BIOS, observador y configuración. Los tiempos siguientes son de lógica Saturn emulada; el tiempo de pared del host no decide la selección.

| Variante | F5, ms | F6, ms | F7, ms |
|---|---:|---:|---:|
| Control global `808d2ea` | 43,7400 | 41,2767 | 49,2983 |
| R07 publicado | 41,5200 | 39,4133 | 48,0667 |
| Sólo extensión de objetos especiales | No medida | No medida | 47,3067 |
| **Sólo geometría, seleccionada** | **41,4850** | **36,8633** | **45,5133** |
| Geometría + extensión de objetos | 41,9917 | 37,2033 | 45,3217 |

La extensión especial tiene equivalencia verificada y elimina 14.574 llamadas genéricas en F7. La combinación elimina 97.571, exactamente la suma de los dos ahorros estructurales. Los tiempos no se suman: añadir objetos a geometría ahorra sólo 0,1917 ms adicionales en F7, mientras pierde 0,5067 ms en F5 y 0,3400 ms en F6 frente a geometría sola. Por ello el código de objetos R07 queda intacto en el producto. El prototipo, los oráculos y las medidas de la ampliación se conservan para investigación.

El perfil de F5 es idéntico entre variantes; por tanto, no se atribuye la diferencia de −0,0350 ms de la selección a trabajo geométrico ejecutado. Tampoco se adjudica con estos datos el coste indirecto de la combinación a una causa concreta de caché, disposición o compilación. No se cambió ninguna de esas políticas.

La primera ejecución F6 de geometría falló en el observador al descomprimir `capture.pending`: una copia parcial de 155.648 bytes. Ocho capturas completas conservadas sí decodifican. El recibo fallido sigue intacto y queda excluido del rendimiento. Una nueva ejecución del mismo BIN/ELF y de todos los mismos inputs completó el protocolo y pasó ambos comparadores. Véase [la identidad de la repetición](native/f6_retry_identity.json).

Resultados completos: [ventanas seleccionadas](native_windows.json), [experimentos](experiments.json) y [controles R07 repetidos](controls/r07_repeat_comparison.json).

## Trabajo pendiente

La selección alcanza 23,6156 / 26,4522 / 21,5590 estados nuevos/s en F5/F6/F7. El objetivo de 53–55 sigue abierto. Quedan 416.480 llamadas genéricas en F7, incluidas 9.301 dentro de geometría; los despachos exteriores tampoco disminuyen. Es necesario volver a atribuir el residual antes de elegir otro cuerpo completo. Las zonas gráficas `9000–9fff` y `b000–bfff` siguen siendo candidatas de la CPU del juego, sin que estas medidas identifiquen un problema del renderizador Saturn.

No se ha validado una campaña nativa continua nueva ni Saturn física. Los replays de checkpoints y el arranque frío acotado tienen sus alcances propios; no sustituyen arranque→F1→F7→créditos→regreso→nueva partida.
