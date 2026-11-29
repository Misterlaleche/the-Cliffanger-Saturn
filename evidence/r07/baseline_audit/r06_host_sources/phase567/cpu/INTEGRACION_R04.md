# R04: aceleración aislada de las fases 5, 6 y 7

Esta ampliación reduce el coste de ejecutar determinadas rutinas originales del Motorola 68000 en Saturn. El contenido de las siete fases procede de R03. Los nuevos ejecutores se encuentran exclusivamente en `phase567/cpu/`; las implementaciones del núcleo, del renderizador, del audio, de los optimizadores anteriores y del SDK se conservan.

El informe `README_R04.md` de la raíz y `evidence/r04/final_validation.json` describen el resultado medido y sus límites. Esta guía define las dependencias para una integración posterior con el motor optimizado.

## Archivos y responsabilidad

| Archivo | Responsabilidad |
|---|---|
| `er567_board.c` | Unidad de traducción alternativa: incluye `project/logic/board.c` intacto, renombra su función `er_fast` y añade una comprobación acotada antes de delegar en ella. |
| `er567_overlay.c` | Conserva la entrada ABI3, comprueba fase/CPU y encadena el overlay original. |
| `er567_scroll.inc` | Ejecuta las secuencias originales de desplazamiento de palabras, desplazamiento de largos y triples de copia de mapas. |
| `er567_map_continuation.inc` | Reutiliza los triples anteriores y añade la preparación de fila, incremento de cursor, DBF y BRA originales. |
| `er567_collision.inc` | Ejecuta las instrucciones seleccionadas de las rutinas de colisión compartidas por las fases tardías. |
| `er567_collision_words.inc` | Palabras y límites de instrucciones fijados contra la ROM World v3. |
| `../../build_late_perf.py` | Receta de construcción R04; las recetas anteriores siguen disponibles. |
| `../../tools/phase567_perf/` | Constructor del overlay, comparación diferencial, reproducción de rutas y diagnóstico nativo separado. |

No compilar simultáneamente `er567_board.c` y `project/logic/board.c`: el primero ya incluye el segundo. El constructor R04 sustituye una sola unidad en la receta. No necesita copiar cambios dentro del núcleo.

## Dependencias obligatorias

| Dependencia | Contrato conservado |
|---|---|
| Programa original | World v3, SHA-256 `899cda0a02f78a2adca384162d868a86c0523e904f99f68b64bcdab308538ffe`. Otra revisión requiere rehacer las pruebas y la identificación de instrucciones. |
| `project/logic/overlay_api.h` | ABI 3, contexto de 48 bytes en SH2; las estructuras `M68kCpu` y `Board` deben mantener sus campos, tamaños y semántica. |
| Cargador existente | Una reserva de 24.576 bytes para `S2CPU.BIN`; comprobaciones originales de cabecera, relocalizaciones y símbolo de entrada. |
| Bus y ROM | Callbacks y caché originales. Las escrituras de mapas pasan por `ctx->w4` y conservan los indicadores de suciedad. El acceso directo se limita a regiones admitidas por las comprobaciones. |
| Núcleo 68000 | Presupuesto indivisible por instrucción, deuda de ciclos, PC/PPC/IR, CCR/SR, registros completos, IRQ, trazas y estado de fallos. |
| Estado de fase | F5: selector 0/ordinal 16; F6: 4/20; F7: 24/24; final: 24/28. Se leen del estado original, no del tiempo del host. |
| Herramientas de construcción | Compilador SH2 GCC 8.2 y SDK suministrados; enlazador y empaquetador conservados. `build_late_perf.py` comprueba las identidades y los límites de memoria. |
| Recursos | Los recursos R03, su contenedor `S567DATA.BIN` y las doce pistas CDDA permanecen en la receta. No se sustituyen gráficos, música ni efectos para ahorrar tiempo. |

Si el motor posterior cambia la estructura del contexto o de la CPU, no basta con conservar el número de versión: hay que adaptar este módulo y repetir las comprobaciones de disposición y equivalencia. Tampoco deben eliminarse los callbacks de mapas ni los compromisos de registros observables durante una lectura/escritura.

## Rutinas originales cubiertas

| Intervalo ROM | Trabajo especializado |
|---|---|
| `0x000518–0x000DBC` | Instrucciones de colisiones, aritmética, comparaciones, movimientos y saltos. Las formas no admitidas, incluidos MOVEM/RTS de salida, vuelven al ejecutor conservado. |
| `0x05D1E0–0x05D35E` | Grupos de desplazamiento de palabras en ambos sentidos. |
| `0x05D38E–0x05DD8C` | Grupos de desplazamiento de largos en ambos sentidos. |
| `0x05DE40–0x05DED8` | Copias de mapas con preparación y avance de filas. La continuación termina en `0x05DEDA`. |

Los intervalos son filtros preliminares: sólo se ejecutan los límites exactos de instrucción reconocidos. La entrada legado real `0x000DBE` queda fuera de la nueva ruta. La prueba del gateway trata explícitamente el falso positivo del bitmap conservador en `0x000DB0–0x000DBC`.

La admisión exige CPU 68000, presupuesto positivo, PC coherente, estado normal de excepciones y ausencia de IRQ no enmascarada, traza o callbacks de instrumentación incompatibles. Una denegación inicial no cambia el estado. Si ya se ha retirado un prefijo válido y la siguiente instrucción exige el camino genérico, se devuelve ese prefijo y se reanuda exactamente en el PC siguiente. La presencia de `pending` conserva directamente el protocolo del overlay anterior.

