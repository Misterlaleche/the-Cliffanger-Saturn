# Evidencia del perfil postoptimización

`final/` corresponde exclusivamente a V3 actor_words sin filtro: `FINAL_RESULTS.md`, `FINAL_COMPARISON.json`, recibo de build y tres validaciones. Son 1.920 estados completos exactos; los seis archivos de contadores/PCs son idénticos byte por byte a V1.

| Antecedente | Ruta |
|---|---|
| Control compacto fijo | `history/control/` |
| V1 con switch | `history/v1/` |
| V4 con filtro exacto | `history/v4/` |
| Remapeo portable y controles negativos | `history/remapping/` |
| Manifiestos anteriores sin reescritura | `history/original_package_manifests/` |
| Recibo del control oracle portable | `oracle/portable_control_receipt.json` |

Los JSON e informes copiados conservan sus bytes y paths históricos. `../final_validation/COPY_PROVENANCE.json` mapea las copias y `../final_validation/BINARY_ARTIFACTS.json` identifica binarios/estados externos. Los comandos actuales con `--variant-source-root` están en el [índice final](../final_validation/README.md). No hay payloads binarios ni snapshots core en este directorio.
