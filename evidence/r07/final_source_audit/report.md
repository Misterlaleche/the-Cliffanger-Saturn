# R07 — auditoría independiente de fuentes finales

**PASS** · 2026-11-29T11:29:00.767937+00:00

Se verificaron por SHA-256 los 17,594 archivos de la base R06 congelada contra 17,598 archivos actuales. Se excluyeron únicamente `__pycache__` y `.pyc`. El resultado es exactamente **2 modificados, 4 añadidos, 0 eliminados y 17,592 sin cambios**.

## Diferencias previstas

| Tipo | Ruta | SHA-256 final |
|---|---|
| Modificado | `phase567/cpu/er567_actor_full.inc` | `5ec0e2cd9f15e2fdcf8503e600adac07f6e21bd25453b19a9833d1164818b2bb` |
| Modificado | `phase567/cpu/er567_overlay.c` | `a14e48170905b7b444ba181f50f8fe350d60140bdc47481b23e91851165c734b` |
| Añadido | `phase567/cpu/er567_actor_words.inc` | `16907675b22e66f7149d901bc52355c8c2f2fc35c31a32eea61ed60a8ca58faa` |
| Añadido | `tests/test_stage567_actor_words.py` | `cf93c95bfb038fad346d5b99f2610faf3cb6e8bb732670ad888d83a7e79b3697` |
| Añadido | `tools/phase567_perf/actor_words_probe.c` | `a78f964c01cda02d5657c3cc2f7b171597b13b5fb57a648d39e5abb7f114ce0b` |
| Añadido | `tools/phase567_perf/gen_actor_words.py` | `fb2e55a1d7795fa617a42fdfb58892c6fc2e6b3bf02059c5fd1a937934e19ecb` |

Los seis hashes y tamaños coinciden con `integration.json`. Entre los 103 pins compilados de R06 sólo cambian los dos archivos previstos; no falta ninguna fuente. Los 12 archivos CPU congelados independientes siguen coincidiendo con R06, tienen `nlink = 1` y un inode distinto del archivo activo.

La lista de archivos y sus metadatos permanecieron estables durante la lectura, al igual que ambos manifiestos de referencia. No se editaron fuentes ni evidencia histórica, no se borraron archivos y no se ejecutaron builds, pruebas ni emuladores.

## Identidad de la evidencia

- Manifiesto R06: `6f624fda8bba80a81f56ac7f70a3de8718825f8d115dfc2995f7062249880002`.
- Manifiesto de integración R07: `6234848c1e9f5fdf166d11fc494e5f45a4367fa0fab7ae2af02c13eedfa037f1`.
- Inventario observado `source_sha256.json`: `4a29b2713585bf124ddd35e266e1cc5633545e28854e2626ae162882d807edc4`.
- Identidad canónica de todos los archivos observados: `7db183b9dcc4ff243263ce0c163baf345eea6197077a182d25c0e2220c74d036`.
- Detalle de comprobaciones: `report.json` (SHA-256 `334521cb158a487fc34b83e2e54776512d2e27792d7e1fa318b1a0c83326ebf0`).