## Composición y memoria

`tools/phase567_perf/build_overlay.py` compila el overlay anterior desde su fuente intacta y renombra únicamente su símbolo público en el objeto a `er567_frozen_overlay`. Enlaza la extensión y aplica el empaquetador original. La prueba compara las secciones asignables del objeto antes y después del cambio de nombre.

El overlay combinado validado ocupa **22.944 bytes** de los **24.576 reservados**, con ABI3/contexto48. La reserva no crece. Su SHA-256 es `4626b56e02cd61a1809d86d992f8b4954b005ab6315952de399cfd47b56ea5b4`. El límite del overlay y el de WRAM residente son comprobaciones distintas; ambos deben pasar en cada enlace final.

El adaptador residente se compila con la receta y el LTO existentes. La memoria de la instantánea continúa requiriendo 27.300 bytes con cabecera. Consultar el `memory_admission.json` del ejecutable concreto: el tamaño del diagnóstico no acredita el tamaño del producto.

## Construcción y retirada

Desde la raíz de las fuentes reunidas, con un directorio de salida nuevo:

```sh
python3 -B build_late_perf.py --output /tmp/edrandy-r04 --disc
```

Esta orden genera el disco normal de siete fases. No contiene checkpoint automático ni parada de diagnóstico.

El control de rendimiento usa `--frozen-baseline`: compila el `Board` y el overlay originales de R03. La opción `--disable-stage567-cpu` mantiene el gateway nuevo pero desactiva sus ejecutores, y sirve para aislar ese coste; no es el control del rendimiento neto publicado.

Para retirar toda la ampliación y construir la base conservada se sigue usando `build_all_stages.py`. No es necesario deshacer ediciones de `project/logic/`, del renderizador o del SDK.

## Pruebas reproducibles

```sh
python3 -B -m unittest discover -s tests -v
python3 -B -m unittest discover -s phase34/tests -v
python3 -B -m unittest discover -s phase567/tests -v
python3 -B -m unittest discover -s phase567/reference -v
python3 -B tools/phase567_perf/compare_routes.py --full --output /tmp/edrandy-r04-routes
```

El oracle de las instrucciones es el intérprete original. Se comparan ciclos, registros, CCR, estado de fallos y accesos de bus ordenados, incluidos A0/A1 durante cada acceso. La comparación de rutas utiliza el motor traducido R03 como control y cubre 46.770 estados completos, incluidos transiciones y final. Son pruebas complementarias; una no sustituye a la otra.

Para repetir un par nativo F6:

```sh
python3 -B build_late_perf.py --output /tmp/edrandy-r04-f6-control --frozen-baseline --diagnostic-checkpoint 68400_sample --benchmark-jobs 600 --benchmark-warmup-jobs 40 --disc
python3 -B build_late_perf.py --output /tmp/edrandy-r04-f6-candidate --diagnostic-checkpoint 68400_sample --benchmark-jobs 600 --benchmark-warmup-jobs 40 --disc
python3 -B tools/phase567_perf/run_benchmark.py --cue /tmp/edrandy-r04-f6-control/game.cue --elf /tmp/edrandy-r04-f6-control/game.elf --output /tmp/edrandy-r04-f6-control-native --maximum-host-seconds 600
python3 -B tools/phase567_perf/run_benchmark.py --cue /tmp/edrandy-r04-f6-candidate/game.cue --elf /tmp/edrandy-r04-f6-candidate/game.elf --output /tmp/edrandy-r04-f6-candidate-native --maximum-host-seconds 600
```

El transporte requiere el runtime Mednafen suministrado y una BIOS aportada por el usuario, fuera de los paquetes de entrega. Sus rutas pueden indicarse con `--runtime` y `--bios`. Los otros checkpoints medidos son `54382_active` y `76201_active`.

Cada lado debe tener el mismo checkpoint, fuente diagnóstica, traza de entradas, calentamiento y número de trabajos. Comparar los bytes finales ERB **y** el recibo CPU/Board/entradas/sonido; dos ejecuciones individualmente aprobadas no demuestran por sí solas un par equivalente.

El diagnóstico genera su propia unidad `main_diagnostic.c` y un wrapper de lectura del renderer. Espera el tick realmente mostrado y mantiene el estado final mediante un bucle con interrupciones habilitadas. Ese wrapper se compila únicamente con `--benchmark-jobs`; no sustituye el renderizador de producción. Los ensayos anteriores con un cierre inestable se conservan como diagnóstico histórico y no fundamentan las cifras finales de presentación.

## Alcance del resultado

Las medidas publicadas son FRT y VBlank de Saturn emulada, con caché Full, ventanas de 600 trabajos y 40 de calentamiento. La velocidad del host o del iPhone no se utiliza para calcular FPS de Saturn. La cadencia es el número de estados nuevos presentados dividido por la duración emulada hasta observar la última presentación; no es un percentil por frame ni una medida en consola física.

R04 no acredita todavía 53–55 FPS, una partida nativa continua de F1 a F7, todas las rutas de juego ni equivalencia arbitraria píxel a píxel. Conserva las limitaciones de contenido y referencia documentadas en R03. Las mejoras observadas se publican por ventana, sin extrapolarlas a toda la fase.
