# Los 193 tests originales

`final/summary.json` identifica el cierre seleccionado V3 sin filtro: 193/193 tests y 42/42 módulos, sin cambios en 308 fuentes. `final/source_before.json` conserva sus hashes y los **42 logs** están en el mismo directorio con los nombres que referencia el resumen.

También se preservan completos `history/v1/` y `history/v4/`: cada uno contiene su resumen, `source_before.json` y sus 42 logs exactos. Los logs se rehasharon durante la copia y se contrastaron con cada resumen.

Los comandos de reproducción y el inventario original de módulos están enlazados desde el [índice final](../final_validation/README.md). No se copiaron binarios ni árboles core.
