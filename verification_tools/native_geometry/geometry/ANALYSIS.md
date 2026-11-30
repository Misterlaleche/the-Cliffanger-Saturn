# R08: cuerpo nativo compartido de geometría

## Resultado

Preparé y congelé un prototipo que cubre los dos preámbulos y las seis sondas de `0x2902..0x2f18` mediante **un cuerpo compartido**, con 84 cabezas de grupos. No modifica fuentes productivas, API pública, caché, CPU, overlay ni inlining global. El coordinador es responsable de integrarlo y medirlo en Saturn emulada.

El candidato congelado es `er_native_geometry_v1.inc`, SHA-256:

`24924bfc390a50deb86096340d386028573e8e389af2c1b94110ff88489b406e`

La matriz ampliada termina en **571.575 casos acumulados**, 349.931 admisiones, 221.644 rechazos sin mutaciones, 4.209.437 instrucciones del decodificador de referencia y **84/84 grupos ejercitados**. Los comparadores incluyen CPU cruda, Board/periféricos y orden de accesos. También se compara el bounded run integrado con su tail original. El recuento incluye la matriz esencial de 259.863 casos: no deben sumarse ambas líneas del log.

Este resultado acredita el contrato comprobado. No mide una ganancia nativa, no acredita Saturn física y no promete alcanzar 53–55 estados/s con esta región aislada.

## Fuentes y oportunidad

| Entrada | Identidad |
|---|---|
| ROM World v3 de 1 MiB | `899cda0a02f78a2adca384162d868a86c0523e904f99f68b64bcdab308538ffe` |
| Bytes ROM `[0x2902,0x2f1a)` | `20734cc7cca1849e841ad5560f180ef40f253234c664e178e63055bafd827c82` |
| Cuerpo original `er09_instruction` | `72c2c28092728e049f242e4afbcdf1065b048fa723cbb7eeaf9d1f42cf3b4ca1` |
| Fuente compacta de control | `/workspace/scratch/5ff592c17efa/performance_recovery/work` |
| Fuente R07 estable de los últimos oráculos | `/dev/shm/cliffanger_r08_8193/r07_source` |

Las 485 instrucciones del disassembly fueron contrastadas byte a byte con la ROM. La adaptación de prueba separa los fetch de instrucciones de los eventos de datos, sin cambiar el cuerpo del decodificador ni sus expectativas. Cada ejecución registra sus inputs y comprueba que no cambiaron.

El perfil preservado/calibrado por el agente de auditoría atribuye a esta región 92.298 retiros genéricos en F7 y 81.854 en F6, con cero en F5, por ventanas de 600 estados medidos. En R07 se registran 1.731 entradas al bounded run en F7 (595 en `2902` y 1.136 interiores) y 1.562 en F6 (553 en `2994` y 1.009 interiores). Por ello el prototipo acepta grupos interiores exactos además de las entradas principales. Son conteos de trabajo; no equivalen a porcentajes de tiempo ni a frecuencias de arista. Las tablas de procedencia se conservan por el auditor bajo `/dev/shm/cliffanger_r08_8193/post_profile/calibration_results/`.

## CFG y llamador

El despacho anterior `22ca..22d8` carga la tabla de punteros en `22da`, toma el índice word firmado de `[A6+106]` y hace `JMP (A0)`. El índice `0x04` selecciona `2994`; `0x18` selecciona `2902`. El salto no crea un marco de pila nuevo. Los destinos vecinos, incluido `2f1a`, permanecen fuera del candidato.

No hay JSR/BSR internos en la región. Ambas preparaciones convergen en `2a1c`; las seis sondas se encadenan hacia delante y terminan mediante RTS en `2ec2` o `2f18`. El destino se lee realmente de la pila: el helper no fija una dirección de retorno.

| Inicio de sonda | Siguiente sonda/limpieza | Resultado |
|---|---|---|
| `2a1c` | `2ae8` | Byte calculado en D0; selección de plano en byte actor+6c. |
| `2ae8` | `2bb4` | Byte calculado en D1; selección de plano en actor+6c. |
| `2bb4` | `2c8c` | Word de tile en actor+62, altura en byte+63; plano en+6a. |
| `2c8c` | `2d64` | Word en+64, altura en+65; plano en+6a. |
| `2d64` | `2e3c` | Word en+66, altura en+67; plano en+6b. |
| `2e3c` | `2ec0` o `2f16`, después RTS | Word en+68, altura en+69; plano en+6b; D7 se limpia. |

