# Perfil final V4: filtro exacto de cabezas

**PASS en F7, F5 y F6**, con 1.920 estados completos idénticos al oráculo fijo: 40 jobs de calentamiento y 600 medidos por fase. La comparación con V1 muestra exactamente dos cambios de contador: disminuyen los intentos y las declinaciones del helper. Los fetches de opcode y extensión, entradas genéricas, resoluciones EA, datos nativos, aceptaciones y grupos permanecen idénticos.

| Fase | Intentos V1 → V4 | Declinaciones V1 → V4 | Intentos eliminados | Aceptaciones V4 | Grupos V4 |
|---|---:|---:|---:|---:|---:|
| F7 | 29.155 → 5.548 | 25.008 → 1.401 | 23.607 | 4.147 | 23.182 |
| F5 | 12.168 → 5.490 | 8.091 → 1.413 | 6.678 | 4.077 | 27.602 |
| F6 | 12.512 → 5.529 | 8.429 → 1.446 | 6.983 | 4.083 | 24.982 |

Los intentos eliminados coinciden exactamente con las entradas V1 a direcciones sin `case`. V4 presenta **cero intentos sin case** en las tres fases. Además, todas las filas por PC de las cabezas implementadas —intentos, declinaciones, aceptaciones y grupos— son idénticas a V1. En F7 desaparecen también los 15.167 intentos del tramo no implementado `0x60640–0x60722`.

La instrumentación cuenta llamadas al helper antes de su guard global. El filtro se ejecuta fuera del helper, por lo que su coste de lookup no está incluido en estos contadores. Estos datos prueban que el filtro evita las llamadas fallidas previstas y conserva el trabajo admitido; la ganancia Saturn requiere el benchmark nativo por separado.

## Identidad exacta

| Entrada V4 | SHA256 |
|---|---|
| `phase567/cpu/er_local_fast.inc` | `951d8a544fa0c704bbd10e53cc8c6784d8afafd796b279028450b95d30526e9c` |
| `phase567/cpu/er_native_objects.inc` | `79b6f2e3c352906a31982d231413d5c5574b825a4dcd7f2a2d1e9d230889a852` |
| `phase567/cpu/er_native_object_heads.inc` | `2d5c7567279c03d6845d74c40f63df420860c7e3063eb9ea03ec8e2c5bd97776` |

La variante usa `variant_v4.json`, una extensión explícita del manifiesto V1 con estos tres deltas fijados. El builder y el runner son los mismos que V1, sin cambios; se revalidaron sus 70 inputs declarados y las ocho piezas del paquete portable. Se conservan los hashes fijos del esquema, stream completo, stream medido, estado final y ERB final. No se cambiaron gates de validación, expectativas del oráculo ni tablas originales.

## Evidencia y reproducción

- `V4_COMPARISON.json` contiene la comparación completa, todas las filas por PC V4 y hashes de las seis validaciones V1/V4.
- Build: `/tmp/cliffanger_region_8193/final_v4/profile_build/build_receipt.json`.
- Cierre: `/tmp/cliffanger_region_8193/final_v4/profile_results/summary.json`.
- Detalle por fase: `/tmp/cliffanger_region_8193/final_v4/profile_results/{f7,f5,f6}/validation.json`.
- Binario V4: `b2bce902d56f60b71bbf353e0a86f4eeb632849bc6bd45e5bbf473e02b66b085`.

Los comandos siguientes requieren conservar las fuentes exactas fijadas en el manifiesto y usan directorios nuevos:

```bash
python3 -B /workspace/scratch/8193d2d3004a/post_profile/build_post_profile.py \
  --baseline-source /workspace/scratch/5ff592c17efa/performance_recovery/work \
  --portable-tools /workspace/scratch/8193d2d3004a/profile_tools/portable \
  --variant /workspace/scratch/8193d2d3004a/post_profile/variant_v4.json \
  --output /tmp/cliffanger_region_8193/final_v4/profile_build_rerun
python3 -B /workspace/scratch/8193d2d3004a/post_profile/run_post_profile.py \
  --build /tmp/cliffanger_region_8193/final_v4/profile_build_rerun \
  --baseline-replay /tmp/cliffanger_portable_profile_8193/baseline \
  --baseline-receipt /tmp/cliffanger_portable_profile_8193/baseline_receipt.json \
  --output /tmp/cliffanger_region_8193/final_v4/profile_results_rerun
```
