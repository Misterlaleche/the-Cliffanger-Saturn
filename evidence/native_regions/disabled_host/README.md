# Replay host con CPU de stage567 deshabilitada

El cierre seleccionado está en `final/build/build_receipt.json` y `final/results/summary.json`. Pasa 1.920 estados completos, sin diferencias y sin grupos nativos. El binario coincide con disabled V1: `e176b5335d978282ba7a6daeced774a529be0075fa29c6b4b720bbe8cc38b5c3`.

Se preservan los cierres anteriores en `history/v1/` y `history/v4/`. Cada uno contiene recibo/compilación, resumen, validaciones por fase, metadatos y stderr. Los estados finales/ERB y ejecutables están indexados para el paquete externo de verificación; este directorio sólo contiene evidencia textual.

El [índice final](../final_validation/README.md) da los comandos con `--disable-stage567-cpu`, `--expect-disabled` y el oracle R06 exacto.
