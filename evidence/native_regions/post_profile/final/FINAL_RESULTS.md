# Perfil final seleccionado: V3 actor_words sin filtro

**PASS en F7, F5 y F6**: 1.920 estados completos idénticos al oráculo fijo, con 40 jobs de calentamiento y 600 medidos por fase. Los dos archivos de contadores de cada fase (`profile.post_counts.json` y `profile.native_pcs.tsv`) son **idénticos byte por byte a V1**. Se conservan todos los intentos, declinaciones, aceptaciones, grupos, fetches, resoluciones EA y solicitudes de datos nativos.

La variante final tiene exactamente dos deltas: puerta de ejecución y kernel de objetos. No contiene `er_native_object_heads.inc` ni su filtro. Los perfiles V4/V5 permanecen como experimentos separados.

## Contadores finales

| Contador | F7 | F5 | F6 |
|---|---:|---:|---:|
| Entradas `er_fast` | 280.446 | 272.365 | 205.153 |
| Entradas `er09_run` | 80.074 | 65.645 | 50.935 |
| Entradas `er09_instruction` | 499.477 | 411.431 | 560.802 |
| Palabras de opcode genérico | 504.277 | 411.431 | 560.802 |
| Palabras de extensión genérica | 357.518 | 332.037 | 421.642 |
| Resoluciones EA | 275.644 | 218.372 | 288.305 |
| Intentos del helper nativo | 29.155 | 12.168 | 12.512 |
| Declinaciones del helper nativo | 25.008 | 8.091 | 8.429 |
| Aceptaciones del helper nativo | 4.147 | 4.077 | 4.083 |
| Grupos nativos ejecutados | 23.182 | 27.602 | 24.982 |

## Reducción frente al control compacto

| Trabajo genérico eliminado | F7 | F5 | F6 |
|---|---:|---:|---:|
| Entradas a `er09_instruction` | 91.645 | 104.100 | 92.178 |
| Palabras de opcode | 91.645 | 104.100 | 92.178 |
| Palabras de extensión | 81.085 | 85.167 | 82.818 |
| Resoluciones EA | 38.814 | 42.563 | 41.662 |

El despacho exterior y las entradas a `er09_run` permanecen iguales al control. Los fetches genéricos se cuentan por `ER09_FETCH16`; las lecturas de datos ROM del kernel permanecen separadas. Las aceptaciones pueden ejecutar varios grupos y no equivalen a una sola instrucción.

El perfil final conserva también los intentos a PCs sin case: 23.607 en F7, 6.678 en F5 y 6.983 en F6. Es coherente con la selección final sin filtro. Estos recuentos describen trabajo host y cobertura de ejecución; no son porcentajes de tiempo ni ciclos SH-2.

## Identidad

| Entrada final | SHA256 |
|---|---|
| `phase567/cpu/er_local_fast.inc` | `28eb8d8972d288370e2e34a9a394a1696c2919dfeb618a58442f33cb68139ba4` |
| `phase567/cpu/er_native_objects.inc` | `79b6f2e3c352906a31982d231413d5c5574b825a4dcd7f2a2d1e9d230889a852` |

- Manifiesto: `variant_final.json`; exactamente dos entradas en `source_changes`.
- Pins originales: `ef2f4be0d8ef6d15adfc6db5b81e828e0ac2c57ae887f3b76f34409da9ed8c2d`.
- Binario final instrumentado: `0de1f8d183091e1d23c77aac7d0d749cc74a57ae4e01254c1cc63d7b0993798e`.
- Builder con remapeo portable: `64e25ba5720c560920306f02d1a300ff7044dc8cfd4dc88f0b65cb9d78ec4a4c`.

El runner conserva el esquema original, streams completo y medido, estado final, ERB final, tick terminal y activación. Los 69 inputs declarados por el build permanecen idénticos. El paquete portable original y sus expectativas no se modificaron.

## Evidencia y reproducción

`FINAL_COMPARISON.json` conserva todas las filas por PC, las identidades, los hashes de las nueve validaciones control/V1/final y las diferencias exactas frente al control. Los outputs completos están en `/tmp/cliffanger_region_8193/final_selected_v3/final_profile_build` y `final_profile_results`.

```bash
python3 -B /workspace/scratch/8193d2d3004a/post_profile/build_post_profile.py \
  --baseline-source /workspace/scratch/5ff592c17efa/performance_recovery/work \
  --portable-tools /workspace/scratch/8193d2d3004a/profile_tools/portable \
  --variant /workspace/scratch/8193d2d3004a/post_profile/variant_final.json \
  --variant-source-root /workspace/scratch/8193d2d3004a/source \
  --output /tmp/cliffanger_region_8193/final_selected_v3/final_profile_build_rerun
python3 -B /workspace/scratch/8193d2d3004a/post_profile/run_post_profile.py \
  --build /tmp/cliffanger_region_8193/final_selected_v3/final_profile_build_rerun \
  --baseline-replay /tmp/cliffanger_portable_profile_8193/baseline \
  --baseline-receipt /tmp/cliffanger_portable_profile_8193/baseline_receipt.json \
  --output /tmp/cliffanger_region_8193/final_selected_v3/final_profile_results_rerun
```

El argumento opcional `--variant-source-root` permite elegir otra raíz final o snapshot que conserve los SHA del manifiesto. No reescribe el manifiesto ni relaja los hashes. La prueba de reubicación y los controles negativos están en `PORTABILITY.md` y `PORTABILITY_RESULT.json`.
