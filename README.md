> **Rama de recuperación:** la base ejecutable sigue siendo R08. El material R09 rescatado es parcial y no está integrado. Consulta [el estado y las instrucciones de relevo](recovery/README.md).

# Edward Randy — geometría nativa sobre el motor compacto

El estado actual se describe en [README_NATIVE_GEOMETRY.md](README_NATIVE_GEOMETRY.md).

La selección R08 añade un cuerpo compartido para las dos preparaciones y seis consultas de geometría `0x2902–0x2f18`, conservando los objetos R07. Las ventanas verificadas dan F5 **23,6156**, F6 **26,4522** y F7 **21,5590 estados nuevos/s**, con estados terminales idénticos. Se verifican los 193 casos originales, la regresión host, los contratos y el arranque frío del ordinario hasta F1. **El objetivo de 53–55 estados nuevos/s sigue abierto.**

`changes/` contiene la unión acumulada aplicable a los dos paquetes R04 de [BASE_R04.json](BASE_R04.json). [CHANGES_SHA256.json](CHANGES_SHA256.json) identifica la unión actual; [NATIVE_GEOMETRY_FILES_SHA256.json](NATIVE_GEOMETRY_FILES_SHA256.json) fija los dos cambios productivos R08. La decisión está en [evidence/native_geometry/adoption.json](evidence/native_geometry/adoption.json), las comparaciones en [native_windows.json](evidence/native_geometry/native_windows.json) y la reproducción en [verification_tools/native_geometry/README.md](verification_tools/native_geometry/README.md).

[README_ENGINE_SCALE.md](README_ENGINE_SCALE.md), `ENGINE_SCALE_FILES_SHA256.json` y `evidence/engine_scale/` conservan el control global `808d2ea`. [README_NATIVE_REGIONS.md](README_NATIVE_REGIONS.md) conserva R07 `d15d754`, control incremental. R06 original `9d029325` sigue siendo la referencia semántica. Los manifiestos históricos se verifican en sus respectivos árboles. No hay una campaña nativa continua nueva de R08 ni prueba en Saturn física. El repositorio contiene código y evidencia textual; los entregables binarios se identifican por separado.
