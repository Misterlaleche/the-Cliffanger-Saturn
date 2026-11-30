# Reproducir R08: geometría nativa y experimentos de objetos

## Fuentes y controles separados

Reconstruir los árboles completos con los dos paquetes R04 de `BASE_R04.json` y aplicar la unión `changes/` del commit correspondiente. Verificar `CHANGES_SHA256.json` antes de compilar. Conservar cuatro identidades distintas:

| Árbol | Commit / selección | Función |
|---|---|---|
| R06 original | `9d0293255f759e2ef538429827c405714d16f093` | Replays y expectativas semánticas originales. |
| Motor compacto | `808d2ea8141cf960d965a2dd16e493b5a01f7258` | Control global de rendimiento y decodificador fijado de los oráculos de cuerpos. |
| R07 | `d15d754d6fb802a9703c6a3c571736f228ae7560` | Control incremental; objetos actor_words originales. |
| R08 | Rama `perf/r08-native-geometry` | Geometría V1 y objetos R07 intactos. |

Los oráculos focalizados de geometría/objetos usan `--control-source` apuntando al motor compacto, que contiene el decodificador fijado. R06 no sustituye ese argumento: se conserva para los replays completos. No aplicar cambios R08 sobre el árbol de referencia.

El SDK, toolchain, BIOS, ROM y runtime recuperados se verificaron contra sus recibos. El adjunto JoEngine no disponible no se usó; la auditoría corresponde a la copia existente y sus hashes. Véanse [la base](../../evidence/native_geometry/base/BASE_AUDIT.md), [la identidad seleccionada](../../NATIVE_GEOMETRY_FILES_SHA256.json) y [la decisión](../../evidence/native_geometry/adoption.json).

Las rutas absolutas de los recibos son procedencia histórica. Las recetas siguientes aceptan ubicaciones nuevas y deben escribir recibos nuevos. No editar hashes ni expectativas para aceptar una reubicación.

## Perfil actualizado

[post_profile/README.md](post_profile/README.md) contiene las cuatro variantes explícitas: calibración R07, objetos especiales, geometría sola y combinación. Los snapshots bajo `variant_sources/` contienen sólo los deltas; `--variant-source-root` permite resolverlos en otra ubicación. Los pins 808d del perfil anterior permanecen intactos.

La revisión independiente construyó desde el repositorio con argumentos relativos y reprodujo F7 de geometría sola: 640 estados exactos y los tres sidecars idénticos. Los contadores de despacho exterior, intentos, retornos, fetch, EA, grupos y datos tienen alcances distintos. Consultar [COST_ATTRIBUTION.md](../../evidence/native_geometry/COST_ATTRIBUTION.md) antes de interpretar los números como ahorro.

## Oráculos de cuerpos

[geometry/ANALYSIS.md](geometry/ANALYSIS.md) documenta el CFG, las dos entradas, las seis sondas, las 84 cabezas, las condiciones de admisión y el raw latch de `2f10`. La matriz ampliada contiene 571.575 casos acumulados, incluidos los 259.863 esenciales.

```sh
repo_root=/ruta/repositorio
r07_tree=/ruta/R07-completo
compact_tree=/ruta/control-808d-completo
selected_tree=/ruta/R08-completo
run_root=/ruta/nueva/salidas
mkdir -p "$run_root"

python3 -B "$repo_root/verification_tools/native_geometry/geometry/run_oracle.py" \
  --source "$r07_tree" --control-source "$compact_tree" \
  --label "$run_root/geometry_boundaries" --mode boundaries
```

`--label` puede ser la ruta absoluta nueva de salida, como arriba; así no se escribe dentro del repositorio. El runner usa el header congelado incluido en su carpeta. Los modos y mutantes no alteran el producto. `verify_geometry_package.py` comprueba el inventario textual y resultados archivados; no sustituye una ejecución nueva del oráculo.

La extensión especial **no se integra**. Su reproducción independiente está en [object_special/README.md](object_special/README.md). El runner exige una puerta R07 por hash; la copia mínima entregada permite usarla sin depender del gate R08:

```sh
special_tools="$repo_root/verification_tools/native_geometry/object_special"
python3 -B "$special_tools/run_oracle.py" \
  --source "$r07_tree" --control-source "$compact_tree" \
  --gate-source "$special_tools/r07_gate_tree" \
  --candidate "$special_tools/er_native_objects.inc" \
  --out "$run_root/special_boundaries" --mode boundaries
```

No sumar admisiones o casos de distintas matrices como si fueran pruebas únicas. Los negativos preservan fallos esperados; los primeros errores de compilación del harness se etiquetan como errores de preparación, no como RED semántico.

## Replay completo y regresión host

El builder nuevo añade un observador geométrico separado del de objetos. Conserva la receta y el layout de estado originales. El paquete de verificación identifica los dos ejecutables R06 por SHA; necesitan las fuentes/fixtures completos como directorio de trabajo.

```sh
r06_tree=/ruta/R06-original
r06_replay=/ruta/paquete/host/r06/replay
r06_intro=/ruta/paquete/host/r06_intro

python3 -B "$repo_root/verification_tools/native_geometry/build_replay.py" \
  --source "$selected_tree" --output "$run_root/replay"

python3 -B "$repo_root/verification_tools/native_regions/compare_host.py" \
  --original "$r06_tree" --baseline "$r06_replay" \
  --candidate "$run_root/replay/replay" --output "$run_root/late" \
  --expect-native-groups

python3 -B "$repo_root/verification_tools/engine_scale/early_regression/run_windows.py" \
  --base "$r06_tree" --baseline "$r06_replay" \
  --candidate "$run_root/replay/replay" --label nueva-R08 \
  --output "$run_root/early"

python3 -B "$repo_root/verification_tools/native_regions/intro_from_replay.py" \
  --build-receipt "$run_root/replay/build_receipt.json" \
  --baseline-intro "$r06_intro" --original "$r06_tree" \
  --output "$run_root/boot/nueva-R08"
```

