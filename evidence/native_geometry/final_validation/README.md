# R08 — cierre host de geometría sola

`FINAL_VALIDATION.json` cierra la identidad seleccionada de geometría V1 con objetos R07 sin la ampliación especial. Su alcance es exclusivamente host: validación del estado, autorización, invariantes y conservación de expectativas. Las medidas nativas, los discos, el mapa de memoria enlazado y las ventanas early/intro/cold start tienen recibos separados del padre y del revisor.

## Identidad seleccionada

| Archivo relativo a fuente | SHA256 |
|---|---|
| `phase567/cpu/er_local_fast.inc` | `69425d32fb5bf48a7e4b716eac365b5f2104abf354dbb98d774415146a03f3e1` |
| `phase567/cpu/er_native_objects.inc` | `79b6f2e3c352906a31982d231413d5c5574b825a4dcd7f2a2d1e9d230889a852` |
| `phase567/cpu/er_native_geometry.inc` | `24924bfc390a50deb86096340d386028573e8e389af2c1b94110ff88489b406e` |

El objeto 6090a continúa siendo el R07 original. El selector de cabezas de objetos está ausente. Al cierre se volvieron a comparar los 309 archivos de fuente registrados antes de las pruebas; ninguno cambió.

## Gates cerrados

| Gate | Resultado | Evidencia |
|---|---|---|
| Tests originales | 193 casos únicos verificados ; 42 módulos | `RECONCILED_ORIGINAL_TESTS.json` |
| Contrato original | 7 configuraciones PASS | `original_contract/receipt.json` |
| Contrato R07 por su runner original | 3 configuraciones PASS | `r07_object_contract/receipt.json` |
| Contrato ampliado de ambas regiones | 3 configuraciones PASS | `native_regions_contract/receipt.json` |
| Replay disabled | 1920 estados exactos; objetos y geometría con cero grupos | `disabled_windows/summary.json`, `geometry_observer_validation.json` |
| Perfil de la identidad seleccionada | 1920 estados exactos; activación observada y contabilidad separada | `post_profile/geometry_only_v1_results/summary.json` |
| Control negativo del contrato | Sólo falla la activación geométrica trusted, como se exige | `contract/geometry_activation_red/receipt.json` |

### Reintento explícito de una compilación

La primera suite conservada ejecutó 193 pruebas: 192 no dieron error y una no llegó a ejecutar su probe porque `cc1` terminó con `Killed signal`. El módulo afectado fue `tests/test_stage567_map_cpu.py`; su prueba de metadata sí pasó. La causa OOM no se confirmó de manera independiente.

Se repitió únicamente ese módulo, sin cambiar fuente, flags, fixtures ni expectativas. Sus dos pruebas pasaron. El hash global de fuente del reintento es idéntico al de la primera suite. Por eso hay 195 ejecuciones contadas y 193 casos únicos verificados. El primer `original_tests/summary.json` mantiene **passed=false**; no se retocó. Se conservan sus 42 logs y su `source_before.json`, más el recibo y log del reintento en `original_tests_retry_map/`. El recibo reconciliado explica qué ejecución valida cada módulo y verifica todos los hashes.

El nuevo contrato también conserva las expectativas de los dos probes anteriores. Trusted activa una vez cada fixture autorizado, la reinstalación pública del mismo o distinto callback revoca el permiso y default/disabled admiten cero grupos. Se verifican 28 cesiones por condiciones de readiness, 21 prioridades de callbacks, 10/16 rutas pending y dos hooks ejecutados por el core real. La fuente del contrato y sus instrucciones portables están en `verification_tools/native_geometry/contract/`.

## Reproducción portable

Se requiere la fuente completa seleccionada, la fuente original R06, el control compacto 808d con sus pins y los dos oráculos del paquete de verificación. Cada subdirectorio de output debe ser nuevo.

