# Perfil explícito del kernel de objetos V1

El kernel V1 elimina trabajo real del intérprete genérico, pero no reduce las entradas al despacho exterior. En F7 se evitan **91.645 entradas a `er09_instruction`, 91.645 palabras de opcode, 81.085 palabras de extensión y 38.814 resoluciones EA** durante 600 jobs medidos. Al mismo tiempo, el helper recibe **29.155 intentos**, de los que **25.008 declinan**. De esos intentos, **23.607 llegan a PCs sin ningún `case` implementado**.

Estos resultados son recuentos de ejecución host. No atribuyen ciclos SH-2, no estiman la ganancia nativa y no sustituyen los benchmarks Saturn. La variante medida es exactamente **V1 con switch**, no V2 ni V3.

## Resultado y ventana

Los dos perfiles —control y V1— pasan F7, F5 y F6 frente al mismo replay original sin instrumentar: **640 estados completos de 56.744 bytes por fase, 40 jobs de calentamiento y 600 medidos, cero diferencias**. Son 1.920 estados contrastados por perfil. Se verificaron el esquema original, ambos hashes de stream fijo (completo y medido), el estado final, el ERB final, el tick terminal y la activación del overlay. El control instrumentado reproduce exactamente los ocho recuentos originales fijados por fase.

| Fase | Tick previo al primer job medido | Fin exclusivo de ticks previos | Estados comparados | Jobs medidos |
|---|---:|---:|---:|---:|
| F7 | 76241 | 76841 | 640 | 600 |
| F5 | 54422 | 55022 | 640 | 600 |
| F6 | 68440 | 69040 | 640 | 600 |

## Trabajo que desaparece

Cada celda indica **control → V1 (cantidad eliminada)**. Los fetches cuentan palabras de 16 bits solicitadas por la vía genérica; las lecturas de datos ROM realizadas por el kernel nativo están separadas.

| Contador | F7 | F5 | F6 |
|---|---:|---:|---:|
| Entradas `er_fast` | 280.446 → 280.446 (0) | 272.365 → 272.365 (0) | 205.153 → 205.153 (0) |
| Entradas `er09_run` | 80.074 → 80.074 (0) | 65.645 → 65.645 (0) | 50.935 → 50.935 (0) |
| Entradas `er09_instruction` | 591.122 → 499.477 (91.645) | 515.531 → 411.431 (104.100) | 652.980 → 560.802 (92.178) |
| Fetches de opcode genérico | 595.922 → 504.277 (91.645) | 515.531 → 411.431 (104.100) | 652.980 → 560.802 (92.178) |
| Fetches de extensión genérica | 438.603 → 357.518 (81.085) | 417.204 → 332.037 (85.167) | 504.460 → 421.642 (82.818) |
| Resoluciones EA totales | 314.458 → 275.644 (38.814) | 260.935 → 218.372 (42.563) | 329.967 → 288.305 (41.662) |
| Resoluciones EA declinadas | 43.367 → 43.367 (0) | 19.972 → 19.972 (0) | 14.498 → 14.498 (0) |
| Entradas genéricas en región de objetos | 116.653 → 25.008 (91.645) | 112.191 → 8.091 (104.100) | 100.607 → 8.429 (92.178) |

Las caídas de `er09_instruction` se limitan íntegramente a la región de objetos; los retornos genéricos distintos de éxito y las resoluciones EA declinadas permanecen iguales. Los porcentajes de entradas genéricas eliminadas son F7 **15,50 %**, F5 **20,19 %** y F6 **14,12 %**. Son proporciones de llamadas, no porcentajes de tiempo.

## Intentos, declinaciones y grupos nativos

El contador de intentos se toma en un wrapper inmediatamente antes del cuerpo original de `er_native_objects`, antes de su guard global. La devolución cero cuenta una declinación; la devolución positiva cuenta una aceptación. `ER_NATIVE_OBJECT_GROUP(id)` sólo suma cuando el kernel admite y ejecuta un grupo. Un mismo helper aceptado puede retirar varios grupos, por lo que aceptaciones y grupos son magnitudes distintas.

| Fase | Intentos | Declinaciones | Aceptaciones | Grupos | Intentos sin case | Declinaciones con case |
|---|---:|---:|---:|---:|---:|---:|
| F7 | 29.155 | 25.008 | 4.147 | 23.182 | 23.607 | 1.401 |
| F5 | 12.168 | 8.091 | 4.077 | 27.602 | 6.678 | 1.413 |
| F6 | 12.512 | 8.429 | 4.083 | 24.982 | 6.983 | 1.446 |

En F7 declina el **85,78 %** de los intentos; el **80,97 %** de todos los intentos entra a una dirección sin case. Los grupos por aceptación son 5,59 en F7, 6,77 en F5 y 6,12 en F6. No se observan llamadas ni grupos fuera de la región instrumentada.

### Foco F7: `0x60640–0x60722`

Este tramo contiene **35 PCs sin case y 15.167 intentos declinados**: **52,02 %** de todos los intentos del helper en F7. No recibe intentos en estas ventanas F5/F6. De sus PCs, los siguientes 23 reciben 600 intentos cada uno, sumando 13.800:

`0x060640, 0x060644, 0x060646, 0x060648, 0x06064c, 0x060652, 0x060656, 0x06065a, 0x060678, 0x06067c, 0x060680, 0x060688, 0x06068c, 0x060690, 0x06069c, 0x0606a0, 0x0606a2, 0x0606a6, 0x0606c6, 0x0606ca, 0x0606cc, 0x0606fa, 0x0606fe`

El resto de las declinaciones sin case se reparte por interiores y caminos no implementados. Entre las cabezas implementadas que más declinan en F7 están:

