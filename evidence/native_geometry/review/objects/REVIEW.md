# Revisión independiente de objetos especiales R08

## Dictamen y alcance

**Sin hallazgos bloqueantes en el delta de objetos especiales frente al kernel y el gate congelados de R07.** La lectura independiente de los cuerpos y del decoder original no ha identificado una divergencia en admisión, registros, CCR, presupuesto, accesos de datos, continuación de llamadas o sincronización de fallos. La comprobación de identidad de esta revisión ha verificado 157 archivos del inventario, 12 recibos de resultados, 35 dependencias originales y los 58 inicios de instrucción del tramo contra los bytes de la ROM.

Este dictamen corresponde a la extensión de objetos por separado. No certifica el enlace, la ubicación de memoria, el arranque ni el rendimiento Saturn de la composición con geometría. Esos resultados necesitan sus propios recibos. No se han ejecutado matrices, compilaciones, replays ni emuladores durante esta revisión; se ha revisado la evidencia archivada y se ha realizado una comprobación nueva de sus identidades. El tiempo host no acredita velocidad Saturn.

## Identidad revisada

| Entrada | SHA-256 |
|---|---|
| Candidato `object_special/er_native_objects.inc` | `9423c3ac3e1090091da6002c9ae40b621c9f5ba102fca4d6257fac548e6e4b58` |
| Base `object_special/r07_kernel.inc` | `79b6f2e3c352906a31982d231413d5c5574b825a4dcd7f2a2d1e9d230889a852` |
| Gate R07 `er_local_fast.inc` | `28eb8d8972d288370e2e34a9a394a1696c2919dfeb618a58442f33cb68139ba4` |
| Contexto de publicación `er_scale_overlay_context.inc` | `ed72d0dc1e517475187f37cc187aa62d25ff6a39d637cb1eb98fa8596b1cec25` |
| Cuerpo de `er09_instruction` del control | `72c2c28092728e049f242e4afbcdf1065b048fa723cbb7eeaf9d1f42cf3b4ca1` |
| ROM World-v3 `PROGRAM.BIN` | `899cda0a02f78a2adca384162d868a86c0523e904f99f68b64bcdab308538ffe` |
| Oráculo archivado `object_special/oracle.c` | `35ec9b85b449765985fe9c7813f5bfe4f26ec1054813505436b7293521d17671` |

El [recibo nuevo](receipt.json) fija además las identidades de cada recibo inspeccionado, el inventario del autor, las dependencias contrastadas y el propio comprobador. Se utilizaron `r07_source` y el control compacto para verificar las dependencias históricas; no se reinterpretó la fuente activa, que el coordinador podía estar integrando en paralelo, como si todavía fuese R07.

El [delta archivado](../../object_special/candidate.diff) coincide exactamente con el delta calculado de ambos headers. Al retirar el nuevo comentario de identificación, las cuatro etiquetas RTS y el bloque añadido, se recupera literalmente el kernel R07 completo. Las 78 cabezas anteriores siguen presentes; se añaden 27, para un total de 105. Los 58 inicios de instrucción de `0x60640..0x60722` coinciden con la ROM; 54 corresponden a instrucciones fuera de las cuatro posiciones de MMIO.

## Admisión, presupuesto y CCR

El helper conserva los requisitos de R07: PC actual igual al argumento, presupuesto positivo, A6 canónico `0x194000`, A5 par con un tramo completo de `0x40` bytes en Work RAM y ausencia de los estados de fallo o reentrada excluidos por el guard. La puerta exterior mantiene `er09_ready`, las condiciones de compilación de Saturn/diagnóstico, `ER_SCALE_RESIDENT_KERNELS` y la exclusión de `ER567_DISABLE_CPU`. La publicación privada se comprueba antes de llamar al helper.

Las comprobaciones anticipadas de datos se limitan a RAM canónica sin efectos laterales y se hacen antes de modificar el estado. Un rechazo inicial deja CPU, Board, accesos y contador de grupos intactos. Los accesos efectivos siguen ocurriendo en su orden original. El helper no retiene punteros entre llamadas; `actor_words` es local, y la siguiente invocación vuelve a validar A5/A6 y los estados de CPU.

`NEED(n)` exige presupuesto estrictamente mayor que el coste anterior a la última instrucción del grupo. La última instrucción puede producir deuda negativa, como en el decoder original; después de ella no comienza otro grupo si el presupuesto es cero o negativo. Cuando una rama corta permitiría una admisión más amplia, el guard conservador puede declinar y dejar que actúe el original. Eso reduce cobertura potencial, pero no cambia la semántica.

