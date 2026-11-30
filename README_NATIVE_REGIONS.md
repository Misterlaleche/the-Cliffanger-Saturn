# R07 — sustitución nativa de objetos comunes

## Resultado y alcance

Se selecciona **V3 `actor_words`, sin el selector exterior de cabezas V4/V5**. Añade cuerpos nativos de objetos comunes sobre el motor compacto, conservando el checkpoint publicado `808d2ea8141cf960d965a2dd16e493b5a01f7258` como control de rendimiento y R06 original `9d0293255f759e2ef538429827c405714d16f093` como oráculo semántico.

La mejora es verificable pero todavía pequeña frente al objetivo de **53–55 estados nuevos por segundo**. No se declara alcanzado ese objetivo ni cerrada una versión para Saturn física.

| Ventana | Lógica control, ms | Lógica R07, ms | Reducción de lógica | Estados nuevos/s control | Estados nuevos/s R07 | Aumento de cadencia |
|---|---:|---:|---:|---:|---:|---:|
| F5 | 43,7400 | 41,5200 | 5,0754 % | 22,4208 | 23,6000 | 5,2597 % |
| F6 | 41,2767 | 39,4133 | 4,5143 % | 23,6935 | 24,7727 | 4,5549 % |
| F7 | 49,2983 | 48,0667 | 2,4984 % | 19,9310 | 20,4301 | 2,5043 % |

Cada ventana mide **600 estados nuevos después de 40 de calentamiento**. Son medidas FRT/VBlank de Saturn emulada con Mednafen, no tiempos host ni medias de fases completas. Los tres comparadores nativos originales pasan: CPU, Board, entradas y ERB terminal coinciden; diagnóstico, observador, configuración, BIOS y runtime son iguales dentro de cada par. [Resultados completos](evidence/native_regions/native_windows.json).

Los controles se reconstruyeron y midieron otra vez antes de evaluar candidatos. Sus `game.raw` coinciden byte a byte con los publicados y reproducen los tiempos de lógica y cadencia del checkpoint. El wrapper diagnóstico incluye una ruta absoluta; por eso control y candidato se construyeron desde el mismo ROOT, sin rebajar el comparador. [Auditoría de base](evidence/native_regions/base/BASE_AUDIT.md).

## Perfil actualizado y elección

El perfil parte del motor compacto publicado; no reutiliza una clasificación histórica del intérprete anterior. Entre las regiones candidatas, objetos comunes es la mayor región genérica compartida por las tres ventanas.

| Región | Retiros genéricos F5 | F6 | F7 | Fracción de retiros genéricos F7 |
|---|---:|---:|---:|---:|
| Objetos comunes, seis intervalos de código | 112.191 | 100.607 | 116.416 | 21,58 % |
| Movimiento, ya incluido en objetos | 56.164 | 45.931 | 56.583 | 10,49 % |
| Geometría `0x2902–0x2f1a` | 0 | 81.854 | 92.298 | 17,11 % |
| Preparación gráfica `0x9ae6–0x9b48` | 0 | 0 | 50.400 | 9,34 % |

Los intervalos de objetos excluyen tablas incrustadas. La geometría sigue entrando por ejecución genérica en estas F6/F7. La preparación gráfica es trabajo de la CPU del juego; estas observaciones no atribuyen por sí mismas un problema al renderizador Saturn.

En F7 se observaron 280.446 entradas al despachador exterior, 80.074 entradas al lote genérico, 591.122 intentos de instrucción genérica, 539.492 retiros genéricos, 314.458 resoluciones EA y 8.287 cortes del lote por presupuesto. El balance exclusivo de cargos guest coincide con los 49.680.880 ciclos solicitados; además se registran 1.061.784 ciclos de presupuesto cancelados por polling.

Estos datos distinguen trabajo guest, despacho, decodificación, fetch y accesos observados. **No permiten repartir de forma exclusiva los milisegundos SH-2** entre esas categorías. Los accesos host a ROM tampoco reproducen los costes de aciertos/fallos de la caché Saturn. Las muestras de PC nativo están sesgadas por los límites de frame del emulador y no se usan como porcentajes de tiempo. [Atribución y límites](evidence/native_regions/COST_ATTRIBUTION.md).

