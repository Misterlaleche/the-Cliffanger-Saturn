# R06: metadatos compactos de colisión

Esta variante cambia únicamente la representación de las tablas de colisión
de `0x518..0xDBC`. Conserva los cuerpos de las 37 operaciones, sus guardas,
accesos de datos, ciclos y publicación del estado. La medición nativa de la
compactación aislada queda pendiente; el ahorro de espacio no demuestra una
mejora de cadencia.

## Representación

Los 1.107 slots originales contienen 144 pares distintos `(handler, palabra)`.
Un índice de un byte por slot selecciona dos diccionarios paralelos: el
handler y la palabra original de ROM. El handler sigue formando parte de la
clave; una palabra que aparezca como instrucción y como extensión no puede
convertir una extensión en una entrada admitida.

| Datos | Bytes |
| --- | ---: |
| Índices de los 1.107 slots | 1.107 |
| Diccionario de 144 handlers | 144 |
| Diccionario de 144 palabras | 288 |
| Total de arrays | **1.539** |
| Arrays originales | 3.321 |
| Ahorro de datos | **1.782** |

El generador nuevo utiliza el generador de dispatch original sin modificar
para la identidad de ROM, los límites originales y la clasificación de
opcodes. No obtiene reglas del ejecutor optimizado. Emite los tokens por
orden de primera aparición, con resultado independiente de la ruta de salida.
Las dos tablas antiguas se conservan como fixtures independientes y dejan de
incluirse en el ejecutor candidato.

## Evidencia del ensayo aislado

El RED compiló las tablas reales de R05, verificó todos sus pares y los 693
heads/414 rechazos y falló después por ocupar 3.321 bytes frente al requisito
de como máximo 1.600 bytes. El GREEN ejecutó el mismo contrato sobre los datos
compactos compilados y pasó con 1.539 bytes.

Los cinco tests nuevos verifican reconstrucción completa de palabras y
handlers, el presupuesto de datos, claves con una misma palabra y distinto
handler, salida determinista y rechazo de ROM o límites alterados antes de
sobrescribir una salida existente. El oráculo original de colisión pasó antes
y después del cambio. Los seis módulos originales seleccionados y el módulo
nuevo sumaron **22 tests aprobados**; incluyen las cuatro ventanas originales
de colisión, el prefijo/gateway de R05, la fusión de scroll y las secuencias
de CPU y mapa. Los archivos de los tests anteriores no se modificaron.

| Overlay SH2, mismas opciones y packer | R05 | Compacto |
| --- | ---: | ---: |
| Archivo / bloque requerido | 23.972 | **22.180** |
| Imagen en memoria | 23.808 | 22.016 |
| Texto ejecutable | 20.380 | 20.372 |
| Relocalizaciones | 25 | 25 |
| Margen dentro de 24.576 | 604 | **2.396** |

El ahorro final es **1.792 bytes**: 1.782 de arrays, 8 de texto generado y
2 de alineación. Los objetos congelados son idénticos a los de R05. El SHA-256
del paquete aislado es
`4722805ea592dd669a054238c638106b025a47b4172169d8831420c53ef1c079`.

Este ensayo no modificó ROOT, el renderer, audio, núcleo, SDK, recursos o
reservas. El loader sigue reservando 24.576 bytes más su cabecera de
asignación; se gana capacidad dentro de ese bloque. La integración requiere
el gate normal de WRAM, las comparaciones de estados y la medición nativa
aislada F5/F7 antes de decidir su adopción.

## Reproducción

Desde el árbol de fuentes con los archivos integrados:

```sh
python tools/phase567_perf/gen_collision_compact.py
python -m unittest discover -s tests -p 'test_stage567_collision_compact.py' -v
python -m unittest discover -s tests -p 'test_stage567_collision_cpu.py' -v
```

Para reproducir el RED de almacenamiento, ejecutar solamente el test
`test_compiled_metadata_preserves_every_word_and_fits_actor_budget` con
`ER567_COMPACT_BASELINE=1`. Esta opción pertenece al probe de pruebas; el
ejecutor de producción no tiene un modo alternativo.
