# Pruebas portables de actor y scroll

Este paquete reproduce las pruebas aceptadas sobre los helpers del candidato seleccionado. No contiene ejecutables, objetos, ROM, SDK ni modelos nuevos. Se suministran las mismas fuentes de prueba y ejecutores que reciben explícitamente las raíces del baseline R06 y del candidato completo.

## Ejecución

Requisitos: Python 3 con biblioteca estándar, `cc`, `objcopy` y los árboles de fuentes suministrados. El baseline debe contener el `PROGRAM.BIN` World-v3 original. El directorio de salida debe ser nuevo y externo al paquete.

```sh
python3 /ruta/al/paquete/run_all.py \
  --baseline /ruta/al/R06-completo \
  --candidate /ruta/al/candidato-completo \
  --output /ruta/a/resultados-nuevos
```

También se pueden ejecutar por separado `actor/run.py` y `scroll/run_scroll.py`, con los mismos tres argumentos. Los recibos guardan comandos, cwd, hashes, salidas y códigos de retorno. Los binarios y objetos se crean exclusivamente bajo `--output`.

Las reproducciones incluidas se invocaron desde `/tmp`. Además, cada binario se ejecutó desde una raíz aislada bajo su directorio de salida, distinta del baseline y del candidato. Un enlace al ROM original permite mantener intactos los `fopen` relativos de los fixtures. Ninguna ruta fija del workspace se usa para encontrar las fuentes.

## Actor: dos suites existentes

El ejecutor genera el mismo shim de prueba aceptado: renombra la entrada del overlay R06, incluye el `er_scale_actor.inc` actual del candidato y, tras un prefijo admitido con ciclos restantes, continúa en el overlay original. El intérprete, Board y soporte diferencial provienen del baseline. El wrapper cuenta admisiones y grupos únicamente para demostrar que se ejecutó el helper.

| Suite | Resultado de la reproducción |
|---|---:|
| Adversarial independiente | 45.693 casos; 225 guardas; 447.733 pasos originales; cero fallos |
| Diferencial de grupos | 66.824 casos; 66.295 admisiones; 529 declinaciones; 25 guardas |
| Cobertura diferencial | 77 inicios originales; 1.373.299 pasos originales; 2.871 retornos completos |
| Cobertura del helper | 9.192 admisiones compactas; los nueve grupos tienen cobertura positiva |

El primer fixture se conserva byte por byte. En `actor_groups_differential.c` se eliminaron únicamente los prefijos absolutos de sus dos includes: `differential.c` y `actor_full_original_pcs.inc`. No cambian instrucciones, datos, matrices, presupuestos, expectativas ni comparaciones. `actor/provenance.json` registra los hashes antes y después.

Las suites conservan comparaciones de CPU serializada, latches auxiliares, Board/dispositivos/estado sucio/raster y orden/valores del bus. Los límites de presupuesto se obtienen del intérprete original. Estos tests ejercitan el componente mediante el shim; la autorización pública/privada de entrada y los replays completos pertenecen a sus pruebas separadas.

## Scroll: puente independiente de páginas

`scroll/page_reentry.c` conserva exactamente el fixture independiente aceptado. Llama al helper actual `er567_scroll_bulk.c`, conserva el estado para la siguiente llamada y compara con `m68k_step` original. La caché de tres slots alterna páginas, invalida y envenena el slot expulsado; no se añade otro modelo.

| Cobertura | Resultado |
|---|---:|
| Casos | 292 |
| Admisiones | 248 |
| Lotes limitados a un grupo | 48 |
| Admisiones inversas con página caliente | 36 |
| Reentradas admitidas tras expulsión | 104 |
| Pasos del intérprete original | 5.544 |
| Diferencias | 0 |

Compara CPU, Board, estado auxiliar y trazas del bus. Conserva las normalizaciones originales del puntero de observación y del buffer de salto temporal. Las declinaciones deben mantener estado y accesos. El README de `scroll` detalla la matriz original y sus pins.

## Matrices ROM/RAM opcionales, también reproducidas

Añadir `--with-matrices` a `run_all.py`, o ejecutar `scroll/run_matrices.py` con los mismos tres argumentos. Se reutilizan cuatro fuentes existentes, byteidénticas; el pequeño wrapper R06 obtiene su include original directamente del baseline y lo copia únicamente bajo la salida.

| Configuración | Cobertura existente reproducida |
|---|---|
| ROM con callbacks ordenados | 3.135 comprobaciones bulk + 2 casos de caché; 800 lotes, 2.826 grupos |
| ROM con acceso directo a páginas | 3.135 comprobaciones bulk + 2 casos de caché; 800 lotes, 2.826 grupos |
| RAM y aliases | 29.726 comprobaciones: 22 admisiones, 6.460 aliases y 23.244 límites; además 39 guardas y 4 pares de fase positivos |

Las matrices comparan con el kernel R06 previo y el intérprete original. La configuración RAM registró 12.056 lotes y 85.998 grupos. Las tres ejecuciones terminaron con código cero y con sus inputs intactos. Su recibo es `scroll/matrix_execution_receipt.json`; no se añadió ninguna expectativa, modelo o caso.

## Identidades y límites

- Baseline: `9d0293255f759e2ef538429827c405714d16f093`.
- Actor seleccionado: `a0e50def81bc185cc0a3eaffcbe1370019e99efb5533c5d1bad68e3ac717e1f8`.
- ROM-scroll seleccionado: `9dc302bba48e1c4d2d29eaffe10df9bc2a6abe9d251374e6555cb4bc27902820`.
- `PROGRAM.BIN`: `899cda0a02f78a2adca384162d868a86c0523e904f99f68b64bcdab308538ffe`.

`actor/execution_receipt.json` y `scroll/execution_receipt.json` contienen las ejecuciones realizadas. Todos sus inputs permanecieron intactos. Los conteos de estas suites son coberturas de componentes y no se suman a las 193 pruebas originales como si fueran módulos adicionales de esa batería. Este paquete no mide rendimiento nativo ni reemplaza la validación integrada en Saturn/Mednafen.
