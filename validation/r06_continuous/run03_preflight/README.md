# Run03: comprobaciones previas y arranque frío

**Estado de este checkpoint: RUNNING. La aceptación de la campaña completa sigue PENDING.**

Run03 es un nuevo proceso nativo desde arranque frío. Usa el mismo BIN y ELF R06 que run02. El directorio de salida completo y los temporales se encuentran en el volumen ejecutable separado `/dev/shm`, para aislar la nueva ejecución del disco de trabajo que agotó su espacio en run02. No se cambió el juego para esta prueba.

## Identidad y alcance

| Elemento | Identidad o condición |
| --- | --- |
| Fuente de juego | R06 `9d0293255f759e2ef538429827c405714d16f093` |
| Inventario previo | 17.594 archivos; `all_match: true` |
| BIN usado, sólo huella publicada | `b096f515d76fe3f140b7515e0e104e91cce6ae9ad4fe2563fc9ab6641332b07d` |
| ELF usado, sólo huella publicada | `c1b3628492ea217d7492116c9bd8d3c1f7c12e1bead0709e6a9b5ab54334b914` |
| Paquete congelado | 32 archivos más `delivery.json`; SHA-256 del delivery `ebe359f4266290babca441535d7a0c3c1dad3e12097d9fd21c9403c87bfd20e8` |
| Captura F5 nativa | `-filesys.state_comp_level 0`: gzip y DEFLATE sin compresión; conserva el contenedor |
| Salida | `/dev/shm/cliffhanger-continuity/run03` |
| Temporales | `/dev/shm/cliffhanger-continuity/run03_tmp` |
| Espacio registrado al arrancar | 5.146.226.688 bytes libres |

El único cambio efectivo del runtime respecto al observador de run02 es nivel de compresión 1 → 0. Se conservan el controlador, el lector, la cadencia, los controles ordinarios y los criterios de aceptación. La derivación desde los originales registra nivel 6 → 0 e invierte exactamente las adaptaciones preexistentes. El nivel 0 no equivale al nivel -1, que elimina la envoltura gzip.

El plan desactiva cargas de estado, inicialización diagnóstica y escrituras en la memoria emulada. Los créditos y continues se obtienen por controles ordinarios. La opción de avance rápido del emulador no constituye una medición de FPS del juego ni una prueba de Saturn física.

## Evidencia conservada

- `plan.json`, `native/command.json`, `source_binding_before.json` y `run03_launch.json` son copias exactas de los registros de arranque.
- `LEVEL0_INDEPENDENT_REVIEW.json` y `.md` aprueban iniciar una nueva ejecución fría. El revisor comprobó por separado las seis fuentes regeneradas y su inversión. Revisó el log exacto de las 32 pruebas del autor, sin volver a ejecutarlas.
- `FIRST_NATIVE_CAPTURE.json` documenta el título fresco y la primera F1 observada: tick de Board 198, tick presentado 196, gzip nativo de 5.002.278 bytes y datos MDFNSVST de 5.001.500 bytes. La captura binaria no forma parte de esta publicación.
- `PAYLOAD_SHA256.json` identifica cada archivo de este checkpoint, salvo el propio manifiesto, con tamaño, SHA-256 y SHA-1 de blob Git.
- El paquete inmutable está en `../tools/r06_continuity_level0/`. Sus documentos de nivel 1 y su delivery previo se preservan como historia. El delivery de nivel 0 conserva el estado previo al arranque; estos recibos externos documentan la revisión y el lanzamiento posteriores.

Run01 quedó incompleto al perderse el entorno. Run02 quedó incompleto por ENOSPC, después de entrar en los créditos originales y antes de verificar la escena 0x78, FINISHED y la nueva partida. Su diagnóstico detallado está en `../run02_interrupted/RUN02_ENOSPC_DIAGNOSIS.json` y `.md`. No se combinan observaciones entre intentos.

## Cierre todavía pendiente

La aceptación requiere una única ejecución continua: título fresco → F1, F2, F3, F4, F5, F6 y F7 → créditos originales con escena 0x78 presentada → FINISHED → SELECT → nueva F1 activa durante al menos 300 ticks, con resultados terminales y auditoría final aceptados. Este checkpoint no contiene ese resultado ni afirma fidelidad audiovisual completa, FPS objetivo o validación en hardware físico.

La publicación contiene únicamente fuentes del harness, documentación y recibos de texto. No incluye BIOS, ROM, BIN, ELF ni savestates. El proceso de juego, sus archivos y sus logs no se modificaron para preparar este checkpoint.
