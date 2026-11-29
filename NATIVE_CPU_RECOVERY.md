# R06 — optimización estructural: estado y recuperación

**Estado al 29 de noviembre de 2026: trabajo bloqueado por la desconexión del entorno de ejecución. La revisión completa sigue sin aceptar.**

Base solicitada: [R06, `9d0293255f75`](https://github.com/Misterlaleche/the-Cliffanger-Saturn/commit/9d0293255f759e2ef538429827c405714d16f093). Rama de trabajo: `perf/r06-native-architecture`.

La mejor prueba completada gana **1,1874 % en estados nuevos por segundo en el checkpoint de la fase 7**, con estado final idéntico al control. El ahorro residente es **16.128 bytes (15,75 KiB)**. La mejora es pequeña respecto al salto de rendimiento solicitado.

Este punto conserva fuentes recuperables y el registro de resultados observados. Los fuentes nuevos se guardan en `native_cpu_working/`; la integración principal del repositorio sigue en R06. [El inventario de esta recuperación](native_cpu_working/DISCONNECT_RECOVERY_MANIFEST.json) distingue los archivos que coinciden con una huella anterior de los registros de sesión. Las nuevas copias recuperadas se archivan en `native_cpu_working/recovered_after_disconnect/`, para conservar intactos los 39 archivos y sus manifiestos del punto anterior.

## Interrupción y alcance de este registro

Después de un primer reinicio se reconstruyó R06, se repitieron los tres controles y se completaron tres candidatos de fase 7. La nueva desconexión ocurrió mientras se compilaban los diagnósticos de las fases 5 y 6 de la variante literal.

La última lectura local falló con `exec-server transport disconnected; failed to resume exec-server session: recovery timed out after 45s`. El entorno quedó marcado como `unavailable`. GitHub siguió accesible.

Los recibos completos, estados finales, mapas y resultados de las ejecuciones recientes estaban preparados localmente, pero su publicación final quedó interrumpida. Su permanencia tras la desconexión no se ha podido comprobar. [El registro estructurado de sesión](native_cpu_working/evidence/session_observations_2026-11-29.json) transcribe valores ya obtenidos; **no es un recibo primario de benchmark ni una nueva ejecución**. Los resultados anteriores al primer reinicio permanecen identificados como históricos en [el registro previo](native_cpu_working/evidence/history/recovery_before_second_disconnect.md).

## Mediciones completadas después de la primera recuperación

Mismo protocolo de R06: Mednafen Saturn, 600 trabajos medidos y 40 de calentamiento, checkpoints fijos y temporización FRT/VBlank del Saturn emulado. Estas cifras no son medidas en Saturn física, ni FPS deducidos del tiempo del ordenador anfitrión.

### Controles R06 repetidos

| Fase | Checkpoint | Lógica, ms/trabajo | Estados nuevos/s |
|---|---|---:|---:|
| 5 | 54382_active | 44,763333 | 21,914324 |
| 6 | 68400_sample | 41,776667 | 23,400041 |
| 7 | 76201_active | 53,703333 | 18,314114 |

Los tres reprodujeron los estados finales y los tiempos de los controles históricos.

### Candidatos de fase 7

| Variante | Lógica, ms/trabajo | Estados nuevos/s | Cambio frente a R06 | Comparador original |
|---|---:|---:|---:|---|
| Páginas unificadas + AOT dividido + semántica en línea | 53,165000 | 18,493387 | +0,9789 % | PASS |
| Expansión semántica general del lote genérico | 54,933333 | 17,912008 | −2,1956 % | PASS |
| **AOT dividido + palabras de extensión constantes** | **53,055000** | **18,531576** | **+1,1874 %** | **PASS** |

La expansión general se descarta por regresión de rendimiento. La variante literal es la mejor entre las tres mediciones completas de fase 7; **todavía no tiene resultados de candidato en las fases 5 y 6 ni aceptación global**.

El estado ERB final de la fase 7 fue idéntico al control, con SHA-256:

`be6248477192e33e35d86ad3f0f943360a26ea9cc4dfe862718dac715731173e`.

El comparador original comprobó el estado completo, la carga de trabajo y la identidad de las opciones y fuentes pertinentes. La coincidencia de un checkpoint no demuestra por sí sola la equivalencia del recorrido completo.

## Cambios estructurales implementados y probados localmente

### 1. Una sola copia de cada página traducida

Se unificaron 28 pares de páginas, manteniendo las 125 funciones principales y eliminando las 28 copias genéricas redundantes. La transformación adapta 1.122 accesos a memoria mediante seis ayudantes. Con base rápida válida se usa la ruta original de RAM; sin ella se conserva el acceso original y su dirección. Los desplazamientos con signo y la comprobación de base nula forman parte de las pruebas.

El generador reconstruido prueba por inversión que las variantes originales coinciden tras normalizar exclusivamente esos accesos. La salida actual tiene SHA-256 `491f1e244229fbdc2d9a1edd74f619880a5ca866c3ccb502736bc792c8645e2c`; su formato difiere del generado antes del primer reinicio.

### 2. Actores y geometría especializados

Se generaron 78 cabeceras de actores y 150 de geometría. Un adaptador copia 15 funciones semánticas originales, cambiando los nombres y la declaración para permitir su expansión en línea. La prueba inversa restaura las definiciones originales byte por byte.

Los bloques se dividen en funciones de hasta 32 cabeceras para acotar el coste del compilador SH-2. Conservan los presupuestos de ciclos, las retiradas de instrucciones, las salidas de control y las puertas exteriores. El resultado privado 4 sólo comunica una continuación interna entre fragmentos y se consume dentro del despachador; el contrato público permanece en 0/1/3.

Una tabla de pertenencia combinada de 3.336 bytes evita repetir selectores exactos en cada instrucción genérica. Los resultados históricos del selector original se conservan mediante correcciones constantes.

### 3. Extensiones de instrucción resueltas al compilar

La última variante fija 156 palabras de extensión verificadas contra la ROM: 73 de actores y 83 de geometría. Permite que el compilador elimine lecturas físicas de esas constantes. Las lecturas de operandos y los caminos dinámicos de datos siguen usando los accesos originales.

Las direcciones dinámicas, impares, no incluidas y los alias altos conservan la llamada original con su dirección original. La comprobación distingue la equivalencia lógica de las palabras de instrucción de las lecturas físicas eliminadas deliberadamente.

La inspección del ELF SH-2 observó que las referencias estáticas a `er_unpack_page` dentro de las funciones nativas pasaron de 144 a 8. Las ocho restantes corresponden a caminos dinámicos de datos de ROM. Son recuentos de código enlazado, no frecuencias de ejecución.

## Tamaño y receta de producción

Las tres variantes completaron la compilación ordinaria con las herramientas y puertas originales.

| Variante | Fin residente | Ahorro frente a R06 |
|---|---|---:|
| R06 | 0x060E3F90 | — |
| AOT dividido | 0x060E17D0 | 10.176 B |
| Expansión general, descartada por rendimiento | 0x060D9B90 | 41.984 B |
| Extensiones constantes | 0x060E0090 | 16.128 B |

El overlay permanece en 24.496 bytes de un límite de 24.576. En la variante literal, la reserva de trabajo permanece en 0x060E4000–0x060F39A8. No se modificaron los límites para admitir el candidato.

En la comparación entre las dos variantes AOT, el código nativo de actores y geometría bajó de 40.872 a 34.896 bytes. La reducción de 5.976 bytes explica toda la disminución de `.text`; la alineación produce una reducción residente neta de 5.952 bytes entre esos dos candidatos.

## Pruebas completadas y límites pendientes

Después de recuperar el entorno se observaron los siguientes resultados individuales:

- Unificación: 51.156 comparaciones de páginas, 36 casos de ayudantes y 490.169 eventos; cero diferencias.
- Actores/geometría: 251.322 comparaciones exactas, 222.406 comparaciones arquitectónicas con el core original y 665.286 instrucciones retiradas; cero diferencias.
- Variante literal: el mismo corpus exacto, con 474.860 eventos lógicos de extensión y 357.438 eventos de operandos. Se ejercitaron las 156 palabras constantes.
- Integración: 94.538 comparaciones del protocolo de lotes y 4.194.432 comparaciones de pertenencia; cero diferencias.
- Controles negativos: los mutantes de base nula, fuga del resultado privado 4, semántica vacía y literal incorrecto compilaron y fueron rechazados al ejecutarse.

Los dos runners literales recibieron después un ajuste limitado al directorio temporal, verificado por comparación de AST. La repetición C con esa última revisión estaba prevista en la suite final y **no llegó a iniciarse**.

Quedan pendientes:

1. Instalar y congelar las últimas versiones de las pruebas, fijando sus identidades.
2. Ejecutar la suite completa del repositorio; el driver preparado incluye ambos ensayos C literales explícitos.
3. Ejecutar las rutas de las siete fases. Los 101.152 estados previstos son el alcance planeado, no un resultado obtenido.
4. Terminar y comparar los diagnósticos nativos del candidato literal en las fases 5 y 6.
5. Publicar los recibos primarios completos y verificar el paquete final antes de aceptar una revisión.

La ruta BOOT preparada compara un estado de arranque capturado con una secuencia sintética común del host. Tampoco debe presentarse como una partida nativa continua de principio a fin.

## Continuidad del trabajo

El directorio de trabajo al desconectarse era:

`/workspace/scratch/5ff592c17efa/native_recovery/work`.

Los generadores y pruebas estaban en los subdirectorios `actor_source`, `dedup_source`, `literal_source`, `wide_source` y `validation_tools` del mismo directorio de recuperación. Las pruebas y builds nativos estaban bajo `/tmp/cliffhanger-architecture`; la colección de evidencia estaba en `/tmp/cliffhanger-final-extras`.

Antes de repetir trabajo hay que comprobar la disponibilidad de esos archivos y sus huellas. La recuperación por GitHub conserva sólo los archivos enumerados en el inventario de publicación. El generador completo de unificación y el script completo de integración AOT permanecían en el directorio de trabajo y no se han podido recuperar del historial en esta segunda desconexión; sus huellas conocidas quedan registradas. Por eso el material publicado todavía no constituye un paquete integrado y reproducible del candidato completo. Los hashes de las salidas locales y de los binarios observados quedan registrados para poder reconocerlos si reaparecen.

**No se ha obtenido todavía la optimización amplia solicitada. La decisión técnica disponible es conservar el candidato literal como mejor experimento medido y mantener la aceptación pendiente de las verificaciones indicadas.**
