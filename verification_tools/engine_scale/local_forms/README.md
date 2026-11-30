# Prueba portable de las seis formas locales aceptadas

```sh
python3 prove_local_forms.py --source /ruta/al/R06_original --output /ruta/nueva/salida
```

Requisitos: Python 3 y `cc` de host; `--cc` permite seleccionar otro ejecutable compatible. La salida debe ser nueva. Se fijan 40 inputs de R06 `9d0293255f759e2ef538429827c405714d16f093`. No se necesitan ROM, checkpoints, un workspace de recuperación ni herramientas Saturn.

Copiar juntos `prove_local_forms.py`, `generate_local.py`, `local_forms.py`, `direct_fixture.c`, `original_inputs_sha256.json` y `expected_results.json`. Los dos archivos del generador son copias idénticas de los ya aceptados. Esta entrada sólo solicita `inline` y `physical`; exige los hashes seleccionados y no ofrece opciones para generar otras disposiciones.

## Qué se vuelve a ejecutar

- **113.952 casos directos:** `direct_fixture.c` es una copia byte por byte del fixture `green_inline` aprobado, SHA256 `d44663332120c526d10d96b654ec530d7eff7d548e2ec0710d34f9a8ac1c3dbe`. Compara el primitive completo derivado con el primitive R06 original; incluye CPU completa y latches raw, Board y accesos de operandos raw ordenados. Se conservan sus seis contadores de rutas.
- **190.408 casos del oráculo original:** lee `tests/cpu/fast_cpu_differential.c` directamente del árbol R06 fijado y sólo adapta los includes hacia el Board y fast derivados. Se conserva `m68k_step`, el cuerpo del fixture, sus casos y la opción `--full`.

No se añaden casos. La adaptación de traza raw de la prueba directa es exactamente la de su runner aprobado. El primitive original se extrae y renombra con inversa exacta. `expected_results.json` conserva los resultados completos anteriores y sus hashes de recibo; se exige igualdad de todos sus recuentos, además de aceptación y cero diferencias.

## Fuente que prueba

| Archivo | SHA256 |
|---|---|
| `er_local_fast.inc` | `475359572b3803d99eb4a5b032d48aa3c1d09dd414fecc6d6ed392bac7ef2c2b` |
| `er_local_forms.inc` | `9de87e8716123b96435d1d5fce4d4b1a2721d5ea50b1eff9530f16daa7e06eb0` |

La salida contiene fuentes derivadas, comandos, logs, binarios host y `verification.json`. Esos binarios son artefactos locales de ejecución y no forman parte del paquete que se publica. El directorio `evidence`, si se distribuye, contiene exclusivamente recibos, logs y un inventario textual de la única ejecución reubicada; los hashes de los ejecutables se conservan sin distribuirlos.

Esta prueba acredita las seis formas en el primitive común. La integración final, el membership exacto, los replays completos y el rendimiento nativo tienen sus evidencias separadas. No afirma una campaña continua ni FPS Saturn.
