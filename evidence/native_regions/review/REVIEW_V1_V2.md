# Revisión independiente: objetos nativos V1 / V2

## Dictamen

No encontré un defecto semántico reproducible en V2. La ampliación independiente de entradas pasa **1.262.533 casos**, compara **10.543.712 instrucciones** del decodificador original fijado y alcanza **las 78 cabezas** del prototipo. Conserva las comparaciones originales de CPU, Board, periféricos, progreso, deuda y orden de accesos; sólo amplía los estados iniciales y el programa conductor.

Sí hay un problema concreto de generación de código SH‑2 que hace razonable rechazar V1 y V2 como optimizaciones de rendimiento: la función grande prepara centenares de instrucciones de direcciones y temporales **antes de comprobar si el PC tiene grupo nativo**. La sustitución del switch interno por saltos directos no elimina esta preparación y aumenta el código ligado. Los resultados de rendimiento comunicados por el coordinador son negativos; esta revisión no ejecutó un emulador ni midió tiempos del host como sustituto de Saturn.

## Identidades revisadas

| Entrada | SHA‑256 |
|---|---|
| V1, `v1.inc` | `463848f703e69cb1689aab3b7071c6d9c4746929851b5844dfba7ee7a5ee6ded` |
| V2 directa, `v2.inc` | `94332763fac434521796622cbb336a21bf18588de401aef7f88f733593fe18cb` |
| Decodificador original, extracción fijada | `72c2c28092728e049f242e4afbcdf1065b048fa723cbb7eeaf9d1f42cf3b4ca1` |
| World v3 `PROGRAM.BIN` | `899cda0a02f78a2adca384162d868a86c0523e904f99f68b64bcdab308538ffe` |
| Oráculo original copiado | `2c02bd591281ff27bf3d1115a5133ee7cdead1810ce386792f3544691a7e7759` |
| Oráculo con entradas adicionales | `95c3784887e7e74c5452b3ce790257194579dce9f06ee8e19675efa0ece45992` |

La copia de referencia procede de `/workspace/scratch/5ff592c17efa/performance_recovery/work`. Las fuentes productivas no fueron editadas por esta revisión. `snapshot_inputs.json`, los manifiestos de cada ejecución y `harness_delta.patch` permiten comprobar el alcance exacto de la adaptación.

## Hallazgo de rendimiento: preparación antes del despacho

En el ELF V1 `_er_native_objects` comienza en `0x060156f8` y ocupa **14.596 bytes**. La ruta que supera todos los guards ejecuta **65 instrucciones** hasta entrar en la preparación. A continuación ejecuta **421 instrucciones SH‑2** antes de cargar el primer pivote del switch; la primera comparación del PC está en `0x06015b5c`.

El recuento excluye los pools de literales, que el desensamblado lineal muestra también como datos interpretados. Los intervalos de código utilizados son:

| Intervalo, final excluido | Instrucciones |
|---|---:|
| `0x06015782..0x060158fa` | 188 |
| `0x06015988..0x06015b5a` | 233 |

La preparación incluye 139 instrucciones `add`, 152 `mov.l`, 35 `mov.w`, 26 desplazamientos y almacenamiento repetido de direcciones temporales. La función reserva **248 bytes de locales** y guarda siete registros más PR, para **280 bytes de marco**.

El gate de `er09_run` admite por rango todo `0x60510..0x60d91`, pero el prototipo sólo implementa 78 cabezas. Por ello una entrada no implementada, como `0x60724`, puede superar los guards, pagar la preparación y terminar en `default: goto done`. Después el run ejecuta una instrucción genérica, vuelve a entrar en el gate en el siguiente PC del mismo rango y puede repetir ese coste. Este comportamiento resulta directamente de las dos fuentes y del ensamblado ligado; su peso exacto dentro de cada escena requiere contadores de admisión y medidas nativas.

V2 ocupa **18.412 bytes**, **3.816 más** que V1. Conserva la reserva de 248 bytes. El margen de programa hasta `0x060e0000` en los recibos de build baja de **7.872 a 4.096 bytes**. La tabla y los saltos directos no solucionan por sí solos la preparación de direcciones del actor.

Dos ajustes localizados merecen comprobarse por generación de código antes de producir otra imagen:

1. Filtrar las cabezas exactas antes de llamar al helper, para evitar el prólogo y la preparación en entradas no implementadas. El filtro exterior conserva el contrato semántico porque esas entradas ya declinan sin mutación.
2. Construir un único puntero local a las palabras del actor después de validar su span, y expresar los accesos por offsets constantes. En las versiones revisadas GCC vuelve a formar muchas veces `(actor + offset - 0x194000) >> 1`, luego convierte el índice a dirección. Un puntero base evita depender de que el compilador deduzca la ausencia de wrap a partir del guard. Debe conservarse la dirección guest para instrumentación y el orden real de lecturas y escrituras.

Dividir por cuerpos completos también puede reducir el alcance de los temporales, pero no acredita una mejora hasta observar el código generado y la medida nativa.

## Interpretación de las tres muestras SH‑2 V1

| PC observado | Instrucción / ubicación | Lo que acredita |
|---|---|---|
| `0x06015700` | `mov.l r11,@-r15`, prólogo | Se llamó a la función. |
| `0x06015788` | `extu.w r0,r9`, carga del SR local | Se superaron todos los guards. |
| `0x06015ae2` | `add r5,r3`, preparación de direcciones | Se superaron los guards; sigue antes del switch. |

