# Auditoría independiente de builds R08: geometría seleccionada y combinado descartado

## Dictamen y alcance

**No se ha encontrado un bloqueo de procedencia, layout, recursos ni arranque en el build ordinario de geometría sola.** Su identidad compilada conserva el kernel de objetos de R07 y añade únicamente geometría y su puerta. Los controles originales de memoria, ISO, recursos, miembros virtuales y CDDA pasan sobre los artefactos finales. El arranque ordinario retenido confirma la asignación real del snapshot que predice el mapa.

El combinado de geometría y objetos especiales queda documentado como **experimento descartado**, conforme a la selección comunicada por root. Sus controles semánticos y de construcción pasan, pero su ventana F5 regresa frente a R07 y su ordinario cruza el siguiente límite de alineación de `JO_WORK`. Ninguno de esos resultados se atribuye al ordinario seleccionado.

Esta auditoría leyó y verificó builds, recibos y saves ya producidos. No lanzó un emulador, no compiló Saturn, no modificó fuentes productivas, no cargó estados ni escribió memoria emulada. Todos sus outputs están en este directorio. La validación corresponde al emulador y a ventanas acotadas; no se presenta como prueba en Saturn físico ni como una partida completa.

## 1. Identidad de las variantes

| Archivo CPU | Geometría sola, seleccionada | Combinado, descartado |
|---|---|---|
| `er_native_objects.inc` | `79b6f2e3c352906a31982d231413d5c5574b825a4dcd7f2a2d1e9d230889a852` | `9423c3ac3e1090091da6002c9ae40b621c9f5ba102fca4d6257fac548e6e4b58` |
| `er_native_geometry.inc` | `24924bfc390a50deb86096340d386028573e8e389af2c1b94110ff88489b406e` | Igual |
| `er_local_fast.inc` | `69425d32fb5bf48a7e4b716eac365b5f2104abf354dbb98d774415146a03f3e1` | Igual |

`SOURCE_FREEZE.json` conserva el estado del combinado antes de cambiar la fuente activa; `GEOMETRY_SOURCE_FREEZE.json` conserva el ordinario seleccionado. En ambos momentos coincidían los **113/113 archivos** del inventario `compiled_source_identity` con los recibos respectivos. Las copias CPU de ambas variantes permanecen separadas.

Frente al ordinario publicado de R07, la selección conserva 111 archivos del inventario sin cambios, modifica `er_local_fast.inc` y añade `er_native_geometry.inc`. No incluye la extensión especial de objetos desde `0x60640`. El combinado conserva 110, modifica además objetos y añade geometría. Frente al control global 808d, las únicas diferencias del inventario son la puerta y los dos headers de regiones añadidos desde entonces.

El inventario del builder abarca fuentes y headers de los directorios declarados; no es por sí solo un grafo de dependencias. Se comprobó además que `board.d` incluye efectivamente los tres headers, que los símbolos nativos están presentes en cada ELF y que la conversión del ELF al `game.raw` mediante el `objcopy` original reproduce el hash exacto. Los cinco artefactos retenidos de cada build coinciden con sus recibos. Se autenticaron también los cinco artefactos de los controles R07 F7, R07 ordinario y 808d F7 utilizados en la comparación.

Los comandos normalizados del combinado F7 son idénticos a R07 F7 y 808d F7. Los del combinado ordinario y del seleccionado ordinario son idénticos a R07 ordinario. La normalización sustituye únicamente las raíces de source y output. Los 35 inputs externos efectivamente enlazados —compilador, linker y objetos bootstrap— coinciden por hash con las copias preservadas R07 y 808d.

### Contrato de publicación y ejecución

Los comandos conservan `ER_SCALE_RESIDENT_KERNELS`, no definen `ER567_DISABLE_CPU`, mantienen FS=64 y no introducen una nueva política de stack. El renombrado privado `board_overlay_install=er_scale_install_trusted` aparece exclusivamente en la unidad original de assets. La puerta nativa y el wrapper de publicación se mantienen bajo los mismos controles privados y públicos; esta auditoría de build no sustituye las pruebas independientes de revocación y fallback.

En el ELF ordinario seleccionado, objetos ocupa 12.532 bytes y geometría 5.898 bytes; en el combinado, objetos ocupa 14.328 bytes. El hecho de que una región esté enlazada no prueba que se active en todos los escenarios: el cold start de F1 conserva los punteros trusted/overlay en cero, como se documenta abajo.

## 2. Gates originales y readback del disco final

Los checkers conservados son byte a byte iguales a R07 y 808d. Se usó el cuerpo original de `memory_gate` y los validadores originales de ISO y CDDA. La tabla registra resultados de una nueva lectura del BIN final, no sólo el estado `passed` del builder.