Se revisaron las sumas y las fronteras de los grupos, incluidos estos casos con mayor riesgo:

| Cabeza | Condición de admisión | Coste retirado | Motivo de atención |
|---|---:|---:|---|
| `60640` | Presupuesto `>80` | `88/90` | Secuencia de tabla, escritura larga, BTST y rama final. |
| `60678` | Presupuesto `>28` | `30/44` | Camino corto BCS y camino largo con MOVE.B final. |
| `606ae` | Presupuesto `>48` | `52` | Tres escrituras seguidas antes de MOVEQ. |
| `606ce` | Presupuesto `>40` | `48/50` | La escritura al actor puede cambiar el global consultado después. |
| `606fa` | Presupuesto `>12` | `20/22` | BTST dinámico sobre byte y rama. |
| `60702` | Presupuesto `>28` | `46` | Lectura global, máscara de palabra e índice de tabla. |

MOVE, MOVEQ, AND, CMP y BTST conservan X conforme a los helpers originales. Las operaciones de byte y palabra conservan las partes superiores del registro cuando corresponde. En `60678`, el camino BCS conserva los flags de CMP; el camino que ejecuta la segunda escritura termina con los de MOVE.B. En `606ce`, BTST sólo reemplaza Z después de los flags del MOVE.L anterior. En `606fa`, el índice de bit de memoria se reduce con `D7 & 7`; no se interpreta como una operación de 32 bits sobre el dato de memoria.

Los 32 CCR están representados en el oráculo completo. El mutante de X falla, y los mutantes de deuda y de admisión demasiado temprana fallan contra el decoder conservado. Esta evidencia se comprobó en sus recibos; no se suman las matrices solapadas como si fueran casos únicos.

## Aliases, orden de acceso y llamadas

La representación `actor_words` y el acceso global a `board.ram` usan el mismo tipo de palabra y no introducen `restrict`. Esto permite que las escrituras al actor se observen en lecturas globales posteriores cuando ambos nombres apuntan al mismo almacenamiento. La revisión ha comprobado especialmente:

- A5 en `0x194fb0`: la escritura larga a `actor+0x28` pisa `0x194fd8/0x194fd9`; el BTST posterior de `606ce` vuelve a leer el global después de esa escritura.
- A5 en `0x194fa0`: `actor+0x38` comparte las palabras de esos globales.
- A5 en `0x194fc8`: la escritura de byte a `actor+0x10` comparte `0x194fd8`.
- Pila dentro del actor y junto a los globales: el JSR escribe primero el retorno real; las lecturas siguientes del actor ven el resultado. No se conserva una copia anticipada del byte de flags para atravesar esa escritura.
- Lecturas y escrituras largas: siguen el orden palabra alta, palabra baja. El mutante que intercambia ambas escrituras falla por el evento de dirección aun cuando el dato no basta para distinguirlas.

Las seis nuevas cabezas JSR validan los cuatro bytes de la pila antes de actuar. Escriben la dirección de retorno de cuatro bytes para JSR relativo o de seis para JSR absoluto, ajustan A7 y cobran `18/20` ciclos respectivamente. `0x6069c` entra en el subprograma local `0x606fa`; `0x6065c` entrega `0x6121c` al camino original; las otras llamadas entregan `0x110`. Las cuatro nuevas cabezas RTS reutilizan el cuerpo de R07: validan la pila canónica, leen su contenido actual, rechazan un destino impar, incrementan A7 y cobran 16 ciclos. El retorno sigue siendo dinámico.

La tabla de `60640` admite únicamente el índice par obtenido del byte `actor+0x25`; incluso su mayor valor queda dentro de la ROM. En `60702`, la máscara de palabra `0x1c` limita el índice a desplazamientos pares de `0..28`. Ambas tablas se leen mediante el acceso ROM existente; no se conserva un puntero a páginas de ROM entre llamadas.

## MMIO, continuaciones y raw fault latches

Las cuatro cabezas `60668`, `60712`, `60716` y `6071e` no aparecen entre los cases del candidato. Los tres primeros casos son rechazados por el decoder residente en el sondeo archivado y quedan para el camino original que lo rodea. El cuarto tiene un tratamiento distinto que debe conservarse: `6071e` ejecuta el acceso de palabra mediante `er12_deco_write_word`, retira 12 ciclos, avanza a `60722` y devuelve `ER11_PREFIX_REJECT`.

