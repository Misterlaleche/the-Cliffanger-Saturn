# Revisión independiente del perfil R08

## Dictamen

**Sin defecto bloqueante en la identidad, comparación de estados, contabilidad ni reproducción portable revisadas.** Las cuatro variantes fijan composiciones distintas y conservan las expectativas del oráculo compacto 808d. La calibración reproduce los contadores R07 anteriores. Una construcción nueva de geometría sola desde el repositorio ha producido el mismo binario host que la construcción archivada, y su ejecución F7 coincide en los 640 estados y en los tres archivos de contadores.

Se han auditado 147 entradas de texto del paquete y 56 binarios/estados originales registrados por su índice; estos últimos se verificaron en sus ubicaciones originales, no se presupone que estén dentro del repositorio git. Los recibos nuevos están en `archived_receipt.json` y `portable_cli_receipt.json`. No se ha modificado ningún manifest congelado, fuente productiva ni informe histórico. No se ha ejecutado un emulador Saturn ni repetido las matrices de los helpers.

## Fuentes y oráculo

Las copias de `verification_tools/native_geometry/post_profile/variant_sources/` coinciden con cada manifest y con los hashes anteriores a instrumentación que conserva su recibo de build:

| Variante | Gate | Objetos | Geometría |
|---|---|---|---|
| Calibración R07 | R07 `28eb8d8972d2…` | R07 `79b6f2e3c352…` | Ausente |
| Geometría sola | Geometría `69425d32fb5b…` | R07 `79b6f2e3c352…` | V1 `24924bfc390a…` |
| Objetos especiales | R07 `28eb8d8972d2…` | Especial `9423c3ac3e10…` | Ausente |
| Combinación | Geometría `69425d32fb5b…` | Especial `9423c3ac3e10…` | V1 `24924bfc390a…` |

Los hashes completos de la selección prevista son:

- Gate: `69425d32fb5bf48a7e4b716eac365b5f2104abf354dbb98d774415146a03f3e1`.
- Objetos R07: `79b6f2e3c352906a31982d231413d5c5574b825a4dcd7f2a2d1e9d230889a852`.
- Geometría V1: `24924bfc390a50deb86096340d386028573e8e389af2c1b94110ff88489b406e`.

Los cuatro manifests fijan `pins.json` con SHA-256 `ef2f4be0d8ef6d15adfc6db5b81e828e0ac2c57ae887f3b76f34409da9ed8c2d` y checkpoint `808d2ea8141cf960d965a2dd16e493b5a01f7258`. El control existente se verificó contra su recibo: SHA-256 `4f425560ccc6f97b98972c27e136d7dd8829d87a68fd4917b4e3faebafb375df`, publicación privada activa y CPU habilitada.

Cada variante conserva tres validaciones de 640 estados: 40 de calentamiento y 600 medidos en F5, F6 y F7, **1.920 estados por variante**. Se cotejaron los hashes de stream completo, stream medido, estado final y ERB final de ambos ejecutables con los pins originales, además del esquema de 56.744 bytes, códigos de salida, ventanas y cero diferencias. Los 1.800 estados medidos sirven para los contadores; los 120 de calentamiento también forman parte del cotejo de estado.

La calibración R07 reproduce todos los campos históricos de trabajo y las tres tablas de objetos byte por byte. Los números geométricos de esa calibración se obtuvieron sobre R07 y no se presentaron como una extrapolación del perfil 808d. El recibo nuevo verifica asimismo que los deltas de la composición y los hashes enlazados por los informes comparativos corresponden a las validaciones archivadas.

## Interpretación correcta de los contadores

La selección de geometría sola permite estas comparaciones directas, por ventana de 600 estados medidos:

| Contador | F6 R07 | F6 geometría | F7 R07 | F7 geometría |
|---|---:|---:|---:|---:|
| Entradas al despacho exterior | 205.153 | 205.153 | 280.446 | 280.446 |
| Entradas a `er09_run` | 50.935 | 50.935 | 80.074 | 80.074 |
| Entradas al decoder genérico | 560.802 | 486.921 | 499.477 | 416.480 |
| Fetches de opcode genéricos | 560.802 | 486.921 | 504.277 | 421.280 |
| Fetches de extensión genéricos | 421.642 | 379.917 | 357.518 | 309.782 |
| Llamadas a `er10_resolve` | 288.305 | 254.197 | 275.644 | 237.063 |
| Entradas genéricas en geometría | 81.854 | 7.973 | 92.298 | 9.301 |
| Grupos geométricos retirados | 0 | 12.452 | 0 | 13.819 |

