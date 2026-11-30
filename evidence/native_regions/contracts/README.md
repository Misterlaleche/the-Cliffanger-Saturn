# Evidencia de contratos

El cierre seleccionado está en `final/original/receipt.json` (7/7 configuraciones) y `final/objects/receipt.json` (3/3 configuraciones), con todos sus logs de compilación y ejecución.

`history/red/` conserva el fallo esperado del stub sin admisión; `history/v1/` conserva GREEN V1 y el contrato original; `history/v4/` conserva ese cierre experimental. `history/reports/` guarda los informes iniciales sin reescribirlos. Las expectativas y el probe de objetos permanecen idénticos entre esas etapas.

La ejecución portable requiere `--original-probe` explícito, como documenta el [índice final](../final_validation/README.md). Los ejecutables y snapshots core no se copian aquí; los binarios correspondientes están indexados para el paquete de verificación externo.
