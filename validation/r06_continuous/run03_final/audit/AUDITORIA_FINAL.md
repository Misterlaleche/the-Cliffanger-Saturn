# Auditoría final independiente — R06, run03

**ACEPTADA: una ejecución nativa continua desde el arranque normal, F1–F7, final original, regreso a selección y nueva F1.** Revisión concluida el 2026-11-30T03:01:54.975049+00:00.

La aceptación se limita a este recorrido del binario Saturn original en Mednafen. No combina estados de run01/run02, no acredita una prueba en Saturn físico ni una partida con un solo crédito. Las entradas de ataque, salto, crédito y START fueron las del controlador ordinario.

## Identidad y salida

Base `9d0293255f759e2ef538429827c405714d16f093`. Se volvieron a comprobar los 21 inputs y 11 copias de código del observador, junto al backend y los recibos. El wrapper congelado comparó antes y después 17.594 archivos R06, 1.556.412.246 bytes: ambos controles coinciden. El auditor vinculó esos controles y no afirma haber repetido el hash completo del árbol.

El proceso terminó con exit 0, sin fallo, después de 3650,462155825 segundos de host (aproximadamente 60 min 50,46 s). Ambos resultados originales tienen passed=true y failure=null. Se conciliaron 34.899 tripletas completas de entrada, un evento inicial y ACK 1–34900; no quedan entradas pendientes ni teclas mantenidas antes de la salida SDL_QUIT. Se registraron 12.013 observaciones, de las cuales 17 corresponden al preboot anterior al código cargado. Sólo aparece un arranque y una carga de disco.

No hubo cargas de savestate, inicialización diagnóstica, escritura de RAM por el observador ni ruta artificialmente acotada. Los prefijos provisionales permanecen byte a byte intactos. Los únicos resets de la secuencia ocurrieron al iniciar la segunda partida: Board 92112→85 y presentación 92111→158; el reloj de vídeo siguió avanzando.

## Hitos de cierre comprobados en estados originales

| Hito | Board | Presentado | Vídeo | Evidencia |
|---|---:|---:|---:|---|
| F7 activa |75117|75117|232582|Snapshot válido, escena 8/24/24|
| Inicio del final |84047|84045|260389|Snapshot válido, escena 20/24/28|
| Fin, escena 0x78 |90716|90714|267088|Snapshot válido y presentación posterior al ancla 90662|
| FINISHED |92112|92111|268581|Snapshot válido; escena original reseteada 0/0/0, clear 1|
| Selección de nueva partida |92112|92111|268641|Pantalla SELECT observada después de FINISHED|
| Inicio de nueva partida |92112|92111|268733|Pantalla STARTING y entradas START/liberación registradas|
| Nueva F1 cualificada |318|315|269383|View mostrado válido, PNG de STAGE1|
| Última observación |341|338|269407|View mostrado válido y presentación en avance|

Las siete fases aparecen en orden. Los 15 primarios originales se decodificaron independientemente a lo largo de los recibos encadenados, y sus bytes anteriores se comprobaron sin cambios. Se verificaron los 57 PNG y 56 archivos after_image únicos. Las dos últimas imágenes comparten legítimamente un único after-F5 con el mismo SHA.

## Salvedad raw resuelta: snapshot productor frente a imagen presentada

El primario de nueva F1 (Board 318) contiene el snapshot productor en escritura: valid=0 y ticks 317. El after-F5 final (Board 341) también tiene valid=0/ticks 340. **No se presentan como snapshots completos.**

El original auxiliar 12005_3646.746.mc0 acredita nueva F1 con snapshot válido en tick 160, escena 8/8/0. En las dos capturas posteriores, el View realmente mostrado tiene valid=1 y source_tick 315/338, igual a displayed_tick, con menú desactivado. Se verificó en R06 que video_reset borra todos los Views; video_world sólo construye un View desde un snapshot válido, y VBlank sólo publica el View válido identificado por el tag mostrado. Por tanto la presentación después del tick 300 está acreditada aunque el productor esté preparando el siguiente snapshot. Los PNG muestran la nueva STAGE1 y el estado CD nativo indica la pista 2 reproduciéndose. Esta resolución utiliza los bytes existentes y el diseño original; no modifica el juego, el observador, sus entradas o los criterios de ejecución.

## Archivos de aceptación

- `FINAL_AUDIT_RECEIPT.json`: decisión global y hashes de ambos resultados.
- `identity_final.json`: identidad final de inputs, copias, BIN/CUE/ELF y controles de fuentes.
- `raw_terminal_final.json`: raw del final, imágenes, View mostrado y ancla adicional de nueva F1.
- `journal_final.json`: reconciliación terminal de entradas, ACK, observaciones y salida.
- Los recibos provisionales preservan los límites intermedios y su cadena de SHA.

Resultados originales:

- continuity_result.json — SHA256 `7fa605d75fc949d7adf42e5391b66e2e30400424a0617babef4b0fd5e348d81e`.
- controller_result.json — SHA256 `8bb20cd7ac7db62cf603f7fc74c79a85c52c2da78a792a8f8ade1d148f920850`.

El sonido estuvo habilitado; no se declara equivalencia audiovisual exhaustiva. La duración de host y la compresión 0 de las capturas no constituyen una medida de FPS ni una mejora de rendimiento nativo. Durante esta auditoría no se ejecutó emulador, pruebas o benchmark, ni se modificaron run03, harness, juego o Git.
