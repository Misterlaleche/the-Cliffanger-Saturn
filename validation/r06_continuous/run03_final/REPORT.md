# R06: campaña continua completa y nueva partida — run03

**VALIDACIÓN ACEPTADA.** Una única ejecución nativa de Mednafen completó el arranque frío, las siete fases en orden, los créditos originales y su escena final `0x78`, la pantalla FINISHED, el regreso a SELECT y una nueva F1 activa y presentada después del umbral de 300 ticks. El proceso terminó con código 0 y ambos resultados originales tienen `passed=true`, sin fallo. La auditoría independiente final acepta este recorrido y vincula los hashes de esos dos resultados. [Decisión y alcance](audit/FINAL_AUDIT_RECEIPT.json) · [Informe independiente](audit/AUDITORIA_FINAL.md).

El juego es el **R06 original identificado**; se utilizó el mismo BIN y ELF que en run02. No se integraron cambios de producto para conseguir este cierre. El recorrido usó controles ordinarios, incluidas monedas y continues: no es una prueba con un solo crédito. Run01 y run02 permanecen como intentos incompletos separados y no aportan estados a run03.

## Resultado observado

| Dato | Resultado |
| --- | --- |
| Duración registrada por el controlador | 3650,4621558250074 s de host: aproximadamente 60 min 50,46 s |
| Observaciones/F5 registrados | 12.013; 17 corresponden al preboot anterior a la aplicación cargada |
| Entradas conciliadas | 34.899 tripletas intent → submitted → delivered, más un evento inicial |
| Entregas nativas | ACK 1…34900, sin huecos ni entradas pendientes al cierre |
| Teclas al salir | Todas liberadas antes de SDL_QUIT |
| Proceso | Un arranque y una carga de disco; caché Full; salida 0 y quit reconocido |
| Nueva F1 al cualificar el umbral | Board 318, presentado 315 |
| Última observación posterior | Board 341, presentado 338 |
| Fuentes antes y después | 17.594 archivos, 1.556.412.246 bytes; `all_match=true` |

Los tiempos son los de esta ejecución de host con su configuración de observación. No son una medida de FPS de Saturn ni una comparación de rendimiento con el arcade. El [resumen del controlador](controller_summary.json) está identificado como **derivado**: conserva los campos del resultado y del resumen de protocolo, y sustituye la lista de 10.758 eventos del controlador por sus conteos. El original íntegro de 4.804.927 bytes fue el utilizado por la auditoría y queda conservado en la evidencia privada; este resumen no lo reemplaza para verificar el cierre.

## Recorrido acreditado

Los valores siguientes proceden directamente de los 15 registros completos del [journal de hitos](continuity_milestones.jsonl). Son los instantes en los que el monitor cualificó cada hito; no se exige igualdad entre Board y presentación ni con los ticks de otra partida.

| Hito | Tick de Board | Tick presentado | Segundos de host |
| --- | ---: | ---: | ---: |
| Título fresco | 0 | 0 | 11,435 |
| Selección inicial | 0 | 0 | 11,888 |
| F1 activa | 198 | 196 | 23,369 |
| F2 activa | 11804 | 11803 | 200,008 |
| F3 activa | 27404 | 27403 | 994,279 |
| F4 activa | 37589 | 37588 | 1503,030 |
| F5 activa | 54096 | 54095 | 2227,522 |
| F6 activa | 61864 | 61863 | 2570,998 |
| F7 activa | 75117 | 75117 | 3152,529 |
| Inicio del cierre original | 84047 | 84045 | 3547,505 |
| Fin: escena 0x78 presentada | 90716 | 90714 | 3623,421 |
| FINISHED | 92112 | 92111 | 3637,562 |
| SELECT de nueva partida | 92112 | 92111 | 3638,192 |
| STARTING de nueva partida | 92112 | 92111 | 3639,543 |
| Nueva F1 cualificada | 318 | 315 | 3649,093 |

La escena final original se identificó mediante modo `0x14`, selector 24, ordinal 28 y clave `0x78`. Hubo avance de presentación posterior al ancla observada en esa escena. Después apareció FINISHED con `confirmed_clear=1` y modo/selector/ordinal originales borrados a `0/0/0`. La secuencia de START, liberación y nuevo START enlaza esa pantalla con SELECT, STARTING y la nueva F1. Un regreso a TITLE por game over no habría satisfecho estas condiciones. [Auditoría de journals](audit/journal_final.json).

Los resets de tick observados son los de la nueva partida: Board `92112→85` durante STARTING y presentación `92111→158` al entrar en PLAY de F1. Los relojes de host y vídeo siguieron avanzando. La última F1 alcanza el umbral en `318/315` y continúa hasta la captura final `341/338`.

## Presentación: salvedad comprobada en los bytes originales

En las capturas de nueva F1 con Board 318 y 341, el productor estaba preparando el siguiente snapshot: `frame_state.valid=0`, con ticks 317 y 340. **Esos snapshots en escritura no se declaran completos.**

La auditoría encontró un snapshot válido de la nueva F1 en tick 160, escena `8/8/0`. En las capturas posteriores, el View realmente mostrado era válido, tenía `source_tick=315/338` y coincidía con el tick presentado, con el menú desactivado. La fuente R06 confirma que el reset vacía los Views, que se construyen desde snapshots válidos y que VBlank publica el View válido identificado por el tag mostrado. Esto acredita la presentación posterior al tick 300 mientras el productor continúa trabajando. El análisis conserva y explica los bytes originales; no modifica el juego, el observador ni sus criterios. [Comprobación raw terminal](audit/raw_terminal_final.json) · [Explicación independiente](audit/AUDITORIA_FINAL.md).

## Capturas nativas seleccionadas

