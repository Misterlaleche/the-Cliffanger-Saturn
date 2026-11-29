# R06: optimización estructural del núcleo nativo — punto de recuperación

Fecha: 2026-11-29. Base exacta: `9d0293255f759e2ef538429827c405714d16f093`.

## Estado de esta rama

Esta rama continúa R06 y no modifica main. Este primer commit conserva el estado de investigación tras un reinicio del entorno que vació /tmp y /dev/shm. Los fuentes recuperados se encuentran ahora en `native_cpu_working/`. La integración y la mejora final de rendimiento siguen pendientes de aceptación.

Las cifras de los experimentos nuevos que aparecen a continuación fueron observadas y comunicadas durante la sesión anterior al reinicio. Sus recibos, ejecutables y estados finales estaban en los directorios temporales perdidos. Por tanto, este documento es un registro de sesión; no sustituye los recibos primarios ni permite reproducir por sí solo esas verificaciones. Los resultados que se reconstruyan se deberán volver a verificar y documentar por separado.

## Recuperación posterior al reinicio

Se han recuperado los generadores de actores, geometría y semántica, el emisor de fragmentos y los cuatro ficheros de las pruebas diferenciales. Los cinco includes de producción se han regenerado desde R06 y coinciden con sus SHA-256 anteriores al reinicio. Véanse `native_cpu_working/delivery.json` y `native_cpu_working/regeneration_verified.json`.

Las comparaciones históricas reconstruidas están marcadas como históricas. No se presentan como nuevas ejecuciones. La unificación de páginas y la publicación final todavía se están recuperando.

El primer control nativo nuevo de R06 después del reinicio ha completado 600 trabajos + 40 de calentamiento: 53.7033333333 ms de lógica y 18.3141139143 estados nuevos/s. Su ERB final vuelve a tener SHA-256 `be6248477192e33e35d86ad3f0f943360a26ea9cc4dfe862718dac715731173e`. Esta repetición confirma el control; no demuestra todavía el rendimiento del candidato.

## Objetivo y condiciones

La petición es optimizar a grandes rasgos: reducir el trabajo del intérprete 68000 en los caminos calientes, conservando el juego y su temporización. Se mantienen el core y ROM originales, los ciclos del huésped, las siete fases, la carga de trabajo, las puertas de aceptación y los comprobadores originales. No se admite frameskip, reproducción de estados, reducción de enemigos ni FPS deducidos del tiempo del host.

No se publica en este punto una nueva distribución jugable BIN/CUE.

## Mediciones nativas observadas antes del reinicio

Mednafen de Saturn, 600 trabajos medidos y 40 de calentamiento, checkpoints fijos. Los tiempos proceden del temporizador/FRT y VBlank emulados; no son una medición en Saturn física ni FPS del host.

Controles R06:

| Fase | Checkpoint | Lógica ms/trabajo | Estados nuevos/s |
|---|---|---:|---:|
| 5 | 54382_active | 44.7633333333 | 21.9143243419 |
| 6 | 68400_sample | 41.7766666667 | 23.4000412465 |
| 7 | 76201_active | 53.7033333333 | 18.3141139143 |

Experimentos comparados en fase 7:

| Variante | Lógica ms/trabajo | Estados nuevos/s | Cambio aproximado |
|---|---:|---:|---:|
| Unificación de páginas duplicadas | 53.2933333333 | 18.4553538674 | +0.771% |
| Política O2 seleccionada | 53.4433333333 | 18.3985972691 | +0.461% |
| AOT de actores con selector por iteración | 55.2566666667 | 17.8053885278 | -2.778% |
| AOT de actores con puerta combinada | 54.2416666667 | 18.1382836140 | -0.960% |
| AOT de geometría con puerta combinada | 54.3000000000 | 18.1108290979 | -1.110% |

Todas las comparaciones nativas anteriores pasaron el comparador original de comportamiento y estado final. Las variantes que empeoran el tiempo no fueron seleccionadas como mejora. La ventaja medida del primer cambio es pequeña y no alcanza el salto de rendimiento buscado.

## Cambio estructural probado: una sola copia de cada página

Se identificaron 28 pares de funciones: la variante con acceso rápido a RAM y su equivalente genérico. El generador comprobaba que, tras normalizar únicamente los accesos a memoria, ambas funciones eran idénticas y tenían los mismos casos en el mismo orden.

Se conservaron 125 funciones principales, se eliminaron 28 duplicados y se sustituyeron 1,122 accesos por seis adaptadores pequeños. El adaptador usa la base rápida sólo cuando existe; en otro caso llama al acceso original, con la dirección original. No forma un puntero nulo antes de comprobarlo.

Resultado observado del enlace de producción:

- R06: fin residente 0x060E3F90.
- Unificación: fin residente 0x060D7790.
- Ahorro: **51,200 bytes (50 KiB)**.
- El overlay existente permaneció en 24,496 bytes de un límite de 24,576.

Pruebas previas: 10 pruebas del generador; 51,156 comparaciones de CPU/Board/orden de accesos; 36 casos de base nula y desplazamiento con signo.

Hash conocido de la salida traducida unificada:
`3a1ab53a62baaa0d953ad496b6d6eade15445662bf9de5a03d3cee51f2847673`.

## Apuesta principal pendiente: bloques AOT con operandos resueltos

Copiar el opcode como constante no bastó: las funciones de resolución de operandos seguían fuera de línea y mantenían buena parte del coste del intérprete.

