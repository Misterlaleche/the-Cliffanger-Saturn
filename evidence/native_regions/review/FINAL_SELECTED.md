# Dictamen final de la variante seleccionada: V3 sin selector exterior

## Selección y resultado de revisión

La selección definitiva es **el kernel V3 `actor_words` con el gate por rango original de V1**. Se ha restaurado esa composición y se ha eliminado el header de cabezas de la fuente activa. No contiene el selector bitmap V4 ni su variante de máscaras V5.

**No encontré un bloqueo semántico ni de identidad en esta composición.** Comprobé de nuevo las dos fuentes seleccionadas, su correspondencia con el build F7 V3 y el hash del ELF real. Este dictamen no da por terminados los builds F5/F6/ordinary ni los 193 tests y contratos finales que el coordinador comunicó como pendientes al solicitar el cierre.

Los informes `REVIEW_FINAL_V4.md` y `REVIEW_FINAL_V5.md` se conservan como revisiones históricas de variantes descartadas. **Este archivo identifica la selección final.**

## Identidad exacta seleccionada

| Pieza | SHA‑256 |
|---|---|
| Gate V1, `er_local_fast.inc` | `28eb8d8972d288370e2e34a9a394a1696c2919dfeb618a58442f33cb68139ba4` |
| Kernel V3, `er_native_objects.inc` | `79b6f2e3c352906a31982d231413d5c5574b825a4dcd7f2a2d1e9d230889a852` |
| ELF F7 V3 | `d972341f4ef4d3424b1bd94248e4c5aa0fdd98d27fb181a54e905ecbeedd86e9` |
| Recibo del build F7 V3 | `627e529ae273b87918d7793542cced4daeb6206886568b650240806140f4b802` |
| Decodificador original conservado | `72c2c28092728e049f242e4afbcdf1065b048fa723cbb7eeaf9d1f42cf3b4ca1` |
| World-v3 `PROGRAM.BIN` fijado por los oráculos | `899cda0a02f78a2adca384162d868a86c0523e904f99f68b64bcdab308538ffe` |

`selected_receipt.json` registra la comprobación contra la fuente activa restaurada y contra el ELF real. `selected/build_f7_receipt.json` fija las mismas dos fuentes en `compiled_source_identity`, no enumera el header de cabezas y declara el mismo hash del ELF. La medida F7 seleccionada también identifica ese ELF.

## Composición semántica

El gate seleccionado conserva:

```c
if (pc - 0x60510u < 0x882u && er_scale_resident_enabled() &&
    er_native_objects(pc)) goto retired;
```

`er09_ready(pc)` permanece antes del loop. El kernel V3 conserva el grafo, grupos, condiciones, costes y admisiones de V1, cambiando únicamente la representación de los accesos al actor mediante una base local de palabras.

La revisión V3 invierte de forma independiente esas sustituciones y recupera el cuerpo de grupos V1 **byte a byte**. Los 83 accesos directos al actor están dentro del span de 64 bytes validado, los word/long usan offsets pares, A5 no cambia dentro del kernel, no hay `restrict` y no se retienen punteros entre llamadas. Las lecturas y escrituras de A0, A3 y pila conservan sus caminos anteriores y pueden solaparse con el actor.

### Confianza privada y revocación

`er_scale_resident_enabled()` continúa siendo obligatorio. La fuente de publicación privada es idéntica al control. La instalación pública revoca el permiso incluso cuando instala **el mismo puntero**; la instalación de otro puntero, el puntero nulo y la desinstalación mantienen sus efectos originales. El kernel no añade una puerta pública ni conserva una copia del ejecutor que pueda sobrevivir a la revocación.

### Fault latches, entradas y continuaciones

Al retirar únicamente el include nativo y los dos bloques del hook, la comprobación final recupera **todo `er_local_fast.inc` del control byte a byte**. Permanecen intactos el decodificador, el protocolo pending/reject, `er09_step`, la prioridad legacy, las condiciones de salida y las llamadas del tail a `er09_sync_fault`.

El kernel publica PC, PPC, IR, SR y deuda al progresar; el tail original mantiene la sincronización de latches. Se volvió a comprobar que no hay buckets legacy no nulos dentro de `0x60510..0x60d91`, por lo que las continuaciones nativas internas no omiten una frontera virtual de ese selector. Los destinos exteriores regresan al mismo tail.

Las entradas sin grupo y los grupos con presupuesto u operandos no admitidos siguen declinando hacia el decodificador original. El coste de esas llamadas es una cuestión de rendimiento; no modifica el estado guest. Los guards originales sobre IRQ/NMI, trace, CPU detenida, bus y callbacks permanecen antes de la ejecución; los guards de fallo del kernel permanecen en V3.

## Evidencia revisada, conservando su versión

