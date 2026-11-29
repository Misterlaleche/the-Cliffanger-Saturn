# Revisión independiente de builds finales R06

**Resultado: PASS.** La construcción normal y los tres diagnósticos finales contienen el paquete integrado correcto y conservan las condiciones de sus controles. Las tres ejecuciones nativas finales y las seis comparaciones contra R04/R05 también pasan las comprobaciones de identidad realizadas sobre sus recibos y artefactos retenidos.

Esta revisión sólo leyó fuentes, mapas, recibos y artefactos ya producidos. No ejecutó nuevas builds, tests, comparadores ni sesiones de Mednafen, y no repitió la auditoría completa R04. El detalle de cada comprobación y los SHA-256 de los recibos están en `/tmp/cliffhanger-r06/final_build_review.json`.

## Identidad de las cuatro builds

| Build | Fuentes coincidentes | Paquete, bytes | Hueco antes del motor, bytes | Auxiliar tras snapshot, bytes | Resultado |
| --- | ---: | ---: | ---: | ---: | --- |
| actor_production | 103/103 | 24,496 | 112 | 6,060 | PASS |
| actor_f5 | 103/103 | 24,496 | 2,368 | 6,060 | PASS |
| actor_f6 | 103/103 | 24,496 | 2,304 | 6,060 | PASS |
| actor_f7 | 103/103 | 24,496 | 2,368 | 6,060 | PASS |

Cada `compiled_source_identity` contiene 103 archivos y coincide con ROOT. Frente a R05 sólo hay tres fuentes compiladas existentes modificadas (`er567_board.c`, `er567_collision.inc`, `er567_overlay.c`) y tres archivos añadidos (`er567_actor_full.inc`, `er567_actor_full_data.inc`, `er567_collision_compact.inc`). No falta ninguna fuente del control.

Las cuatro copias reales de `resources/S2CPU.BIN` tienen **24.496 bytes** y SHA-256 **`c941847c99624e6b12bcf348cdf26deb12ae6e424e2bd90d22b29cee02e204f2`**. Sus manifiestos y recibos de construcción declaran paquete escrito, imagen/memoria de 24.268 bytes, bloque requerido de 24.496, límite original de 24.576 y 41 relocaciones. El margen es de **80 bytes**. Las fuentes del overlay y sus ELF también coinciden con los recibos.

El compilador y objcopy coinciden por hash con R05. Los objetos congelados anterior y renombrado son idénticos a R05. Los comandos de construcción mantienen las mismas opciones tras sustituir únicamente la carpeta de salida y resolver una diferencia de nombre del intérprete: `python` y `python3` apuntan al mismo `python3.12`, con SHA-256 `fa67443527ed9647f760d807e2a38f26340757123e643c4639cf273ed15d5ea7`.

## Memoria normal

El mapa normal confirma `__bend = 0x060e3f90`, comienzo del área del motor `0x060e4000` y fin `0x060f39a8`. La aritmética independiente sobre esos símbolos reproduce el recibo: 112 bytes intermedios, 33.360 bytes auxiliares antes de reservar el snapshot de 27.300 y **6.060 bytes auxiliares restantes**. El fragmento intermedio de 112 bytes no se cuenta como zona de asignación utilizable por el gate.

El recibo normal es idéntico al de R05. Usa el `project/main.c` normal, sin inicialización diagnóstica; la omisión de la traza antigua de fase 1 ya era parte de R05. Los diagnósticos tienen huecos intermedios distintos, pero no sustituyen la comprobación normal. El margen de 80 bytes del paquete es una restricción distinta de esos márgenes residentes. Esta comprobación acredita la admisión enlazada definida por el gate; no inventa una nueva medida de heap de hardware físico.

## Diagnósticos y recursos

Para F5, F6 y F7 se verificaron los bytes de `main_diagnostic.c`, `render_diagnostic.c`, `BENCH.BIN`, `inputs.tsv` y `manifest.json`. Cada archivo coincide con su control R04 y R05 de la misma fase. Los manifiestos completos, incluidos checkpoint, entradas, 600 jobs, 40 de calentamiento y configuración de observación, son iguales. También coinciden con los manifiestos embebidos en los recibos de build.