Cada sonda consume dos words por `(A4)+`. `X=0x8000` omite la sonda. En las otras rutas aplica reflexión según bit5 del actor, suma coordenadas y offsets globales, intenta el plano A0 y después A1, y resuelve una altura byte mediante A2/A3. El alto de cada registro se conserva o reemplaza según el tamaño real de cada instrucción. Un `LSL.B` no se trata como desplazamiento word: los bits 8–15 importan en entradas interiores arbitrarias.

Los preámbulos enmascaran actor+14/+16, escriben D7 completo en actor+62/+66/+6a, calculan cuatro offsets en A6+172..178 y seleccionan tablas/reflejos. `2902` usa `a6dae` para A0 y `a6d06` para A1; `2994` usa `a6d06` para ambos. Las tablas de alturas A2/A3 se leen desde ROM **absoluta** `0x178 + índice`, no desde A6+178. A4 procede de `[A5+c] - 0x18`.

`caller_context.asm.txt`, `entry_context.asm.txt` y `geometry.asm.txt` documentan estos límites. El barrido de opcodes directos no encontró JSR/BSR/JMP directo a la región; los punteros y el despacho indirecto anterior explican sus entradas. El inventario de ocurrencias crudas no se presenta como un perfil de llamadas.

## Admisión, memoria y alias

El bounded run mantiene `er09_ready`, la confianza privada `er_scale_resident_enabled()`, los compile gates existentes y el tail original. El kernel exige PC exacto, presupuesto positivo, A6 canónica `194000`, A5 par con span RAM completo de `0x6e` y ausencia de estados de fallo/reentrada/callback de memoria. Los PCs que no sean una de las 84 cabezas declinan; no se redondean a una cabeza ni se salta una instrucción.

La base local de palabras del actor evita recalcular sus direcciones para cada acceso. No usa `restrict`, no sobrevive a la llamada y no implica que A5 no se solape con los globales, tablas, pares de A4 o pila. Se mantienen las lecturas/escrituras en el orden original:

- La limpieza con D7 ocurre antes de las lecturas de globales posteriores del preámbulo.
- Las sondas leen los pares sucesivamente; no se precargan los seis pares porque A4 puede señalar RAM que las sondas escriben.
- En las últimas cuatro sondas se guarda el tile antes de leer los temporales globales. Ese store puede solaparse con ellos.
- La escritura del flag de plano precede a la consulta de altura, incluso si la tabla de altura solapa el propio actor.
- Los longs se leen/escriben mediante dos words high→low. El RTS lee el valor vigente de la pila después de las escrituras del cuerpo.

Los sondeos de admisión sólo comprueban spans/direcciones o miran RAM ordinaria sin efectos. No producen eventos de datos y no sustituyen la lectura real posterior. Los operandos de dispositivo, no canónicos o inválidos se dejan al camino conservado. No se conserva ningún puntero a una página ROM entre accesos; se usa `fr1/fr2` en cada lectura ROM efectiva.

## Presupuesto y deuda

Cada grupo admite su cuerpo sólo si el presupuesto permite **empezar la última instrucción**; esa última instrucción puede generar deuda. La admisión puede ser conservadora entre ramas con longitudes diferentes. Un grupo que no cabe devuelve decline sin cambiar CPU, Board ni accesos. Si ya hubo progreso, se publica únicamente lo retirado, con su PC/PPC/IR/SR/deuda y el siguiente PC original.

Ejemplos revisados:

| Grupo | Antes de la última instrucción | Coste completo relevante |
|---|---:|---:|
| Preparación `2902/2994` | 200 | 212 |
| Par de sonda + comparación + BEQ | 32 | 42 tomado / 44 no tomado |
| Coordenadas y primer test de plano | 112 | 122 tomado / 120 no tomado |
| Índice y lectura word de tile + BEQ | 40 | 50 tomado / 48 no tomado |
| Sufijo de altura del plano inferior | 42 | 46 hacia registro / 54 hacia memoria |
| D7=0 seguido de RTS | 4 | 20 |

La matriz recorre presupuestos desde −1 hasta 216 en cada cabeza admitida, además de ventanas más largas. Compara contra instrucciones originales retiradas hasta la misma deuda, y rechaza que una instrucción nueva comience con presupuesto agotado.

## Fronteras de raw fault latches

El intervalo tiene una diferencia relevante respecto a objetos: el bucket `2f10` contiene el bit `0x20`, correspondiente a la entrada legacy real **`2f1a`**, justo fuera del candidato. Por tanto, el baseline conserva sincronizaciones en los falsos positivos `2f10`, `2f12`, `2f16` y `2f18`, aunque continúe dentro del mismo bounded run.

