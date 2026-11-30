# Evidencia de revisión independiente de objetos nativos

El punto de entrada vigente es **[FINAL_SELECTED.md](FINAL_SELECTED.md)**: kernel V3 `actor_words` y gate por rango V1, sin selector exterior. Los informes V4 y V5 son históricos de variantes revisadas y descartadas. No se ha reescrito ninguno de los informes anteriores para convertir sus pruebas en evidencia de otra variante.

## Verificación portable sin ROM ni binarios

Desde este directorio, en cualquier ruta:

```sh
python3 verify_review_package.py
python3 check_selected.py
```

El primer comando contrasta hashes, tamaños y el inventario de archivos de texto contra `PACKAGE_SHA256.json`. El segundo comprueba las dos SHA seleccionadas, ausencia del selector, identidad de la publicación privada, recuperación exacta del control al retirar el hook, fronteras legacy y composición del recibo de build F7.

Para comprobar artefactos externos reales:

```sh
python3 check_selected.py --source /ruta/al/source/completo --elf /ruta/al/game.elf
```

Ambos parámetros son opcionales. Sin `--elf`, el comprobador valida la identidad registrada del ELF en los recibos y no afirma haber leído un binario ausente. Sin `--output`, sólo verifica y escribe el resultado en stdout.

## Índice

| Ruta | Contenido |
|---|---|
| `FINAL_SELECTED.md`, `selected_receipt.json` | Dictamen y comprobación de la composición final restaurada. |
| `selected/` | Fuentes seleccionadas, control textual, recibo de build F7, recibos previos V3 y de la selección F7. |
| `REVIEW_V1_V2.md`, `extra_input_summary.json`, `bounds_v2*` | Revisión y entradas independientes V2; se conserva su atribución histórica. |
| `REVIEW_V3.md`, `v3_*receipt.json` | Cambio a `actor_words`, inversión exacta de la representación y spans. |
| `REVIEW_FINAL_V4.md`, `v4*` | Selector bitmap exterior histórico. |
| `REVIEW_FINAL_V5.md`, `v5*` | Selector de máscaras histórico. |
| `sh2_v1` a `sh2_v5` | Ensamblados y recibos de inspección de los builds correspondientes. |
| `oracle_original.c`, `oracle.c`, `review_extension.c`, `harness_delta.patch` | Oráculo copiado, extensión exclusivamente de entradas y diff completo. |
| `generation*`, `make_*.py`, snapshots `v1.inc`/`v2.inc`/`v3.inc` | Entradas y generadores preservados por versión. |

## Scripts históricos y reproducción dinámica

Los scripts de las primeras revisiones conservan sus rutas originales para mantener sus identidades y recibos. En particular, `check_v4_integration.py` y `check_v5_delta.py` fijan el entorno temporal de aquellas variantes y deben rechazarse sobre la composición final V3. No son verificadores de la selección actual.

`run_oracle.py` admite `--source`, `--control-source` y `--candidate` explícitos, pero necesita un árbol completo que aporte la ROM World-v3 fijada, los headers Board/core y sus C originales. El paquete no incluye esas dependencias ni binarios. Las fuentes adaptadas de los builds de oráculo conservan includes absolutos históricos; el runner regenera los includes al recompilar con los árboles completos indicados.

`audit_native_elf.py` requiere Capstone con soporte SH y un ELF externo. Los recibos y el ensamblado preservado permiten inspección estática sin ejecutar ese ELF. No se ejecuta un emulador desde los verificadores portables del paquete.

## Alcance de la copia

`PACKAGE_SHA256.json` enumera todos los archivos versionados de este paquete, salvo el propio manifiesto. La copia conserva informes y evidencia histórica byte a byte. Se excluyeron ejecutables del oráculo, archivos core, ELF, ROM, imágenes de disco, savestates y cachés de Python.

Los pendientes de validación global que existían al emitir `FINAL_SELECTED.md` permanecen explícitos. Este directorio no infiere su finalización a partir de que haya terminado la revisión de código.
