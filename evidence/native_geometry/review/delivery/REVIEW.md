# Cierre independiente de entrega R08

**PASS; no se encontró un bloqueo.** `adoption.json`, `delivery/BINARY_SPEC.json` y `delivery/RECEIPT.json` son consistentes con la selección **geometría V1 sola, conservando el kernel de objetos R07**. El combinado permanece identificado como experimento descartado.

## Archivos finales comprobados

| ZIP | Bytes | Miembros | SHA-256 |
|---|---:|---:|---|
| `Cliffanger_R08_geometry_disc.zip` | 204.130.130 | 6 | `27dd3ecd3c52a00199f6565afcc716a78a0fa54e00788fec73a4537e1454f0ce` |
| `Cliffanger_R08_geometry_verification.zip` | 31.152.807 | 218 | `8cdc5a2a1eea36b3457d5b09ccc048cc73566984daf449543a09cf1954b80143` |

Se calculó de nuevo el SHA-256 de ambos ZIP y se cotejó su tamaño con el recibo. La especificación tiene SHA `89484274541a14a4177d0f063c71fa5fd5fb5033cf23a067dfd031eb394851bb`, igual al fijado por el empaquetador.

Se leyeron el directorio central y los dos archivos de metadatos de cada ZIP: `README.md` y `CONTENTS_SHA256.json`. Su contenido coincide exactamente con la especificación, y los nombres y tamaños de los miembros también coinciden. El disco contiene los cuatro artefactos ordinarios seleccionados; el otro ZIP contiene 216 payloads de verificación más sus metadatos.

## Consistencia de la entrega

- Las diez referencias de evidencia de `adoption.json` resuelven y coinciden por SHA. Sus cifras de tests, contratos, disabled, regresión y ventanas coinciden con los recibos revisados; conserva el fallo inicial de la suite y el reintento F6.
- Los tres hashes de código seleccionado coinciden con `changes/`. Objetos conserva `79b6f2e3c352906a31982d231413d5c5574b825a4dcd7f2a2d1e9d230889a852`; no se sustituye por la extensión especial.
- BIN/CUE/ELF/map del disco coinciden con los artefactos ordinarios de la auditoría nativa. `host/selected/replay` coincide con el recibo de geometría sola; los ejecutables intro y sus referencias tienen las rutas y hashes previstos.
- Las 220 referencias de origen de payload existen y conservan el tamaño declarado. Se cotejaron 91 entradas binarias de los índices de perfil y validación final con la especificación del ZIP. Los ERB nativos seleccionados coinciden con `native_windows.json`.
- La captura F6 parcial permanece dentro de `invalid_observer_capture`, identificada como evidencia inválida; no sustituye una medición aceptada.

El nombre de formato `cliffanger-r07-binary-delivery-receipt-v1` procede del empaquetador original sin cambios. La identidad de los archivos, la especificación y ambos manifiestos internos seleccionan R08 explícitamente; no hay una discrepancia de producto.

El [recibo de esta revisión](receipt.json) conserva las identidades y resultados. No se repitió la descompresión completa ni la validación CRC/de cada payload que ya registra el empaquetador. No hubo compilaciones, replays, emulación ni modificaciones del repositorio o los paquetes.
