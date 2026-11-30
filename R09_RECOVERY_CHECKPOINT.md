# R09 — punto de recuperación tras desconexión del entorno

**Estado: implementación y pruebas terminadas en el entorno local; entrega sin finalizar.**

Este archivo conserva el estado observado el 30 de noviembre de 2026. Se escribió
mediante el conector de GitHub después de que el executor quedara `unavailable`.
**Este commit contiene únicamente el punto de recuperación. No contiene el código
R09 ni sus recursos o binarios.** El resto de esta rama sigue correspondiendo a
R08 hasta que se recupere y publique el árbol de trabajo. No se ha mezclado con
la rama principal.

## Petición que originó la revisión

Continuar desde R08; asegurar F1–F7; restaurar el logo de Data East y la
animación de entrada; ocultar HUD/créditos durante las cargas; corregir los
sprites corruptos al pulsar Start desde attract; ampliar el diagnóstico para
distinguir las cargas reales del CD.

Base R08: `a687ad396d78c8fc5dd50f3ed2b84970feebbfcc`.
Antes de editar se verificaron los 47 hashes de la unión acumulada R08.

## Ubicación de los resultados antes de la desconexión

| Elemento | Ruta local |
|---|---|
| Repositorio y evidencia | `/tmp/cliffanger-r09` |
| Fuentes completas de trabajo | `/tmp/cliffanger-r09-build` |
| Construcción final ordinaria | `/tmp/cliffanger-r09-native03` |
| Base completa R08, sin editar | `/workspace/scratch/8193d2d3004a/source` |
| Workspace de esta continuación | `/workspace/scratch/df75d7a58fde` |

Estas rutas identifican archivos cuya existencia se comprobó antes de la
desconexión. No garantizan que el servicio los conserve tras reiniciar el entorno.
No sustituir los archivos perdidos por otros nuevos bajo los mismos hashes.

El repositorio local estaba en `fix/r09-flow-diagnostics`, todavía con HEAD R08 y
los cambios sin commit. Esta rama remota se creó posteriormente desde ese mismo
R08 para guardar este documento. Si se recupera el repositorio local, incorporar
primero este commit remoto sin perder los cambios locales.

## BIN/CUE final construido y verificado

| Archivo | Bytes | SHA-256 |
|---|---:|---|
| game.bin | 285662160 | `6cd45173980097c12a6e4b2cf077ee03403100ea3be6b5a670fc581bdcee94d2` |
| game.cue | 615 | `df38a495f9666afbca254d4e19a73a62bad4b707e90fb5d0d5d599a5ba8e9574` |
| game.elf | 524780 | `c52cb2ab5c8db8785e2f025cfae31a80809d7deff092a26f2e1f030fb6e0512f` |
| game.raw | 461980 | `1fbdf851ce9bddcee3751a5f53163610cd7441b01b704826ca0021fecd1784d3` |

Mapa final: `32ec213c5fd64bd6006c4a7cbc557206a31e3c69dfbdf919c40ab8658aba3b1d`.

Los recibos están copiados en `evidence/flow_r09/build/`, incluido
`rebuild_receipt.json`. El estado de ese recibo es
`BUILT_REQUIRES_NATIVE_VALIDATION`, porque registra exclusivamente la construcción;
las pruebas nativas posteriores tienen sus propios informes y no deben
reescribir retrospectivamente el recibo de construcción.

Se verificaron la identidad de las fuentes compiladas, los recursos, el contenido
del BIN real, 39 miembros virtuales, las doce pistas anteriores y la nueva pista.
El ISO contiene 62 archivos más las dos entradas de directorio: exactamente
64 registros. El disco tiene trece pistas de audio y una de datos.

Admisión de memoria:
- `__bend = 0x060e1120`.
- `JO_WORK = 0x060e4000–0x060f39a8`.
- Zona intermedia: 12000 bytes; auxiliar: 33360 bytes.
- Instantánea de 27300 bytes admitida; quedan 6060 bytes auxiliares.

