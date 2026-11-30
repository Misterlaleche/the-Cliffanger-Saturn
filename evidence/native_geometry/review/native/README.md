# Reproducir esta auditoría de procedencia

El informe principal es `REPORT.md`. El directorio conserva scripts, fuentes congeladas pequeñas, recibos nuevos, stdout/stderr y hashes. No contiene emuladores ni nuevos builds del juego. Las dos variantes se conservan separadas: `selected_sources/` contiene el combinado analizado primero, y `selected_geometry_sources/` contiene los tres headers de la selección posterior. Los checkers comunes originales están en `selected_sources/tools/`.

## Dependencias

Se necesitan Python 3 con `hashlib.file_digest`, `nm`, los originales `game.elf`, `game.raw`, `game.map`, `game.bin`, `game.cue`, sus recibos, S2CPU separado, el toolchain original y los WAV del source. Para el análisis nativo se necesitan los planes, recibos, fuentes del lector y saves retenidos. Estos inputs permanecen externos por tamaño y procedencia. Sus hashes están en los informes y en los recibos originales.

Los comandos se parametrizan con raíces, builds y outputs. Los recibos históricos y planes nativos contienen también rutas absolutas de toolchain, inputs y saves: para repetirlos sin cambios debe conservarse esa disposición, o prepararse una vista de esas dependencias equivalente en las rutas registradas. No se afirma que baste este subdirectorio aislado.

La auditoría no lee los headers CPU activos para deducir qué se compiló: usa las identidades del build, sus dependencias, las copias congeladas y los artefactos. `SOURCE_FREEZE.json` y `GEOMETRY_SOURCE_FREEZE.json` registran las comparaciones con el source realizadas antes de cambiarlo de variante.

## Disco, ELF y memoria

Cada ejecución exige un directorio de salida nuevo para preservar los recibos anteriores. Ejemplo para la selección, usando las rutas de esta sesión:

```bash
python3 -B /dev/shm/cliffanger_r08_8193/final_review/audit_builds.py \
  --source /workspace/scratch/8193d2d3004a/source \
  --build /dev/shm/cliffanger_r08_8193/builds/geometry_v1_only_ordinary \
  --baseline r07_f7=/tmp/cliffanger_region_8193/builds/objects_actor_words_v3_f7 \
  --baseline r07_ordinary=/tmp/cliffanger_region_8193/builds/objects_final_production \
  --baseline control808d_f7=/tmp/cliffanger_region_8193/builds/control_f7 \
  --pins /dev/shm/cliffanger_r08_8193/final_review/geometry_cpu_pins.json \
  --out /dev/shm/cliffanger_r08_8193/final_review/reproduced_geometry
```

Para el combinado se sustituyen los `--build` por `combined_v1_f7` y `combined_v1_ordinary`, se usa `combined_cpu_pins.json` y otra salida nueva. Puede repetirse `--build` para ambos. `--frozen` permite ubicar `selected_sources` fuera de la posición relativa por defecto; su directorio padre debe conservar `AUDIT_TOOL_IDENTITY.json`.

El script verifica los cinco hashes finales, resuelve símbolos ELF32 SH, reproduce ELF→raw con el objcopy original, vuelve a ejecutar el cuerpo original de `memory_gate`, reconstruye el ISO desde el BIN y lo autentica, vuelve a comprobar su capacidad, lee cada recurso, valida cada miembro virtual y ejecuta el verificador original de las 12 pistas CDDA. Elimina únicamente sus copias temporales propias de ISO/raw. Sus enlaces temporales `game.map` y `tracks/` se pueden retirar al empaquetar; `TEMPORARY_LINKS_REMOVED.json` documenta la limpieza aplicada a los recibos de esta entrega.

## Ventanas y cold start retenidos

```bash
python3 -B /dev/shm/cliffanger_r08_8193/final_review/audit_native.py \
  --native /dev/shm/cliffanger_r08_8193/native \
  --builds /dev/shm/cliffanger_r08_8193/builds \
  --cpu-pins /dev/shm/cliffanger_r08_8193/final_review/geometry_cpu_pins.json \
  --out /dev/shm/cliffanger_r08_8193/final_review/reproduced_native.json
```

Este segundo script autentica las tres ventanas completadas y los comparadores preservados, comprueba que F6 se repitió con los mismos inputs tras su captura fallida, y decodifica sólo los ocho saves ordinarios retenidos. No inicia procesos de emulación. No modifica planes, estados ni recibos históricos.

## Índice

- `REPORT.md`: dictamen, variantes, layout, recursos, medidas, cold start y límites.
- `SOURCE_FREEZE.json`, `GEOMETRY_SOURCE_FREEZE.json`, `*_cpu_pins.json`: identidad de variantes.
- `AUDIT_TOOL_IDENTITY.json`: checkers, linker y reglas originales iguales a R07/808d.
- `EXTERNAL_LINK_IDENTITY.json`: 35 inputs externos del enlace iguales a los controles.
- `MEMORY_COMPARISON.json`: direcciones y cálculo de los dos layouts.
- `combined_readback/`, `geometry_readback/`: recibos del readback nuevo; sus stdout/stderr están junto al script.
- `NATIVE_AUDIT.json`: inputs, comparadores, fallo excluido y ocho saves ordinarios autenticados.
- `ARTIFACTS_SHA256.json`: inventario de los archivos pequeños efectivamente entregados, excluyendo el propio manifiesto.

Omisiones expresas: BIN/ELF/raw/mapas originales, controles completos, WAV, toolchain, ROM, saves grandes y copias temporales del ISO reconstruido. El informe conserva las identidades de esos inputs y requiere sus ubicaciones para repetir las lecturas. Los symlinks temporales de validación no se entregan como copias de recursos.
