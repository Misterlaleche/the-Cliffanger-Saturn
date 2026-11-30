# Generador y verificador portable de membership R06

La entrada es explícita y no depende del workspace de recuperación:

```sh
python3 membership_tool.py --source /ruta/a/fuentes_r06 --output /ruta/nueva/salida
```

`--source` identifica los inputs originales R06. `--output` debe ser un directorio nuevo. Sólo se escribe en esa salida; no se modifica el árbol de fuentes, ningún gate del juego ni Git. Se requiere Python 3 y un compilador C de host (`cc`, configurable mediante `--cc`). No se usan emuladores, compilador SH2, ROM de juego ni checkpoints para estas pruebas sintéticas.

Para comprobar una salida ya producida sin reescribirla ni ejecutar pruebas:

```sh
python3 membership_tool.py --source /ruta/a/fuentes_r06 --output /ruta/salida --check
```

## Implementación única

El paquete produce exactamente la variante ya probada: bitmap plano, sincronización virtual del fault latch y corte público de colisiones `0xdb0..0xdbc`. Los hashes exigidos son:

| Archivo generado | SHA256 obligatorio |
|---|---|
| `er_exact_legacy_membership.inc` | `ae451f00b34c96e279faec8f460f077b5306c6574752457a4a3137befa1bc78e` |
| `er_exact_fast.inc` | `d3413b732db7dba69f22d040d77927f6d9fd87df0e9ec4f83044a451a918c726` |

Los headers de producción no contienen includes absolutos. El archivo fast conserva el cuerpo original y modifica únicamente el bloque de límites; el generador verifica su inversa exacta. No incorpora las formas locales, actor, scroll u otras integraciones de root: `fast.diff` es el cambio mínimo para componerlo con ellas.

`compiler_inputs_sha256.json` fija los 38 archivos originales de `project/logic`, incluidos todos los headers y helpers usados por el fixture. También se fijan el adapter público R06 y `tests/cpu/fast_cpu_differential.c`: **40 inputs en total**. El árbol puede ser una copia mínima que contenga esos archivos en sus rutas relativas originales. Un árbol de producto con esos inputs alterados será rechazado; no se adapta silenciosamente a otra revisión.

## Comprobaciones que ejecuta

`audit_selectors.py` consume las 417 páginas y los 153 selectores originales, tanto switches como tablas de computed goto. Verifica los 28 pares RAM/generic y extrae 2.141 entradas reales. El no nulo de cada byte exacto se comprueba contra los 26.688 buckets originales; sólo siete falsos positivos intersectan la puerta pública collision y se conserva su corte.

El primer ejecutable C contrasta la tabla con un witness obtenido de los switches originales:

- Tabla seleccionada: **524.293 casos**, cero falsos positivos y negativos.
- Control negativo conservador original: 10.379 falsos positivos detectados.
- Mutación que omite `9b48`: exactamente un falso negativo detectado.

El segundo ejecutable C compara el lote seleccionado con el `er09_run` original. Reutiliza los snapshots y callbacks del fixture original, y compara CPU completa, incluidos latches brutos inválidos, Board/dispositivos/dirty/raster y accesos de operandos ordenados:

- Seleccionado: **23.318 lotes + siete límites públicos**, cero diferencias.
- Mutación de test sin sync virtual, conservando la guarda collision: 22.024 discrepancias de lote detectadas.
- Mutación de test sin guarda collision, conservando el sync: siete salidas de prioridad incorrectas detectadas.

Las mutaciones existen sólo en los programas de prueba. No son variantes del header generado ni opciones de integración. `verification.json` conserva comandos, resultados, hashes de binarios y artefactos de prueba.

## Prueba de portabilidad realizada

La herramienta completa y una copia mínima de 40 inputs originales se trasladaron a directorios independientes bajo `/dev/shm`; desde allí se ejecutó la CLI con `--source` y `--output`. Se reprodujeron los dos hashes obligatorios y todas las pruebas positivas y negativas. No se usó el árbol de scripts anterior ni ningún include fijo de su workspace.

Este paquete cubre extracción de entradas y semántica de lotes. Los replays de juego de estado completo, la regresión de fases tempranas, el A/B nativo y la validación del producto combinado son evidencias separadas. No atribuye FPS ni una campaña continua a estas pruebas sintéticas.
