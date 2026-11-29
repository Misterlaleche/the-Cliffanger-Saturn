# Edward Randy — R06: rutina completa de actores

Fecha: 29 de noviembre de 2026. Proyecto: The Cliffanger. Base funcional: R04 de siete fases; control inmediato: R05.

## Resultado y decisión

R06 incorpora un ejecutor especializado de la rutina completa de actores y una representación compacta de los metadatos de colisión. En la ventana más lenta de las tres medidas, el inicio de la fase 7, alcanza **18,3141 estados nuevos por segundo**, frente a **16,5418 en R05**: una mejora del **10,71 %**. Frente a R04, la mejora es del **13,01 %** en esa ventana.

Se adopta como checkpoint incremental con un compromiso explícito: F5 retrocede un **0,49 %** y F6 un **0,65 %** frente a R05. Ambas siguen por encima de R04. R05 se conserva íntegro como alternativa y control. No se calcula una media entre fases ni se afirma que R06 acelere todas las ventanas frente a R05.

**El objetivo de 53–55 estados nuevos por segundo sigue pendiente.** La entrega recoge código, pruebas y evidencia de rendimiento; no es una nueva publicación de disco jugable.

### Estados nuevos presentados por segundo

| Ventana | R04 | R05 | R06 | Cambio R06/R05 | Cambio R06/R04 |
| --- | ---: | ---: | ---: | ---: | ---: |
| F5 | 20,8939 | 22,0219 | 21,9143 | -0,49 % | 4,88 % |
| F6 | 23,1734 | 23,5536 | 23,4000 | -0,65 % | 0,98 % |
| F7 inicial | 16,2057 | 16,5418 | 18,3141 | 10,71 % | 13,01 % |

### Coste medio de lógica por actualización

| Ventana | R04 | R05 | R06 | Diferencia R06−R05 |
| --- | ---: | ---: | ---: | ---: |
| F5 | 46,9750 ms | 44,5317 ms | 44,7633 ms | 0,2317 ms |
| F6 | 42,2050 ms | 41,4950 ms | 41,7767 ms | 0,2817 ms |
| F7 inicial | 60,7867 ms | 59,5450 ms | 53,7033 ms | -5,8417 ms |

En F7, el ahorro de lógica respecto a R05 es de **5,8417 ms por actualización**, un **9,81 %**. El cambio en estados presentados no tiene por qué coincidir con ese porcentaje: también intervienen la entrega del estado y la cadencia de presentación.

Las seis comparaciones originales, tres contra R04 y tres contra R05, pasan sin excepciones. Sus recibos están en `evidence/r06/native/actor_f5/`, `actor_f6/` y `actor_f7/`, como `paired_r04_comparison.json` y `paired_r05_comparison.json`. El resumen calculado desde esos recibos es `evidence/r06/final_summary.json`; la decisión explícita está en `evidence/r06/validation/adoption_decision.json`.

## Qué cubren las mediciones

Cada ventana contiene **600 actualizaciones y 600 estados nuevos presentados**, después de **40 de calentamiento**. Los checkpoints son `54382_active`, `68400_sample` y `76201_active`. Se mantienen las mismas entradas por tick, fuentes literales del diagnóstico, observadores, configuración, BIOS y runtime de Mednafen 1.32.1 con caché Full.

Los tiempos se obtienen de FRT y VBlank del Saturn emulado. No son tiempos del ordenador anfitrión, promedios de fases completas ni mediciones en hardware físico. Se cuentan estados nuevos; repetir un refresco de vídeo no incrementa esta medida.

En las tres ejecuciones R06 no hay estados omitidos, descartes de caché, medidas FRT inválidas ni wraps registrados del contador de lógica. El ERB final coincide byte a byte con sus controles, y también coinciden los campos observados de CPU, Board y entradas. El diagnóstico carga el checkpoint al arrancar; durante la medida no se inyectan escrituras externas ni savestates.

El ERB no serializa todo el estado SH2, el SCSP en vivo ni el historial raster previo. Estas comprobaciones no sustituyen una prueba de continuidad nativa de las siete fases ni una comparación acústica completa.

## Implementación

### Rutina completa de actores

R05 aceleraba pequeños prefijos de movimiento. R06 cubre los **77 comienzos de instrucción** de la rutina original `0x62B56–0x62C66`, incluyendo movimiento, cambios de signo, límites, ramas, animación, actualización de sprite y retorno admitido.

El ejecutor puede entrar y detenerse en los puntos originales. Respeta el presupuesto de ciclos y la deuda resultante cuando la última instrucción lo sobrepasa. Esta propiedad es necesaria: algunas rutas completas cuestan más ciclos que el presupuesto máximo de una llamada.

Se conservan los registros y sus mitades no escritas, CCR, PC/PPC/IR, fault latches, orden de accesos y alias entre actor, valores de mundo y pila. Los accesos indexados usan los valores vivos de A0 y D0. Las palabras de instrucción se vuelven a obtener mediante el acceso original en cada uso, evitando retener un puntero de página ROM que una lectura de datos pueda invalidar.

