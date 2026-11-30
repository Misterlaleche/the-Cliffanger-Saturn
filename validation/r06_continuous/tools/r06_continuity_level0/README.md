# Observador R06 con DEFLATE de nivel 0

**Estado: preparado y probado; run03 no iniciado por esta entrega.**

Esta copia aislada cambia únicamente la opción efectiva de guardado F5 de
`-filesys.state_comp_level 1` a `-filesys.state_comp_level 0`. La derivación
reversible desde el observador original conserva el cambio explícito **6 → 0**.
El nivel 0 conserva el envoltorio gzip y usa DEFLATE sin compresión. La opción
que elimina también el envoltorio es -1; no se ha seleccionado.

El Mednafen exacto 1.32.1 aceptó el valor 0 en una invocación de inspección de
settings sin argumento de juego. Su definición declara un entero con rango
-1..9 y valor predeterminado 6. La configuración aislada guardó el valor 0.
Ayuda y extracción de definiciones terminaron con código 255 sin juego: ese
código no se presenta como una ejecución nativa aprobada. La evidencia y la
distinción entre esos caminos están en `evidence/level0_setting_acceptance.json`.

## Verificación

Se observó primero un fallo de aserción porque la copia aún seleccionaba nivel
1. Tras cambiar la derivación y regenerar el runtime, **32 pruebas Python
pasaron**, sin fallos, errores ni pruebas omitidas: los 23 casos del monitor,
los seis del driver y tres de formato/derivación. Los archivos del monitor y
del driver de pruebas son idénticos a la copia congelada anterior.

El lector original sin cambios produjo los mismos bytes de WorkRAMH y todos
los mismos 776 campos de sus 18 secciones para una captura existente,
representada como raw MDFNSVST y gzip de niveles 0, 1 y 6. Son conversiones de
una muestra existente para probar el lector; no son nuevas capturas de un
emulador ni una medición de FPS. Véanse `evidence/level0_tests.json`,
`evidence/level0_tests.log` y `evidence/level0_format_equivalence.json`.

Desde este directorio, ejecutar las pruebas requiere estas variables:

```sh
export TMPDIR=/dev/shm/cliffhanger-continuity/tmp_uncompressed
export PYTHONDONTWRITEBYTECODE=1
export ER_CONTINUITY_SOURCE_ROOT=/workspace/scratch/5ff592c17efa/native_recovery/continuous_r06/work
export ER_CAPTURE_SAMPLE=/workspace/scratch/5ff592c17efa/native_recovery/continuous_r06/run02/native/checkpoints/latest_verified.mc0
python3 -B -m unittest -v test_driver test_continuity test_fast_capture
```

El directorio temporal debe existir. Las variables de ubicación son sólo para
las pruebas; no cambian la política de entradas ni las condiciones de éxito.
Los temporales, las salidas nuevas y la inspección de settings de esta entrega
se han mantenido bajo `/dev/shm/cliffhanger-continuity`.

## Alcance y procedencia

El controlador, la cadencia configurada, el transporte con ACK, el backend de
teclas, el lector, el monitor y las condiciones de aceptación conservan sus
bytes anteriores. `evidence/level0_protocol_equivalence.json` documenta las
comparaciones completas. Cambiar el coste de serialización puede cambiar el
momento real en que se observa una partida y, por tanto, los ticks de las
entradas decididas a partir de esas observaciones. No se afirma que dos
intentos tengan entradas en ticks idénticos ni una mejora determinada de FPS.

Los archivos y recibos de nivel 1 se conservan en `history_level1/`. Los otros
informes de compresión heredados son históricos; no son mediciones nuevas del
nivel 0. `base_delivery.json` conserva la entrega base anterior y
`runtime/derivation.json` describe la derivación actual exacta. `delivery.json`
enumera los hashes de esta nueva copia, excluyéndose a sí mismo.

La muestra original ocupa 2.278.359 bytes; su contenido raw ocupa 5.001.500 y
la conversión de prueba gzip0, 5.001.903. El destino tmpfs aislado evita depender
del volumen que produjo ENOSPC en run02; esta entrega no modifica la retención.
Run02 continúa siendo un intento interrumpido e incompleto. No se ha cambiado
el juego, escrito su RAM, cargado un savestate, publicado Git ni arrancado
run03. Las pruebas del observador no acreditan una campaña completa.
