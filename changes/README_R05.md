# Edward Randy — R05 incremental de rendimiento

Fecha: 29 de noviembre de 2026. Base: R04 de siete fases.

Este checkpoint incorpora dos optimizaciones comprobadas de CPU: selección
precalculada de instrucciones de colisión y fusión de grupos de scroll largo.
Mejora las tres ventanas nativas medidas y conserva sus estados finales. El
objetivo de 53–55 estados nuevos por segundo **todavía no se ha alcanzado**.

## Resultado medido

Cada fila compara 600 actualizaciones y presentaciones nuevas después de 40
de calentamiento, con el mismo checkpoint, las mismas entradas y las mismas
fuentes de diagnóstico. Se usa Mednafen 1.32.1 con caché Full, el mismo runtime
y la misma BIOS. Los tiempos proceden de FRT y VBlank de Saturn emulado; no
son segundos de ejecución del ordenador anfitrión.

| Ventana | Lógica R04 | Lógica R05 | Reducción del coste | Estados nuevos/s R04 | Estados nuevos/s R05 |
| --- | ---: | ---: | ---: | ---: | ---: |
| F5, checkpoint 54382 | 46,9750 ms | 44,4367 ms | 5,4036 % | 20,8939 | 22,0761 |
| F6, checkpoint 68400 | 42,2050 ms | 41,4950 ms | 1,6823 % | 23,1734 | 23,5536 |
| F7 inicial, checkpoint 76201 | 60,7867 ms | 59,8483 ms | 1,5436 % | 16,2057 | 16,4584 |

Las comparaciones completas están en
`evidence/native/r05_fusion_f5/paired_r04_comparison.json`,
`evidence/native/r05_fusion_f6/paired_r04_comparison.json` y
`evidence/native/r05_fusion_f7/paired_r04_comparison.json` del paquete de
evidencia. Incluyen hashes de ERB final, campos observados de CPU/Board,
entradas, número de trabajos, presentaciones, runtime y diagnóstico.

Las tres ejecuciones terminan con 600 trabajos y 600 estados presentados,
sin descartes de caché, estados omitidos ni medidas FRT inválidas. El estado
ERB final es idéntico al de R04 en cada ventana. No se inyectan escrituras en
memoria emulada ni savestates durante la ejecución; el diagnóstico carga su
checkpoint al arrancar y suministra las entradas originales por tick.

Son ventanas acotadas, no medias de fases completas ni mediciones en una
Saturn física. Tampoco equivalen a contar refrescos de vídeo que repiten el
mismo estado. El ERB y los campos observados no contienen todo el estado de
los SH2, el SCSP en vivo ni el historial raster previo.

## Qué cambia

La selección de colisiones usa una tabla de 1.107 bytes, fijada a la ROM
original y a 693 comienzos independientes de instrucción. Selecciona 37
cuerpos ya existentes, preservados byte a byte. Las otras 414 posiciones
rechazan la entrada. Se evita repetir la clasificación dispersa del opcode
en cada instrucción. El generador valida el SHA256 de toda la ROM y los
límites antes de emitir una tabla determinista. Véase
`docs/r05_collision_dispatch.md`.

La fusión de scroll conserva las lecturas, escrituras, alias y deuda de las
tres instrucciones originales, y calcula de una vez el estado final que
sobrevive al grupo. El camino individual continúa atendiendo presupuestos
cortos y entradas parciales. Se verifica contra el intérprete original y un
fixture independiente de R04. Véase `docs/r05_scroll_fusion.md`.

El candidato sólo de colisiones era ligeramente más rápido en F5 y F6. La
fusión añade 0,0933 ms y 0,0350 ms, respectivamente, en esas ventanas, y ahorra
0,6283 ms adicionales en F7. Se mantiene por la mejora en la fase más lenta.
El resultado combinado de la tabla anterior es el que se entrega.

## Validación y memoria

- **183 pruebas aprobadas en 39 módulos**, con la suite original y las ocho
  pruebas nuevas. Cada módulo se ejecuta en un proceso nuevo, sin omitir
  pruebas ni modificar fixtures. El recibo final marca `complete: true`.
- **46.770 comparaciones exactas** de estados host de 56.744 bytes frente al
  ejecutable R04 original fijado por hash. Son seis reproducciones, algunas
  con ventanas solapadas; no son 46.770 ticks únicos ni un nuevo arranque
  nativo completo de las siete fases. Incluyen la ruta de F5 hasta final y
  reinicio, ventanas de F6/F7, una entrada fría y créditos.
- El oráculo original de colisiones admite **2.305.520 comparaciones** en
  cuatro casos y conserva las comprobaciones de rechazos, flags, ciclos y bus.
- El test ampliado de scroll conserva 45.811 casos originales y añade 243
  casos dirigidos, 512 de valores/CCR y 28 de callbacks. Las revisiones
  independientes no encontraron defectos bloqueantes.
- La auditoría de los **17.564 archivos** del manifiesto R04 no encuentra
  ausencias y sólo detecta dos archivos existentes modificados:
  `phase567/cpu/er567_collision.inc` y `phase567/cpu/er567_scroll.inc`.
- La compilación normal y las tres compilaciones diagnósticas pasan sus
  gates originales. El bloque de overlay requiere **23.412 / 24.576 bytes**:
  quedan **1.164 bytes**. ABI3 y contexto de 48 bytes permanecen iguales.
  La construcción normal conserva 112 bytes entre programa y área del motor;
  el área auxiliar admite el snapshot de 27.300 bytes y deja 6.060 bytes.