El retorno rápido sólo se admite con un tramo de pila canónico y destino completo `0xC4EE`; las demás situaciones continúan por la ruta original. Las entradas no admitidas no inventan estado ni completan instrucciones de forma aproximada. En el nuevo rango de actores, el gateway público valida ABI y tamaño de contexto antes de acceder al CPU o Board.

Durante la revisión se detectó y corrigió una entrada con ABI inválida que podía alcanzar un puntero nulo. El caso fallido y las pruebas posteriores quedan conservados. El resultado final incluye **693 llamadas independientes con contextos inválidos** a lo largo de las 77 entradas, sin ese fallo.

El contrato, el arnés diferencial y sus fixtures quedan en `changes/tools/phase567_perf/actor_full_design.md` y los archivos adyacentes. La revisión independiente está en `evidence/r06/actor_review/report.md`.

### Metadatos compactos de colisión

Para hacer sitio al ejecutor completo, las tablas de colisión se representan mediante **1.107 tokens** y un diccionario de **144 pares** de handler/palabra ROM. Los datos pasan de **3.321 a 1.539 bytes**, manteniendo las 693 cabezas admitidas y las 414 posiciones rechazadas. Los cuerpos originales de operación permanecen iguales.

El paquete SH2 de la variante sólo compactada baja de 23.972 a **22.180 bytes**: libera **1.792 bytes** reales del bloque. La compactación tiene un pequeño coste medido frente a R05: **+0,1517 ms** de lógica en F5 y **+0,0433 ms** en F7. No se midió F6 de forma aislada para esa variante. Se utiliza por el espacio que permite recuperar; la ganancia aceptada se mide sobre la combinación final con actores.

Los generadores y fixtures originales de colisión siguen presentes. Los cinco tests nuevos comprueban los datos decodificados y el límite de tamaño. La fusión de scroll introducida en R05 también se conserva.

## Validación del candidato final

| Comprobación | Resultado |
| --- | --- |
| Suite completa | **193 pruebas / 42 módulos**, cero fallos, errores u omisiones |
| Fuentes durante la suite | **149 archivos protegidos**, sin cambios antes/después; los 40 módulos anteriores coinciden con R05 |
| Rutas contra el ejecutable R04 | **46.770 comparaciones exactas**, cero diferencias; estados host de 56.744 bytes |
| Oráculo completo de actores | **66.824 casos**: 66.295 equivalentes y 529 rechazos seguros; 77 cabezas, 25 guardas |
| Pasos originales en ese oráculo | **1.373.299**, con 2.871 retornos completos |
| Revisión diferencial independiente | **1.626 casos**, dos fronteras explícitas de progreso parcial y 693 llamadas con ABI/contexto inválido |
| Comparaciones nativas finales | **6/6** contra R04 y R05; mismo estado final, diagnóstico y entorno |
| Construcciones | Construcción normal y tres diagnósticos admitidos por los gates originales |

Las 46.770 comparaciones proceden de seis rutas, algunas solapadas. Incluyen F5 hasta el final y reinicio, ventanas de F6/F7, entrada fría y créditos. No representan 46.770 ticks únicos ni un nuevo recorrido nativo completo. El ejecutable R04 de control se identifica por hash antes de usarlo.

Los tests originales de colisiones, prefijos, scroll y gateway siguen pasando. Se actualiza únicamente el fixture de gateway introducido en R05 para reflejar que una dirección antes exterior ahora pertenece al rango completo: se conserva ese caso y se añaden las nuevas fronteras y la precedencia de entrada. El test original de gateway de R04 permanece intacto.

La auditoría de **17.564 archivos del manifiesto R04** lee 1.552.417.668 bytes: **17.560 archivos son idénticos**, no falta ninguno y sólo cambian cuatro rutas existentes dentro de `phase567/cpu/`: `er567_collision.inc`, `er567_scroll.inc`, `er567_board.c` y `er567_overlay.c`. Los nuevos archivos de R05/R06 se enumeran por separado en `CHANGES_SHA256.json`.

## Memoria

| Medida del candidato final | Resultado |
| --- | ---: |
| Imagen/memoria del overlay | 24.268 bytes |
| Bloque requerido por el paquete | **24.496 bytes** |
| Límite original | 24.576 bytes |
| Margen restante | **80 bytes** |
| ABI / contexto | 3 / 48 bytes |
| Relocaciones | 41 |
| Margen entre programa normal y área del motor | 112 bytes |
| Área auxiliar disponible después del snapshot | 6.060 bytes |

El gate normal es el que acredita el margen residente; los diagnósticos omiten el menú y no sustituyen esa comprobación. No se amplían límites ni se cambia el ABI. El margen de 80 bytes obliga a liberar espacio antes de añadir otro bloque sustancial.

SHA256 del paquete real final, idéntico en la construcción normal y las tres diagnósticas:

```text
c941847c99624e6b12bcf348cdf26deb12ae6e424e2bd90d22b29cee02e204f2
```

## Entorno y dependencias