Para liberar duplicados se borraron únicamente `native03/cd/`,
`native03/tracks/` y `native03/game.iso` después de comprobar otra vez el hash
del BIN/CUE. Se conservaron BIN/CUE/ELF/mapa/recibos. Los archivos de construcción
intermedios native01/native02 también habían sido reducidos; sus informes y
capturas relevantes seguían conservados.

## Implementación que estaba en el árbol local

### Fases

La auditoría independiente del disco final pasó:
`evidence/flow_r09/r09_stage_assets.json`.

| Fase | Selector original | Ordinal activo | Bancos |
|---|---:|---:|---|
| F1 | 8 | 0 | Residencia F1 |
| F2 | 12 | 4 | Residencia F2 |
| F3 | 16 | 8 | 0, 1, 2 |
| F4 | 20 | 12 | 1 |
| F5 | 0 | 16 | 1, 2, 3 |
| F6 | 4 | 20 | 0, 1, 2 |
| F7 | 24 | 24 | 0, incluido el final |

No se añadió selector de fases: «Comenzar partida» inicia F1. F4 banco0 y F5
banco0 son entradas de referencia no seleccionadas, no fases ausentes. Los
recursos y callbacks de las siete fases están comprobados; esta afirmación no
equivale a haber completado una campaña nativa nueva de siete fases.

### Presentación y cambios de recursos

R08 reproducía HUD/barco sobre negro y fragmentos de portada al pulsar Start
desde attract. R09 oculta VDP1 y VDP2 antes de reemplazar recursos. El menú
espera su primer tag completo; el mundo espera una vista válida de los recursos
nuevos. F1→F2 usa la misma barrera. El texto de carga deja de añadirse a una
tabla que acaba de entrar en PLAY.

La fuente del menú pasó de la dirección mutable 0x36800 a la copia idéntica
e inmutable ya existente en 0xf000. El panel de diagnóstico dispone de su
propia barrera y al cerrarlo invalida vistas antiguas.

Renderer final `project/render.c`, 43876 bytes:
`b4c7511d64fb7cbb1680fe48e1f942210bb8d692626014175e9f080516bed3d9`.

### Apertura original

Se incorporaron los estados originales 1–2431: Data East, puntuaciones y
secuencia narrativa, antes de la portada existente en 2432. La comparación
registró 147309358 píxeles de arte RGB555 y cero diferencias; excluye
explícitamente las huellas originales de INSERT COIN/créditos de la cabina.
Se conservaron 27 latches raster visibles distribuidos en 12 estados.

Cadencia 37609/38634, sin saltar estados. Los comandos y cronología usan
244964 bytes temporales en WRAM baja 0x00200000; no amplían el heap. Los
punteros se revocan antes de reutilizar esa zona para PROGRAM/ROMPACK.
El atlas y las LUT permanecen residentes: no hay lecturas por cuadro durante
la reproducción. Start permite saltarla.

Los efectos 0x35 y 0x1A son originales. La pista6 anterior duraba19.2s, frente
a23.693707s del intervalo musical original. Se añadió la música completa 0x0F
como pista física14, conservando muestras y números de las doce pistas previas.
La nueva captura tiene1044893 muestras estéreo PCM16 a44100Hz y571 muestras
cero de relleno para1778 sectores, sin cambio de ganancia ni remuestreo.

Procedencia:
- ROM suministrado: SHA-256
  `59944ff10c07d83e27af3dacdad87f042bc07a98305ef10eefa5c7c415d77914`.
- `asset_sources/Verificacion/R09/startup/manifest.json`:
  `8118b07d1ffee450c79fd03682f9091da202ca47b8d1ea7a01d39e6205a1346f`.
- `project/startup_assets.json`:
  `ad56e318870af41ac60d311174eb06baf302703a284b0601c98288916bd28e3b`.

### Diagnóstico

X abre/cierra; izquierda/derecha cambia las cuatro páginas; Y dentro del panel
reinicia estadísticas conservando la caché. Fuera del panel, Y conserva su
función de crédito. La lógica queda detenida mientras el panel está abierto.

