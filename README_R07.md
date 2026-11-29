# The Cliffanger — R07: rendimiento incremental

Fecha: 29 de noviembre de 2026. Base aceptada: R06, commit `9d0293255f759e2ef538429827c405714d16f093`.

## Resultado y decisión

Se adopta R07 como punto de control de fuentes. La ventana inicial de fase 7 mejora de **18,31411 a 18,71515 estados nuevos presentados por segundo**, un **2,190 % frente a R06**. El tiempo de lógica baja de **53,703 a 52,525 ms**. El bloque de código ocupa **24.216 de 24.576 bytes**, con **360 bytes libres**, frente a los 80 de R06.

La ventana de fase 5 registra una pequeña regresión: **44,783 frente a 44,763 ms** de lógica y **−0,061 %** de estados nuevos presentados. La de fase 6 cambia **+0,065 %**, de **23,40004 a 23,41531** estados/s. Se conserva este balance explícito; no se promedian las fases ni se presenta una mejora uniforme.

**El objetivo de 53–55 estados nuevos/s sigue pendiente.** Las cifras siguientes son tres ventanas acotadas en Mednafen Full, cada una con 40 trabajos de calentamiento y 600 estados nuevos medidos. No representan la media de una fase completa ni una prueba en Saturn física.

## Comparación nativa

| Ventana | Lógica R04, ms | Lógica R06, ms | Lógica R07, ms | Estados/s R06 | Estados/s R07 | Cambio frente a R06 | Cambio frente a R04 |
|---|---:|---:|---:|---:|---:|---:|---:|
| 5 | 46,975 | 44,763 | 44,783 | 21,91432 | 21,90095 | -0,061 % | +4,820 % |
| 6 | 42,205 | 41,777 | 41,752 | 23,40004 | 23,41531 | +0,065 % | +1,044 % |
| 7 inicial | 60,787 | 53,703 | 52,525 | 18,31411 | 18,71515 | +2,190 % | +15,485 % |

Las cifras son observaciones de las ventanas conservadas, sin una serie de repeticiones ni intervalos de confianza. Las variaciones pequeñas se informan con su signo medido; no se atribuyen automáticamente a ruido ni se generalizan al juego completo.

Los checkpoints son `54382_active`, `68400_sample` y `76201_active`. Se mantienen entradas, número de trabajos, tick final, presentación del último estado, renderizador de diagnóstico, ROM/recursos, BIOS, ejecutable Mednafen, modo Full, observador y argumentos originales. El comparador original verifica esas identidades y los bytes del estado final antes de calcular tiempos.

Las seis comparaciones R07 frente a R04/R06 pasan. Los estados ERB finales, CPU, Board y entradas coinciden exactamente. No hay estados omitidos, grupos de sprites descartados, inyección de memoria ni cargas de estado durante la medición. El diagnóstico interno inicializa su checkpoint de la misma forma que los controles aceptados; esto no demuestra por sí solo continuidad de arranque de una nueva versión jugable.

Los milisegundos proceden del FRT del Saturn emulado; la tasa de estados nuevos se obtiene del número presentado y los VBlank transcurridos. No se usa el tiempo de pared del ordenador ni la frecuencia de refresco como sustituto de progreso del juego.

## Cambios implementados

### Selector público separado del acceso directo antiguo

R06 ya interceptaba el intervalo completo de la rutina de actores en su entrada pública. Tras una declinación volvía directamente al intérprete conservado. Sin embargo, su selector posterior mantenía los prefijos antiguos en el grafo enlazado.

R07 introduce `er567_selected_nonactor` para la ruta pública y conserva `er567_selected` con sus tres entradas directas y sus guardas anteriores. El enlazador puede descartar la envoltura antigua no utilizada por el producto, mientras las pruebas directas siguen comprobando el mismo comportamiento.

Este cambio solo reduce el paquete de **24.496 a 23.948 bytes** y deja **628 libres**. Su medición aislada en fase 7 pasa de **53,703 a 53,673 ms**, apenas **+0,051 %** en estados presentados. El beneficio demostrado de esta separación es principalmente la capacidad recuperada.

### Tabla de instrucciones inmutables de actores