```bash
repo_root=/ruta/al/repositorio
selected_source=/ruta/a/fuente_seleccionada
original_r06_source=/ruta/a/fuente_original_r06
compact_source=/ruta/a/control_compacto_808d
verification_root=/ruta/al/paquete_de_verificacion
validation_out=/ruta/a/salidas_nuevas

python3 -B "$repo_root/verification_tools/run_engine_scale_tests.py" \
  --source "$selected_source" \
  --inventory "$repo_root/verification_tools/engine_scale_test_inventory.json" \
  --output "$validation_out/original_tests"
python3 -B "$repo_root/verification_tools/engine_scale/kernel_contract/run_tests.py" \
  --source "$selected_source" --original "$selected_source" \
  --output "$validation_out/original_contract"
python3 -B "$repo_root/verification_tools/native_regions/contract/run_object_contract.py" \
  --source "$selected_source" \
  --original-probe "$repo_root/verification_tools/engine_scale/kernel_contract/contract_probe.c" \
  --output "$validation_out/r07_object_contract"
python3 -B "$repo_root/verification_tools/native_geometry/contract/run_native_regions_contract.py" \
  --source "$selected_source" \
  --original-probe "$repo_root/verification_tools/engine_scale/kernel_contract/contract_probe.c" \
  --r07-object-probe "$repo_root/verification_tools/native_regions/contract/object_contract_probe.c" \
  --output "$validation_out/native_regions_contract"
python3 -B "$repo_root/verification_tools/native_geometry/build_replay.py" \
  --source "$selected_source" --disable-stage567-cpu \
  --output "$validation_out/disabled_build"
python3 -B "$repo_root/verification_tools/native_regions/compare_host.py" \
  --original "$original_r06_source" \
  --baseline "$verification_root/verification_binaries/oracles/r06_original" \
  --candidate "$validation_out/disabled_build/replay" --expect-disabled \
  --output "$validation_out/disabled_windows"
```

En el replay disabled comprobar además que cada `candidate.info.json` contiene tanto `native_object_groups={}` como `native_geometry_groups={}`. Los archivos de esta entrega tienen esa comprobación explícita adicional en `geometry_observer_validation.json`.

El perfil ya ejecutado usa exactamente los tres hashes seleccionados y se reutiliza por identidad. Para reconstruirlo, emplear el README del paquete de perfil con `variant_geometry_only_v1.json` y `--variant-source-root "$selected_source"`; no utilizar el manifest combinado. El oráculo portable compacto tiene SHA `4f425560ccc6f97b98972c27e136d7dd8829d87a68fd4917b4e3faebafb375df`; el original R06 tiene SHA `f876cb04aef977b277231f659571b38f08b5976a632bc2d25b142ca3d15853e5`.

## Entrega

`DELIVERY_INDEX.json` identifica cada archivo textual, su ruta destino relativa al repositorio, tamaño y SHA256. Incluye los 42 logs originales, su hash de fuente, el reintento, contratos, disabled, control negativo y antecedentes del harness. Los ejecutables y estados se listan en `binary_artifacts` con sus rutas dentro del paquete externo; las copias del core y los snapshots completos de CPU se excluyen.

El inventario del perfil de las cuatro variantes está congelado por separado en `post_profile/DELIVERY_INDEX.json`. Los resultados de composición y objetos especiales conservan su etiqueta experimental y no se mezclan con este cierre seleccionado.

## Rutas de destino desde la raíz del repositorio

Los recibos conservan sus paths originales. El índice copia sus bytes sin reescribirlos y proporciona las rutas nuevas siguientes:

| Contenido | Ruta de destino |
|---|---|
| Cierre host y reconciliación | `evidence/native_geometry/final_validation/` |
| Suite original,42 logs y hashes fuente | `evidence/native_geometry/original_tests/final/initial_suite/` |
| Módulo repetido sin cambios | `evidence/native_geometry/original_tests/final/retry_map/` |
| Contrato original7 | `evidence/native_geometry/contracts/final/original/` |
| Contrato R07 por runner original | `evidence/native_geometry/contracts/final/r07_objects/` |
| Contrato de ambas regiones | `evidence/native_geometry/contracts/final/native_regions/` |
| Antecedentes del harness y control negativo | `evidence/native_geometry/contracts/history/` |
| Replay disabled | `evidence/native_geometry/disabled_host/final/` |
| Auditoría anterior a integración R08 | `evidence/native_geometry/base_audit/` |
| Herramientas nuevas del contrato | `verification_tools/native_geometry/contract/` |

El índice separado de perfil asigna sus tools a `verification_tools/native_geometry/post_profile/` y sus cuatro variantes a `evidence/native_geometry/post_profile/`.
