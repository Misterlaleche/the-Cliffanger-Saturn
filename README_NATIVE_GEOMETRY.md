# R08 — geometría nativa compartida

R08 añade un cuerpo nativo común para las dos preparaciones y las seis consultas de terreno de `0x2902–0x2f18`. Reduce el coste de lógica de las ventanas F6/F7 respecto a R07 y mantiene F5. **El objetivo de 53–55 estados nuevos por segundo sigue abierto.**

La selección es **geometría sola sobre los objetos R07 sin cambios**. También se implementó, verificó y midió una extensión completa de objetos especiales; su combinación pierde rendimiento en F5 y no se adopta. Su código y evidencia quedan disponibles como experimento.

## Controles y resultado nativo

| Referencia | Commit | Uso |
|---|---|---|
| Motor compacto publicado | `808d2ea8141cf960d965a2dd16e493b5a01f7258` | Control global de rendimiento, preservado. |
| R07 publicado | `d15d754d6fb802a9703c6a3c571736f228ae7560` | Control incremental de esta continuación. |
| R06 original | `9d0293255f759e2ef538429827c405714d16f093` | Referencia semántica independiente de los replays y oráculos existentes. |

Cada ventana mide **600 estados nuevos después de 40 de calentamiento**. Se conservan diagnóstico, entradas, configuración, runtime, BIOS y observador. Los comparadores originales exigen igualdad de CPU/Board terminal, entradas y ERB.

| Ventana | Lógica `808d`, ms | Lógica R07, ms | **Lógica R08, ms** | Reducción frente a `808d` | Reducción frente a R07 |
|---|---:|---:|---:|---:|---:|
| F5 | 43,7400 | 41,5200 | **41,4850** | 5,16 % | 0,08 % |
| F6 | 41,2767 | 39,4133 | **36,8633** | 10,69 % | 6,47 % |
| F7 | 49,2983 | 48,0667 | **45,5133** | 7,68 % | 5,31 % |

| Ventana | Estados nuevos/s `808d` | R07 | **R08** |
|---|---:|---:|---:|
| F5 | 22,4208 | 23,6000 | **23,6156** |
| F6 | 23,6935 | 24,7727 | **26,4522** |
| F7 | 19,9310 | 20,4301 | **21,5590** |

F5 no ejecuta geometría en esta ventana: sus contadores son idénticos a R07. Su pequeña diferencia de tiempo no se atribuye a trabajo geométrico retirado. Son medidas FRT/VBlank de Saturn emulada, no tiempos host ni medias de fases completas.

La primera ejecución F6 falló al descomprimir una captura parcial del observador. Se conserva como fallida y no aporta rendimiento. La repetición válida usa exactamente el mismo binario y todos los mismos inputs y herramientas. Los [resultados completos](evidence/native_geometry/native_windows.json), [experimentos](evidence/native_geometry/experiments.json) y [recibo de la repetición](evidence/native_geometry/native/f6_retry_identity.json) documentan esa distinción.

## Perfil y sustitución

El perfil actualizado sobre R07 encuentra 92.298 llamadas genéricas en la región geométrica en F7 y 81.854 en F6. Los dos preámbulos seleccionan tablas y offsets; seis sondas encadenadas calculan coordenadas, consultan un plano, prueban el alternativo y resuelven altura. No hay llamadas internas. Un cuerpo parametrizado comparte ese recorrido y admite 84 cabezas para reanudar correctamente las entradas interiores.

En F7 la selección elimina **82.997 llamadas al decodificador**, **47.736 fetches de extensión** y **38.581 resoluciones de dirección efectiva**. En F6 elimina 73.881, 41.725 y 34.108, respectivamente. El despacho exterior y las entradas a `er09_run` permanecen iguales: se retira trabajo dentro del lote manteniendo las fronteras originales.

Los contadores de datos registran accesos realizados por el helper; no implican que el juego lea o escriba menos datos. Tampoco permiten dividir el tiempo SH-2 en porcentajes exclusivos de despacho, caché, datos y trabajo útil. El [informe de atribución](evidence/native_geometry/COST_ATTRIBUTION.md) separa lo medido de esos límites.

Los únicos cambios productivos respecto a R07 son:

- `phase567/cpu/er_native_geometry.inc`: cuerpo compartido, admisión de spans, flags, presupuesto/deuda y sincronizaciones virtuales de fallos.
- Seis líneas en `phase567/cpu/er_local_fast.inc`: inclusión bajo los gates existentes y entrada privada al helper antes del fetch, con retorno al tail original.

El helper mantiene el orden de accesos y admite alias entre actor, globales, tablas y pila. Los casos no canónicos, dispositivos, entradas no implementadas o grupos que no caben continúan en el camino original. Los RTS leen la pila vigente; no fijan el destino. Se preservan los raw fault latches de los falsos positivos del bucket `2f10`, incluso cuando la última instrucción deja deuda.

La publicación pública del callback, incluido el mismo puntero, sigue revocando la autorización privada. Los contratos ejercitan la puerta real del producto, IRQ/hooks/pending, las variantes default/trusted/disabled y la prioridad del callback. No se cambia el reparto de trabajo entre los dos SH-2.