El hash literal común del renderer diagnóstico es `f1d5006b74a90af11c75ae783ca8067d0f615c011bee135987e47e4b778f7b2a`; se mantuvo el mismo ROOT absoluto. El renderer y main originales siguen coincidiendo con sus hashes registrados.

Los recibos de recursos de fase 3/4 y fase 5/6/7 son iguales a R05, incluidos el paquete virtual y los hashes de sus miembros. En los recibos de payload del disco sólo cambian `0.bin` y `S2CPU.BIN`, como corresponde al programa residente y al overlay. Los tres gates ISO registran **63 entradas de 64 admitidas**; las tres comprobaciones CDDA registran las **12 pistas verificadas**.

## Ventanas nativas finales

| Ventana | Checkpoint | Lógica media, ms | Estados nuevos/s | Presentación vs. R05 | Presentación vs. R04 |
| --- | --- | ---: | ---: | ---: | ---: |
| F5 | 54382_active | 44.763333 | 21.914324 | -0.488400% | +4.884005% |
| F6 | 68400_sample | 41.776667 | 23.400041 | -0.651890% | +0.977836% |
| F7 | 76201_active | 53.703333 | 18.314114 | +10.714286% | +13.010204% |

Se verificaron los hashes de las capturas terminales y ERB finales, el enlace de cada captura con su ELF y los archivos fijados por los recibos de entrada. Los ERB finales coinciden con los controles R04 y R05 correspondientes. También coinciden los estados de CPU/Board, fuentes del observador, librería del backend, configuración del emulador salvo la ruta del disco, caché Full y hashes de runtime/BIOS.

Los seis recibos del comparador pasan; sus métricas coinciden con los resúmenes originales y sus porcentajes se recalcularon aritméticamente. El comparador conservado mantiene SHA-256 `7e38ee2c8e3cb2aadb2fc759082001a3f516a9bdaa2365594ccab8f8399e8af3`.

Cada ventana presenta exactamente 600 estados después de 40 de calentamiento, con tick terminal y tick mostrado iguales al previsto. No aparecen estados omitidos, descartes de caché, solicitudes gráficas del benchmark, FRT inválidos, wraps del contador de lógica, savestates cargados ni escrituras externas. Las medias de lógica se obtienen de los totales FRT divididos por 600; la tasa de presentación se reproduce con 600 dividido por el tiempo emulado.

**El resultado no es una mejora uniforme frente a R05.** F5 pierde 0,488400 % de estados nuevos/s y F6 pierde 0,651890 %; sus costes medios de lógica aumentan 0,231667 y 0,281667 ms. F7 gana 10,714286 % de estados nuevos/s y ahorra 5,841667 ms de lógica. Las tres ventanas siguen por encima de R04. Estos resultados respaldan la decisión explícita de priorizar la ventana más lenta y conservar R05; no justifican ocultar las regresiones, promediar fases ni extrapolar a una fase completa. No hay medición en Saturn físico.

## Conservación de evidencia y discos reproducibles

Antes de la reclamación de espacio, esta revisión verificó mediante SHA-256 los dos discos F7: `game.bin` (280.835.856 bytes) y `game.iso` (35.565.568 bytes), además de su captura terminal, ERB, ELF, RAW, mapa, CUE, recibos y fuentes. El recibo `/tmp/cliffhanger-r06/f7_generated_media_retention_review.json` limita la reclamación a esas dos rutas exactas, con 316.401.424 bytes lógicos en total. El revisor no eliminó archivos. La revisión final utiliza ese recibo cuando los discos ya no están, y comprueba que la evidencia retenida sigue presente.

## Evidencia material pendiente de revisión de entrega

Las builds y las tres ventanas nativas ya tienen evidencia suficiente dentro del alcance descrito. Quedan por revisar el informe final en su versión definitiva, el manifiesto y contenido del ZIP, su lectura posterior, y el recibo final de durabilidad en GitHub. El informe debe conservar las pérdidas F5/F6 y la mejora F7 con sus unidades y alcance. No se propone repetir suites ni benchmarks que ya tienen entradas verificadas y resultados finales válidos.
