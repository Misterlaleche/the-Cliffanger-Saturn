# R08 candidato: camino especial de objetos desde 0x60640

## Estado de esta entrega

Candidato congelado `er_native_objects.inc`, SHA256
`9423c3ac3e1090091da6002c9ae40b621c9f5ba102fca4d6257fac548e6e4b58`.
Amplía R07 V3 `actor_words`, SHA256
`79b6f2e3c352906a31982d231413d5c5574b825a4dcd7f2a2d1e9d230889a852`.
No modifica la puerta exterior, la publicación privada, el decodificador ni
las políticas de caché/inlining/overlays. Esta subtask no ejecutó emuladores y
no escribió en el source activo ni en el repositorio. La medición, el tamaño
SH-2 y la decisión de integración corresponden al proceso del padre.

## Alcance y oportunidad observada

El perfil final R07 registró 15.167 intentos fallidos del helper en 35 PCs de
`0x60640..0x60722` durante F7; no hay filas de este tramo en las ventanas F5/F6.
Se observan 600 entradas a `60640`, 520 retornos cortos por `60700` y 80 rutas
que alcanzan la preparación de dispositivos. Los 317 intentos en
`60712/60716/6071e` conservan el camino original. Los restantes 14.850 son un
límite de oportunidad por conteos: el presupuesto y las entradas interiores
pueden mantener parte de ese trabajo genérico. No son una previsión de tiempo
SH-2, de cadencia ni del número final de intentos eliminados.

`scope_reproduced.json` fija por hash los tres perfiles y el selector legacy;
`inspect_scope.py` reproduce la extracción. Los 15 buckets de 16 bytes desde
`60640` hasta `60720` son **cero**. `110` y el retorno de prueba `c4ee` son
entradas legacy exactas; `6121c` y `6058a` tienen bucket cero.

El cuerpo principal abarca `60640..606f8`; su subrutina local abarca
`606fa..60722`. Se representan los 54 inicios de instrucción ordinaria de
ambos cuerpos, con 27 cabezas admitidas y fallback en los otros interiores.
El kernel pasa de 78 a 105 cabezas. No se amplían los otros cinco movimientos
que R07 todavía deja originales ni el dispatcher auxiliar desde `60724`.

Los cuatro accesos de dispositivo `60668`, `60712`, `60716`, `6071e` permanecen
originales. En particular, `6071e` ya ejecuta `er12_deco_write_word` y devuelve
`PREFIX_REJECT`: se conserva ese corte original. Los seis JSR se retiran con
su pila y continuación exactas, pero los cuerpos externos `6121c` y `110`
no se traducen aquí. `6121c` puede continuar por el decodificador dentro del
mismo lote; `110` conserva la prioridad legacy.

### Recorridos y grupos

| Cabeza(s) | Trabajo / salida | Presupuesto mínimo | Cargo de ciclos guest |
|---|---|---:|---:|
| `60640` | Tabla de sprite, actor+c, byte24, prueba bit7 → `6065c/60678` | 81 | 88/90 |
| `6065c`, `6069c` | JSR relativo → `6121c/606fa` | 1 | 18 |
| `60672`, `60696`, `606c0`, `606f2` | JSR absoluto → `110` | 1 | 20 |
| `60660` | NOP y prueba bit6 de D1 → `60668/60678` | 15 | 22/24 |
| `6066e`, `60692`, `606ee` | D5.w = `63/24/25`, continúa al JSR | 1 | 8 |
| `60678` | Byte10, comparación de D0, selección del byte10 | 29 | 30/44 |
| `60682` | Entrada interior válida al byte10 = `20` | 1 | 16 |
| `60688` | Actor+2c y máscara `1f` → `6069c/60692` | 21 | 30/28 |
| `606a0` | NOP y global fd9 → `606a8/606c6` | 17 | 24/26 |
| `606a8` | Actor+38 → `606c6/606ae` | 13 | 22/20 |
| `606ae` | Animación `73448`, actor+2c, global fd9, D5 = 6 | 49 | 52 |
| `606c6` | Global fd8 → `606ce/606cc` | 13 | 22/20 |
| `606ce` | Animación `73580`, después prueba bit7 del global fd8 | 41 | 48/50 |
| `606de` | Animación `7345a` | 1 | 24 |
| `606e6` | Actor+2c, global fd8 y D5.w=25 | 25 | 32 |
| `606fa` | BTST byte actor+3f con D7&7 → `60702/60700` | 13 | 22/20 |
| `60702` | Global21, máscara `1c` y tabla ROM → `60712` | 29 | 46 |
| `606cc`, `606f8`, `60700`, `60722` | RTS con continuación dinámica | 1 | 16 |

