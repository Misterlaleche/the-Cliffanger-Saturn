# Reproducción de R07: perfil, objetos nativos y evaluación

## Entradas separadas

Preparar el árbol R04 completo con los dos ZIP de `BASE_R04.json`. Aplicar la unión `changes/` del commit que corresponda y verificar su `CHANGES_SHA256.json`:

| Árbol | Unión aplicada | Uso |
|---|---|---|
| R06 original | `9d0293255f759e2ef538429827c405714d16f093` | Replays originales, fixtures, suite y expectativas semánticas |
| Control motor compacto | `808d2ea8141cf960d965a2dd16e493b5a01f7258` | Coste residual y comparación de rendimiento |
| Candidato R07 | Rama/commit de esta entrega | Selección V3 sin header de cabezas |

No aplicar R07 sobre los controles conservados. Los SDK, ROM, BIOS y runtime recuperados se verifican mediante los hashes de los recibos de base. Los dos ZIP R04 son inputs externos; el repositorio no los sustituye. Véanse [la guía del perfil](profile/README.md) y [la auditoría](../../evidence/native_regions/base/BASE_AUDIT.md).

Los recibos históricos conservan rutas absolutas como procedencia. Las instrucciones siguientes permiten una nueva ubicación; cada ejecución nueva debe producir su propio recibo. No cambiar hashes fijados ni expectativas para aceptar una reubicación o un candidato.

## Perfil del control y perfil posterior

[profile/README.md](profile/README.md) explica la construcción desde fuentes fijadas, el control autocontenido, el control externo con recibo y la reproducción con sólo los 60 inputs requeridos. Sus 33 archivos de contadores y los 640 estados de cada fase están fijados.

El perfil posterior tiene manifiestos propios y herramientas en `post_profile/`. Permite `--variant-source-root` para resolver las rutas relativas de un manifiesto en otra ubicación, sin alterar ese manifiesto. Consultar su índice de entrega y `PORTABILITY.md`. El perfil de R07 no sustituye los pins de `profile/`.

## Oráculos de cuerpos y contratos

[objects/README_DELIVERY.md](objects/README_DELIVERY.md) es la entrada portable. Seleccionar expresamente `er_native_objects_actor_words.inc`: el valor por defecto histórico del runner es V1. La guía incluye matrices completas y de fronteras, los negativos de flags/deuda/orden y el stub RED actual. También documenta los tres headers tempranos no conservados y los artefactos reconstruibles omitidos.

En ese **oráculo focalizado de cuerpos**, `run_oracle.py --original` (alias de `--control-source`) debe apuntar al **control compacto 808d2ea**, que contiene `phase567/cpu/er_local_fast.inc` y el cuerpo fijado de `er09_instruction`. R06 original no contiene ese archivo y no sirve como ese argumento. R06 sigue siendo la referencia independiente de los replays completos y de los oráculos existentes; no se sustituye ni se modifica.

El contrato original sigue en `verification_tools/engine_scale/kernel_contract/`. La extensión que ejecuta el helper real está en `contract/`; su runner admite una ubicación explícita del probe original. No sustituir el probe fijado por una copia editada. La entrega conserva los siete checks originales y los tres adicionales de la selección.

## Replay host y ventanas completas

El paquete binario de verificación incluye los ejecutables R06 originales fijados, además del candidato y del modo desactivado. Linux x86_64 y el layout de 56.744 bytes por estado son parte de la receta. Para construir un nuevo candidato:

```sh
repo_root=/ruta/repositorio
candidate_tree=/ruta/R07-completo
r06_tree=/ruta/R06-original
run_root=/ruta/nueva/salidas
r06_replay=/ruta/paquete-binario/host/r06/replay

python3 -B "$repo_root/verification_tools/native_regions/build_replay.py" \
  --source "$candidate_tree" --output "$run_root/replay"

python3 -B "$repo_root/verification_tools/native_regions/compare_host.py" \
  --original "$r06_tree" --baseline "$r06_replay" \
  --candidate "$run_root/replay/replay" --output "$run_root/late" \
  --expect-native-groups

python3 -B "$repo_root/verification_tools/engine_scale/early_regression/run_windows.py" \
  --base "$r06_tree" --baseline "$r06_replay" \
  --candidate "$run_root/replay/replay" --label repeticion-R07
```