Estas cuatro PNG se conservaron sin edición. Sus bytes, hashes, observaciones previas y posteriores se detallan en [IMAGE_SELECTION.json](IMAGE_SELECTION.json); se preservan también las líneas originales de los [registros visuales](selected_visual_captures.jsonl) y sus [intervalos F5/F9/F5](selected_visual_brackets.jsonl).

### Créditos originales

![Créditos originales del equipo, GRAPHIC DESIGNER](images/original_credits.png)

`game-0045.png`, durante los créditos, con escena completada `0x54`. Es una captura periódica revisada visualmente; no se presenta como el hito de inicio de créditos.

### Escena final 0x78

![Fin, escena original 0x78](images/credits_scene_78.png)

`game-0049.png`, vinculada al hito `presented_credits`: aparece «Fin» y el registro identifica la escena `0x78`.

### FINISHED

![Las siete fases superadas, pulsa START](images/finished.png)

`game-0052.png`: pantalla «LAS 7 FASES SUPERADAS / PULSA START», después del final original.

### Nueva F1

![STAGE 1 al comenzar una nueva partida](images/new_game_f1.png)

`game-0055.png`, vinculada a `restart_phase_one`: nueva «STAGE 1». Su F5 posterior conserva la presentación en avance.

## Identidad, configuración y protocolo

| Elemento | Identidad |
| --- | --- |
| Base R06 | `9d0293255f759e2ef538429827c405714d16f093` |
| BIN | `b096f515d76fe3f140b7515e0e104e91cce6ae9ad4fe2563fc9ab6641332b07d` |
| ELF | `c1b3628492ea217d7492116c9bd8d3c1f7c12e1bead0709e6a9b5ab54334b914` |
| CUE | `7a6d8c46894c12d04769760bc51e227414a533df49e231a493e4e05601f56afd` |
| Paquete de observación congelado | Delivery SHA-256 `ebe359f4266290babca441535d7a0c3c1dad3e12097d9fd21c9403c87bfd20e8` |
| Captura F5 | Nivel 0: gzip con DEFLATE sin compresión; conserva la envoltura |
| Sonido | Activado; sin grabación completa de audio |

El único cambio efectivo del observador respecto a run02 fue el nivel de compresión F5 de 1 a 0. El controlador, lector, cadencia y criterios permanecieron congelados. Los outputs y temporales se situaron en el volumen ejecutable separado `/dev/shm`, evitando el filesystem que agotó su espacio en run02. El nivel 0 no elimina el contenedor gzip; no se usó el nivel -1.

La auditoría volvió a verificar los 21 inputs, las 11 copias de código del observador, el backend y los recibos de identidad. El wrapper congelado realizó la comparación completa de fuentes antes y después; el auditor vinculó esos controles y no afirma haber repetido por segunda vez el hash entero del árbol. Se decodificaron los 15 primarios mediante recibos encadenados y se verificaron los 57 PNG y 56 after-F5 únicos. Las dos imágenes finales comparten legítimamente el mismo after-F5. [Identidad final](audit/identity_final.json).

No se usaron cargas de savestate, inicialización diagnóstica, una ruta acotada ni escritura de RAM por el observador. Las capturas F5 son archivos de observación originales, no puntos de reanudación de la partida. Los prefijos intermedios de journals conservan sus SHA y enlazan con el cierre terminal sin sustituir ni coser estados.

## Intentos anteriores, conservados por separado

**Run01 — INCOMPLETE.** El entorno se perdió después de observar F6. No se estableció la causa de la sustitución del entorno; no se atribuye a un defecto del juego, OOM ni una duración máxima fija. [Recibo de interrupción](../run01_interrupted/interruption_receipt.json).

**Run02 — INTERRUPTED_INCOMPLETE_ENOSPC.** Alcanzó el cierre original y su última observación aceptada fue Board 87752, display 87750, escena `0x6c`. El guardado de la siguiente captura y los resultados finales fallaron por falta de espacio. No acreditó `0x78`, FINISHED ni nueva F1. [Diagnóstico conservado](../run02_interrupted/RUN02_ENOSPC_DIAGNOSIS.json).

Run03 es una ejecución nueva e independiente, no una continuación de esos intentos. La identidad real del juego se establece por la base y los hashes; la etiqueta histórica «R07» del disco no convierte este build en otra revisión.

## Evidencia y alcance de la aceptación

El [resultado combinado original](continuity_result.json) y la [decisión independiente](audit/FINAL_AUDIT_RECEIPT.json) vinculan estos resultados:

- `continuity_result.json`, 8.247 bytes: `7fa605d75fc949d7adf42e5391b66e2e30400424a0617babef4b0fd5e348d81e`.
- `controller_result.json` original, 4.804.927 bytes: `8bb20cd7ac7db62cf603f7fc74c79a85c52c2da78a792a8f8ade1d148f920850`.

[EVIDENCE_SHA256.json](EVIDENCE_SHA256.json) identifica los resultados, journals completos y fuentes de evidencia utilizados aquí. [CONTENTS_SHA256.json](CONTENTS_SHA256.json) identifica los archivos de este payload público, salvo el propio manifiesto. Los recibos provisionales y el recibo de copia local conservan su estado histórico; la decisión global final es `FINAL_AUDIT_RECEIPT.json`.

Esta aceptación demuestra **este recorrido continuo del binario Saturn R06 en Mednafen**. No acredita una Saturn física, FPS objetivo, una partida con un solo crédito ni equivalencia audiovisual exhaustiva con el arcade. La publicación contiene texto, código de verificación y PNG seleccionadas; los resultados extensos y estados originales se conservan en la entrega privada. El payload público no contiene BIOS, ROM, BIN, ELF, savestates ni identificadores privados de almacenamiento.