El prototipo reproduce esas fronteras. En el grupo que contiene `2f0c..2f12`, sincroniza después de la lectura indexada y del SUB; los commits y la limpieza final mantienen las demás sincronizaciones cuando aún queda presupuesto. El tail externo original sigue siendo responsable de su sincronización final. No se introduce una salida adicional al dispatcher por el bucket.

El mutante que omite sólo la sincronización tras `2f0c` falla con entrada `2f04`, presupuesto43: PC final `2f16`, PPC `2f12`, IR `1b44`, deuda−11, SR y accesos coinciden, pero el raw latch es `a55a1202` en lugar de `2f0e`. Es un control explícito de un error que una comparación arquitectónica limitada no detectaría.

## Oráculo y controles negativos

`oracle.c` conserva el snapshot de CPU completa, Board, bancos/dispositivos, dirty/raster/paleta y orden byte/word de accesos. `run_oracle.py` fija el decodificador y ROM por SHA. La copia integrada del run se genera del texto original con únicamente el hook privado y su etiqueta de continuación; el tail se mantiene literal.

| Recibo | Resultado |
|---|---|
| `essentials_v1/receipt.json` | GREEN: 259.863 casos, todos los CCR, presupuestos, ramas, alias, guardas e integración; 84 grupos. |
| `boundaries_v1/receipt.json` | GREEN: total acumulado571.575, barrido de todos los bytes de entrada y presupuestos por cabeza; 4.209.437 instrucciones. |
| `red_empty_built/receipt.json` | RED de cobertura para stub vacío en el primer caso obligatorio. Usa la revisión previa del oráculo, cuya misma aserción inicial permanece en la revisión ampliada. |
| `red_flags/receipt.json` | RED por X flag incorrecta con PC/deuda/accesos iguales. |
| `red_debt/receipt.json` | RED por cargo212→213 y frontera de instrucción distinta. |
| `red_order/receipt.json` | RED por invertir los words de un store long, incluso cuando sus valores son cero. |
| `red_raw_fault/receipt.json` | RED exclusivamente por el raw fault latch descrito arriba. |

La integración contrasta instalación privada, publicación pública del mismo callback, publicación nula, desinstalación y nueva publicación privada. Las tres formas de revocación ejercitadas producen cero grupos nativos y conservan el estado del run original. Los contratos públicos originales no se alteran; la revisión del producto integrado sigue correspondiendo a sus gates normales.

Las carpetas iniciales `red_empty` y `smoke_v1` conservan un error de compilación del harness (se asignó un entero a un callback de bus antes de darle su firma correcta). No son controles RED de comportamiento ni pruebas GREEN. Los recibos posteriores usan el callback correctamente tipado; el helper congelado no cambió durante las matrices esenciales y ampliadas.

## Integración y reproducción

Incluir el header bajo los mismos gates de objetos: Saturn o host autorizado, `ER_SCALE_RESIDENT_KERNELS` y ausencia de `ER567_DISABLE_CPU`. Antes del fetch del run:

```c
if (pc - 0x2902u < 0x618u && er_scale_resident_enabled() &&
    er_native_geometry(pc)) goto retired;
```

La etiqueta debe ser el tail original ya utilizado por objetos, no una vía de retorno que omita los latches. No debe cambiar `board_overlay_install`: la publicación pública del mismo callback sigue revocando confianza.

Hooks de observación, no-op por defecto:

| Hook | Contrato |
|---|---|
| `ER_NATIVE_GEOMETRY_GROUP(id)` | PC guest de la cabeza de un grupo realmente retirado; no se emite al declinar. |
| `ER_NATIVE_GEOMETRY_DATA(kind,address,value)` | 1 read byte; 2 read word; 257 write byte; 258 write word. Longs son dos words en orden. Sin fetch ni sondeos de admisión. |

`FROZEN_V1.json` enumera las 84 cabezas explícitas y el hash del candidato. El script acepta fuentes restauradas en otra ubicación mediante argumentos; requiere compilador C y los inputs originales completos que registran los manifiestos:

```sh
python3 -B run_oracle.py --label fresh --mode boundaries \
  --source /ruta/fuente_R07 --control-source /ruta/control_compacto
```

La configuración por defecto usa las rutas de esta sesión. El inventario portable contiene rutas relativas para los artefactos textuales y hashes de los binarios excluidos; no incorpora ROM, ejecutables ni discos.

El margen ligado ordinario R07 es 7.744 bytes antes de `engine_work`. El cuerpo compartido se eligió para limitar texto/rodata; su tamaño SH2 y su admisión de memoria deben comprobarse en el build real. Los contadores host no sustituyen esa comprobación ni la medida nativa incremental frente a R07 y global frente a `808d2ea`.