La identidad seleccionada está en [NATIVE_GEOMETRY_FILES_SHA256.json](NATIVE_GEOMETRY_FILES_SHA256.json). El kernel de objetos conserva SHA `79b6f2e3c352906a31982d231413d5c5574b825a4dcd7f2a2d1e9d230889a852`.

## Por qué no se añade la extensión especial de objetos

El prototipo cubre los caminos admitidos de `0x60640–0x60722`, incluidas llamadas y la subrutina local, dejando los operandos MMIO y los callees externos en la continuación original. Aislado mejora F7 de 48,0667 a 47,3067 ms.

Combinado con geometría llega a 45,3217 ms en F7, sólo 0,1917 ms mejor que geometría sola. A cambio, F5 sube a 41,9917 ms y F6 a 37,2033 ms: peores que la selección. La combinación también mueve `JO_WORK` al siguiente alineamiento y deja menos margen auxiliar. Los recuentos estructurales suman; los tiempos nativos no.

El prototipo y sus matrices se conservan en [object_special](verification_tools/native_geometry/object_special/README.md), con [revisión independiente](evidence/native_geometry/review/objects/REVIEW.md). No se han reabierto las políticas de caché, CPU en RAM interna, cadena global de especializaciones, inlining general ni overlay residente.

## Validación realizada

| Control | Resultado |
|---|---|
| Oráculo de geometría | 571.575 casos acumulados, 84/84 cabezas, 4.209.437 instrucciones de referencia; CPU cruda, Board y accesos ordenados iguales. |
| Sensibilidad de geometría | Controles negativos de cobertura, flags, deuda, orden y raw fault detectados. |
| Replay completo R06 | 11.720 estados: 1.920 tardíos, 9.160 tempranos/transiciones/créditos y 640 de intro, sin diferencias. |
| Pruebas originales | 193 casos únicos verificados en 42 módulos, sin cambiar expectativas. |
| Contratos reales | 7 configuraciones originales + 3 de objetos R07 + 3 ampliadas; revocación y prioridades conservadas. |
| Modo desactivado | 1.920 estados iguales, cero grupos de objetos y geometría. |
| Perfil | Cuatro variantes fijadas por hash y 1.920 estados por variante; reproducción portable independiente F7 idéntica. |
| Ventanas nativas | F5/F6/F7 pasan los comparadores originales frente a R07 y `808d2ea`. |
| Disco ordinario | Gates originales de memoria, recursos, ISO y CDDA; readback independiente de 60 recursos, 39 miembros virtuales y 12 pistas. |
| Arranque frío | Disco ordinario sin cargar ni modificar estados; título/menú/partida hasta F1, tick 359 y estado mostrado 356. |

Los 571.575 casos geométricos **incluyen** los 259.863 esenciales; no se suman ambas cifras. En la suite original, el compilador de un módulo fue terminado antes de ejecutar su diferencial. La primera pasada verificó 192 casos; se repitió sólo ese módulo con las mismas fuentes, flags y expectativas y pasó 2/2. La reconciliación conserva ambos resultados: 195 ejecuciones contabilizadas, **193 casos únicos verificados**, no una primera suite íntegramente verde.

El cierre host, la reconciliación, los logs, las revisiones y la evidencia nativa se enlazan desde [adoption.json](evidence/native_geometry/adoption.json) y la [guía de reproducción](verification_tools/native_geometry/README.md).

## Memoria y entregables

El ordinario seleccionado termina en `0x060df940`. `JO_WORK` se mantiene en `0x060e0000–0x060ef9a8`; quedan 1.728 bytes físicos antes de él, que el asignador original no cuenta como zona utilizable por ser menores de 4.096. El snapshot de 27.300 bytes cabe en el auxiliar y deja 22.444 bytes hasta el límite de pila. El arranque observa el snapshot válido en `0x060ef9b8`. `S2CPU.BIN` conserva sus 24.496 bytes y su hash R07.

`changes/` es la unión acumulada aplicable a los dos paquetes R04 de [BASE_R04.json](BASE_R04.json), verificada por [CHANGES_SHA256.json](CHANGES_SHA256.json). Los manifiestos y documentos R06/R07 permanecen como referencias históricas de sus commits; no deben usarse como si fijaran el nuevo gate R08. El repositorio conserva código y evidencia textual. Los entregables binarios se identifican por sus hashes de contenido y se distribuyen por separado.

## Alcance pendiente

La velocidad objetivo sigue lejos, especialmente en F7. No hay una nueva campaña nativa continua completa ni prueba en Saturn física. Para cerrar una futura versión sigue pendiente **arranque→F1→F7→créditos→regreso→nueva partida** con el ordinario exacto. Las ventanas host de créditos no validan ese ciclo nativo.

Esta iteración tampoco mide nuevas ventanas de rendimiento/CD en F2/F3/F4. El siguiente cuerpo se debe elegir con una nueva atribución del residual, conservando el control global `808d2ea` y usando R08 como comparación incremental cuando corresponda.
