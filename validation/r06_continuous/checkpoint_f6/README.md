# Continuidad R06 — checkpoint hasta F6

**Estado: RUNNING / resultado final PENDING.** Instantánea iniciada en `2026-11-29T23:55:11.911957+00:00` (UTC). La partida nativa continua `run01` sigue en ejecución; este checkpoint conserva progreso parcial y no acredita una campaña terminada.

El monitor ha observado el título desde arranque fresco y las fases F1 → F2 → F3 → F4 → F5 → F6, en ese orden. Su última observación incluida corresponde a F6, tick de lógica `63510`, tick presentado `63510` y `4892.967` segundos de host. Los indicadores `completed` y `failed` son ambos `false`.

## Hitos conservados

Los ticks siguientes identifican observaciones de esta ejecución, no duraciones obligatorias para futuras partidas. La calificación exige el avance de presentación definido por el monitor publicado.

| Fase | Primera observación de lógica | Hito calificado: lógica | Hito calificado: presentación |
| --- | ---: | ---: | ---: |
| F1 | 156 | 183 | 181 |
| F2 | 11790 | 11804 | 11804 |
| F3 | 27395 | 27403 | 27402 |
| F4 | 37583 | 37589 | 37589 |
| F5 | 52329 | 52340 | 52340 |
| F6 | 60104 | 60116 | 60115 |

Siguen pendientes F7, los créditos y la escena final presentada, el retorno legítimo por FINISHED y la nueva partida con F1 activa durante al menos 300 ticks. La aceptación final se determinará al terminar el mismo recorrido continuo.

## Almacenamiento operativo

El espejo operativo actual es `/dev/shm/cliffhanger-continuity/run01_live`. La copia al espejo anterior del workspace alcanzó su guarda de espacio libre de 25 MiB; la reubicación del espejo permite conservar evidencia periódica sin consumir el escaso espacio restante. Este incidente de almacenamiento no fue un fallo de la partida. El recorrido nativo continúa en `/tmp/cliffhanger-continuity/run01`.

## Procedencia y alcance

Se conserva la base R06 `9d0293255f759e2ef538429827c405714d16f093` y el harness previamente publicado en esta rama. El padre de este checkpoint es `c19844db99b6bfd9d9ac75582d02d39b8d238da4`. La preparación de este checkpoint sólo leyó las tres fuentes indicadas y escribió su staging en `/dev/shm`; no intervino sobre el juego ni sus procesos.

`continuity_milestones.jsonl` incluye únicamente un prefijo con líneas completas. Los dos JSON son lecturas completas válidas; cada archivo tiene su instante de captura y su identidad SHA-256 en `CONTENTS_SHA256.json`. Las lecturas son consecutivas, no una transacción simultánea de los tres archivos. Se conservan los bytes originales de cada lectura.

Este directorio añade sólo evidencia textual y documentación. Los registros referencian capturas F5 locales como evidencia operativa, pero no incluyen sus bytes, imágenes de disco, ROM, BIOS ni savestates. Los checkpoints anteriores de la rama permanecen intactos.
