# Motor compacto sobre R06

Este checkpoint reduce el coste del motor conservando el comportamiento de R06. Las tres ventanas nativas verificadas mejoran: **F5 +2,31 %, F6 +1,25 % y F7 +8,83 % en estados nuevos presentados por segundo**. La lentitud sigue siendo una diferencia importante con el arcade; este resultado todavía no alcanza el objetivo histórico de 53–55 estados/s.

Base de producto: `9d0293255f759e2ef538429827c405714d16f093`. La rama parte de la validación continua R06 `307d070a74173736b5c45e327d763ee58ed98537`. Aquella campaña identifica el binario anterior y no se atribuye automáticamente a éste.

## Resultado medido

| Ventana | Lógica R06 | Lógica nueva | Estados/s R06 | Estados/s nuevos | Aumento |
|---|---:|---:|---:|---:|---:|
| F5, `54382_active` | 44,7633 ms | 43,7400 ms | 21,9143 | 22,4208 | **2,3111 %** |
| F6, `68400_sample` | 41,7750 ms | 41,2767 ms | 23,4000 | 23,6935 | **1,2541 %** |
| F7, `76201_active` | 53,7033 ms | 49,2983 ms | 18,3141 | 19,9310 | **8,8284 %** |

Son 600 estados nuevos después de 40 de calentamiento por ventana, medidos mediante FRT/VBlank de Saturn emulada con Mednafen 1.32.1. Se conserva el mismo runtime, BIOS, observador, configuración, inputs y fuentes de diagnóstico que en cada control R06. Los tres comparadores estrictos pasan con el ERB terminal idéntico y sin estados omitidos ni descartes de caché. El tiempo de ejecución del ordenador no se usa como velocidad de Saturn.

Los porcentajes corresponden a estas ventanas acotadas. No son medias de una fase entera, no tienen intervalos estadísticos y no deben sumarse a los resultados de experimentos individuales. Véanse [las comparaciones completas](evidence/engine_scale/native_windows.json).

En F7 el coste de lógica baja 4,405 ms por estado, un 8,2025 %. Aun así, 19,93 estados/s requiere aproximadamente otro factor 2,7 para llegar a 53–55. La mejora del motor queda implementada; el objetivo de velocidad arcade permanece abierto.

## Cambios del motor

| Cambio | Trabajo que evita | Conservación del comportamiento |
|---|---|---|
| Páginas traducidas compartidas | Elimina 28 pares duplicados RAM/generic; libera 64.768 bytes en el experimento aislado | La transformación inversa reconstruye todo `translated.inc` original; conserva direcciones raw y el orden de accesos |
| Lotes de actor | Agrupa nueve regiones y reduce llamadas y derrames de registros observados en SH-2 | Mantiene admisión, flags, deuda de ciclos, aliases y fallback en entradas interiores |
| Scroll ROM → RAM por página | Procesa grupos dentro de una página ROM de 2 KiB, resolviendo una sola vez el puntero | Respeta límites de página, orden forward/reverse y reentrada tras expulsión; no retiene el puntero entre llamadas |
| Seis formas genéricas locales | Resuelve formas frecuentes dentro de su rama de decodificación | Conserva el camino original para otras formas y para accesos no admitidos |
| Membership exacto y filtro raster | Evita salidas falsas del intérprete y llamadas al raster fuera de su región | Preserva sincronizaciones de fallos, límites de presupuesto, polling y prioridad de la puerta pública de colisiones |

La tabla exacta contiene 2.141 entradas reales. El filtro anterior marcaba 12.520 PCs pares; sus 10.379 falsos positivos podían terminar lotes innecesariamente. La versión seleccionada mantiene las actualizaciones originales de los latches en esos cortes, aunque continúe ejecutando dentro del lote. **La tabla sola se descartó:** pasaba los replays fijos, pero fallaba las pruebas dirigidas de estado bruto de fallos.

Actor y scroll sólo entran en su ruta residente después de la publicación privada de la imagen original validada. El constructor remapea esa publicación únicamente en `project/assets.c`. La instalación pública de cualquier callback —incluido el mismo puntero— revoca la autorización, al igual que la desinstalación. `ER567_DISABLE_CPU` desactiva los kernels tardíos; `--frozen-baseline` conserva su construcción anterior. API, loader e imagen original `S2CPU.BIN` permanecen intactos.

El delta de producto son **dos archivos existentes modificados y ocho archivos nuevos**. Se compararon 1.133 fuentes originales: sólo difieren el constructor y el adaptador previsto. El intérprete de referencia, datos, gráficos, audio, main, fixtures, observadores y gates originales conservan sus bytes. El [recibo de preservación](evidence/engine_scale/original_source_preservation.json) y el [manifiesto del delta](ENGINE_SCALE_FILES_SHA256.json) fijan esos límites.

## Verificación