Se generan **137 palabras de 16 bits, 274 bytes**, correspondientes exactamente a `0x62B56–0x62C67` del programa World-v3 fijado. El generador comprueba el tamaño y SHA-256 del programa completo, además del fragmento; una ROM distinta o truncada se rechaza antes de tocar la salida.

La macro `ACT_EXT` lee esa tabla para códigos de operación y extensiones. Se conservan los ayudantes de lecturas reales de operandos, incluso si la dirección de datos cae dentro del propio intervalo de instrucciones. No se cambian flags, presupuestos, deuda de ciclos, guardas, estado de fallo, alias de RAM, orden de bus ni las instrucciones retiradas.

La combinación gana **2,138 %** de estados presentados frente al selector separado en la ventana inicial de fase 7. Es una comparación del programa completo; incluye los efectos reales de disposición y caché. No se atribuye ese porcentaje como coste exclusivo de una función.

### Memoria y alternativas

| Variante | Paquete requerido | Margen | Resultado |
|---|---:|---:|---|
| R06 aceptado | 24.496 B | 80 B | Admitido |
| Solo selector separado | 23.948 B | 628 B | Admitido |
| Solo palabras de actores | 24.764 B, derivado del ELF rechazado | −188 B | Rechazado por el empaquetador original |
| R07 combinado | **24.216 B, paquete real** | **360 B** | Admitido |

No se escribió un paquete sobredimensionado para la variante rechazada. R07 conserva ABI 3, contexto de 48 bytes y 41 reubicaciones. Recupera **280 bytes netos** respecto a R06. La compilación normal mantiene `__bend = 0x060E3F90` y una separación intermedia de 112 bytes. Tras las asignaciones registradas quedan 0 bytes disponibles en ese espacio intermedio y 6.060 bytes auxiliares, después de la instantánea de 27.300 bytes; los 112 no son margen adicional utilizable.

SHA-256 del paquete R07: `f36f3efce777ed76b09232146983038b49b1ab71c474d92c401fd023423b27e6`.

## Verificación de corrección

La batería completa pasa **197 pruebas en 43 módulos**, sin omisiones, fallos ni errores. Cada módulo se ejecutó en su proceso aislado original. Las 42 fuentes de módulos anteriores permanecen intactas; se añade un módulo con cuatro pruebas específicas. Todas las fuentes protegidas conservan su identidad durante la ejecución.

El comparador original de actores pasa **66.824 casos**: 66.295 coincidencias aceleradas y 529 declinaciones seguras, 77 cabezas, 25 guardas, 1.373.299 pasos del núcleo original y 2.871 retornos completos. No se alteró su oráculo. Las pruebas nuevas observaron primero un fallo real con R06 por sus resoluciones repetidas; después verificaron la ausencia de búsquedas de instrucciones, las lecturas vivas de datos, la reconstrucción de la tabla compilada y el rechazo de ROM inválida.

La revisión independiente comprueba todos los accesos de extensiones de las 77 cabezas: el índice máximo es 136 dentro de la tabla de 137 palabras. La auditoría de árbol encuentra exactamente **2 archivos existentes modificados y 4 añadidos**, con **17.592 archivos anteriores sin cambios y ninguno eliminado**, respecto a la instantánea R06. La integración de siete fases, SDK, núcleo, renderizador, audio, recursos y controles originales permanece conservada.

### Rutas completas del huésped

| Ruta | Estados completos | Diferencias |
|---|---:|---:|
| `54382_active` → `93776` | 39.394 | 0 |
| `68400_sample` → `69300` | 900 | 0 |
| `76201_active` → `77101` | 900 | 0 |
| `79200_sample` → `80100` | 900 | 0 |
| `cold_70500_sample` → `71400` | 900 | 0 |
| `90000_sample` → `93776` | 3.776 | 0 |
| **Total** | **46.770** | **0** |

Se usó el ejecutable R04 original fijado por su recibo, sin sustituirlo por un control con aceleradores desactivados. Cada estado comparado contiene 56.744 bytes. Los seis hashes de flujo también coinciden con R06. Esto acredita equivalencia de las rutas comprobadas en host; no mide velocidad SH2.

## Perfil actual y siguiente prioridad