**La reducción demostrada se encuentra dentro del lote residente.** F7 evita 82.997 entradas al decoder, 47.736 fetches de extensión y 38.581 llamadas al resolvedor de EA. El número de entradas al despacho exterior y a `er09_run` no baja. Por tanto, estos datos no respaldan afirmar que se hayan eliminado 82.997 llamadas al dispatcher exterior.

`generic_instruction_calls` registra entradas, incluidas las que declinan. Los retornos se contabilizan aparte; en la selección geométrica, la reducción observada coincide con la de `return_1`, mientras que los otros retornos se conservan. No es correcto identificar universalmente ese contador con instrucciones guest retiradas. Tampoco debe inferirse el número de fetches a partir de él: F7 ya conserva 4.800 fetches de opcode más que entradas al decoder, por los caminos de ejecución instrumentados. Los fetches se cuentan donde se invoca la macro y se clasifican comparando dirección con PC; los accesos ROM de un helper como datos quedan fuera de esas cifras.

EA mide llamadas al resolvedor `er10_resolve` y su resultado; no mide ciclos SH-2, todo cálculo de dirección posible ni accesos de memoria. En F7 disminuyen 38.581 resoluciones exitosas y permanecen 43.367 declinadas; en F6 disminuyen 34.108 exitosas y permanecen 14.498 declinadas.

Los nombres heredados `native_kernel_*`, `native_object_groups` y `native_data_*` siguen correspondiendo sólo a objetos. Geometría tiene sus contadores separados. En F7 se observan 10.901 intentos de helper geométrico, 9.301 rechazos, 1.600 aceptaciones y 13.819 grupos. Un intento se registra antes del guard; una aceptación puede retirar varios grupos. Las tablas distinguen cabezas implementadas de otras entradas, pero no distinguen todas las causas de rechazo ni cuánto cuesta cada guard. No permiten atribuir el mismo coste a todos los intentos.

Los 27.598 eventos de lectura y 8.999 de escritura geométricos F7 registran los datos procesados por el nuevo helper. Que esos contadores fueran cero en R07 significa que el trabajo estaba en otra ruta; no demuestra que el candidato haya añadido tráfico guest ni permite calcular una reducción de tráfico total. Una operación long son dos eventos word en orden alto→bajo; los sondeos puros de admisión y los fetches están excluidos. El FNV1a64 geométrico preservado comprueba diagnósticamente el orden de `kind,address,value`; no sustituye la comparación de estado ni constituye una prueba criptográfica de todos los accesos del juego.

En estas ventanas, la combinación conserva la tabla geométrica y su checksum de datos de geometría sola, y la tabla de objetos de la variante especial. Las diferencias de los contadores enteros resultan aditivas. Esto es una observación sobre cantidades de trabajo; **no acredita aditividad de tiempos, ciclos, efectos de caché o coste de guard en SH-2**.

En F5 todos los contadores comparados son idénticos entre las cuatro variantes, y no hay intentos ni grupos geométricos. La pequeña diferencia de tiempo F5 comunicada por el coordinador no puede atribuirse con este perfil a instrucciones ejecutadas por el helper de geometría. Las medidas Saturn F5/F7 y la medida F6 pertenecen a sus propios recibos; el perfil no las reemplaza.

## Comprobación portable desde el repositorio

Se ejecutaron las CLI archivadas sin editarlas, con cwd en el repositorio y argumentos relativos para tools, manifest, snapshot de variante y recibo de control. `--variant-source-root` resolvió los deltas por sus keys conservando todos sus hashes. No hizo falta corregir rutas ni modificar manifests.

La construcción generó `acd5969794af1106750994643ce8a4c635728d499be35dde620ad655e240b720`, **idéntico al binario host de geometría sola archivado**. El replay nuevo se limitó a F7: 640 estados idénticos al oráculo y todos los hashes de estado fijados correctos. `profile.post_counts.json`, `profile.native_pcs.tsv` y `profile.geometry_pcs.tsv` coinciden byte por byte con los originales. Los 160 archivos observados por el wrapper permanecieron intactos.

Los comandos exactos, cwd, logs y hashes están en `portable_cli_receipt.json`. Los puntos de entrada de la revisión son:

```sh
python3 -B /dev/shm/cliffanger_r08_8193/profile_review/audit_archived_profile.py
python3 -B /dev/shm/cliffanger_r08_8193/profile_review/run_portable_cli.py
```

El segundo comando exige que sus directorios de salida no existan; el recibo entregado corresponde a la ejecución ya terminada. Su finalidad es reproducibilidad de la CLI y de los contadores, sin medir velocidad host como sustituto de Saturn. Las rutas históricas que aparecen en los informes se conservan como procedencia; `DELIVERY_INDEX.json` proporciona su correspondencia con el paquete del repositorio.