- **193/193 pruebas originales**, en 42 procesos de módulo, incluyendo `tests`, `phase34/tests`, `phase567/tests` y `phase567/reference`. Fuentes sin cambios durante la batería: [resumen](evidence/engine_scale/original_tests/summary.json).
- **11.720 estados completos host con la optimización activada**: 1.920 en F5–F7 y 9.800 en introducción, F1–F4, cuatro transiciones, créditos y cierre lógico. Cero diferencias en CPU, latches raw, Board, dispositivos, dirty, paleta y raster. Otros **1.920 estados** pasan con los kernels tardíos desactivados.
- Membership: 524.293 casos de selector, 23.318 lotes y siete límites de prioridad, con controles negativos efectivos. La herramienta portable reproduce los mismos headers desde inputs R06 fijados.
- Actor: oráculo de 66.824 casos y revisión adversarial de 45.693 casos, además de guardas de entrada. Scroll: matrices RAM/ROM y una revisión independiente de 292 casos que comprueba los valores después de expulsión y reentrada.
- Contrato público: siete compilaciones y siete ejecuciones independientes, incluyendo los gateways originales con y sin opt-in. No se modificaron sus expectativas: [revisión final](evidence/engine_scale/review/REVIEW.md).
- **Disco ordinario**, sin inicialización de benchmark: arranque frío, menú y F1 jugable observada después del tick 300, sin cargar savestates ni escribir memoria emulada: [resultado](evidence/engine_scale/cold_start/controller_result.json).

La regresión host utiliza ventanas independientes restauradas desde fixtures originales. De sus 9.800 estados adicionales, 9.513 inputs tienen filas originales contrastadas, 223 prolongan la receta periódica y 64 prolongan neutralmente el core después del cierre. Esos últimos no acreditan el menú residente. El [informe de regresión](evidence/engine_scale/early_regression/FINAL_KERNELS_CONTRACT.md) detalla el alcance.

No se ha ejecutado una nueva campaña nativa continua de siete fases con este binario ni se ha probado Saturn física. El ERB nativo terminal no serializa toda la máquina SH-2 ni las voces SCSP vivas; no se afirma equivalencia acústica completa.

## Memoria y recursos

La construcción ordinaria pasa el gate original. Su programa termina en `0x060db000`, frente a `0x060e3f90` del R06 ordinario: **36.752 bytes menos** tras integrar los nuevos kernels y tablas. Después de reservar el snapshot de render quedan 4.096 bytes intermedios y 38.828 auxiliares. No se ampliaron límites.

La imagen original `S2CPU.BIN` conserva sus 24.496 bytes y SHA256 `c941847c99624e6b12bcf348cdf26deb12ae6e424e2bd90d22b29cee02e204f2`. Los recursos y la capacidad ISO pasan sus comprobaciones originales. Los recibos están en [builds](evidence/engine_scale/builds).

## Reproducir y construir

Este repositorio conserva un checkpoint textual. `changes/` contiene la unión acumulada aplicable a los dos paquetes base descritos en [BASE_R04.json](BASE_R04.json); incluye R05, R06 y este delta. Mantener una copia R06 separada permite repetir los generadores y oráculos contra sus inputs originales.

1. Reconstruir los paquetes base según [README_R06.md](README_R06.md).
2. Copiar la unión actual de `changes/` sobre una copia de trabajo de esas fuentes.
3. Comprobar los hashes de [CHANGES_SHA256.json](CHANGES_SHA256.json).
4. Desde la raíz completa, ejecutar:

```sh
python3 -B build_late_perf.py --output /ruta/nueva/disco-motor-compacto --disc
```

El directorio de salida debe ser nuevo. `game.cue` abre el disco completo y referencia `game.bin`. Para jugar se usa el disco ordinario, no los discos de benchmark.

La batería original se reproduce desde este checkpoint con:

```sh
python3 verification_tools/run_engine_scale_tests.py \
  --source /ruta/fuentes-completas-candidatas \
  --output /ruta/nueva/pruebas-originales
```

Las herramientas y pruebas adicionales se documentan en [verification_tools/engine_scale](verification_tools/engine_scale/README.md). Los archivos `R06_FILES_SHA256.json`, los checkpoints anteriores y `validation/r06_continuous/` conservan su función histórica; no identifican la nueva imagen.

## Experimentos descartados

Se probaron políticas de caché, CPU en RAM interna, una puerta genérica global, variantes de actor/scroll y copias residentes del overlay con enlace directo al contexto. Los cambios que empeoraron el tiempo nativo se excluyeron, aunque conservaran el estado. Las copias residentes también revelaron una incompatibilidad de la instalación pública, que motivó la prueba y corrección de contrato seleccionada.

El primer intento final de F6 se interrumpió por falta de espacio del observador y no se acepta. Se repitió desde cero con los mismos BIN/ELF y la misma configuración; sólo el reintento completo figura en la tabla. Se conservan [el recibo de interrupción](evidence/engine_scale/excluded_f6_interruption.json) y [las mediciones experimentales](evidence/engine_scale/experiments.json).