El núcleo 68000, la lógica congelada de R04, el SDK, los constructores,
recursos, renderizador y audio mantienen los hashes originales. Los nuevos
tests y generadores son archivos adicionales. Las comprobaciones de audio
son de recursos, lógica y comandos observados; este benchmark no demuestra
equivalencia acústica del SCSP en vivo.

La primera ejecución global de las pruebas de R04 encontró cuatro fallos al
reservar una dirección fija del proceso host en `test_render_memory.py`, antes
de entrar en código de producción. El módulo original pasó sus ocho pruebas
en un proceso nuevo. La validación final separa los módulos en procesos,
manteniendo todas sus aserciones y sin cambiar ese archivo.

## Perfil para continuar

El segundo perfil diagnóstico de F7 distingue 27 grupos de entradas al
despachador. El bloque de actores `0x62B56–0x62FFF` acumula 10,9329 ms por
actualización, y `0x60510–0x60FFF` acumula 4,6104 ms, en ese build instrumentado.
El primero representa aproximadamente el 20,02 % del tiempo medido dentro de
`er_fast`. Son los siguientes candidatos de investigación.

Estos valores incluyen lotes completos clasificados por su PC inicial: no son
costes exclusivos de las instrucciones que caen dentro del rango. La
instrumentación añade coste, puede alterar la caché y usa deltas FRT de 16
bits; un wrap completo dentro de una llamada subcontaría. La clasificación
también consulta el bitmap legacy antes de medir. Por ello el perfil sirve
para priorizar y no se usa como evidencia de ganancia de producción.

El perfil conserva el candidato sólo de colisiones, anterior a la fusión, y
su estado final coincide con R04. Sus fuentes, categorías, recibos, ELF,
capturas y limitaciones se conservan en `evidence/profile/profile02/`.

## Cómo aplicar el checkpoint

Es una ampliación incremental. Requiere extraer y reunir, como en R04, los
dos paquetes base en el mismo árbol:

| Paquete base | Bytes | SHA256 |
| --- | ---: | --- |
| Edward_Randy_R04_7_Fases_Fuentes.zip | 479.489.620 | `6f50cbaef0ded18bd04d507e45825b22bd573f27543caec2ef6e525ec63e2679` |
| Edward_Randy_R04_7_Fases_Referencias_y_Pruebas.zip | 344.816.512 | `f35988b22bcc23be2a0e9f6845cf246aa9de347f8aaa9787c734758d4ca1ab43` |

Sobre una copia de ese árbol, copiar el contenido de `changes/` conservando
las rutas relativas. `CHANGES_SHA256.json` identifica exactamente los archivos
de la ampliación. Los originales de los dos archivos sustituidos y los
patches se incluyen en la evidencia, para revisar o revertir esos cambios.
Los manifiestos históricos R04 se conservan con sus hashes originales.

Desde la raíz del proyecto resultante:

```sh
python3 tools/phase567_perf/gen_collision_dispatch.py
python3 -m unittest discover -s tests -p test_stage567_collision_dispatch.py -v
python3 -m unittest discover -s tests -p test_stage567_scroll_fusion.py -v
python3 tools/phase567_perf/build_overlay.py /tmp/edrandy-r05-overlay
python3 build_late_perf.py --output /tmp/edrandy-r05-production
```

Para reproducir la suite completa, ejecutar por separado los módulos
`test*.py` de `tests`, `phase34/tests`, `phase567/tests` y `phase567/reference`,
con los comandos individuales registrados en `evidence/validation/final_tests/summary.json`.
La receta original exige también sus recursos y toolchain fijados por hash;
una selección de archivos C/H no sustituye a los dos paquetes R04.

## Reproducir las comparaciones

`verification_tools/verify_routes_r05.py` acepta `--project`, `--control`,
`--control-receipt` y `--output`. El control original incluido está en
`evidence/r04_control/replay`, con su `receipt.json`. El script comprueba su
hash antes de compararlo con el candidato recién compilado. Para otro sistema
host, hay que reconstruir y fijar un control desde los paquetes R04 antes de
aplicar los cambios.

El CLI histórico `tools/phase567_perf/compare_routes.py` utiliza un control
con `ER567_DISABLE_CPU`: es otra comparación, no sustituye al control R04 de
este checkpoint.

Los diagnósticos nativos se reconstruyen con la receta original, por ejemplo:

```sh
python3 build_late_perf.py --output /tmp/edrandy-r05-f7 \
  --diagnostic-checkpoint 76201_active --benchmark-jobs 600 \
  --benchmark-warmup-jobs 40 --disc
python3 tools/phase567_perf/run_benchmark.py \
  --cue /tmp/edrandy-r05-f7/game.cue --elf /tmp/edrandy-r05-f7/game.elf \
  --output /tmp/edrandy-r05-f7-native --runtime /ruta/AppDir \
  --bios /ruta/mpr-17933.bin --maximum-host-seconds 600
```

Los checkpoints de F5 y F6 son `54382_active` y `68400_sample`.
`verification_tools/compare_native.py` compara las observaciones y ERB antes
de calcular diferencias de tiempo. Se conservan resúmenes, estados finales,
fuentes diagnósticas, mapas, ELF y recibos de las construcciones de control y
candidatas. Los discos temporales de diagnóstico se pueden reconstruir; no
forman parte de esta entrega. La BIOS y el runtime son dependencias externas.

La igualdad validada y la mejora medida cubren lo descrito aquí. El siguiente
salto hacia 53–55 estados nuevos por segundo requiere reducir mucho más el
coste restante de CPU, especialmente los lotes de actores señalados por el
perfil.
