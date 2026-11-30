# Apertura R09 recuperada: estado para continuar en Codex

Esta carpeta queda separada de `source/`. No se ha compilado R09 ni integrado
estos archivos en R08 durante la recuperación. `recovery_manifest.json` y
`reports/` comparan cada archivo recuperado con su hash histórico, cuando existe.
Una coincidencia confirma identidad de archivo; no confirma por sí sola una
nueva compilación, un disco o una ejecución nativa.

## Recuperado ahora

Se transcribieron llamadas previas y se comprobaron sus hashes finales:
`startup.c`, `startup.h`, `build_startup.py`, los dos manifiestos, las pruebas
de apertura y sombras, `capture_audio_used.lua` y `commands.tsv`.

`INTROFX.BIN` se volvió a generar exclusivamente con `audio_bank()` del
generador recuperado y los dos bancos R08 comprobados. Coincide con los9260
bytes y SHA256 históricos. El informe de esa operación está en
`evidence/r09_startup/introfx_recovery.json`.

`provenance.json` se transcribió del contenido histórico completo. Root recuperó
del inventario original el SHA256 5f94bc46f96e4f66b45b4f0bba5ce5eb9da33968a9db09f795ee2033994954a4
y confirmó ahora la identidad exacta de sus 3078 bytes.
Sus afirmaciones de observación describen la sesión anterior, no esta sesión.
El manifiesto detallado que sí coincide exactamente conserva igualmente el
resultado histórico de2431 cuadros: no se ha vuelto a ejecutar esa prueba.

## Sigue faltando

De los siete binarios originales de apertura, solo se recuperó INTROFX.
Faltan `INTRO.BIN`, `13_0F_INTRO.wav`, los tres archivos `.xz` observados y la
captura WAV original completa. También faltan los cuerpos completos de los
scripts de estados, referencia y raster, así como `timing.tsv` y `raster.tsv`.
Los pines disponibles figuran en `missing_files` del inventario.

No se entrega un `main.c` supuesto. Sus decisiones y fragmentos conocidos se
conservan en `patches/INCOMPLETE_CAPTURE_AND_MAIN.txt`. El renderer completo
tampoco se recreó: `diagnostic_visibility.patch` conserva únicamente el delta
literal de sombras, sin integrar. Requiere el renderer R09 anterior a sombras
SHA256 `cb34b7cdf3a8c12652370c715c6deaae37df110171b97731c12e289a7efff244`.
Los otros cambios de renderer y diagnóstico deben recuperarse por separado.

## Búsqueda negativa realizada tras el reinicio

Ámbito exclusivo:

- `/workspace/scratch/df75d7a58fde`
- `/workspace/scratch/8193d2d3004a`
- `/workspace/scratch/5ff592c17efa`

Se inspeccionaron89241 rutas; no había archivos normales con ninguno de los
siete tamaños finales. Se revisaron los nombres internos de21 ZIP/TAR; no
contenían las rutas R09 buscadas. Se calcularon hashes de los tres miembros
ZIP con tamaños coincidentes: ninguno correspondía a un recurso perdido.
Se examinaron2080 blobs Git locales y12 commits sin referencia; ninguno
contenía marcadores de apertura R09. Los commits encontrados eran R05/R06.
El repositorio usa objetos remotos diferidos: esta búsqueda local no acredita
que no existan copias remotas. No se efectuó una búsqueda remota en esta tarea.

## Recaptura concreta que falta

1. Trabajar en una copia aislada del árbol R08, conservar su estado original y
   sus doce pistas. Verificar el ROM World ver.3, SHA256
   `59944ff10c07d83e27af3dacdad87f042bc07a98305ef10eefa5c7c415d77914`.
   El decodificador está en `asset_sources/Arcade/extraccion_R05/arcade.py`.

2. Recuperar MAME0.276. El ejecutable usado antes tenía SHA256
   `b2dc14200a8318a5e123ad58491e68a4473fd14cfafd2e075c40600ad38cdf86`.
   El paquete Debian de origen tenía SHA256
   `6de36282082c0d64ee0c60202ff7eead84e4aff7c1643ccd15e77a52cdd338d0`.
   No se incluye ese ejecutable ni se ha buscado fuera del ámbito autorizado.

