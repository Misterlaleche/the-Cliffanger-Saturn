# Motor compacto sobre R06

Este archivo acompaña la unión de cambios aplicable a las fuentes completas R04 reconstruidas. El delta nuevo parte del producto R06 `9d0293255f759e2ef538429827c405714d16f093`.

Resultados verificados en ventanas acotadas: F5 +2,31 %, F6 +1,25 % y F7 +8,83 % en estados nuevos presentados por segundo. El objetivo de velocidad arcade sigue pendiente.

El informe completo, los hashes y la evidencia se conservan en el [checkpoint Git](https://github.com/Misterlaleche/the-Cliffanger-Saturn/blob/perf/r06-engine-scale/README_ENGINE_SCALE.md).

Tras aplicar toda la unión de cambios sobre la raíz completa, construir el disco ordinario con una salida nueva:

```sh
python3 -B build_late_perf.py --output /ruta/nueva/disco-motor-compacto --disc
```

Abrir `game.cue`, que referencia `game.bin`. La nueva imagen ha pasado arranque frío, menú y F1; no tiene una nueva validación nativa de campaña completa ni prueba en Saturn física.
