# Prueba portable de vida útil de páginas ROM

`page_reentry.c` es una copia byte por byte del fixture independiente aceptado. El ejecutor cambia únicamente la selección de rutas y la ubicación de las salidas; no modifica casos, expectativas, oráculo ni modelo de caché.

```sh
python3 /ruta/al/paquete/scroll/run_scroll.py \
  --baseline /ruta/al/R06-completo \
  --candidate /ruta/al/candidato-completo \
  --output /ruta/a/resultado-nuevo
```

Se necesita Python estándar, `cc` y el `PROGRAM.BIN` original incluido en el árbol R06 suministrado. No se usa un SDK SH2 ni un emulador. El directorio de salida debe ser nuevo y externo a este paquete: contendrá el ejecutable, logs y recibo. El paquete publicable sólo contiene fuente, ejecutor, pins, documentación y recibo.

## Qué se compara

El fixture llama directamente al helper seleccionado `phase567/cpu/er567_scroll_bulk.c` y compara cada admisión contra el intérprete original `m68k_step`. Conserva el estado real del candidato para la llamada siguiente, expulsa la página anterior, envenena su slot y carga la continuación en otro slot.

Compara CPU, Board y el estado auxiliar capturado por el fixture original, además de la secuencia y los valores de accesos al bus. La comparación de CPU normaliza exclusivamente el puntero de observación `fc_cb` y el buffer temporal `fault_trap`, exactamente como en el fixture original. Las declinaciones deben conservar estado, accesos y número de callbacks.

La caché de prueba tiene tres slots y un mapa de 512 páginas. El modo `ER567_TEST_ROM_PAGES` ejercita la lectura directa de páginas del helper. Una página fría debe producir un callback ROM; una página ya residente debe producir cero. El fixture comprueba reentradas con la dirección del slot anterior invalidada y envenenada.

## Cobertura exacta existente

La matriz original combina ambas direcciones, estados caliente/frío, páginas `0`, `0x90000`, `0xff800`, offsets `0`, `2`, `4`, `2040`, `2042`, `2044` y presupuestos `124`, `752`. Son 144 primeras llamadas y 144 continuaciones después de expulsión. Añade cuatro declinaciones por un long que cruza el límite de página.

| Resultado | Cantidad |
|---|---:|
| Casos | 292 |
| Admisiones | 248 |
| Lotes limitados a un grupo | 48 |
| Admisiones inversas con página caliente | 36 |
| Reentradas admitidas después de expulsión | 104 |
| Pasos del intérprete original | 5.544 |
| Diferencias | 0 |

Este puente no agrega modelos ni casos y no acredita tiempos nativos. Las matrices existentes se ofrecen como una ejecución opcional y separada, descrita al final.

## Identidad y reproducción realizada

`pins.json` fija 37 archivos de baseline, incluido el ROM, y el helper seleccionado. El ejecutor comprueba sus hashes antes y después de la ejecución. También exige que el reporte final coincida exactamente con los conteos aceptados.

- R06: `9d0293255f759e2ef538429827c405714d16f093`.
- Fixture: `4e1eb5833c1ba3e19d285b7595832c0cacf89451cc12ce5da450c15588039602`.
- Helper: `9dc302bba48e1c4d2d29eaffe10df9bc2a6abe9d251374e6555cb4bc27902820`.
- ROM: `899cda0a02f78a2adca384162d868a86c0523e904f99f68b64bcdab308538ffe`.

La reproducción de `execution_receipt.json` se lanzó con cwd `/tmp`. El compilador y el ejecutable usaron un directorio aislado bajo la salida, distinto del baseline y del candidato. Allí sólo se creó un enlace al ROM verificado para conservar el `fopen` relativo del fixture intacto. Compilación y ejecución terminaron con código cero; todos los inputs permanecieron intactos.

## Matrices opcionales existentes

```sh
python3 /ruta/al/paquete/scroll/run_matrices.py \
  --baseline /ruta/al/R06-completo \
  --candidate /ruta/al/candidato-completo \
  --output /ruta/a/matrices-nuevas
```

Este ejecutor necesita también `objcopy` para renombrar el entry del objeto original phase34, siguiendo la receta aceptada. Compila tres configuraciones de cuatro fuentes copiadas sin cambios: `scroll_rom_bulk_differential.c`, `scroll_ram_compat_differential.c`, `scroll_bulk_gateway.c` y `scroll_bulk_r06.c`.

No se incluye otra copia de un modelo de CPU o kernel original. El ejecutor obtiene `phase567/cpu/er567_scroll.inc` directamente del baseline verificado y crea una copia byteidéntica bajo la salida, `fixtures/er567_scroll_r06.inc`. Los otros oráculos se compilan directamente del mismo baseline. El helper probado procede del candidato.

| Configuración | Cobertura existente |
|---|---|
| ROM con callbacks host | 3.135 comprobaciones bulk: 3.120 de matriz y 15 de admisión; además, 2 casos de caché. |
| ROM con `ER567_TEST_ROM_PAGES` | Las mismas 3.135 comprobaciones y 2 casos de caché, usando acceso directo a páginas. |
| Compatibilidad RAM | 29.726 comprobaciones bulk: 22 de admisión, 6.460 aliases y 23.244 límites; además, 39 guards y 4 pares de fase positivos. |

Las dos configuraciones ROM conservan 800 lotes y 2.826 grupos observados; registran respectivamente 10.213 y 9.196 instalaciones de página. RAM conserva 12.056 lotes y 85.998 grupos. Estos conteos sirven como expectativas de cobertura, no como mediciones de rendimiento.

`matrix_pins.json` fija las cuatro fuentes completas, el helper y los inputs originales. La reproducción queda en `matrix_execution_receipt.json`, con comandos, resultados por configuración, hashes y cwd externo. El ejecutor no altera el fixture de 292 casos ni sus expectativas.