Son 1.920 estados tardíos, 9.160 tempranos/transiciones/créditos y 640 de intro: 11.720 comparaciones completas con R06. Los observadores de geometría deben ser positivos en F6/F7 y vacíos en F5 para estas ventanas.

Para disabled, construir con `--disable-stage567-cpu`, comparar con `--expect-disabled` y exigir además mapas vacíos tanto en `native_object_groups` como en `native_geometry_groups`. Los recibos finales conservan la comprobación explícita de ambos observadores.

## Suite original y contrato público/privado

```sh
python3 -B "$repo_root/verification_tools/run_engine_scale_tests.py" \
  --source "$selected_tree" --output "$run_root/original-tests"

python3 -B "$repo_root/verification_tools/native_geometry/contract/run_native_regions_contract.py" \
  --source "$selected_tree" \
  --original-probe "$repo_root/verification_tools/engine_scale/kernel_contract/contract_probe.c" \
  --r07-object-probe "$repo_root/verification_tools/native_regions/contract/object_contract_probe.c" \
  --output "$run_root/native-contract"
```

El inventario original son 42 módulos/193 pruebas. El contrato nuevo conserva los probes anteriores por hash y ejecuta ambos helpers a través de la puerta real. El [README del contrato](contract/README.md) explica reinstalación pública del mismo callback, IRQ/hooks, pending y las tres configuraciones. El contrato original de siete configuraciones y el R07 también se ejecutan por sus runners originales; el [cierre host](../../evidence/native_geometry/final_validation/README.md) da las recetas y los recibos.

La primera suite de esta entrega **no** fue íntegramente verde: `cc1` fue terminado en el diferencial de mapas. Se conservan los 42 logs originales y se repite sólo el módulo afectado con las mismas fuentes/flags/expectativas. La [reconciliación](../../evidence/native_geometry/final_validation/RECONCILED_ORIGINAL_TESTS.json) verifica 193 casos únicos, con 195 ejecuciones contabilizadas. No se cambió una expectativa para cerrar el gate.

## Diagnóstico nativo y disco ordinario

Usar `build_late_perf.py` y el comparador nativo originales, sin alterar instrumentación ni puertas:

```sh
python3 -B "$selected_tree/build_late_perf.py" \
  --output "$run_root/build_f7" --disc --diagnostic-checkpoint 76201_active \
  --benchmark-jobs 600 --benchmark-warmup-jobs 40

python3 -B "$selected_tree/tools/phase567_perf/run_benchmark.py" \
  --cue "$run_root/build_f7/game.cue" --elf "$run_root/build_f7/game.elf" \
  --output "$run_root/native_f7" --runtime /ruta/runtime/AppDir \
  --bios /ruta/mpr-17933.bin --maximum-host-seconds 300

python3 -B "$repo_root/verification_tools/compare_native.py" \
  /ruta/control_nativo_f7 "$run_root/native_f7" \
  --output "$run_root/f7_vs_control.json"
```

Los otros checkpoints son `54382_active` para F5 y `68400_sample` para F6. Comparar cada ventana con R07 y con el control global 808d. No aceptar el tiempo host como rendimiento Saturn.

Para reproducir comparaciones estrictas en otra máquina, construir cada control y candidato sucesivamente bajo el **mismo ROOT de fuente**, guardando sus binarios y recibos en salidas separadas e inmutables. El wrapper de render contiene un include absoluto; un cambio de ROOT cambia su hash y el comparador lo rechaza. Reconstruir cada identidad desde su unión verificada, conservando separados los árboles semánticos de referencia. No relajar el comparador para ocultar ese cambio.

```sh
python3 -B "$selected_tree/build_late_perf.py" --output "$run_root/ordinary" --disc

python3 -B "$selected_tree/tools/phase567_native/run_route.py" \
  --cue "$run_root/ordinary/game.cue" --elf "$run_root/ordinary/game.elf" \
  --output "$run_root/cold" --runtime /ruta/runtime/AppDir \
  --bios /ruta/mpr-17933.bin --maximum-host-seconds 300 --stop-after-tick 300
```

El ordinario no restaura un checkpoint diagnóstico. Sus gates originales y el readback independiente están en [la revisión nativa](../../evidence/native_geometry/review/native/REPORT.md). El arranque frío acotado sólo demuestra ese tramo y la asignación del snapshot; la activación geométrica se acredita por los oráculos/contratos y ventanas tardías.

## Evidencia y límites

- [Ventanas y comparación de rendimiento](../../evidence/native_geometry/native_windows.json).
- [Experimentos, incluida la combinación no seleccionada](../../evidence/native_geometry/experiments.json).
- [Atribución y límites de los contadores](../../evidence/native_geometry/COST_ATTRIBUTION.md).
- [Cierre de host](../../evidence/native_geometry/final_validation/FINAL_VALIDATION.json), [revisión de geometría](../../evidence/native_geometry/review/geometry/REVIEW.md), [revisión del perfil](../../evidence/native_geometry/review/profile/REVIEW.md) y [revisión nativa](../../evidence/native_geometry/review/native/REPORT.md).

Los fallos de preparación, la captura F6 parcial y el ensayo de compilación terminado permanecen visibles con su resolución. La evidencia no acredita 53–55 estados/s, medias de fases completas, una campaña nativa continua nueva, el ciclo de regreso/nueva partida ni Saturn física.
