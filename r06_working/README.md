# R06 — checkpoint EXPERIMENTAL de rendimiento

**Estado: trabajo en curso; adopción pendiente de validación nativa.** Este
checkpoint conserva los **107 archivos de R05 sin cambiar ningún byte** y
añade solamente `r06_working/`. La base aceptada sigue siendo R05, commit
`9c562f32795bc307633048497ab1714c04797efb`, árbol
`199a991e5bb3768433ccded2c3b1b65af13fc9d8`.

La rama `checkpoint/r06-rendimiento-20261129` guarda una instantánea revisable
del trabajo experimental. El commit no sustituye R05 ni declara alcanzado
un nuevo rendimiento del juego. Las mediciones posteriores y la decisión
de adopción se registrarán en otro checkpoint.

## Contenido y estado

| Material | Estado en esta captura |
|---|---|
| Compactación de metadatos de colisión | Implementada; cuatro archivos portables y documentación en `changes/` |
| Contrato de datos | Los 1.107 pares originales se reconstruyen exactamente: 693 cabezas admitidas y 414 posiciones rechazadas |
| RED de memoria | Las tablas reales de R05 preservan los pares, pero ocupan 3.321 bytes y fallan el límite nuevo de 1.600 bytes |
| GREEN de memoria | Diccionario conjunto de 144 pares, 1.539 bytes de arrays; cinco pruebas nuevas correctas |
| Oráculo y regresión | El oráculo original pasa antes y después; 22 pruebas de siete módulos pasan en el candidato aislado |
| Paquete SH2 aislado | 23.972 → 22.180 bytes; ahorro medido de 1.792 bytes; margen de 2.396 dentro del límite existente de 24.576 |
| Comparación nativa F5 | Estados y configuración coinciden; coste lógico medio 44,531667 → 44,683333 ms, aumento de 0,151667 ms (+0,340582 %) |
| Comparación nativa F7 | Pendiente en esta captura |
| Ejecutor de actores ampliado | Solo análisis y contrato independiente; no se incluye una implementación ni se declara validado |

El resultado F5 cubre 600 estados nuevos después de 40 de calentamiento en
la configuración de Saturn emulada documentada por los recibos. Es una
ventana acotada, no una media de toda la fase ni una prueba en Saturn física.
No establece una mejora de velocidad. La compactación libera memoria;
su coste y su conveniencia junto con el futuro ejecutor requieren los
restantes controles. No se relajan los límites de memoria ni las pruebas
de equivalencia.

## Organización

- `changes/`: cuatro archivos de código/pruebas con sus rutas relativas al
  proyecto, más `docs/r06_collision_compact.md`. La inclusión anterior se
  conserva en el árbol R05; este directorio guarda la candidata compacta.
- `design.md` y `plan.md`: diseño y secuencia de trabajo acordados, conservados
  como documentos de planificación; sus objetivos no son resultados medidos.
- `evidence/collision_compact/`: informe de integración, hashes portables,
  RED/GREEN, oráculo, registro de módulos y comparación de tamaño SH2.
- `evidence/compact_integration.json`: integración local para evaluación,
  explícitamente anterior a la decisión de adopción.
- `evidence/native_f5/`: comparaciones completadas de F5 con R05 y R04.
- `actor_analysis/`: informe, contrato, listado parcial de la rutina,
  analizador y sonda independiente del núcleo original con su recibo.
  El recibo documenta 4.928 casos de una instrucción; no valida un nuevo
  ejecutor. El binario de la sonda y su salida completa no se publican aquí.
- `memory_analysis/`: auditoría de tamaño, reservas y despacho que motivó
  el requisito de memoria.
- `CAPTURE.json`: fuentes y hashes fijados para esta captura.
- `SHA256.json`: tamaño, SHA-256 y SHA de blob Git de cada archivo añadido,
  salvo el propio manifiesto. El recibo externo de publicación incluye
  también el hash del manifiesto y la verificación remota de todos los blobs.

Los informes anteriores conservan sus fechas lógicas y rutas locales de
evidencia. Donde indiquen medición nativa pendiente, describen el estado
de su entrega original; la tabla anterior y los recibos F5 reflejan la
información disponible al fijar este checkpoint.

## Reproducción y alcance

Los archivos de `changes/` se aplican por sus rutas relativas sobre el
proyecto de trabajo correspondiente a R05, con sus dependencias y entradas
fijadas por hash. Las tablas antiguas, el generador de despacho independiente
y el oráculo original siguen siendo fixtures sin cambios. Los recibos
conservan los comandos y los resultados concretos; la suite completa de
integración y la decisión nativa corresponden a la continuación del trabajo.

Este repositorio guarda código y evidencia textual. La captura no incorpora
BIOS, ROM completa, ejecutables de runtime, imágenes de disco ni ZIP binarios.
Los identificadores y hashes de esos insumos se conservan para verificar
la correspondencia con el entorno de trabajo autorizado.