`joengine-2026.3.zip` y `Mednafen_Emulator-1.32.1-anylinux-x86_64.AppImage` están disponibles en las fuentes del proyecto y se han leído correctamente. Cuatro herramientas seleccionadas del ZIP de JoEngine coinciden por hash con las usadas en las construcciones. El recibo de disponibilidad y hashes se conserva como `evidence/r06/attachments_restored.json`.

El núcleo 68000 original, SDK, recursos, renderizador, audio y gates mantienen sus identidades. Las recetas usan las dependencias del proyecto; la entrega no redistribuye la BIOS, la ROM completa ni el runtime.

## Cómo aplicar y reproducir

El paquete contiene la unión de cambios R05 y R06 para aplicarla directamente sobre los dos paquetes R04 reunidos en el mismo árbol. No requiere aplicar primero el ZIP R05.

| Base requerida | Bytes | SHA256 |
| --- | ---: | --- |
| Edward_Randy_R04_7_Fases_Fuentes.zip | 479.489.620 | `6f50cbaef0ded18bd04d507e45825b22bd573f27543caec2ef6e525ec63e2679` |
| Edward_Randy_R04_7_Fases_Referencias_y_Pruebas.zip | 344.816.512 | `f35988b22bcc23be2a0e9f6845cf246aa9de347f8aaa9787c734758d4ca1ab43` |

Copiar `changes/` sobre una copia del árbol R04, conservando rutas. `CHANGES_SHA256.json` fija los archivos aplicables; `FILES_SHA256.json` identifica todos los miembros del ZIP. Los cuatro originales R04 sustituidos y el patch correspondiente se conservan para revisión y reversión.

Desde la raíz resultante:

```sh
python3 tools/phase567_perf/gen_collision_compact.py
python3 -B -m unittest discover -s tests -p test_stage567_collision_compact.py -v
python3 -B -m unittest discover -s tests -p test_stage567_actor_full.py -v
python3 tools/phase567_perf/build_overlay.py /tmp/edrandy-r06-overlay
python3 build_late_perf.py --output /tmp/edrandy-r06-production
```

La suite completa se ejecuta en procesos separados por módulo, con los comandos de `evidence/r06/validation/final_tests/commands.json`. Esto conserva todas las aserciones y evita interferencias entre tests que reservan direcciones fijas en el proceso host.

La herramienta conservada `verification_tools/verify_routes_r05.py` sirve también para R06 mediante `--candidate-label`; usa el control `evidence/r04_control/replay` y su recibo. El CLI histórico `compare_routes.py`, que desactiva la extensión CPU en su control, no sustituye esta comparación contra R04.

Desde la raíz del ZIP extraído, para revisar los resultados nativos empaquetados, por ejemplo F7:

```sh
python3 verification_tools/compare_native.py   evidence/native/r05_actor_f7 evidence/r06/native/actor_f7
python3 verification_tools/compare_native.py   evidence/native/r04_f7 evidence/r06/native/actor_f7
```

Desde la raíz del árbol de fuentes, para reconstruir un diagnóstico:

```sh
python3 build_late_perf.py --output /tmp/edrandy-r06-f7   --diagnostic-checkpoint 76201_active --benchmark-jobs 600   --benchmark-warmup-jobs 40 --disc
python3 tools/phase567_perf/run_benchmark.py   --cue /tmp/edrandy-r06-f7/game.cue --elf /tmp/edrandy-r06-f7/game.elf   --output /tmp/edrandy-r06-f7-native --runtime /ruta/AppDir   --bios /ruta/mpr-17933.bin --maximum-host-seconds 600
```

Los controles y el candidato de una nueva comparación deben construirse desde el mismo ROOT: el wrapper de renderer incluye una ruta literal, que cambia al reubicar el árbol. R06 se midió desde el ROOT original y mantiene el comparador estricto. Los recibos archivados sí se pueden comparar desde otra carpeta sin reconstruirlos.

El ZIP conserva estados finales, capturas terminales, resúmenes, fuentes diagnósticas, ELF, mapas, paquetes overlay y recibos. Los discos BIN/ISO/CUE de diagnóstico quedan fuera de la entrega. El checkpoint textual de GitHub conserva código, documentación y recibos; los binarios de evidencia pertenecen al ZIP. `README_R05.md` y `r06_working/` documentan estados históricos: este informe y la decisión final rigen R06.

## Trabajo que queda

La mejora de F7 es comprobable, pero aún dista mucho del objetivo de cadencia. Antes de otra ampliación conviene recuperar margen del overlay y obtener un perfil del candidato R06 para localizar el coste restante. Los 10,9329 ms atribuidos al grupo de actores en el antiguo perfil instrumentado eran del candidato anterior; no deben reutilizarse como coste residual de R06 ni convertirse en una predicción de ahorro.

La siguiente optimización tendrá que contrastarse también en F5 y F6, donde esta revisión ha medido pequeñas regresiones respecto a R05. Los resultados anteriores quedan conservados para que esa decisión se base en la misma carga y en estados equivalentes.