1. Rendimiento y peticiones gráficas.
2. RAW/caché: peticiones, tramos servidos desde RAM, llamadas al lector, sectores,
   bytes recibidos, reintentos, errores, lecturas del índice y último archivo/
   sector; junto a estadísticas agregadas del SDK.
3. Escena/vídeo: ticks CPU/vista/presentación, modo, selector, ordinal, script,
   clave de fase, EDSR/TVSTAT, BGON/PRISA/PRISB, calidad del reloj.
4. 68000: PC/SR/IR, D0–D7, A0–A7 y latches históricos de excepción.

BGON/PRISA/PRISB son puertos sin lectura de retorno. El código final conserva
cada valor programado en sombras volátiles, y X captura esas sombras antes
de ocultar el mundo. Los rótulos dicen «ULT. PROGRAMADO». EDSR/TVSTAT se leen
del hardware. Se añadió una regresión con puertos simulados de solo escritura.

Las peticiones gráficas no son lecturas físicas. RAW observa el adaptador;
el SDK también recibe accesos directos de otros cargadores. Los bytes del SDK
son solicitados; sus VBlanks no miden exclusivamente tiempo mecánico ni cubren
por completo retornos erróneos. No sumar RAW y SDK como tráfico independiente.
No se cambió la política de caché ni el orden de audio/lectura.

## Pruebas finales observadas

### Suite histórica y casos R09

- `evidence/flow_r09/preserved_tests_final/summary.json`: PASS, 42 módulos,
  193 casos originales, fuentes sin cambios durante la ejecución.
- Inventario original:
  `727c9dbac4d15d3a925771cf967a3f73bba96c15fabb0c287b46f6a15b868788`.
- Solo el pequeño arnés C de viewport declara cuatro globals nuevos en dos
  líneas; la normalización reconstruye exactamente el hash original.
  Las expectativas y los otros41 módulos no se alteran.
- `evidence/flow_r09/r09_tests_final/summary.json`: PASS, 48 casos nuevos
  más5 comprobaciones existentes afectadas; fuentes sin cambios.
- Desglose de los48 nuevos: presentación12, render de apertura3, recursos8,
  CDDA5, diagnóstico de disco7, transiciones10 y visibilidad3.
- Además: controles de admisión del generador de benchmarks y regresión del
  verificador F1→F2. No sumar casos solapados para inflar el total.
- 59 archivos protegidos de CPU/geometría, perf.c/h y scene_audio.c permanecían
  idénticos a R08.

### Apertura, attract, partida nueva y diagnóstico

Informe autoritativo:
`evidence/flow_r09/native_r09_final_verified/result.json`.

PASS sobre native03, Full cache,84.405091458s host,267 observaciones,
60 estados originales retenidos, salida normal, entradas sin cambios.
No cargas de estado, escrituras de memoria ni modificación de estados.

La secuencia recorre2431 estados y llega naturalmente a la portada/attract.
Start vuelve a SELECT y arranca F1 nueva. Se capturan las cuatro páginas,
la congelación/reanudación de lógica y el reset sin vaciar la caché.
Los registros anteriores a X263/1030/1794 coinciden con las sombras0107/0406/0702.
La música está en track14/PLAY en la parte tardía (posición2313,22.79s,
sin repetición) y se detiene en2358.

En ese ensayo RAW ya estaba a cero antes de Y, por lo que no prueba por sí
solo RAW-no-cero→0; ese comportamiento sí tiene prueba host. Se evita confundirlo
con el reset automático de contabilidad al cambiar de fase.

Informes adicionales:
`R09_NATIVE_FLOW_REPORT.md`, `r09_attract_visual_audit.json`.
La prueba R08 `native_r08_attract` reproduce la corrupción anterior.

Se conservan los ensayos intermedios, claramente separados:
- native02 corrigió el flujo pero reveló el problema de leer puertos de escritura.
- `native_r09_final` falló por un error de ancho del analizador (5×32 en lugar
  de5×16); no era un fallo del producto.
