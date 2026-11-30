# Auditoría provisional independiente de run03

**Estado: PROVISIONAL / PENDING.** No es una aceptación final de campaña y no se ha emitido `passed:true`. El objeto de esta auditoría es el prefijo finito de un único arranque de R06, con título, selección y F1–F5; el proceso puede haber avanzado después de los cortes aquí fijados.

Recibo principal: `PROVISIONAL_AUDIT_RECEIPT.json`. Elaborado 2026-11-30T02:36:13.359869+00:00.

## Identidad y arranque

Base: `9d0293255f759e2ef538429827c405714d16f093`. Se verificaron de nuevo los 21 archivos fijados por el plan de run03, el backend `host_keys.so` y seis copias de infraestructura. Los 103 pins de código compilado del recibo de build coinciden con el inventario R06. El auditor no volvió a leer el árbol completo: el chequeo inicial del wrapper informa 17.594 archivos/1.556.412.246 bytes, y su comprobación final sigue pendiente.

El log acotado contiene un solo arranque de Mednafen y una sola carga del CUE. Las observaciones recorren TITLE → SELECT → STARTING → PLAY, y F1–F5 en orden. El plan no admite continuación, carga de estados, inicialización diagnóstica, cambio de bytes de estados ni escritura de memoria emulada. La tecla de carga está desasignada. Los eventos observados pertenecen a la whitelist del transporte congelado. El avance rápido 10, sonido 1 y compresión de capturas gzip 0 corresponden al plan autorizado.

El BIN y ELF se reutilizan deliberadamente del build ordinario de run02, pero sus hashes se comprobaron otra vez para run03. No se importaron observaciones, ACK, estados de partida ni capturas de run02.

## Cortes exactos

| Archivo | Bytes del prefijo completo | SHA-256 |
|---|---:|---|
| `live_events.jsonl` | 21215143 | `17f08567b26d23d7f3a479d29f99412af2aa3fbdb9f0588a27109108a55aee2d` |
| `native/run.log` | 2351314 | `eac8d4b7b091c46e5b9a872e4b0ec9deb667a67ce359a38f50f15ce1b7d7d282` |
| `observations.jsonl` | 22315888 | `dbb10ca2d5be2260e983620ec2cab981cedd51217e8296c8877ec907a1895569` |
| `continuity_milestones.jsonl` | 20270 | `72c56cd2b1423604ba0052e818710533fd1e1a9cb82cce2933a318e1833ce318` |
| `visual_brackets.jsonl` | 150326 | `850a58617f94cf22caad7b2ec602be0850781ceedc59d8187a32f971dea3592a` |

Los tres journals se fijaron por tamaño antes de leer y sus límites terminaban en líneas completas. Los manifiestos de hitos/imagen también quedaron fijados por bytes y SHA. Sus cortes son independientes y no representan una fotografía simultánea del proceso.

Se reconciliaron 24653 tripletas completas intent/submitted/delivered más el evento inicial programado: ACK 1…24654 coincide exactamente con 24654 entregas del log. Una petición F5, ID 17017, quedó pendiente de envío justo en el corte; una lectura posterior separada documentada en el recibo la encontró enviada y confirmada como ACK 24655. No se alteraron por ello los límites ni conteos principales.

El prefijo contiene 8481 observaciones: 8464 válidas y 17 previas al código de aplicación cargado. No aparecen estados inválidos posteriores ni regresiones de Board, vídeo o presentación; tampoco demo, pausa o panel diagnóstico. Su última observación es F5 tick 61588, presentado 61588, video 190836, host 2564,180624247 s. La ausencia de errores sólo se refiere al prefijo examinado.

## Estados primarios y presentación

Se verificaron siete primarios originales: tamaño, SHA, archivo ordinario, descompresión y coincidencia de todos los campos decodificados con la observación almacenada. Para las cinco fases activas se leyó además directamente `frame_state.valid=1` y su tick exacto, cubriendo los campos que no exporta el NativeReader. Las escenas originales coinciden con los selectores y ordinales de las fases.

| Hito | Board | Presentado | Ancla inicial de fase | Video | PNG asociado |
|---|---:|---:|---:|---:|---|
| fresh_title | 0 | 0 | — | 38 | `game-0000.png` |
| selection | 0 | 0 | — | 69 | `game-0001.png` |
| F1 | 198 | 196 | 175 | 839 | `game-0002.png` |
| F2 | 11804 | 11803 | 11790 | 14326 | `game-0004.png` |
| F3 | 27404 | 27403 | 27396 | 74155 | `game-0011.png` |
| F4 | 37589 | 37588 | 37582 | 111752 | `game-0016.png` |
| F5 | 54096 | 54095 | 54084 | 166096 | `game-0023.png` |

Para cada fase activa, la presentación cruza el tick ancla de la primera observación. Cada PNG tiene hash exacto y un intervalo documentado entre el F5 anterior y el posterior; los siete F5 posteriores también se reparsaron y coinciden con sus registros. Esto verifica la vinculación y el progreso de presentación, sin exigir igualdad entre Board y el tick presentado. No constituye una comparación exhaustiva de píxeles con el arcade ni evidencia sonora grabada.

## Pendiente de aceptación

F6, F7, secuencia original de ending/créditos y escena 0x78 presentada; FINISHED después del reset original; regreso a selección y segunda F1 con al menos 300 ticks; liberación de botones, ACK de salida y exit 0; resultados terminales e identidades de entrada/fuentes antes y después. El protocolo está en `PROTOCOLO_FINAL_RAW.md`.

No se ejecutó emulador, benchmark ni pruebas del proyecto durante esta auditoría. No se modificaron el run, su harness, el juego, las entradas o Git. Sólo se escribieron los recibos de este directorio.

## Recibos vinculados

- `identity_prefix.json`: 9209 bytes, SHA-256 `825d05ded6d69a9148138f570ea836c3bc8df8bb09adddce843dae44594b3863`.
- `raw_primary_prefix.json`: 22058 bytes, SHA-256 `36a3e9cb36210ed36372ffe9b06457ad4c31c5fbc70a7724cb91ed40f02c9c1a`.
- `journal_prefix.json`: 20295 bytes, SHA-256 `817d3c90489487330e35aa871eab63e6991a654527130edeb82ba9f5ed58e332`.