| Build | Artefactos autenticados | Recursos raíz | Registros ISO, incluyendo `.` y `..` | Miembros virtuales | Pistas CDDA |
|---|---:|---:|---:|---:|---:|
| `combined_v1_f7` | 5/5 | 61/61 | 63/64 | 39/39 | 12/12 |
| `combined_v1_ordinary` | 5/5 | 60/60 | 62/64 | 39/39 | 12/12 |
| `geometry_v1_only_ordinary` | 5/5 | 60/60 | 62/64 | 39/39 | 12/12 |

Se reconstruyó el ISO temporalmente desde los payloads MODE1/2352 del BIN. Sus bytes y SHA-256 reproducen el ISO de cada recibo original, antes de volver a ejecutar la comprobación de todos los directorios. La ISO temporal propia se retiró después; no se alteró ningún artefacto del build.

El readback de los 39 miembros de `S567DATA.BIN` comprobó nombre único, extensión, alineación, bytes, SHA-256 y CRC32. CDDA comprobó todo el PCM, su orden, los offsets INDEX, la extensión total y cada byte de padding contra las 12 WAV autenticadas. Son 239.991.024 bytes de audio/padding por disco. Los cambios de tamaño de la pista de datos desplazan los índices absolutos como corresponde, sin cambiar audio ni insertar los gaps lógicos en el BIN.

**S2CPU sigue idéntico** en los tres builds auditados y en todos los controles: 24.496 bytes, SHA-256 `c941847c99624e6b12bcf348cdf26deb12ae6e424e2bd90d22b29cee02e204f2`. Se verificó tanto el archivo separado como el recurso extraído del disco. No se amplió ni cambió el overlay.

En las comparaciones de la misma modalidad, el único recurso de disco que cambia es `0.bin`. Los datos de juego, los miembros virtuales y las pistas conservan sus hashes. `BENCH.BIN` sólo pertenece a los diagnósticos; el ordinario no lo contiene.

Evidencia: `combined_readback/AUDIT.json`, `geometry_readback/AUDIT.json`, sus `BUILD_AUDIT.json`, `ISO_READBACK.json` y `CDDA_READBACK.json`; `AUDIT_TOOL_IDENTITY.json` y `EXTERNAL_LINK_IDENTITY.json` documentan herramientas e inputs.

## 3. Memoria: efecto real del siguiente JO_WORK

| Ordinario | R07 | Combinado descartado | Geometría sola |
|---|---:|---:|---:|
| `__bend` | `060de1c0` | `060e0100` | `060df940` |
| Inicio `JO_WORK` | `060e0000` | `060e4000` | `060e0000` |
| Fin `JO_WORK` | `060ef9a8` | `060f39a8` | `060ef9a8` |
| Tamaño `JO_WORK` | 63.912 B | 63.912 B | 63.912 B |
| Hueco físico previo | 7.744 B | 16.128 B | 1.728 B |
| Auxiliar desde su alineación de 16 B | 49.744 B | 33.360 B | 49.744 B |
| Snapshot con cabecera de allocator | 27.300 B | 27.300 B | 27.300 B |
| Auxiliar tras snapshot | 22.444 B | 6.060 B | 22.444 B |

El linker original alinea `JO_WORK` a `0x4000` y conserva su ASSERT frente a `0x060fbc00`. El combinado crece 8.000 bytes respecto a `__bend` de R07; rebasa el antiguo inicio de work por 256 bytes y obliga a desplazar todo work 16 KiB. El hueco anterior crece 8.384 bytes, pero el auxiliar pierde 16.384. No se gana RAM con el salto: la suma libre pierde los 8.000 bytes de crecimiento.

El F7 diagnóstico combinado no cruza ese límite: termina en `060df7c0`, deja 2.112 bytes físicos previos y conserva 22.444 auxiliares después del snapshot. Por eso su éxito no podía justificar por sí solo el ordinario combinado.

La selección crece **6.016 bytes** desde R07 y queda **1.728 bytes** antes del siguiente límite. `JO_WORK` y la zona auxiliar conservan sus direcciones. El gate original descarta huecos inferiores a 4.096 bytes para su simulación, por lo que registra `[0, 22444]`; los 1.728 bytes físicos siguen existiendo. El SDK admite zonas desde 1.024 bytes, pero ese pequeño hueco no puede alojar el snapshot de 27.300 bytes. No se cambió ninguno de estos umbrales.

Evidencia: símbolos ELF y mapas en los recibos de auditoría, `MEMORY_COMPARISON.json`, linker y SDK congelados. El margen de 1.728 bytes es el margen de crecimiento antes del próximo salto de alineación, no un presupuesto adicional que esta entrega haya consumido ni una autorización para ampliar código.