Los mínimos protegen el último inicio de instrucción de cada grupo: puede
terminar con deuda negativa, pero ninguna instrucción empieza con presupuesto
agotado. Son conservadores en alguna rama corta. `original_instruction_costs.csv`
se obtuvo del decodificador original antes de escribir el candidato; la matriz
diferencial contrasta los cargos agregados y cada estado final sin tomar sus
expectativas del kernel.

## Contrato semántico

Se conserva la admisión V3: A5 canónico/par dentro de un span RAM de 64 bytes;
A6 exactamente `194000`; sin faults activos, acceso a espacio de programa ni
reentrada de memoria. La confianza y los pendientes de CPU pertenecen al
caller original. La tabla inicial requiere índice par antes de todo efecto;
pila y retorno se comprueban antes del JSR/RTS. Un rechazo sin progreso no
cambia CPU, Board, hooks ni accesos observados.

No hay `restrict` ni anticipación de datos. Actor, pila y los globals
`194fd8/194fd9` pueden solaparse. El long de animación se escribe antes de leer
el global que podría haber cambiado por alias. Los longs y JSR/RTS mantienen
el orden high-word/low-word. Los guards pueden inspeccionar RAM canónica sin
efectos para decidir admisión; el acceso real conserva su lugar original.

`ER_NATIVE_OBJECT_GROUP(id)` sólo se ejecuta tras la admisión de un grupo.
`ER_NATIVE_OBJECT_DATA` permite contrastar dirección guest cruda, ancho,
lectura/escritura, valor y orden. Los raw fault latches no se sincronizan en el
helper: el tail original de `er09_run` conserva cada corte y su efecto.

## Evidencia ejecutada

Todas estas pruebas usan el mismo candidato congelado y el mismo `oracle.c`
SHA256 `35ec9b85b449765985fe9c7813f5bfe4f26ec1054813505436b7293521d17671`.
Los casos de las matrices se solapan; no se suman como estados únicos.

| Salida | Resultado |
|---|---|
| `red_r07_scope` | R07 intacto compila y falla exactamente por cobertura ausente en 60640 |
| `green_smoke_v1` | 28 casos obligatorios, 27 grupos, 179 pasos originales |
| `green_directed_v1` | 189.360 casos; 40.812 hits, 148.548 declines; 171.299 pasos originales |
| `green_full_v1` | 1.841.180 casos; 727.580 hits; 2.045.779 pasos originales; 32 CCR |
| `green_boundaries_v1` | 1.484.828 casos; 644.636 hits; 2.373.827 pasos; presupuestos 1..200 |
| `green_run_v1` | 239.424 lotes completos; 147.824 con grupos nuevos; estado raw/orden exactos |
| `negative_flags_v1` | Detecta X invertido en 60640 |
| `negative_debt_v1` | Detecta cargo inicial aumentado un ciclo |
| `negative_order_v1` | Detecta escritura low-word antes de high-word aunque el estado final coincide |
| `negative_fault_v1` | Detecta sync prematuro de fault latches en 6065c→6121c |
| `negative_admission_v1` | Detecta retiro cuyo último inicio ya tiene presupuesto cero |
| `red_stub` | Stub literal returns0 debe fallar la misma cobertura; recibo independiente |

La matriz dirigida incluye cada byte del intervalo, índices pares/impares,
33 escenarios de alias/guards, pila con retorno impar o alias de 24 bits,
retornos locales y externos, RAM de ambos extremos y globals que se solapan
con campos del actor. La matriz de lotes compara una copia literal del
`er09_run` R07 con `er09_run` del control compacto, con el mismo decodificador.
Comprueba revocación pública con el mismo puntero, uninstall, IRQ no enmascarada,
trace/NMI pendientes, bit trace de SR, stopped y wait_bus. Compara CPU entera,
Board, bancos/dispositivos, dirty/paleta, frame/rows y accesos, sin normalizar
los fault latches. No usa pasos individuales con sincronización artificial.

Los primeros directorios `red_r07` y `red_r07_fixed` conservan errores de
preparación del harness (include/ABI host); **no acreditan RED semántico**.
`red_r07_scope` es el RED válido previo a la implementación. `red_stub` añade
la comprobación literal del stub después de cerrar la misma versión del oracle.