3. Restaurar los tres scripts completos desde otra copia si aparece. Si no
   aparece, escribir nuevos scripts identificados como nuevos y revisarlos.
   Usar el script R08 `project/tools/presentation/capture_title.lua` como
   referencia de direcciones y DMA, no presentarlo como el script R09 perdido.
   Su SHA256 comprobado ahora es
   `552d62bf989c36f9cebe9c608d1173e9001f60da9355f036f970ea4e7ca8dfa9`.
   Controles:0x140000/0x150000; DMA sprites:0x1ac000, origen0x1bc000;
   mapas:0x144000,0x146000,0x154000,0x156000; filas:0x14c000,0x14e000,
   0x15c000,0x15e000; paleta:0x188000. Los contratos de captura y el caso
   de raster parcial constan en `INCOMPLETE_CAPTURE_AND_MAIN.txt`.

4. Ejecutar un reset limpio sin inputs, cargas de estado, escrituras de
   memoria ni descarte de cuadros. Conservar2432 estados de34848 bytes y2433
   referencias RGB de256x240. Obtener también las observaciones antes de las
   escrituras de control de scanline. No sustituir el raster parcial por una
   instantánea final: causó diferencias reales en la transición del ranking.
   Transmitir/comprimir la referencia durante la captura para no almacenar
   cientos de megabytes de cuadros crudos.

5. Para el audio puede reutilizarse el script recuperado exacto. Desde una
   copia de trabajo, preparar un directorio vacío de captura y ejecutar una
   nueva observación con esta forma de comando (ajustar rutas del ejecutable,
   plugins y bibliotecas):

   ```sh
   ER_STARTUP_CAPTURE=/ruta/captura_nueva SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy \
   /ruta/mame edrandy -rompath asset_sources/Arcade/roms \
     -noreadconfig -nowriteconfig -nothrottle -skip_gameinfo \
     -video none -sound none -noautoframeskip -frameskip 0 \
     -samplerate 44100 -wavwrite /ruta/captura_nueva/original_entrance_audio.wav \
     -autoboot_delay 0 \
     -autoboot_script asset_sources/Verificacion/R09/startup/source/capture_audio_used.lua
   ```

   Este es un comando recomendado para la recaptura, no una afirmación de
   haber recuperado íntegra la línea de órdenes histórica de audio. Comparar
   el WAV y el TSV nuevos contra los pines antes de usarlos. El WAV histórico
   tenía1841616 muestras estéreo PCM16/44100,41.76segundos. La música0F cubría
   muestras[729292,1774185); el generador conserva1044893 muestras originales
   y añade571 ceros para1778 sectores. El efecto35 queda antes y1A después.
   No completar la música con la antigua05_0F.wav de19.2segundos.

6. No cambiar los pines para hacer pasar una captura discrepante. Investigar
   primero las diferencias. Si se acredita una nueva observación válida que
   cambia datos históricos, conservar ambos manifiestos y documentar el motivo.
   Cuando las fuentes estén disponibles, ejecutar en la copia integrada:

   ```sh
   python project/tools/presentation/build_startup.py --verify-original
   python -m unittest discover -s tests -p test_startup_presentation.py -v
   python -m unittest discover -s tests -p test_diagnostic_visibility.py -v
   ```

   Comparar los recursos resultantes con los hashes históricos y renovar los
   informes de verificación. Las pruebas de recurso pueden saltarse cuando
   faltan binarios: un resultado con esos saltos no acredita la apertura.

7. Recuperar/integrar las rutas de main, las barreras de renderer y el dibujante
   nativo `draw_startup_art`; no mezclar CARGANDO y el primer mundo en una tabla
   VDP1. Mantener la RAM temporal baja0x00200000 y liberar todos sus punteros
   antes de assets_init. No convertir esa región en heap general.

8. Reconstruir y verificar un disco completo nuevo. La música completa se
   añade como pista física14; las doce pistas históricas mantienen número,
   orden y PCM. Los nuevos archivos ISO pueden cambiar índices absolutos.
   Mantener el verificador histórico estricto de12 pistas; usar una extensión
   R09 explícita que compruebe las13 pistas de audio. Comprobar todos los bytes
   PCM, rellenos, índices, entradas ISO, memoria y nueva ejecución nativa.

## Diagnóstico: evidencia anterior y comprobación pendiente

El test de sombras recuperado coincide exactamente con su hash histórico.
El fallo anterior en native02 daba[0003,000E,0000,0000,0000] en
er_diagnostic_display. Antes de X, el estado emulado tenía
BGON0107/PRISA0406/PRISB0702. El parche conserva valores programados mediante
sombras bajo ER_FLOW_DIAGNOSTICS y etiqueta ULT.PROGRAMADO. Los .mc0 de esa
ejecución se perdieron; estos valores se conservan como transcripción del
hallazgo, no como una nueva lectura. Repetir la comprobación en la nueva imagen.