| PC de entrada | Intentos | Declinaciones | Aceptaciones | Grupos retirados en ese PC |
|---|---:|---:|---:|---:|
| `0x060cbe` | 201 | 199 | 2 | 401 |
| `0x06090a` | 189 | 160 | 29 | 1.040 |
| `0x060532` | 195 | 144 | 51 | 1.056 |
| `0x06055a` | 185 | 117 | 68 | 603 |
| `0x060576` | 381 | 116 | 265 | 1.084 |
| `0x060544` | 175 | 105 | 70 | 375 |

Los grupos por PC pueden superar las aceptaciones de ese PC porque también se alcanza la cabeza mediante continuación interna desde otro grupo. El perfil no discrimina qué guard causa cada declinación ni cuántos intentos llegan a la preparación de direcciones o al switch. El dato soporta revisar el coste de las entradas sin case; no permite multiplicarlas sin más por un coste SH-2 constante.

En F5, nueve interiores de `0x6090a` (`0x6090e`, `0x60912`, `0x60914`, `0x60916`, `0x6091a`, `0x6091c`, `0x6091e`, `0x60922`, `0x60926`) reciben 166 intentos cada uno. En F6, once interiores reciben 164 cada uno: dos tras `0x605e6` y nueve entre `0x60a3e` y `0x60a5e`. Las tablas completas por PC se conservan junto a cada validación.

## Identidad y separación del perfil original

- Checkpoint base: `808d2ea8141cf960d965a2dd16e493b5a01f7258`.
- `pins.json` original: `ef2f4be0d8ef6d15adfc6db5b81e828e0ac2c57ae887f3b76f34409da9ed8c2d`.
- Puerta V1 `er_local_fast.inc`: `28eb8d8972d288370e2e34a9a394a1696c2919dfeb618a58442f33cb68139ba4`.
- Kernel V1 `er_native_objects.inc`: `463848f703e69cb1689aab3b7071c6d9c4746929851b5844dfba7ee7a5ee6ded`.
- Replay original sin instrumentar: `4f425560ccc6f97b98972c27e136d7dd8829d87a68fd4917b4e3faebafb375df`.
- Perfil control: `e7ae0c7838b5fb7dd493103ad345b1e50b725f1994b93c18101a14cb1bedf90c`.
- Perfil V1: `a2646d51e6a80181e14d942b7dc9dbe058627d601164eca60f1a180d8e9c8abe`.

Cada variante tiene un manifiesto explícito propio. El builder verifica los 57 archivos base fijados y los fixtures, copia el código CPU en una carpeta diagnóstica y aplica sólo los deltas que constan en ese manifiesto. El runner llama al validador original del replay control, conserva sus expectativas de estado y escribe contadores en sidecars. La instrumentación no cambia el stdout del replay. Las ocho piezas del paquete portable siguen idénticas a `PORTABLE_FILES_SHA256.json`; todos los inputs declarados de ambos builds se revalidaron sin cambios al cerrar este informe.

La comparación de los contadores originales es aplicable al perfil control. Los contadores V1 tienen un esquema explícito postoptimización; no se han sustituido los hashes de las 34 tablas previas ni debilitado los gates originales. Este trabajo no ejecutó emuladores ni modificó el producto, el repositorio o el paquete portable.

## Reproducción

Los outputs deben ser directorios nuevos. El siguiente ejemplo usa sufijo `_rerun`; las ejecuciones ya terminadas usan `control_build`, `v1_build`, `control_results` y `v1_results` bajo `/tmp/cliffanger_region_8193/post_profile`.

```bash
for profile_tag in control v1; do
  python3 -B /workspace/scratch/8193d2d3004a/post_profile/build_post_profile.py \
    --baseline-source /workspace/scratch/5ff592c17efa/performance_recovery/work \
    --portable-tools /workspace/scratch/8193d2d3004a/profile_tools/portable \
    --variant /workspace/scratch/8193d2d3004a/post_profile/variant_${profile_tag}.json \
    --output /tmp/cliffanger_region_8193/post_profile/${profile_tag}_build_rerun
  python3 -B /workspace/scratch/8193d2d3004a/post_profile/run_post_profile.py \
    --build /tmp/cliffanger_region_8193/post_profile/${profile_tag}_build_rerun \
    --baseline-replay /tmp/cliffanger_portable_profile_8193/baseline \
    --baseline-receipt /tmp/cliffanger_portable_profile_8193/baseline_receipt.json \
    --output /tmp/cliffanger_region_8193/post_profile/${profile_tag}_results_rerun
done
```

El manifiesto V1 apunta al snapshot congelado `/tmp/cliffanger_region_8193/host/objects_v1/source/phase567/cpu`. Requiere esos archivos exactos; no toma silenciosamente la versión actual de `source`. El replay requiere los recursos de programa y fixtures del `baseline-source`.

## Evidencia

- `COMPARISON.json`: ambas identidades, todas las diferencias de contadores, hashes de las seis validaciones, ventanas, principales PCs y tramo F7 completo.
- `/tmp/cliffanger_region_8193/post_profile/control_build/build_receipt.json` y `v1_build/build_receipt.json`: inputs, comandos, deltas de instrumentación y outputs.
- `/tmp/cliffanger_region_8193/post_profile/{control_results,v1_results}/summary.json`: cierre de las tres fases y garantía de inputs sin cambios.
- Cada subdirectorio `f7`, `f5`, `f6`: `validation.json`, `profile.post_counts.json`, `profile.native_pcs.tsv`, estado final y ERB final de perfil y oráculo.

Una medición nativa de otra variante debe identificarse y validarse por separado. V3 pretende conservar la misma política de admisión, pero estos resultados sólo demuestran la ejecución de los bytes V1 identificados arriba.
