# Reproducción de las pruebas del motor compacto

Estas herramientas conservan los fixtures y expectativas usados durante la implementación. Las pruebas de componentes son independientes de las medidas nativas; sus tiempos host no son FPS Saturn.

Se necesita Python 3 y un compilador C de host (`cc`; `objcopy` para algunos oráculos). La ejecución de referencia fue Linux x86_64. Los generadores fijan las fuentes originales por SHA256 y rechazan un árbol distinto. Mantener una reconstrucción R06 original separada del candidato completo evita sobrescribir el oráculo.

## Páginas compartidas

Generar desde el R06 original:

```sh
python3 shared_pages/tools/native_cpu/unify_pages.py \
  --root /ruta/R06-original --output /ruta/nueva/paginas
```

Para repetir los tres contratos estructurales, desde `shared_pages`:

```sh
ER_NATIVE_SOURCE_ROOT=/ruta/R06-original python3 -B -m unittest \
  discover -s tests -p test_unify_pages.py -v
```

El diferencial completo compara las páginas originales y las seleccionadas, incluido el orden de accesos:

```sh
python3 shared_pages/tests/native_cpu/run_page_differential.py \
  --baseline /ruta/R06-original \
  --candidate-file /ruta/candidato/phase567/cpu/er_native_pages.inc \
  --receipt /ruta/nueva/paginas-diferencial.json
```

La prueba admite mutaciones negativas explícitas; véase `--help`. El generador recupera por inversión todos los cuerpos originales y sus dos caminos de acceso.

## Membership exacto y cortes virtuales

```sh
python3 exact_membership/membership_tool.py \
  --source /ruta/R06-original --output /ruta/nueva/membership
```

La ejecución genera ambos headers inseparables, compara 524.293 selectores y 23.318 lotes más siete prioridades, y exige controles negativos efectivos. `--check` verifica posteriormente una salida existente sin volver a compilar ni escribir. No requiere ROM ni checkpoints. [Detalles](exact_membership/README.md).

## Seis formas locales

```sh
python3 local_forms/prove_local_forms.py \
  --source /ruta/R06-original --output /ruta/nueva/formas-locales
```

Genera únicamente la variante `inline/physical` seleccionada y ejecuta los fixtures de 113.952 y 190.408 casos. Esta prueba acredita la primitiva; la composición con membership está verificada por separado en los replays y en la revisión de fuentes. [Detalles](local_forms/README.md).

## Actor y scroll ROM/RAM

```sh
python3 components/run_all.py \
  --baseline /ruta/R06-original --candidate /ruta/candidato-completo \
  --output /ruta/nueva/componentes --with-matrices
```

Incluye ambos oráculos actor, los 292 casos independientes de vida de página y las matrices ROM/RAM. Los runners crean sus shims en la salida y toman el helper seleccionado del candidato. No escriben en baseline o candidato. [Cobertura y recibos](components/README.md).

## Instalación y desactivación del ejecutor

```sh
python3 kernel_contract/run_tests.py \
  --source /ruta/candidato-completo --output /ruta/nueva/contrato
```

Para usar sólo el delta pequeño, añadir `--original /ruta/R06-original`. Ejecuta los tres probes dirigidos y ambos gateways originales con y sin opt-in. Sustitución, reinstalación del mismo puntero, uninstall, null, pending y disable conservan sus expectativas. [Detalles](kernel_contract/README.md).

## Regresión de estados completos

`early_regression/run_windows.py` es el comparador de las 14 ventanas originales. Recibe dos ejecutables con la interfaz del replay R06 y fija el hash del baseline usado. Los ejecutables exactos se conservan en el paquete binario de verificación; no se sustituyen por un build distinto sin identificarlo explícitamente:

```sh
python3 early_regression/run_windows.py \
  --base /ruta/R06-original --baseline /ruta/replay-R06 \
  --candidate /ruta/replay-candidato --label repeticion-nueva
```

El manifiesto de fuentes originales requerido por este runner se incluye en `generic_profile/original_source_sha256.json`; debe conservarse junto al árbol de herramientas.

Los scripts de intro conservan la derivación utilizada a partir del recibo de compilación y sus fuentes. La evidencia de la integración final incluye el opt-in `ER_SCALE_RESIDENT_KERNELS` y la instalación privada después de restore; un replay host compilado sin esa activación no demuestra que haya ejecutado los nuevos kernels.

Estas ventanas restauradas no equivalen a la campaña nativa continua. El informe de alcance y los resultados están en [evidence/engine_scale](../../evidence/engine_scale).

## Pruebas originales y medidas de Saturn

La entrada [run_engine_scale_tests.py](../run_engine_scale_tests.py) ejecuta los 42 módulos originales, 193 pruebas en total, y comprueba que sus fuentes no cambian. Su inventario incluye las tres carpetas de pruebas fuera de `tests/`.

Las medidas nativas usan los constructores, `tools/phase567_perf/run_benchmark.py` y [compare_native.py](../compare_native.py) originales. La base y el candidato se construyen con el mismo ROOT y el mismo diagnóstico de 600 jobs/40 warmup. No modificar opciones, observador, BIOS, inputs o expectativas para hacer coincidir un resultado.
