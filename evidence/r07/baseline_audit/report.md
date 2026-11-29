# R07 — auditoría de base R06

Resultado: **PASS**. Verificación cerrada en `2026-11-29T11:08:14.071939+00:00`.

Base aceptada: `9d0293255f759e2ef538429827c405714d16f093` en `checkpoint/r06-rendimiento-20261129`. Se contrastaron los bytes locales con el recibo remoto final conservado; esta auditoría no consultó de nuevo el estado remoto de GitHub.

## Código y compilaciones aceptadas

- Los 14 archivos integrados de R06 y los 33 archivos acumulados de R05/R06 coinciden entre el árbol activo, el checkpoint preparado y los hashes del recibo Git final.
- Las cuatro compilaciones aceptadas —normal, F5, F6 y F7— conservan coincidencia de sus 103 entradas compiladas y 21 entradas del overlay, en cada caso.
- Coinciden todos los grupos de fuentes registrados al cerrar las pruebas R06: 48 de producción, 12 CPU, 8 core, 1 ROM, 42 módulos y 101 soportes/oráculos. Son recuentos por grupo, con solapamientos.
- Los artefactos de compilación retenidos y sus recibos coinciden. El overlay normal ocupa **24.496 / 24.576 bytes**, con margen de 80 bytes y SHA-256 `c941847c99624e6b12bcf348cdf26deb12ae6e424e2bd90d22b29cee02e204f2`. El recibo de memoria normal mantiene 112 bytes intermedios y 6.060 auxiliares.

## Herramientas activas

Se usaron únicamente las rutas registradas en las compilaciones R06 y la instalación extraída que ya estaba activa. El adjunto actual joengineZIP se informó como no disponible y no se abrió ni se usó. No se sustituyó el SDK.

| Herramienta | SHA-256 verificado |
|---|---|
| `JoEngineCueMaker` | `b45095f165db3262421c055d2807965ca991f0070c40de1fc2f39dbd0c100d9f` |
| `JoEngineIsoToBin` | `1a6633248c4a7fb38b1e3b835b7a8f27ec0faf99a55e4aff8a00e4f7dcda562c` |
| `sh-none-elf-gcc-8.2.0` | `02e24e5ebc1bed33b47138f51491812156c4fc66fd10b85ccd37485de48d75f1` |
| `sh-none-elf-objcopy` | `63856f30ea7fc230f3eda28a71549c460166feecfa87701ce0df9beef1ffe6a9` |
| `genisoimage` | `fd29f111c051f915d74fe3481fc12f3de1fc6ce09c1a6f7ff3e2dad60ffd177a` |

Los cinco ejecutables de la tabla existen y sus hashes coinciden con los pins históricos. El intérprete Python externo indicado en los comandos también existe y es ejecutable; su hash se registró como observación actual, pues R06 no conserva un pin binario histórico de ese intérprete.

| Runtime / BIOS | SHA-256 verificado |
|---|---|
| Mednafen launcher | `b943527d09894d9e41da18d5d8b37ed4bdc1379ea1cb7f745853106aa61a3d25` |
| Mednafen binario | `2a2df36c3a4231b0f9d61c8ebf2ea9fe339fe326ab20a67477170fa4ed8b3242` |
| BIOS MPR-17933 | `96e106f740ab448cf89f0dd49dfbac7fe5391cb6bd6e14ad5e3061c13330266f` |

Los tres hashes coinciden con los comandos nativos aceptados de F5, F6 y F7.

## Controles independientes para R07

Las copias se escribieron por bytes, sin hardlinks; cada destino tiene inode independiente y nlink 1. Se verificaron el contenido y la estabilidad del origen después de copiar.

- `r06_cpu_originals/`: 12 archivos CPU de R06.
- `r06_host_sources/`: las 53 fuentes fijadas por el control de rutas R06.
- `r06_host_control`: ejecutable de 648,080 bytes; SHA-256 `d08191cad04f1f5183fa4b4c0650be1b2f32b901410fe74693f2b09e5012300b`.
- `r06_control_receipt.json`: procedencia, hashes y comprobaciones de independencia. También se guardaron copias exactas del recibo de fuentes y resumen de rutas de origen.

## Evidencia nativa conservada

Estos valores se leen de R06 aceptado; no se ejecutó una nueva medición. Cada fase completó 600 trabajos medidos y 40 de calentamiento. Los ERB terminales y las capturas retenidas coinciden con sus recibos; los seis comparadores contra R04/R05 siguen registrados como PASS.

| Fase | Lógica media (ms) | Estados nuevos / s | Tick terminal presentado |
|---|---:|---:|
| F5 | 44.7633333333 | 21.9143243419 | 55022 |
| F6 | 41.7766666667 | 23.4000412465 | 69040 |
| F7 | 53.7033333333 | 18.3141139143 | 76841 |

La evidencia corresponde a diagnósticos deterministas en el runtime nativo de Mednafen, sin cargas de estado ni escrituras externas de memoria; no es una prueba en Saturn físico ni una validación de continuidad de una edición jugable.

## Candidatos de limpieza verificados

La auditoría no borró archivos. Se verificaron exactamente estos cuatro discos generados antes de cualquier limpieza del coordinador:

| Ruta bajo `/tmp/cliffhanger-r06/bench/` | Bytes lógicos | SHA-256 |
|---|---:|---|
| `actor_f5/game.bin` | 280,835,856 | `a8f8fca72e9150cf06162f9552659ec03fec942308e5255ce234f657157c99e1` |
| `actor_f5/game.iso` | 35,565,568 | `bf5a6979c57d818ea1a387d25bb8c8c395dd1116f391ae656fbfd51ef6ce2e61` |
| `actor_f6/game.bin` | 280,835,856 | `b92bbc143074c7769c57df7b6a71f7f804591dfd44e429b2f2911c559123eb0e` |
| `actor_f6/game.iso` | 35,565,568 | `a9dddc48641911bcd5a09bac0f01183f7134937023d0d679f3d1bb094a7e4cf1` |

Total: **632,802,848 bytes lógicos**, **632,807,424 bytes asignados** (603.492 MiB). Los cuatro tenían nlink 1. Los BIN coinciden además con los pins de los comandos nativos; los ISO coinciden con sus recibos de capacidad.

Se comprobó el archivo R06 `/workspace/scratch/dc8b8c2799bc/deliverables/Edward_Randy_R06_Rendimiento_Incremental.zip` con SHA-256 `7352c149a718b09fe965fe0eb873cbe00f497f1a300de789d208f7b8e65a3bb2`. Coinciden 84 archivos locales/archivados por fase, incluidos recibos, terminales ERB, capturas finales, checkpoint terminal y comparadores. Las recetas, fuentes y artefactos menores permanecen disponibles para regenerar diagnósticos; no se realizó una reconstrucción para prometer identidad binaria de una futura regeneración.

## Alcance

No se ejecutaron builds SH-2, suites, replays, comparadores ni emuladores. No se repitió la auditoría completa de R04. No se modificaron el árbol activo ni la evidencia histórica; `/tmp/cliffhanger-r05/actor_native` se mantuvo intacto. El detalle verificable está en `report.json`, `r06_control_receipt.json` y `cleanup_candidates.json`.