El `oracle_run.inc` probado es literalmente el `er09_run` de R07, salvo su nombre. Al retirar los dos bloques condicionales del hook nativo, el texto coincide byte por byte con el run del control compacto. En consecuencia, un resultado `ER11_PREFIX_REJECT` sale del lote antes de volver a intentar `60722`, y ejecuta la sincronización final con PPC=`6071e` e IR=`3d47`. Esa sincronización deja el raw `fault_pc` en `60722` con validez activa. Una ejecución posterior del RTS puede invalidar la validez; la función de sincronización conserva el valor raw cuando invalida.

Los quince buckets de 16 bytes desde `60640` hasta `60720` son cero. No hay una frontera virtual interna que el nuevo cuerpo suprima. El destino `0x110` sí es una entrada legacy exacta y conserva la salida del lote. El bucket de `0x6121c` es cero: al salir del helper hacia ese destino, no debe adelantarse una sincronización que el decoder original todavía no realiza. El candidato no llama a `er09_sync_fault`; el mutante que la añade prematuramente al salir falla en `6065c→6121c`, comparando el estado completo de CPU.

Esto es distinto de geometría, donde el bucket `2f10` exige conservar cortes virtuales concretos. No se ha trasladado esa política al tramo de objetos sin evidencia.

## Publicación privada y resultados conservados

La implementación de `board_overlay_install` pone `er_scale_trusted_executor=0` incondicionalmente antes de asignar el callback público. No existe una excepción por igualdad del puntero. `board_overlay_uninstall` también revoca el permiso. La concesión explícita sigue limitada a `er_scale_install_trusted`, y `er_scale_resident_enabled` exige callback no nulo y coincidencia con el puntero privado.

El contrato 1 de la prueba integrada instala primero el callback de forma privada y después vuelve a instalar exactamente el mismo callback mediante la API pública. Se exige cero grupos nativos y se compara el estado completo y el orden de accesos con el run original. Los otros contratos archivados cubren uninstall, IRQ no enmascarada, traza pendiente, NMI, bit de traza del SR, CPU detenida y callback de espera. La prioridad de otros callbacks continúa siendo responsabilidad de `er09_ready`, cuyo cuerpo permanece original; esta matriz concreta no debe presentarse como prueba nueva de cada modalidad posible de callback.

| Recibo archivado | Resultado conservado y verificado |
|---|---|
| `red_r07_scope`, `red_stub` | Rechazo por cobertura ausente en `60640`, con compilación válida. |
| `green_smoke_v1` | 28 casos, 27 grupos, 179 pasos originales. |
| `green_directed_v1` | 189.360 casos; incluye aliases y estados de rechazo dirigidos. |
| `green_full_v1` | 1.841.180 casos, 727.580 admisiones, 2.045.779 pasos originales. |
| `green_boundaries_v1` | 1.484.828 casos, 644.636 admisiones, 2.373.827 pasos originales. |
| `green_run_v1` | 239.424 lotes, 147.824 con grupos nuevos. |
| Cinco negativos | Flags, deuda, orden de acceso, raw fault y admisión temprana detectados. |

Los intentos iniciales `red_r07` y `red_r07_fixed` fueron problemas de compilación del harness y no se cuentan como controles negativos semánticos. Los recibos anteriores se cotejaron con sus logs y sus seis entradas copiadas; los que reutilizan una compilación se enlazan además con el hash del recibo de construcción correspondiente. Las dependencias originales se contrastaron contra las raíces congeladas, incluida la ROM y el cuerpo exacto del decoder.

## Reproducción y límites del cierre

Desde este paquete, con `object_special`, `r07_source` y el control compacto disponibles:

```sh
python3 geometry/independent_objects/check_review.py
```

Las opciones `--objects`, `--r07-source` y `--control-source` permiten reubicar las dependencias sin alterar sus pins. `--out` sólo admite un recibo dentro de esta carpeta de revisión. El comprobador no escribe en el candidato ni en la fuente productiva.

El [comprobador independiente](check_review.py) y el [recibo](receipt.json) respaldan las afirmaciones de identidad. El juicio semántico anterior documenta la lectura independiente del código y del oráculo; no equivale a una demostración exhaustiva de todos los posibles estados de 68000. La composición con geometría, las pruebas generales, los contratos del frente público y la medición nativa quedan atribuidos a sus informes específicos del coordinador.