## 4. Ventanas nativas y selección

Las tres ventanas seleccionadas conservan 40 jobs de calentamiento y 600 estados nuevos medidos, flags de admisión cero, tick final mostrado, cero omisiones, cero cache drops, cero solicitudes de gráficos en la ventana y timers válidos. Se autenticaron BIN, CUE, ELF, inputs, fuentes del observador, biblioteca backend, captura final y ERB final. Los ERB coinciden exactamente con R07 y 808d y los seis comparadores originales pasan.

| Fase | R07, lógica ms/job | Geometría sola, lógica ms/job | Reducción frente a R07 | Estados presentados/s | Reducción frente a 808d |
|---|---:|---:|---:|---:|---:|
| F5 | 41,520000 | 41,485000 | 0,0843% | 23,615568 | 5,1555% |
| F6 | 39,413333 | 36,863333 | 6,4699% | 26,452221 | 10,6921% |
| F7 | 48,066667 | 45,513333 | 5,3121% | 21,558957 | 7,6777% |

F5 queda esencialmente al nivel de R07 en esta ventana; una diferencia de 0,035 ms no demuestra por sí sola una mejora estable. F6 y F7 aportan el ahorro medido. No se promedian las fases ni se extrapola esta ventana a todo el juego.

El combinado obtiene 41,991667 ms en F5, 37,203333 en F6 y 45,321667 en F7. Frente a geometría sola, ahorra sólo 0,191667 ms adicionales en F7, pero empeora F5 y F6. Su F5 regresa 1,1360% frente a R07. La selección excluye objetos especiales; los resultados de sus oráculos siguen perteneciendo a ese experimento y no amplían el alcance del kernel seleccionado.

### F6 fallido y repetición

`native/geometry_v1_only_f6` conserva su resultado fallido por gzip parcial: `capture.pending` tiene 155.648 bytes y falla al descomprimir, mientras ocho saves completos conservados sí decodifican según su análisis. No contiene una medida válida de rendimiento. La repetición válida es `geometry_v1_only_f6_repeat` y conserva exactamente los mismos inputs, fuentes del observador, backend y modo de caché. Esta auditoría verificó esas identidades y no reescribió el fallo original.

Evidencia de ventanas y fallo: `NATIVE_AUDIT.json`, que pinnea cada plan, recibo y comparador, y las rutas originales que contiene.

## 5. Cold start ordinario y snapshot observado

El cold start utiliza exactamente el BIN ordinario seleccionado, `d6c04a7e5a2e698df7fab969e56259abdcde81f06f7148920025427d4d3fb925`, y su ELF `c37a8d16c8eb597d8f2fe71feee7585fd3e71a9a84aa789dd285146c17ba2fa7`.

El controlador termina PASS con caché Full, sin inicialización diagnóstica, sin cargas de estado, sin modificación de bytes de estado y sin escrituras externas a memoria emulada. La lectura independiente autenticó los ocho saves retenidos mediante el lector original y el ELF exacto. Los primeros estados sin firma de código cargado no se interpretan como estado de la aplicación. Después se observa título válido, selección, arranque y juego de F1.

En los saves de juego, `resources=1`, el snapshot apunta a **`0x060ef9b8`**, tiene `valid=1`, pertenece a la zona 2 y su bloque contiene **27.300 bytes**. El payload de 27.292 termina en `0x060f6454`, dejando **22.444 bytes** hasta el stack. Es la dirección y tamaño predichos por el layout, confirmados en memoria nativa. El último save alcanza tick 359, con tick mostrado 356 y un trabajo de lógica en curso; es un corte ordinario asíncrono, no el corte final sincronizado de los benchmarks.

Los punteros trusted y overlay siguen en cero durante F1. Este cold start demuestra arranque y asignación del snapshot del ordinario elegido; la activación y revocación de las regiones se cubren por las pruebas de contrato y las ventanas posteriores, no por este tramo de F1. La ejecución se limita al inicio de juego tras tick 300 y no certifica continuidad de todas las fases.

## 6. Límites y entrega

No quedan hallazgos bloqueantes dentro de lo auditado. Los límites materiales son el margen de 1.728 bytes antes de la próxima alineación, el carácter acotado de las ventanas y del cold start, y la ausencia de prueba física. La reducción de memoria auxiliar del combinado es un resultado real de un artefacto descartado, no una propiedad de la selección.

`README.md` contiene los comandos de reproducción y las dependencias externas. Los BIN/ELF/mapas originales, WAV y saves no se duplican aquí. Los recibos pinnean sus rutas y hashes; la ausencia de copias voluminosas no se presenta como un paquete autónomo completo.