## Código seleccionado

El delta productivo modifica `phase567/cpu/er_local_fast.inc` y añade `phase567/cpu/er_native_objects.inc`. [Hashes del delta](NATIVE_REGIONS_FILES_SHA256.json).

Se sustituyen el recorrido normal de objetos `0x60510–0x60606`, la animación/selección `0x6083c–0x6093e` y cinco cuerpos completos de movimiento, incluidos sus RTS: entradas `0x60968`, `0x60a3a`, `0x60b30`, `0x60ba8` y `0x60cbe`. El camino especial desde `0x60640`, los otros movimientos, las llamadas externas y los casos no admitidos continúan por las rutas originales. No se presenta toda la región `0x60510–0x60fff` como traducida. Esta lógica es distinta del actor ya optimizado `0x62b56–0x62c66`.

El helper mantiene varios grupos dentro de una entrada nativa hasta encontrar un presupuesto, salida o continuación que deba respetarse. V3 valida el intervalo de 64 bytes del actor en WorkRAM y forma una base canónica `u16 *actor_words` con offsets constantes. No emplea `restrict`, no conserva punteros de páginas ROM y no anticipa lecturas de datos. El orden original se conserva también cuando actor, pila o tabla se solapan.

El gate exige `er_scale_resident_enabled()`. Instalar un callback por la API pública, incluso reinstalar el mismo puntero, sigue revocando la autorización privada. No se cambia el decodificador, el protocolo pending/reject ni la sincronización final de fault latches. Los presupuestos, la deuda negativa de la última instrucción, los flags, las entradas interiores y las fronteras de interrupción conservan sus reglas originales. No cambia el reparto entre los dos SH-2.

## Por qué se eligió V3

| Variante | Lógica F7, ms | Estados nuevos/s F7 | Decisión |
|---|---:|---:|---|
| Control `808d2ea` | 49,2983 | 19,9310 | Referencia |
| V1, cuerpos con switch | 49,8467 | 19,7121 | Descartada: empeora el control |
| V2, enlaces directos entre los mismos cuerpos | 49,9383 | 19,6796 | Descartada: empeora el control |
| **V3, base canónica del actor** | **48,0667** | **20,4301** | **Seleccionada** |
| V4, selector exacto exterior | 48,1983 | 20,3721 | No mejora V3; tampoco en F5 |
| V5, selector exacto con máscaras constantes | 48,0833 | 20,4185 | No mejora el mejor resultado V3 |

V1 ya eliminaba trabajo genérico, pero el SH-2 ligado preparaba direcciones con 421 instrucciones y 248 bytes de locales antes de seleccionar el grupo. V3 baja esa preparación a 11 instrucciones y 20 bytes de locales; el cuerpo ligado baja de 14.596 a 12.532 bytes. Es una revisión localizada del trabajo introducido por este prototipo, sin reabrir las políticas de caché, CPU en RAM interna, cadenas globales, inlining general ni overlays residentes descartados.

V4/V5 reducen intentos sin cuerpo, pero su coste adicional no mejora la mejor ventana. La diferencia V5–V3 es sólo 0,0167 ms en esta medida; no se atribuye significación estadística a esa diferencia ni se suman porcentajes entre variantes. Se conserva la composición V3 más simple. [Experimentos y decisiones](evidence/native_regions/experiments.json).

El perfil de la selección final confirma en F7 **91.645 intentos genéricos menos**, 172.730 palabras menos de opcode/extensión y 38.814 resoluciones EA menos. Las entradas al despachador exterior y al lote genérico permanecen iguales. La reducción ocurre dentro del lote; no se afirma haber eliminado globalmente el despacho. Los contadores de trabajo de V3 coinciden byte a byte con V1, mientras sus resultados nativos son distintos. [Perfil final](evidence/native_regions/post_profile/final/FINAL_RESULTS.md).

## Validación de la composición final