- `native03_diagnostic_abi_check.json` demuestra la decodificación correcta.
- `native_r09_final_verified` es la ejecución final completa que pasó.

### F1→F2 real con entradas normales

Directorio: `evidence/flow_r09/native_r09_f1_f2/`.

- Controlador original: PASS,634 observaciones F5,320.12s host, salida normal.
- Final original F1 observado en tick11544.
- Primera F2 plenamente válida y presentada: tick11790.
- Último estado: tick11863. No se ha completado F2.
- 45 estados originales retenidos,81644860 bytes; carpeta total comunicada
  por el agente92776299 bytes.
- Ocho observaciones durante la carga: asset_phase0, bank_hidden1 y
  BGON/PRISA/PRISB0. Todas sus miniaturas F5 originales son RGB(0,0,0) en
  todos sus píxeles, comprobadas directamente contra sus bytes y SHA.
- Primera F2:48 páginas ROM, memoria ROM/flamas asignada, overlay5,
 26/26 metadatos FX2 correctos, vista válida y tick mostrado11790.
- Root inspeccionó personalmente captura negra, primer cielo F2 y
  posterior avión/jeep/personaje.

Resultado autoritativo: `transition_result_reassessed.json`, PASS.
El primer `transition_result.json`, FAIL, se conserva sin cambios:
su verificador exigía erróneamente modo4. Una captura original publicada de R08
con su puntero de snapshot decodificado establece modo8/selector12.
Se corrigió solo esa expectativa con una regresión RED→GREEN (10casos) y se
reevaluaron las observaciones intactas. No hubo segundo recorrido del emulador.

Reevaluación:
- Wrapper original SHA:
  `3edb6d0148b447f619bf1c41da9b23a39691fb29d455a83dd8a6da13846c9f19`.
- Wrapper corregido SHA:
  `5e3fcc865d3a10d6b04a403892af39a2cca3e81df980bedfbcb2b75c8510d9a1`.
- Observaciones SHA:
  `2539cbda665e7067b2c86a42205dd3f550f7afb7045509064831629576665adb`.
- Fixture R08:
  `evidence/r09/phase2_transition_preparation/r08_f2_mode_fixture.json`,
  SHA`5ade057974849dbf73b3188327fad6f7570f9fef5e8d74e3357dd32496f188f0`.
- Se conservan tanto `sources/` como `analysis_sources/`.

Telemetría y visibilidad:
`visibility_and_telemetry.json` fue la última escritura del agente y
terminó correctamente antes de la desconexión.
- F1:500 observaciones calificadas entre ticks186–11786, RAW0 y SDK0.
- Carga F2 en tick11789: RAW28672→389244 bytes,26 peticiones,191 sectores,
  cero errores; SDK32768→1249280 bytes solicitados,35 llamadas y289 VBlanks
  acumulados de lectura satisfactoria.
- Primera F2 tick11790: ambos contadores ya a cero por reset de contabilidad.
- Ventana negra observada: video_clock16760→17036,276 VBlanks.
  Las muestras exteriores acotan el intervalo a16729→17066.
  No se afirma una duración exacta de las instrucciones no muestreadas.
- Los segundos host no son una medición nueva equivalente de rendimiento de
  Saturn; no convertirlos en una promesa de tiempo de carga en hardware.

## Recursos privados necesarios para reconstruir

El inventario `evidence/r09_startup/file_inventory.json` enumera20 archivos
de texto más el propio inventario y7 binarios privados (14569836 bytes).

