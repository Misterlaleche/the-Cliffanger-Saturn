# Validación independiente final V4

**PASS: 193/193 tests originales en 42/42 módulos; contrato original 7/7 configuraciones; contrato nuevo 3/3; replay disabled de 1.920 estados exactos; perfil V4 de 1.920 estados exactos.**

La fuente permaneció congelada y sin cambios durante todos los gates. El cierre revalidó los hashes de los tres archivos V4, los archivos fuente seguidos por el runner original, los 42 logs de módulos, todos los inputs de contratos/builds y el mismo probe de objetos usado en RED y GREEN.

## Contrato de admisión

El probe nuevo mantiene SHA256 `017dabcd71d42872e84b28b55f91524bc76828d08fa764aa6823b5b7226cbaf9`. Incluye el contrato original sin cambios (`c26b9f6c55ca591a6a9027c5cc456cc2bc0be48db76d376bb8fe70293774050f`). Trusted ejecuta exactamente las dos admisiones previstas, en `0x6090a`; default y disabled ejecutan cero. Se preservan las comprobaciones de reinstalación pública con el mismo o distinto callback, revocación, uninstall, null, prioridad de callbacks y rutas pending, junto al estado CPU/Board contra la referencia genérica.

## Disabled y perfil

Disabled coincide con el oráculo original en 1.920 estados completos, no ejecuta ningún grupo y produce el mismo binario que disabled V1: `e176b5335d978282ba7a6daeced774a529be0075fa29c6b4b720bbe8cc38b5c3`.

El perfil V4 conserva exactamente todos los contadores V1 excepto intentos y declinaciones del helper. Ambos disminuyen por el número exacto de entradas V1 sin case: F7 23.607, F5 6.678, F6 6.983. Quedan cero entradas sin case; las filas de todas las cabezas implementadas permanecen iguales. Detalle: `post_profile/V4_RESULTS.md` y `post_profile/V4_COMPARISON.json`.

Estos son gates host para los bytes V4 documentados. El benchmark nativo y cualquier futura variante V5 necesitan sus propias identidades y evidencia.

## Rutas y recibos

`FINAL_VALIDATION.json` conserva la identidad completa, resultados de cada configuración, rutas y hashes de los siete recibos. Los outputs íntegros están bajo `/tmp/cliffanger_region_8193/final_v4/`:

- `original_tests`: 42 logs, inventario de fuentes y `summary.json`.
- `original_contract`: siete compilaciones/ejecuciones y `receipt.json`.
- `object_contract`: tres compilaciones/ejecuciones y `receipt.json`.
- `replay_disabled`, `replay_disabled_windows`: build, tres ventanas, estados finales y ERB.
- `profile_build`, `profile_results`: variante explícita V4, contador por fase/PC y oráculo completo.

No se modificaron fuentes, fixtures, expectativas originales ni emuladores en esta tarea.