Se desarrolló un adaptador semántico que copia 15 funciones originales, cambia sólo sus identificadores y su prefijo de declaración para hacerlas always_inline, y prueba que la transformación inversa restaura cada definición original byte por byte. El core genérico original permanece intacto.

Regiones seleccionadas:

- Actores: 78 cabeceras, 62 del gestor y 16 de movimiento.
- Geometría: 150 cabeceras, 57 de fase 5 y 93 compartidas por fases 6/7.
- La selección exacta excluye extensiones, huecos y direcciones impares.
- Se conserva cada retirada de instrucción, su presupuesto de ciclos, las salidas de control y las puertas de prioridad originales.

La puerta combinada evita comprobar los selectores exactos en cada instrucción genérica. Conserva una única tabla gruesa de 3,336 bytes y restituye el resultado histórico del selector legacy mediante correcciones constantes de sus bytes alterados.

Contrato público de los bloques:

- 0: no hubo retirada; no volver a intentar la misma primitiva.
- 1: hubo avance; aplicar los límites exteriores originales.
- 3: hubo avance y rechazo/límite; terminar el lote.
- La sincronización de fallo permanece en el punto exterior original.

### Última versión, dividida para acotar el compilador

La expansión completa preservó comportamiento, pero las compilaciones grandes de SH-2 fueron terminadas por falta de recursos. La última versión divide el código en funciones privadas de un máximo de 32 cabeceras:

| Familia | Cabeceras por función |
|---|---|
| Actores | 32, 30, 16 |
| Geometría | 32, 25, 32, 32, 29 |

Un resultado privado 4 permite continuar por una arista ordinaria comprobada a otro fragmento con presupuesto positivo. El despachador público lo consume; nunca puede exponerlo. Conserva el avance previo y convierte un rechazo posterior en 3. JSR, RTS y JMP mantienen su salida ordinaria 1.

Resultados comunicados de las pruebas C completas de esta última versión:

| Comprobación | Actores | Geometría | Total |
|---|---:|---:|---:|
| Comparación exacta de estado y accesos ordenados | 86,295 | 165,027 | 251,322 |
| Comparación arquitectónica con el core original | 83,387 | 139,019 | 222,406 |
| Instrucciones retiradas | 251,758 | 413,528 | 665,286 |
| Casos explícitos añadidos de frontera | 10 | 10 | 20 |
| Fallos | 0 | 0 | 0 |

Tres pruebas adicionales del emisor y despachador pasaron. Una prueba negativa que exponía deliberadamente el resultado privado 4 no llegó a ejecutarse: el compilador fue terminado y después el entorno se desconectó. **No se cuenta como una prueba negativa superada.**

No se obtuvo enlace de producción de esta versión dividida, tamaño admitido por las puertas originales ni medición nativa. La corrección C no demuestra una mejora de rendimiento.

Hashes conocidos para comprobar la recuperación:

- Cuerpo actores dividido: `06ccfcf694ffc1078ac04910456fa1448e588d5943d8787f170d7884ea113078`.
- Cuerpo geometría dividido: `9247df97ed25d12399ef34b9d7cb84e82c03c56c085c4aa453c744992ba84b64`.
- Adaptador semántico: `979c744fa54ad3b1915dcc80ad6b32284afb4895ae4ee55da0bc2e330295a94f`.

## Fuentes originales fijadas

| Fichero | SHA-256 |
|---|---|
| project/cd/PROGRAM.BIN | 899cda0a02f78a2adca384162d868a86c0523e904f99f68b64bcdab308538ffe |
| project/logic/translated.inc | 4d3e95cb1a1c4e35a66b8f76f9a677a7942d2609d3f3c342cca3382329527f4c |
| project/logic/board.c | f86468822b7035cb5c4dc1475b0819a7f745b49332f3b536ea78e770183ff466 |
| project/logic/fast_cpu.inc | ab418ab892402c73ddccc90231efb0981e5da1e5bd8634c3340a0fd43e82ef1c |
| project/logic/fast_fault.inc | ddb3f41d5f4ef3b04858b18d6501f8509ff736e5644e9d4ea12549d59f640cd8 |
| project/logic/legacy_membership.inc | 8916733fd547c46e2dbca99905eea122598568de62f90a68acf8c3c024902a03 |
| build_late_perf.py | 93ee4a672ca5cdc823565385882ecedd18bde4255a2d58016ce2f89c7ebdcd88 |
| rebuild17.py | 93a2ef72809672c44ad679888c8783d1c5895019787cf77a8bcc729ec0290e72 |

## Trabajo necesario para aceptar una revisión

1. Recuperar los generadores y pruebas, distinguir recuperación exacta de reconstrucción y publicar los fuentes recuperados en esta rama.
2. Restaurar R06 exacto desde sus fuentes y SDK, sin tomar R07 como base.
3. Regenerar las salidas y confrontar los hashes conocidos.
4. Volver a ejecutar las pruebas de generación, diferenciales y controles negativos pertinentes.
5. Compilar con la receta original, admitir el tamaño residente/overlay y conservar los recibos.
6. Comparar las rutas de las siete fases y el estado nativo final con R06.
7. Medir los mismos checkpoints en el temporizador de Saturn emulado; seleccionar sólo una mejora demostrada.

Los archivos de evidencia históricos de R06 que ya estaban en este repositorio permanecen disponibles y no han sido sustituidos por este registro.
