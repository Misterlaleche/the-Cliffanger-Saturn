# R05: selección precalculada de instrucciones de colisión

Esta nota documenta el **primer candidato, sólo con dispatch de colisiones**.
Sus tamaños y hash corresponden a esa etapa. El checkpoint final incorpora
también la fusión de scroll y los prefijos de actores, descritos en
`README_R05.md`, `docs/r05_scroll_fusion.md` y `docs/r05_actor_prefix.md`.
El bloque final de las tres optimizaciones ocupa 23.972 bytes.

## Diseño y alcance

La revisión sustituye únicamente la selección de instrucciones en
`phase567/cpu/er567_collision.inc`. El índice existente `(pc - 0x518) / 2`
consulta una tabla de 1.107 bytes. Los 693 comienzos de instrucción originales
seleccionan uno de 37 cuerpos; las otras 414 posiciones contienen cero y
rechazan la entrada. Los opcodes desconocidos también se clasifican como cero.

Los 34 grupos del `switch` de R04 y los tres grupos de saltos/MOVEQ mantienen
sus cuerpos byte a byte. Los opcodes, registros y palabras de extensión
originales siguen aportando los operandos. El bloque de retirada, presupuesto,
CCR, registros, latch de excepción, validación de direcciones y orden de
lecturas/escrituras conserva su implementación anterior.

El generador contiene los grupos explícitos de R04; no analiza el ejecutor
modificado para reconstruirlos. Valida antes de emitir:

- SHA256 de todo `project/cd/PROGRAM.BIN`:
  `899cda0a02f78a2adca384162d868a86c0523e904f99f68b64bcdab308538ffe`.
- Los 693 límites independientes de
  `tools/phase567_perf/collision_original_pcs.inc`, ordenados, únicos, pares y
  dentro del intervalo. Su representación como enteros de 32 bits big endian
  tiene SHA256
  `d6b572796a8fa690afe235aa3314775d8e715d0e1b51f945efea8cc4b56b4ffd`.

No se modifica el núcleo 68000, el oráculo diferencial, el SDK, los
constructores, el renderizador, el audio ni la reserva del overlay.

## Regeneración y pruebas

Desde la raíz del proyecto:

```sh
python3 tools/phase567_perf/gen_collision_dispatch.py
python3 -m unittest discover -s tests -p test_stage567_collision_dispatch.py -v
python3 -m unittest discover -s tests -p test_stage567_collision_cpu.py -v
python3 tools/phase567_perf/build_overlay.py /tmp/r05-overlay
```

El generador acepta `--rom`, `--boundaries` y `--output`. Un ROM alterado,
incluso fuera de estas rutinas, o unos límites alterados impiden generar la
tabla. La salida es determinista e independiente de la ruta de destino.

Las seis pruebas nuevas fallaron primero por ausencia del generador y pasan
con la implementación. Cubren selección de instrucciones conocidas, los 693
límites, todas las posiciones no admitidas, opcodes no implementados, rechazo
de ROM corrupta, rechazo de límites alterados y reproducción exacta del
archivo incluido por el ejecutor.

El oráculo diferencial original, sin cambios, pasó sus cuatro ventanas:

| Ventana | Comparaciones admitidas | Entradas rechazadas | Sitios de ruta observados | Pasos 68000 originales |
| --- | ---: | ---: | ---: | ---: |
| F5, 54382–55282 | 593.414 | 17.594 | 326 | 3.849.319 |
| F6, 68400–69300 | 574.884 | 17.016 | 133 | 3.674.630 |
| F7, 79200–80100 | 574.578 | 16.982 | 126 | 3.672.060 |
| F6 frío, 70500–70618 | 562.644 | 16.778 | 0 | 3.562.719 |

Cada ejecución incluye los límites originales, combinaciones de CCR,
presupuestos cortos, casos de alias/dirección y comparación del estado de CPU,
Board y bus. La ventana fría conserva sus comprobaciones sintéticas aunque
esa ruta no entre en la rutina.

El empaquetado SH2 requiere **22.992 bytes**, frente a 22.944 en R04. El límite
se mantiene en 24.576 bytes y quedan 1.584 bytes de margen. La imagen ocupa
22.840 bytes de memoria; se conserva ABI3 con contexto de 48 bytes. El paquete
obtenido tiene SHA256
`61705b199495de296c68bc27936a8c050c5ab1196871dcf54a3d5f49885f5135`.

Estas pruebas demuestran equivalencia y admisión de memoria. El rendimiento
se decide con las medidas A/B de Saturn/Mednafen y el mismo estado final;
el tiempo del anfitrión no demuestra una mejora en Saturn.
