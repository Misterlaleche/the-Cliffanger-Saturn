# Edward Randy — regiones nativas sobre el motor compacto

El estado actual se describe en [README_NATIVE_REGIONS.md](README_NATIVE_REGIONS.md).

La selección R07 sustituye recorridos completos de objetos comunes y mejora las tres ventanas respecto al checkpoint publicado `808d2ea`: F5 pasa a **23,6000**, F6 a **24,7727** y F7 a **20,4301 estados nuevos/s**, con estados terminales idénticos. Pasa las 193 pruebas originales, la regresión host y el arranque frío del disco ordinario hasta F1. **El objetivo de 53–55 estados nuevos/s sigue abierto.**

`changes/` contiene la unión acumulada R05+R06+motor compacto+regiones nativas aplicable a los dos paquetes R04 de [BASE_R04.json](BASE_R04.json). [CHANGES_SHA256.json](CHANGES_SHA256.json) identifica la unión actual; [NATIVE_REGIONS_FILES_SHA256.json](NATIVE_REGIONS_FILES_SHA256.json) fija los dos archivos de código seleccionados. La decisión y sus pruebas están en [evidence/native_regions/adoption.json](evidence/native_regions/adoption.json); las instrucciones, en [verification_tools/native_regions/README.md](verification_tools/native_regions/README.md).

[README_ENGINE_SCALE.md](README_ENGINE_SCALE.md), `ENGINE_SCALE_FILES_SHA256.json` y `evidence/engine_scale/` conservan el checkpoint de rendimiento `808d2ea`. R06 original `9d029325` sigue siendo el oráculo semántico. Las campañas continuas anteriores identifican sus propios binarios: no acreditan una campaña completa de R07 ni Saturn física. El repositorio contiene código y evidencia textual; los entregables binarios se identifican por separado.