| Evidencia | Variante y resultado | Archivo del paquete |
|---|---|---|
| Oráculo del implementador completo | V3; 168.981 casos, 1.190.626 instrucciones originales; PASS | `selected/upstream_oracles/actor_words_full/receipt.json` |
| Entradas, alias y presupuestos ampliados del implementador | V3; total acumulado de 547.811 casos y 1.971.791 instrucciones; 78/78 grupos; PASS | `selected/upstream_oracles/actor_words_boundaries/receipt.json` |
| Controles negativos flags, deuda y orden | Mutantes de V3; fallos de comportamiento esperados | `selected/upstream_oracles/actor_words_negative_*/receipt.json` |
| Ventanas host previas F5/F6/F7 | V3; 1.920 estados, cero diferencias | `selected/v3_host_windows_summary.json` |
| Ampliación independiente de entradas | V2 histórica; 1.262.533 casos, 10.543.712 instrucciones; 78/78 grupos; PASS | `extra_input_summary.json` |
| Inversión exacta de `actor_words` y spans | V3; PASS | `v3_representation_receipt.json` |
| Inspección del ELF y ensamblado | V3; función de 12.532 bytes, 20 bytes de locales, 11 instrucciones de preparación posterior al guard | `sh2_v3/receipt.json` |
| Identidad de la composición restaurada | V3 + gate V1; PASS | `selected_receipt.json` |

El oráculo de boundaries imprime un resultado intermedio de 48.611 casos y después el total acumulado de 547.811; **no se suman ambas líneas**. Los 1.262.533 casos independientes corresponden a V2 y no se atribuyen de nuevo a V3.

Los comparadores originales de CPU/Board/deuda/accesos no fueron debilitados por esta revisión. No se repitió el fuzz al restaurar las dos fuentes ya revisadas.

## Evidencia F7 de la selección

Leí y preservé los recibos de la ventana nativa F7 emitidos por el coordinador: 40 jobs de calentamiento y 600 estados presentados nuevos, observados mediante FRT/VBlank de Saturn emulada. Son resultados de esa ventana acotada, no tiempos del host ni promedios de toda la fase.

| Variante | Lógica media, ms | Estados presentados/s |
|---|---:|---:|
| Control | 49,298333 | 19,930962 |
| **V3 seleccionada** | **48,066667** | **20,430087** |
| V4, descartada | 48,198333 | 20,372113 |
| V5, descartada | 48,083333 | 20,418466 |

V3 muestra una reducción de lógica del 2,4984 % frente al control en esa ventana. V5 no redujo el valor observado frente a V3; la diferencia es pequeña y estos recibos no proporcionan un intervalo de confianza. La selección del coordinador conserva V3 y elimina la complejidad del selector exterior.

El comparador V3 marca coincidencia exacta final de CPU/Board/inputs, las mismas fuentes de diagnóstico, runtime/BIOS y configuración del observador. El ERB final coincide: `be6248477192e33e35d86ad3f0f943360a26ea9cc4dfe862718dac715731173e`. Los recibos no acreditan una prueba en Saturn física.

Las fuentes de estas cifras están en `selected/f7_selection/`; esta revisión no lanzó un emulador.

## Pendientes explícitos al emitir este cierre

La última instrucción del coordinador mantiene pendientes los siguientes gates para la composición restaurada. **No se certifica aquí que hayan terminado.**

| Gate | Estado cubierto por este informe |
|---|---|
| Builds seleccionados F5/F6 y ordinary | Pendientes de cierre por el coordinador; no inferidos del build F7. |
| Validaciones y medidas correspondientes a esos builds | Pendientes; no sustituidas por las ventanas host V3 previas. |
| Suite final de 193 tests y contratos finales | Comunicada como activa; los resultados V4 anteriores no se presentan como resultados de la restauración V3. |

Los recibos posteriores del coordinador pueden cerrar estos pendientes sin alterar las identidades ni la historia que documenta este informe.

## Paquete portable y límites

Este directorio contiene informes, scripts, recibos, logs y fuentes/ensamblados de revisión. Excluye binarios ejecutables, ELF, imágenes de disco, ROM, savestates y volcados core. Los hashes de binarios se conservan como identificadores; los binarios deben obtenerse de sus artefactos de build correspondientes para volver a verificarlos.

`verify_review_package.py` verifica el manifiesto con rutas relativas. `check_selected.py` valida por defecto los snapshots seleccionados sin depender de la ubicación original. Acepta `--source` y `--elf` para comprobar una fuente y un ELF externos. Los scripts históricos y sus rutas de ejecución se conservan sin reescribir; `README.md` explica cuáles son portables y qué entradas externas requieren los demás.

```sh
python3 verify_review_package.py
python3 check_selected.py
```

**Dictamen de revisión:** la composición V3 + gate V1 está identificada y no tiene una corrección semántica pendiente encontrada por esta revisión. El cierre de adopción integral corresponde a los gates finales enumerados arriba.
