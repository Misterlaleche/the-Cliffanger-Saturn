# Edward Randy — motor compacto sobre R06

El estado actual se describe en [README_ENGINE_SCALE.md](README_ENGINE_SCALE.md).

La nueva combinación mejora las ventanas verificadas respecto a R06: F5 un 2,31 %, F6 un 1,25 % y F7 un 8,83 %, conservando los estados finales. Pasa las 193 pruebas originales y el arranque ordinario hasta F1. El objetivo de 53–55 estados nuevos/s sigue pendiente.

`changes/` contiene la unión acumulada R05+R06+motor compacto aplicable a los dos paquetes base R04. `CHANGES_SHA256.json` identifica sus archivos; `ENGINE_SCALE_FILES_SHA256.json` fija el delta nuevo. `evidence/engine_scale/` conserva la evidencia del candidato seleccionado.

`README_R05.md`, `README_R06.md`, los recibos anteriores, `r06_working/` y la campaña continua R06 son históricos. La campaña previa identifica el binario R06 anterior. Este repositorio conserva el checkpoint textual; los paquetes entregables añaden el disco y los artefactos binarios de verificación.