Las últimas dos muestras descartan que todas las invocaciones muestreadas rechazaran en el guard. Ninguna de las tres demuestra que se retirara un grupo. La muestra escasa y el sesgo temporal del capturador impiden atribuir porcentajes de tiempo a estas regiones.

## Verificación semántica adicional V2

| Matriz | Casos | Hits | Declines | Instrucciones originales |
|---|---:|---:|---:|---:|
| 78 cabezas; todos los presupuestos −1..220; 3 variantes; 7 CCR | 363.636 | 299.376 | 64.260 | 1.469.828 |
| Estados pseudoaleatorios reproducibles, alias A0/A3/A5/pila, extremos y registros completos | 350.000 | 280.134 | 69.866 | 1.898.957 |
| Todos los 65.536 índices word en siete entradas de movimiento/tabla | 458.752 | 327.680 | 131.072 | 6.434.270 |
| Todas las posiciones pares de pila `0x193ffe..0x198002`, once JSR/RTS | 90.145 | 90.101 | 44 | 740.657 |
| **Total** | **1.262.533** | **997.291** | **265.242** | **10.543.712** |

El fuzz usa semilla inicial `0x6a51b8e3`, varía posiciones del actor, datos, registros completos, punteros a extremos de ROM/RAM y destinos de retorno. La unión de cobertura alcanza 78/78 grupos. Las ejecuciones verifican que las fuentes de referencia, la ROM, el binario de prueba y sus entradas copiadas permanecen iguales durante la prueba. No modifican expectativas, comparadores ni el cuerpo del decodificador.

### Aspectos revisados sin defecto encontrado

- **Presupuesto y deuda:** el test permite terminar la última instrucción con deuda; rechaza que el original necesite comenzar otra con presupuesto no positivo para alcanzar el estado nativo. La matriz exhaustiva local añade cortes que no estaban en la lista discreta original.
- **Alias y orden:** los accesos reales permanecen después de las escrituras anteriores. Las sondas de admisión sólo miran RAM ordinaria, y no sustituyen las lecturas instrumentadas. Se comprueban los dos words de cada long en su orden original.
- **Entradas interiores:** las no enumeradas declinan; las 78 enumeradas se ensayan como entradas independientes, sin asumir que llegan desde el grupo anterior.
- **Flags:** el comparador conserva todos los bits del SR y los registros completos. Se incluyen datos negativos, carry, borrow, índices word extremos y truncamientos parciales.
- **Fronteras y fallos:** la tabla exacta de legacy tiene **cero buckets no nulos** dentro del intervalo nativo completo. No se omite una actualización virtual de fault latch o una prioridad legacy al unir estos grupos. El tail exterior sigue siendo el original. Los saltos fuera de la región retornan a ese tail.
- **IRQ, trace y callbacks:** `er09_ready` sigue antes del gate nuevo y mantiene sus rechazos originales para IRQ no enmascarada, NMI, trace, CPU detenida, bus ocupado y callbacks. El helper añade rechazos de estados de fallo y espacio de operandos; no introduce callbacks ni dispositivos en un grupo admitido.
- **Publicación privada:** el caller exige `er_scale_resident_enabled()`. La API pública revoca el token incluso al reinstalar el mismo puntero. El helper es estático y no añade otra puerta pública.
- **Punteros:** no aparecen nuevos punteros persistentes al actor, al contexto o a la ROM en el header; los locales se descartan al retornar.
- **Generación V2:** ejecutar el generador copiado sobre V1 fijada reproduce V2 byte a byte. Cada retiro conserva COMMIT; las aristas estáticas reemplazan la redistribución, mientras JMP/RTS dinámicos conservan despacho. La matriz cubre todos los bloques compartidos expandidos.

## Límites

La equivalencia adicional se ejecutó en host contra el decodificador original; no prueba por sí sola ABI, endian, ejecución efectiva o velocidad en SH‑2. La inspección estática usa los ELF reales de V1 y V2. No se ejecutaron nuevos controles negativos en esta revisión: los controles negativos previos son evidencia del implementador. No se ha revisado aquí ninguna variante posterior a V2.

## Reproducción y recibos

Desde `/workspace/scratch/8193d2d3004a`:

```sh
python3 independent_review/run_oracle.py --source source --control-source /workspace/scratch/5ff592c17efa/performance_recovery/work --candidate independent_review/v2.inc --label bounds_v2
python3 independent_review/run_additional.py fuzz
python3 independent_review/run_additional.py angles
python3 independent_review/run_additional.py stacks
```

`extra_input_summary.json` resume las cuatro ejecuciones. Cada carpeta `bounds_v2*` contiene su recibo y logs. `generation_receipt.json` documenta la reproducción del generador y `legacy_boundaries_receipt.json` la comprobación de prioridad.

```sh
PYTHONPATH=/workspace/scratch/6554353aa5e4/1944-work/recovery/hostdeps/results12 python3 independent_review/audit_native_elf.py --elf /tmp/cliffanger_region_8193/builds/objects_v1_f7/game.elf --out independent_review/sh2_v1 --version v1
PYTHONPATH=/workspace/scratch/6554353aa5e4/1944-work/recovery/hostdeps/results12 python3 independent_review/audit_native_elf.py --elf /tmp/cliffanger_region_8193/builds/objects_direct_v2_f7/game.elf --out independent_review/sh2_v2 --version v2 --assembly independent_review/sh2_v2/ccSxpZuB.ltrans2.ltrans.s
```

`sh2_v1/receipt.json` y `sh2_v2/receipt.json` fijan los ELF y sus funciones por hash. Los dos `.ltrans.s` relevantes de V2 quedaron preservados para que la revisión siga siendo comprobable tras limpiar los temporales del build.