| Ruta relativa a las fuentes completas | Bytes | SHA-256 |
|---|---:|---|
| project/cd/INTRO.BIN | 614496 | `ba148c94673bd1649dc248475c19f6e9c40609ce5bd1a361a2bc40af68f23a8b` |
| project/cd/INTROFX.BIN | 9260 | `2931a163c056075425272fb05ff359148886ec03f05cc37d039616d9ce540eb0` |
| project/tracks/13_0F_INTRO.wav | 4181900 | `48b5c83d3defaf2ce05beaf2e3521ad662a592e2132103822605bb09eefa1767` |
| asset_sources/Verificacion/R09/startup/source/startup_states.bin.xz | 99728 | `084a7f4c786fd61747a7c7973459408616ffa63692da39eb8760b902a935970a` |
| asset_sources/Verificacion/R09/startup/source/reference_rgb32.bin.xz | 2291748 | `d94b7b03896ecfd14cd1f4f6fd1d3ff6124f55d6ed92c335795154b29ed35824` |
| asset_sources/Verificacion/R09/startup/source/raster_states.bin.xz | 6196 | `f253cf4cdc7aed74928e31dd0feb751fe175ff8dcb71d9427a5ba1d1ae7ec59d` |
| evidence/r09_startup/original_entrance_audio.wav | 7366508 | `d89c52d8611bd5df245a69c7c92718a03835eee72821447ccc9290651e3ccf5c` |

Estos recursos y las capturas nativas no deben añadirse al repositorio público.
El ZIP privado de actualización debe contenerlos junto con el código.
El ROM y el SDK base ya aportados no se vuelven a publicar.

## Tareas pendientes para completar la entrega

1. Recuperar acceso al entorno y comprobar que los archivos siguen presentes
   con las identidades anteriores. No recompilar ni repetir las pruebas sin una
   necesidad concreta: la versión final ya estaba verificada.
2. Incorporar este punto de recuperación remoto en el repositorio local.
3. Terminar documentación:
   - README.md aún describe R08.
   - README_FLOW_R09.md aún contiene el párrafo de validación pendiente.
   - El plan aún conserva casillas sin marcar.
   - `final_source_coverage.json` es anterior al último pase193 y debe
     regenerarse a partir de `preserved_tests_final/source_before.json`.
   - Crear `R09_ACCEPTANCE.json` con los informes finales y sus límites.
   - La revisión documental final independiente no se realizó por desconexión;
     no contar esa revisión como aprobada.
4. Sincronizar los README del overlay y refrescar `CHANGES_SHA256.json`
   (82 archivos acumulados en el último inventario) y
   `FLOW_R09_FILES_SHA256.json` (36 deltas en el último inventario).
   Comprobar que los deltas de código coinciden con las fuentes finales probadas.
5. Añadir a git solo texto/código explícitamente seleccionado, revisar el diff,
   hacer commit y push de R09. No añadir ROM/BNK/BIN/WAV/PNG/estados nativos.
6. Crear y verificar los paquetes propuestos:
   - `Cliffanger_R09_disco.zip`: BIN/CUE final, guía y recibos pertinentes.
   - `Cliffanger_R09_actualizacion.zip`: repositorio de texto/código y
     `private_resources/` con los7 archivos anteriores. Es actualización sobre
     las fuentes completas R08, no una nueva distribución completa del SDK.
   - `Cliffanger_R09_verificacion.zip`: informes/logs/capturas y originales
     seleccionados; declarar con precisión la selección si no incluye todos.
7. Guardar los archivos de entrega de forma persistente, verificar los resultados
   individuales y entregar enlaces reales. Ninguno de esos ZIP existía ni había
   sido guardado al producirse la desconexión.

Para reconstruir sobre una copia completa de R08, aplicar `repo/changes/`,
después `private_resources/`, y ejecutar
`python3 -B build_late_perf.py --output /ruta/nueva/r09_build --disc`.
La salida debe ser nueva; no debilitar los controles para admitir archivos
ausentes o modificados.

## Límites que debe conservar la entrega

- Disponibilidad de F1–F7 verificada; recorrido nativo nuevo hasta entrada F2.
- No campaña continua nueva de siete fases ni prueba en Saturn física.
- No nueva mejora de velocidad acreditada.
- Los núcleos CPU/geometría, rendimiento y audio de R08 se conservaron.
- El objetivo anterior de53–55 estados nuevos/s sigue pendiente.
- La entrega y publicación efectiva de código/binarios siguen pendientes.
