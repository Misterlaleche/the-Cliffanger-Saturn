# R07 — validación completa de rutas contra R04

**PASS: seis rutas, 46.770 estados completos, cero diferencias.**

Candidato: `R07 selector split plus pinned actor words`. Se ejecutó el driver original `/tmp/cliffhanger-r05/verify_routes_r05.py` sin modificaciones, contra el binario histórico exacto `/tmp/cliffhanger-r05/current_profile/replay` y su `receipt.json`. No se sustituyó ni se recompiló el control.

## Cobertura y resultado

| Checkpoint | Inicio | Final | Estados completos | Diferencias |
|---|---:|---:|---:|---:|
| `54382_active` | 54382 | 93776 | 39,394 | 0 |
| `68400_sample` | 68400 | 69300 | 900 | 0 |
| `76201_active` | 76201 | 77101 | 900 | 0 |
| `79200_sample` | 79200 | 80100 | 900 | 0 |
| `cold_70500_sample` | 70500 | 71400 | 900 | 0 |
| `90000_sample` | 90000 | 93776 | 3,776 | 0 |

Cada estado contiene 56.744 bytes del conjunto CPU, Board, dispositivos, dirty y raster. Se compararon **2.653.916.880 bytes por variante**, byte a byte durante la ejecución. Los flujos se procesaron en memoria; se conservan sus hashes completos, los seis informes, las trazas de entradas y los recibos. Los seis hashes de flujo coinciden además con los de R06 aceptado.

La compilación del candidato terminó correctamente y los doce procesos de replay —dos por ruta— terminaron con código 0. Las 54 fuentes fijadas permanecieron estables durante la validación y coincidieron de nuevo al revisar los resultados. Los seis archivos de integración conservan los hashes finales previstos.

## Identidad exacta

| Elemento | SHA-256 |
|---|---|
| Control R04 | `9f82f6b2a644593e2e4f14b9b775a148b1fb89e23db188c375316b3f3ab6cbab` |
| Recibo original R04 | `ec7c9b9a03e80d3e5f6a9d282607da0279a915f54f1c84873bc4c35b18e6f1a5` |
| Candidato R07 | `b3bee55b179c1a921448834adf6bb70d1661a2723f2e4c4375a9ceb536c01d16` |
| Driver original | `ed9b8a91d8dfe5ec8a20946139ac428b9abc982b32b29b942b08f54766347fc7` |
| Recibo de fuentes del candidato | `68ea00800a944a3fd7e9ab204931dc8da9a95b5a3f3bfb1ff6f837a26604fca8` |
| Resumen del comparador | `48fde3b32af9c32868241250843e49546b842bfd41735e60e9361e2b7cbeeb84` |

## Auditoría de fuentes independiente

El informe en `../final_source_audit/` compara 17.594 archivos congelados de R06 con 17.598 actuales, ignorando únicamente `__pycache__` y `.pyc`. Confirma exactamente dos modificaciones, cuatro incorporaciones, cero eliminaciones y 17.592 archivos sin cambios. Los seis hashes y tamaños coinciden con `integration.json`; las 12 copias CPU independientes de R06 siguen intactas.

## Alcance y procedencia

Esta validación compara estados host completos; no mide rendimiento SH-2 ni acredita hardware Saturn. No se ejecutó un emulador nativo ni se editaron fuentes. Se deshabilitó la escritura de bytecode Python para evitar cambios de caché en ROOT.

El driver original conserva un texto histórico «R04 versus R05» en el campo `scope` de cada caso. Se dejó intacto para respetar la herramienta original. La etiqueta del resumen, el manifiesto de integración, los 54 pins y el hash del ejecutable identifican inequívocamente el candidato R07 ejecutado.

`validation_receipt.json` recoge las comprobaciones finales; `source_receipt.json` y `summary.json` son las salidas originales del driver. Se incluyen copias exactas del driver, el recibo original del control, los logs y el recibo de ejecución. `evidence_manifest.json` fija todos los archivos retenidos de esta carpeta.