El último runner conserva su ubicación de salida histórica y exige una etiqueta nueva. No ejecutar con una etiqueta que sobrescriba evidencia. Para intro se deriva únicamente la receta original de inputs:

```sh
python3 -B "$repo_root/verification_tools/native_regions/intro_from_replay.py" \
  --build-receipt "$run_root/replay/build_receipt.json" \
  --baseline-intro /ruta/paquete-binario/host/r06_intro \
  --original "$r06_tree" --output "$run_root/boot/repeticion-R07"
```

La salida de intro debe estar dentro de `boot/`. Su build nuevo necesita conservar las fuentes y snapshots referenciados por el recibo, no sólo el ejecutable.

Para comprobar desactivación, construir con `--disable-stage567-cpu` y comparar con `--expect-disabled`. Los contadores de grupos deben ser cero. Los contadores host acreditan activación; sus tiempos no son velocidad Saturn.

## Suite original y diagnóstico Saturn

```sh
python3 -B "$repo_root/verification_tools/run_engine_scale_tests.py" \
  --source "$candidate_tree" --output "$run_root/original-tests"
```

El inventario original identifica 42 módulos/193 pruebas. No reducir el inventario a `tests/` ni cambiar sus expectativas. Los logs de la composición seleccionada se conservan en `evidence/native_regions/original_tests/final/`.

Construir el control y el candidato con `build_late_perf.py` original, el mismo ROOT y las mismas opciones del manifiesto diagnóstico. Los recibos `evidence/native_regions/{control_builds,builds}/f*/rebuild_receipt.json` registran comandos, fuentes y recursos completos. Las ventanas usan `--benchmark-jobs 600 --benchmark-warmup-jobs 40` y los checkpoints F5/F6/F7 fijados en el perfil. `tools/phase567_perf/run_benchmark.py` recibe CUE, ELF, runtime, BIOS y una salida nueva. `verification_tools/compare_native.py` permanece intacto.

Para la comparación nativa no reutilizar un wrapper de otro ROOT: contiene un include absoluto y el comparador exige identidad. Los controles de esta entrega demuestran además igualdad del `game.raw` con el checkpoint publicado. Los mismos 48 slots de caché ROM se usan en todas las ventanas tardías, sin cambios de política.

El disco ordinario se construye sin opciones de inicialización diagnóstica:

```sh
python3 -B "$candidate_tree/build_late_perf.py" \
  --output "$run_root/ordinary" --disc
```

Su recibo exige los gates originales de memoria, recursos, ISO y CDDA. El arranque frío entregado usa el runner original `tools/phase567_native/run_route.py` con `--stop-after-tick 300`; eso verifica F1 activa, no una campaña completa. La campaña futura debe incluir créditos, regreso y nueva partida con el binario ordinario exacto.

## Índice de evidencia

- [Decisión final](../../evidence/native_regions/adoption.json), [ventanas](../../evidence/native_regions/native_windows.json) y [experimentos](../../evidence/native_regions/experiments.json).
- [Perfil y límites de atribución](../../evidence/native_regions/COST_ATTRIBUTION.md).
- [Oráculos de objetos](../../evidence/native_regions/object_oracles/README.md) y [revisión independiente](../../evidence/native_regions/review/README.md).
- `evidence/native_regions/host/{late,early,intro}/`: estados completos, recetas e inputs.
- `evidence/native_regions/final_validation/`: identidad de fuente y cierre de suite, contratos, modo desactivado y perfil final.
- `evidence/native_regions/builds/ordinary/` y `cold_start/`: disco y arranque sin restaurar estado.

Los contadores, los oráculos y los binarios diagnósticos tienen alcances distintos. Ninguno convierte una ventana en media de fase o en una prueba de Saturn física.
