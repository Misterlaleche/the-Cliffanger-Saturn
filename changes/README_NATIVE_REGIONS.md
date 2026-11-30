# R07: regiones nativas sobre 808d2ea

Esta unión acumulada añade a R05, R06 y el motor compacto la selección V3 de objetos comunes, sin el selector exterior experimental V4/V5. Los archivos productivos nuevos respecto al control son `phase567/cpu/er_local_fast.inc` y `phase567/cpu/er_native_objects.inc`.

Control de rendimiento: `808d2ea8141cf960d965a2dd16e493b5a01f7258`. Oráculo semántico: R06 `9d0293255f759e2ef538429827c405714d16f093`. El repositorio contiene la explicación completa en `README_NATIVE_REGIONS.md`, los hashes en `NATIVE_REGIONS_FILES_SHA256.json`, el perfil y los recibos en `evidence/native_regions/` y herramientas en `verification_tools/native_regions/`.

F5/F6/F7: 41,5200 / 39,4133 / 48,0667 ms de lógica; 23,6000 / 24,7727 / 20,4301 estados nuevos por segundo. Cada medida corresponde a 600 estados tras 40 de calentamiento. Pasa la suite original, los oráculos y el arranque frío ordinario hasta F1. No acredita campaña nativa continua completa ni Saturn física. El objetivo de 53–55 estados nuevos/s sigue abierto.
