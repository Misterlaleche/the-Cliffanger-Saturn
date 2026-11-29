# R05: prefijos de movimiento de actores

Esta especialización añade únicamente tres entradas del programa World v3.
Las pruebas de CPU/bus, las 46.770 comparaciones de estados host, los gates
de memoria y los A/B nativos de F5/F6/F7 pasan. El prefijo se incorpora a la
entrega final. Las medidas de cadencia proceden de Saturn emulado, no del
tiempo de ejecución de las pruebas host.

## Contrato de entrada

| Entrada | Instrucciones | Presupuesto mínimo | Ciclos cargados | PC final | PPC final | Fault PC final |
| --- | ---: | ---: | ---: | --- | --- | --- |
| `0x62B56` | 6 | 81 | 100 | `0x62B6E` | `0x62B68` | `0x62B6C` |
| `0x62B5C` | 5 | 65 | 84 | `0x62B6E` | `0x62B68` | `0x62B6C` |
| `0x62B7C` | 5 | 65 | 84 | `0x62B8E` | `0x62B88` | `0x62B8C` |

Se conservan las guardas existentes de fase, ABI, CPU, interrupciones,
excepciones y callbacks. A5 debe ser par y señalar un intervalo canónico de
Work RAM de `0x24` bytes. Las otras entradas y los presupuestos insuficientes
se rechazan antes de leer datos o modificar el estado; continúan por el
dispatcher congelado.

La entrada principal escribe primero el byte `1` en `A5+0x11`. El núcleo
común lee una velocidad de 16 bits en `A5+0x20` o `A5+0x22`, extiende su signo
y desplaza ocho bits usando aritmética unsigned. D0 recibe ese resultado.
Después suma D0 a la posición larga en `A5+4` o `A5+8`, conserva la escritura
completa y vuelve a leer su palabra alta para ejecutar el `ANDI.W #0x01FF`.
La palabra baja de la posición sobrevive.

El orden de datos es: escritura de byte opcional, lectura de velocidad,
lecturas alta/baja de posición, escrituras alta/baja de la suma, relectura de
la palabra alta y escritura de la palabra alta enmascarada. Son ocho o siete
eventos. No se omite la escritura intermedia de la suma.

X procede del carry de la suma de 32 bits. Z depende sólo de la palabra alta
enmascarada, incluso si la palabra baja es distinta de cero. N/V/C quedan a
cero y se conservan los bits superiores de SR. IR termina en `0x026D` y el
latch de fault es válido. No cambian los registros de dirección, D1, D7 ni
`target_cycles`.

La última instrucción es `ANDI.W` con inmediato y desplazamiento. El
intérprete fija el fault PC antes de consumir el desplazamiento, por eso el
latch final es PC final menos dos, no PC final. Los tests comprueban estos
valores ejecutando primero las instrucciones originales.

El grupo usa únicamente RAM directa. El contrato de traza conserva accesos,
valores y A0/A1; los metadatos intermedios PC/SR/deuda/fault se publican al
terminar el grupo, como en la fusión de desplazamiento ya existente.

## Alcance del gateway

El adaptador residente añade el intervalo de selección `0x62B56..0x62B7C`.
El overlay admite solamente las tres entradas de la tabla. Los veinte PCs
pares del intervalo no pertenecen al bitmap legacy conservador ni a los
selectores phase2/raster/phase34. El nuevo verificador de gateway comprueba
esa precedencia y conserva los protocolos anteriores de fallback y pending.

Las entradas internas `0x62B5C` y `0x62B7C` cubren reanudaciones. El generic
congelado puede atravesarlas dentro de un lote, de modo que no se presupone
que el kernel acelerará ambos ejes en cada pasada.

## Pruebas y procedencia

`tools/phase567_perf/fixtures/actor_prefix_world_v3.json` conserva las dos
secuencias exactas y sus límites originales, procedentes del listado Ghidra
R04. El SHA256 de todo `PROGRAM.BIN` es
`899cda0a02f78a2adca384162d868a86c0523e904f99f68b64bcdab308538ffe`.

El wrapper diferencial incluye `differential.c` sin modificarlo y añade la
traza de bytes necesaria para la primera instrucción. Pasaron 1.364 casos:
1.071 admisiones exactas y 293 rechazos intactos, además de 25 guardas y tres
comprobaciones explícitas de metadatos del intérprete. Se cubren todos los
CCR iniciales, velocidades negativas, carry, Z con palabra baja no nula,
presupuestos alrededor de cada corte y límites/alineación de A5.

El nuevo gateway pasó once entradas aceptadas/rechazadas/sin overlay, seis
fronteras externas, el nuevo intervalo completo y el protocolo pending
anterior. Los tests originales no cambian.

Desde la raíz del proyecto:

```sh
python3 -m unittest discover -s tests -p test_stage567_actor_prefix.py -v
python3 tools/phase567_perf/build_overlay.py out/actor_overlay
python3 build_late_perf.py --output out/actor_normal
```

## Memoria observada

El overlay requiere **23.972 bytes**, 560 más que el candidato de dos
optimizaciones. Quedan **604 bytes** bajo la reserva intacta de 24.576.

Con los mismos flags, objetos y linker script del build normal de control,
el gateway pasa de **88 a 104 bytes**. `.text` crece 16 bytes, absorbidos por
la alineación antes de `.rodata`: `program_end` permanece en `0x060E3F90`.
El gate normal mantiene 112 bytes de hueco central y 6.060 bytes auxiliares
después de la instantánea, sin ampliar ninguna reserva.

El paquete del overlay tiene SHA256
`1210463d1c3f1add3e34dbb419593055bb5608b6475ebd645d4e696b5d16ef29`.
La compilación normal completa desde el ROOT original confirmó esos límites.

## Decisión nativa

Con 600 trabajos medidos tras 40 de calentamiento, las tres ejecuciones
finales pasan la comparación literal de main y renderer diagnósticos, los
hashes de runtime, BIOS y observadores, la configuración, y los estados ERB
finales frente al control. El ensayo previo en un snapshot reubicado se
conserva como exploratorio: su wrapper de renderer contenía otra ruta y el
comparador estricto lo rechazó. No se relajó ese requisito; se reconstruyó y
midió desde el mismo ROOT que los controles.

| Ventana | Dos optimizaciones | Con prefijo actor | Diferencia de coste |
| --- | ---: | ---: | ---: |
| F5 | 44,4367 ms | 44,5317 ms | +0,0950 ms |
| F6 | 41,4950 ms | 41,4950 ms | 0,0000 ms |
| F7 inicial | 59,8483 ms | 59,5450 ms | −0,3033 ms |

Se conserva el prefijo por la reducción en la fase más lenta. F5 y F6
también permanecen por debajo del coste de R04. El coste de memoria y el
pequeño retroceso de F5 frente a la etapa intermedia quedan explícitos; no se
atribuye al prefijo todo el tiempo de la rutina de actores. Los resultados
finales frente a R04 y sus límites figuran en `README_R05.md`.