| Comprobación | Resultado y alcance |
|---|---|
| Oráculo V3 completo | 168.981 casos; comparación de CPU/Board y orden de accesos con la instrucción original |
| V3, aliases y presupuestos 1–200 | 547.811 casos; 78 entradas. Se solapa con la matriz anterior; no se suman como estados únicos |
| Negativos dirigidos | Detectan mutaciones de flags, deuda y orden; el orden puede diferir aunque CPU/RAM final coincidan |
| Contrato de publicación | 7/7 pruebas del contrato original y 3/3 del helper real; revocación por el mismo puntero incluida |
| Suite original | 193/193 pruebas en 42 módulos; 308 fuentes fijadas inalteradas |
| Regresión host activa | 11.720 estados completos iguales: 1.920 F5/F6/F7, 9.160 tempranos/transiciones/créditos y 640 de intro |
| CPU tardía desactivada | 1.920 estados completos iguales y cero grupos nativos nuevos |
| Ventanas nativas | F5/F6/F7 pasan el comparador original; mejora en las tres |
| Disco ordinario | Construido sin inicialización diagnóstica; controles originales de memoria, ISO, recursos y CDDA pasan |
| Arranque frío ordinario | Título, selección e inicio hasta F1 activa, tick de Board 305; sin cargar estados ni escribir memoria emulada |
| Revisión independiente | Identidad de fuente/ELF, alias, presupuestos, continuación y permiso privado verificados |

El caso dirigido `0x6090a`, presupuesto 145, ejecuta 10 instrucciones y termina con PC `0x6092c`, PPC `0x60926`, IR `0x026d` y deuda −19, igual que el original. Los rechazos por direcciones impares, aliases no canónicos o faults preservan la continuación sin mutación parcial no declarada.

Las referencias de validación tienen dos niveles: R06 original fija los replays completos, fixtures y suite; el oráculo focalizado de cuerpos compara los grupos con `er09_instruction` del control compacto `808d2ea`, cuyo cuerpo fija por hash. Su argumento `--original` necesita ese árbol compacto, porque R06 original no contiene `er_local_fast.inc`. Esta distinción no cambia las expectativas semánticas conservadas.

El binario ordinario termina en `0x060de1c0`, 12.736 bytes más arriba que el control. Quedan 7.744 bytes en el tramo intermedio y 22.444 bytes auxiliares tras la reserva de snapshot. El overlay `S2CPU.BIN` conserva sus 24.496 bytes y su hash. [Memoria](evidence/native_regions/builds/ordinary/memory_admission.json) · [Recursos](evidence/native_regions/builds/ordinary/iso_capacity_receipt.json) · [Arranque](evidence/native_regions/cold_start/controller_result.json).

La revisión de fuentes confirma que los 1.131 archivos originales conservados no cambian y que el delta compilado respecto a `808d2ea` son únicamente los dos archivos citados. Los informes intermedios conservan su fecha lógica y sus pendientes originales; [adoption.json](evidence/native_regions/adoption.json) cierra los gates con los recibos finales, sin reescribir esa historia.

## Reconstrucción y continuidad

Usar los dos paquetes R04 identificados en [BASE_R04.json](BASE_R04.json), reunir sus árboles y aplicar `changes/` de esta rama. Comprobar [CHANGES_SHA256.json](CHANGES_SHA256.json). No basta clonar el repositorio textual. Para los controles, preparar árboles separados aplicando la unión del commit `808d2ea` y la de R06 original; no sobreescribirlos con R07. [Guía de reproducción](verification_tools/native_regions/README.md).

`ENGINE_SCALE_FILES_SHA256.json` sigue identificando el checkpoint histórico: no es el manifiesto de la nueva selección. Los ZIP binarios de entrega tienen su propio inventario; el disco ordinario contiene `game.bin` y `game.cue` y se abre mediante el CUE.

**Quedan pendientes** la campaña nativa continua de este binario arranque → F1 → F7 → créditos → regreso → nueva partida y la prueba en Saturn física. Las ventanas host restauradas y los créditos lógicos no sustituyen esa campaña. Tampoco se acredita una mejora nativa de CD/cadencia en F2/F3/F4.

El perfil deja dos líneas concretas para el siguiente hito: el camino especial de objetos desde `0x60640`, que sigue genérico, y la geometría común desde `0x2902` en F6/F7. La preparación gráfica observada es otra región CPU por estudiar. Cada sustitución necesita su propio oráculo y comparación nativa; los conteos actuales no anticipan cuánto tiempo SH-2 se ganará.