Se ha capturado un perfil nuevo de R06; no se reutilizan costes residuales del perfil anterior a su rutina completa. Las principales categorías de entrada son actores `62B56–62C67` (**4,622 ms/trabajo**), actores `60510–60FFF` (**4,610**) y scroll largo (**4,427**). La franja adyacente `62C68–62FFF` no recibe llamadas en esta ventana.

Son tiempos inclusivos de lotes del despachador instrumentado, no costes exclusivos por instrucción. El total interior es 47,392 ms y la lógica instrumentada 60,818 ms; los **13,427 ms restantes** incluyen trabajo genérico, Board, bucle de CPU y perturbación del observador. Las lecturas del temporizador y la instrumentación pueden cambiar caché y contención. El delta FRT de 16 bits exige intervalos individuales inferiores a 78,036 ms; el mayor residuo observado no demuestra por sí solo ausencia de una vuelta completa.

Ese perfil registró `-ffspeed 10.0` mientras R06 conservaba el token `10`. Se documenta la equivalencia numérica y la falta de identidad literal; **no se presenta como comparación de rendimiento aprobada por el comparador original**. El primer ensayo del selector tuvo esa misma discrepancia y se conservó como histórico. Se repitió con el valor predeterminado original; todas las comparaciones nativas finales pasan sin modificar comparador, herramientas ni recibos históricos.

La siguiente investigación útil es afinar la atribución de `0x60510–0x60FFF` antes de traducir otra rutina. La categoría amplia todavía puede agrupar varios recorridos. Los 360 bytes libres siguen siendo una restricción real; cualquier nueva optimización tendrá que ganar capacidad o demostrar que cabe bajo el mismo límite.

## Entrega y reproducción

Este paquete es la unión incremental de **37 archivos sobre R04**, con las modificaciones anteriores R05/R06 y las seis entradas de R07. `changes/` contiene las fuentes actuales; los manifiestos de cambios y `FILES_SHA256.json` permiten comprobar los bytes. Los archivos R06 reemplazados se conservan como evidencia histórica. Los parches cubren los cuatro archivos ya existentes en R04 y los dos modificados desde R06; los nuevos archivos se copian desde `changes/`.

Las herramientas originales de compilación y comparación se mantienen. Las carpetas de evidencia contienen las pruebas, rutas, perfiles, capturas finales, mapas, ELF y paquetes internos necesarios para revisar la conclusión. Los recibos fijan la ROM/BIOS/runtime utilizados, pero el archivo incremental no los distribuye. Tampoco contiene un nuevo disco jugable BIN/CUE/ISO.

El código, documentación y evidencia textual se conservan en la rama `checkpoint/r07-rendimiento-20261129` de `Misterlaleche/the-Cliffanger-Saturn`, derivada de R06. El recibo final de Git identifica el commit y la verificación de bytes; `main`, R05 y R06 permanecen separados. El archivo ZIP añade evidencia binaria de diagnóstico y se entrega aparte.

En este turno el adjunto JoEngine figura no disponible. Se utilizó el SDK ya extraído y verificado del entorno R06, sin afirmar haber abierto de nuevo ese ZIP. Los medios internos reproducibles se retiraron después de comprobar sus hashes y la captura final para liberar espacio; se conservaron sus fuentes, recursos, compilados y recibos. No se utilizó Dropbox.

## Referencias de evidencia dentro del paquete

- `evidence/r07/bench/`: comparaciones nativas, compilaciones y estados finales de las tres ventanas.
- `evidence/r07/final_tests/`: 43 logs, resumen y pins de la batería completa.
- `evidence/r07/routes/`: resultados de las seis rutas y controles originales.
- `evidence/r07/review/` y `evidence/r07/final_source_audit/`: revisiones y auditoría del árbol.
- `evidence/r07/profile/`: perfil instrumentado, capturas, límites y cualificación de argumentos.
- `evidence/r07/actor_words/` y `evidence/r07/memory/`: ciclo de prueba, oráculo y alternativas de tamaño.
- `CHANGES_SHA256.json`, `R07_FILES_SHA256.json`, `CHECKPOINT_SHA256.json`, `FILES_SHA256.json`: identidades de fuentes y entrega.