## Reproducción portable

Requisitos: Python 3, compilador C con GNU99 y un árbol reconstruido de R07 con
`project/logic` y el ROM World-v3. El control es el árbol compacto `808d2ea`,
que contiene `phase567/cpu/er_local_fast.inc`; R06 original no contiene ese
archivo y no puede usarse como este control focalizado. R06 sigue siendo el
oráculo de los replays completos del proyecto.

Pines del runner:

- ROM de 1 MiB: `899cda0a02f78a2adca384162d868a86c0523e904f99f68b64bcdab308538ffe`.
- Cuerpo `er09_instruction`: `72c2c28092728e049f242e4afbcdf1065b048fa723cbb7eeaf9d1f42cf3b4ca1`.
- Archivo gate R07: `28eb8d8972d288370e2e34a9a394a1696c2919dfeb618a58442f33cb68139ba4`.

Desde esta carpeta, ajustar sólo las dos rutas de árboles y la ruta de salida:

```sh
python3 run_oracle.py --source /path/to/r07 --control-source /path/to/compact-control --gate-source ./r07_gate_tree --out /path/to/new-output --mode full
python3 run_oracle.py --source /path/to/r07 --control-source /path/to/compact-control --gate-source ./r07_gate_tree --out /path/to/new-boundaries --mode boundaries
python3 run_oracle.py --source /path/to/r07 --control-source /path/to/compact-control --gate-source ./r07_gate_tree --out /path/to/new-directed --mode directed
python3 run_oracle.py --source /path/to/r07 --control-source /path/to/compact-control --gate-source ./r07_gate_tree --out /path/to/new-run --mode run
python3 run_oracle.py --source /path/to/r07 --control-source /path/to/compact-control --gate-source ./r07_gate_tree --candidate ./stub.inc --out /path/to/new-red --mode smoke
python3 run_oracle.py --source /path/to/r07 --control-source /path/to/compact-control --gate-source ./r07_gate_tree --out /path/to/new-negative --mode smoke --mutant order
```

`--mutant flags|debt|order|fault` espera exit 1 en modo smoke;
`--mutant admission` espera exit 1 en modo full. El RED también espera exit 1.
Los demás modos del candidato congelado esperan exit 0. `run_existing.py`
permite ejecutar otro modo sin recompilar, usando un directorio recién
construido e inputs todavía presentes e inalterados.

`make_special.py` reconstruye el header desde `r07_kernel.inc`, comprobando
el pin. `prepare_harness.py --out /path/to/oracle.c` reconstruye exactamente
el oracle desde `r07_oracle.c`; no consume el candidato para crear expectativas.
`inspect_scope.py` recibe `--source`, `--profiles` (directorio con f5/f6/f7) y
`--out`. `verify_results.py` verifica los recibos y sus copias de inputs locales.

El runner copia/adapta únicamente dos aspectos de prueba: separa opcode fetch
de eventos de datos, y renombra la copia literal del run a
`special_candidate_run`. La definición del contexto privado es la original.
El define host se usa sólo al leer su ABI para omitir assertions de pointers
SH-2 de 32 bits; el callback dummy de confianza no ejecuta código guest.

## Inventario y límites

`ARTIFACTS_SHA256.json` inventaría archivos pequeños entregables y sus hashes.
Se conservan fuentes de mutantes/stub, manifests de dependencias, stdout,
stderr y comandos de compilación/ejecución. Los binarios host `*/oracle` están
fuera del inventario entregable y son reconstruibles; no se copian el ROM,
el core voluminoso ni el árbol completo del producto. Los manifests fijan sus
hashes/rutas históricas; un cambio de ubicación requiere reconstruir con el CLI.

El snapshot `r07_gate_tree` contiene sólo gate/context de R07 para que la
integración posterior del candidato en el source activo no cambie la referencia.
Los recibos históricos siguen usando sus rutas originales. Las matrices GREEN
terminaron antes de la integración del padre y registran source_unchanged=true;
los mutantes siguientes usan el snapshot del padre y el control compacto.
No se reescriben recibos para atribuirles una fuente distinta.

Esta evidencia focalizada no sustituye el comparador de 1.920 estados, las
ventanas nativas ni la admisión de memoria. No demuestra mejora de rendimiento,
ni cobertura de los cuerpos externos/MMIO, ni toda la región de objetos.
