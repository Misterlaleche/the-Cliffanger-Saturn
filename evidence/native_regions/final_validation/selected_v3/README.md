# Validación final seleccionada: V3 actor_words sin filtro

**Todos los gates asignados pasan sobre los bytes definitivos V3**, con el selector de cabezas ausente. La fuente permaneció congelada y sin cambios.

| Gate | Resultado |
|---|---|
| Tests originales | 193/193, 42/42 módulos |
| Contrato original | 7/7 configuraciones |
| Contrato nuevo de objetos | 3/3 configuraciones, mismo probe RED/GREEN |
| Replay disabled | 1.920 estados exactos, cero grupos nativos |
| Perfil final | 1.920 estados exactos; todos los contadores/PCs idénticos a V1 |

## Identidad de la selección

| Archivo | SHA256 |
|---|---|
| `er_local_fast.inc` | `28eb8d8972d288370e2e34a9a394a1696c2919dfeb618a58442f33cb68139ba4` |
| `er_native_objects.inc` | `79b6f2e3c352906a31982d231413d5c5574b825a4dcd7f2a2d1e9d230889a852` |

`phase567/cpu/er_native_object_heads.inc` está ausente. El manifiesto de perfil `post_profile/variant_final.json` contiene sólo los dos deltas anteriores. Los resultados V4 y V5 no se presentan como gates de esta identidad final.

## Contratos

El probe nuevo mantiene SHA256 `017dabcd71d42872e84b28b55f91524bc76828d08fa764aa6823b5b7226cbaf9`. El contrato original incluido mantiene `c26b9f6c55ca591a6a9027c5cc456cc2bc0be48db76d376bb8fe70293774050f`. No se modificaron expectativas.

| Configuración nueva | Casos de objetos | Admisiones | Casos de prioridad callback | Casos pending |
|---|---:|---:|---:|---:|
| default | 5 | 0 | 21 | 10 |
| trusted | 8 | 2 | 21 | 16 |
| disabled | 8 | 0 | 21 | 16 |

Las dos admisiones trusted corresponden a la publicación privada y su restitución, y ejecutan `0x6090a` mediante la ruta real `er_fast`/`er09_run`. Las reinstalaciones públicas con el mismo o distinto callback revocan el kernel. Uninstall, null, disable, prioridad de callbacks y rutas pending conservan sus expectativas, junto al CPU/Board raw comparado contra la referencia genérica.

## Disabled y perfil

Disabled produce exactamente el mismo binario que V1 disabled (`e176b5335d978282ba7a6daeced774a529be0075fa29c6b4b720bbe8cc38b5c3`), pasa las tres ventanas de 640 estados y no ejecuta grupos.

El perfil final coincide con el oráculo original en 1.920 estados. Sus seis archivos de contadores y PCs —dos por fase— son idénticos byte por byte a V1. En F7 mantiene 29.155 intentos, 25.008 declinaciones, 4.147 aceptaciones y 23.182 grupos. F5 mantiene 12.168 / 8.091 / 4.077 / 27.602; F6, 12.512 / 8.429 / 4.083 / 24.982.

El detalle y la comparación con el control compacto están en `post_profile/FINAL_RESULTS.md` y `post_profile/FINAL_COMPARISON.json`. Son recuentos host, no medidas de ciclos ni tiempo Saturn. El remapeo opcional de fuentes está documentado y probado en `post_profile/PORTABILITY.md`.

## Integridad y evidencia

El cierre revalidó 308 fuentes del runner original, los 42 hashes de logs, los inputs de contratos/builds y las ocho piezas del paquete portable original. Todos los gates pasaron y todos sus inputs permanecieron sin cambios.

`FINAL_VALIDATION.json` contiene identidades, salidas de cada configuración y rutas/hash de los siete recibos. Los outputs íntegros están bajo `/tmp/cliffanger_region_8193/final_selected_v3/`:

- `final_original_tests`: 42 logs, `source_before.json` y `summary.json`.
- `final_original_contract`: siete compilaciones/ejecuciones y `receipt.json`.
- `final_object_contract`: tres compilaciones/ejecuciones y `receipt.json`.
- `final_disabled_build` / `final_disabled_windows`: build y tres ventanas completas.
- `final_profile_build` / `final_profile_results`: variante explícita final, contadores y oráculo.

No se ejecutaron emuladores ni se modificaron fuentes del producto, fixtures o expectativas en esta validación.
