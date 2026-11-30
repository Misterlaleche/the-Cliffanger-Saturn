# R06: ejecución compacta del motor

## Objetivo y autorización

El usuario pide acelerar el motor a una escala perceptible porque la lentitud es la principal diferencia al jugar. La base funcional elegida sigue siendo R06 (`9d0293255f759e2ef538429827c405714d16f093`), cuyo ciclo continuo quedó validado en `307d070a74173736b5c45e327d763ee58ed98537`. Esta tarea implementa y mide optimizaciones; no se limita a proponerlas.

## Evidencia y enfoque

La reconstrucción del control reproduce F7 exactamente: 53,703333 ms de lógica y 18,314114 estados presentados/s, 600 trabajos después de 40 de calentamiento. El estado final conserva SHA256 `be6248477192e33e35d86ad3f0f943360a26ea9cc4dfe862718dac715731173e`.

El segundo SH2 ya ejecuta la lógica. El coste dominante es la ejecución 68000, incluyendo intérpretes compactos que todavía decodifican y publican cada instrucción. El camino genérico y sus ayudantes exceden la caché de 4 KiB. No se observa una frecuencia de descompresión ROM que justifique cambiar primero su caché.

Se consideran tres enfoques: más traducción genérica e inlining (el experimento anterior regresó), cambios de renderer (no corresponden al coste dominante medido) y bloques semánticos compactos con fallback exacto. Se elige el tercero como decisión de implementación del asistente. La deduplicación de páginas traducidas libera capacidad para esos bloques, conservando el acceso directo a RAM cuando se admite.

## Contrato

- Conservar entradas por tick, reglas, actores, IRQ/raster, temporización guest y orden de accesos observables.
- Conservar límites de ciclos, deuda de la última instrucción, registros/CCR, PC/PPC/IR y latches de excepción. Una admisión rechazada no modifica estado.
- Mantener el core original, recursos, audio, render y pruebas como controles. Usar adaptadores generados desde fuentes protegidas, con transformación acotada y verificable.
- No ampliar límites de memoria ni quitar las comprobaciones de construcción para admitir un candidato.
- Medir rendimiento sin instrumentación mediante FRT/VBlank del Saturn emulado. No convertir tiempo host, tamaño de código o número de pruebas en una mejora de FPS.
- Comparar F5/F6/F7 en las mismas ventanas, entradas, ROOT, runtime, BIOS y opciones; exigir estado final exacto y presentación sin descartes.
- Los experimentos descartados y las limitaciones se registran. La campaña anterior prueba R06, no acredita automáticamente el candidato nuevo.

## Componentes

1. Generador reversible de páginas duplicadas y adaptador Board, con oráculo diferencial de las páginas originales.
2. Bloques compactos de actores y scroll. Admisión por límites comprobables; camino exacto actual para entradas interiores, presupuestos pequeños y accesos no admitidos.
3. Perfil host de instrucciones genéricas para seleccionar las siguientes combinaciones por frecuencia real; no es un benchmark Saturn.
4. Comparaciones nativas, regresión host, construcción ordinaria con gates originales y revisión independiente antes de adoptar.

No se fija una ganancia ficticia de antemano. El objetivo histórico de 53–55 estados/s continúa abierto hasta que una medición lo alcance. Un incremento marginal se documentará como tal, y se seguirá investigando el coste residual.
