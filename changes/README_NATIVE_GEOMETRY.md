# R08 — geometría nativa compartida

Selección: cuerpo común `0x2902–0x2f18`, con dos preparaciones y seis sondas, sobre objetos R07 sin modificaciones. La extensión especial de objetos se conserva sólo como experimento verificado.

El control global sigue siendo `808d2ea8141cf960d965a2dd16e493b5a01f7258`; el incremental es R07 `d15d754d6fb802a9703c6a3c571736f228ae7560`; R06 original `9d0293255f759e2ef538429827c405714d16f093` permanece como referencia semántica.

En ventanas nativas de 600 estados después de 40 de calentamiento: F5 41,4850 ms / 23,6156 estados nuevos/s; F6 36,8633 ms / 26,4522; F7 45,5133 ms / 21,5590. No son medias de fase ni medidas en Saturn física. El objetivo 53–55 sigue abierto.

La guía completa, manifiestos, oráculos, contratos, resultados y experimentos están en la rama `perf/r08-native-geometry` del repositorio del proyecto: `README_NATIVE_GEOMETRY.md`, `NATIVE_GEOMETRY_FILES_SHA256.json`, `evidence/native_geometry/` y `verification_tools/native_geometry/`. Verificar la unión acumulada `changes/` con `CHANGES_SHA256.json` tras reconstruir los dos paquetes R04.

Se verificaron los 193 casos originales (un módulo repetido tras terminarse su compilador, con las mismas expectativas), 11.720 estados host, contratos de revocación, modo disabled, F5/F6/F7 y arranque frío del ordinario hasta F1. Falta una campaña nativa continua nueva con créditos, regreso y nueva partida, así como Saturn física.
