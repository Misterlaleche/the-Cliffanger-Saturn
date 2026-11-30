# R08: formato y empaquetado para MODE y SAROO

Revisión del 30 de noviembre de 2026.

**Resultado:** se puede preparar el mismo `game.bin` y el mismo `game.cue`, sin
modificar sus bytes, para las estructuras de carpetas documentadas por MODE
y SAROO. No se ha encontrado una incompatibilidad de formato que justifique
parchear el juego, cambiar sus gaps o generar dos imágenes diferentes.

**Límite:** ésta es una revisión del formato, de los bytes del archivo
recuperado y de fuentes primarias. **No se ha probado esta imagen en una
Saturn física con MODE ni con SAROO.** No acredita arranque, audio, campaña
F1–F7, retorno/reinicio ni rendimiento en esos dispositivos. Tampoco recupera
ni valida un disco R09.

## Identidad de la imagen recuperada

Se leyó el CUE directamente de `Cliffanger_R08_geometry_disc.zip` y se calculó
el hash completo del BIN por streaming desde el ZIP, sin extraerlo. La
identidad efectiva es la entrega **R08** que contiene ese archivo:

| Archivo | Bytes | SHA-256 |
|---|---:|---|
| `game.bin` | 280753536 | `d6c04a7e5a2e698df7fab969e56259abdcde81f06f7148920025427d4d3fb925` |
| `game.cue` | 576 | `ac3eaafeeb313c9707baf0490ee9762300c2ec0a5429e2038d2fb300554104bb` |
| `game.elf` | 517764 | `c37a8d16c8eb597d8f2fe71feee7585fd3e71a9a84aa789dd285146c17ba2fa7` |

SHA-256 del ZIP recuperado:
`27dd3ecd3c52a00199f6565afcc716a78a0fa54e00788fec73a4537e1454f0ce`.

### Aviso visible: el IP conserva identificadores R07

El encabezado de arranque embebido contiene estos metadatos heredados:

- Producto/versión: `ER-SAT-R07V0.070`.
- Título: `THE CLIFFHANGER EDWARD RANDY R07`.
- Fabricante: `JO-ENGINE`.
- Áreas: `JTUE`.

No se ha cambiado ese encabezado para sustituir R07 por R08. **R08 identifica
la entrega recuperada mediante los hashes anteriores; el texto interno R07
es heredado.** Un menú que muestre metadatos del disco podría presentar esa
leyenda. No debe confundirse la etiqueta interna con una reconstrucción
nueva, ni presentarse este BIN como R09.

## Estructura comprobada del disco

El CUE referencia exactamente `FILE "game.bin" BINARY`. Tiene trece pistas:
la 01 es `MODE1/2352` y las 02–13 son `AUDIO`. El BIN contiene 119368 sectores
completos de 2352 bytes, sin resto. Los trece `INDEX 01` son crecientes y el
primero es `00:00:00`.

También conserva `POSTGAP 00:02:00` al final de la pista de datos y
`PREGAP 00:02:00` antes de la primera pista de audio. No se han eliminado,
convertido en bytes de silencio ni ajustado esos valores.

Se comprobó la cabecera de sector inicial, la identificación
`SEGA SEGASATURN ` en su carga útil y el descriptor primario ISO9660 del
sector 16. El IP declara tamaño `0x1800` y dirección de carga del programa
`0x06004000`. El arranque ya está dentro del BIN: no se añade un `IP.BIN`
externo a las carpetas de los dispositivos. El cargador de SAROO también
obtiene el IP de los primeros sectores del disco y comprueba su identificación
Saturn; véase [game_load.c, revisión fijada][saroo-load].

## Carpetas y nombres

| Destino | Ruta de organización del paquete | Ruta final en el medio del dispositivo |
|---|---|---|
| MODE | `Saturn/Cliffanger_R08/` | `/Saturn/Cliffanger_R08/` |
| SAROO | `SAROO/ISO/Cliffanger_R08/` | `/SAROO/ISO/Cliffanger_R08/` |

Cada carpeta de juego contiene sólo los dos archivos de imagen necesarios:
`game.bin` y `game.cue`. Los ZIP sitúan estas carpetas directamente en su raíz. Para MODE se copia
`Saturn/` a la raíz. Para SAROO se copia la carpeta `SAROO/` que contiene
`ISO/` a la raíz, conservando los archivos y la configuración de firmware
que ya tenga el usuario.

Se mantienen nombres sencillos y la referencia `game.bin` del CUE, sin
renombrados inconsistentes. La decisión de usar nombres ASCII cortos es una
precaución de empaquetado, no una afirmación de que ambos dispositivos
requieran nombres DOS 8.3. No se colocan varios CUE alternativos en la misma
carpeta: SAROO selecciona el primero que encuentra, según
[find_cue_iso en cdimg.c][saroo-cue].

### MODE

El [manual oficial de Terraonion][mode-manual] documenta BIN/ISO/WAV+CUE
entre los formatos admitidos (página 4), FAT32 y exFAT, la carpeta `Saturn`
en la raíz y una carpeta propia por juego (página 23). La
[ficha oficial del producto][mode-product] confirma BIN/ISO+CUE y el soporte
de imágenes Redump/Tosec. La imagen R08 se mantiene como BIN/CUE mixto; no se
convierte en un ISO que perdería las pistas CDDA.

El manual remite al firmware más reciente del dispositivo registrado
(página 31). No se ha verificado en una fuente oficial pública un número de
versión mínimo específico para este juego. El paquete no incluye ni modifica
firmware MODE.

### SAROO

El [repositorio oficial tpunix/SAROO][saroo-repo] documenta FAT32/exFAT,
CUE/BIN de uno o varios BIN y un juego por carpeta bajo `/SAROO/ISO/`.
El parser de la [revisión fijada][saroo-cue] admite `FILE ... BINARY`,
`MODE1/2352`, `AUDIO` y numeración consecutiva de pistas como la de esta imagen.

La [última publicación oficial consultada es v0.9][saroo-release], publicada
el 12 de febrero de 2026. Su nota exige actualizar el FPGA a la serie `06`.
Eso es una dependencia de ese firmware, **no un mínimo de versión probado
para este juego**. Esta revisión no flashea ni distribuye firmware.

El README general conserva instrucciones históricas sobre `ramimage.bin`.
Para la línea v0.9, el código carga `/SAROO/mcuapp.bin` y
`/SAROO/ssfirm.bin`; véanse [Main/main.c][saroo-mcu] y
[saturn_main.c][saroo-main]. Por eso el paquete del juego sólo añade su
carpeta bajo `ISO/` y no reemplaza los archivos existentes del cartucho.

## Diferencia real de SAROO: tratamiento de gaps

En `parse_cue()` de v0.9, las ramas `PREGAP` y `POSTGAP` reconocen las
directivas pero no aplican su duración. Ese comportamiento continúa en el
archivo de `master` consultado, que tiene el mismo blob Git:
`2709a5fd4703f5cb5ad6fc9d0372aefcd4ba7f33`.

El mismo código toma el offset físico de `INDEX 01`. La lectura de sectores
en [saturn_main.c][saroo-main] utiliza la relación
`file_offset + (fad - fad_start) * sector_size`. Por tanto, una petición a un
desplazamiento relativo dentro de la pista sigue alcanzando el mismo PCM,
aunque los gaps lógicos no se representen como en un lector que los aplique.

La fuente R08 recuperada, `project/scene_audio.c`, obtiene la base mediante
`__jo_cd_track_start_fad(active_track)` y añade offsets relativos para los
bucles; en los demás casos reproduce por número de pista. **Inferencia de
compatibilidad:** esta diferencia del parser no demuestra un fallo de audio
del juego ni exige cambiar sus bytes. No equivale a una prueba física de que
toda combinación de cartucho, firmware y consola funcione correctamente.

Se conserva el CUE original. No se preparan variantes con gaps borrados o
silencios añadidos sin una reproducción concreta que justifique el cambio.

## Sin parches adicionales ni promesas de rendimiento

No se ha modificado código del juego, IP, sectores, orden de pistas, PCM,
CUE, firmware ni configuración específica del juego. No se aporta una
sección de `saroocfg.txt` con retardos inventados. El formato de esos ajustes
está documentado en el [archivo de configuración oficial][saroo-config],
pero la existencia de ajustes para otros juegos no constituye evidencia de
que éste los necesite.

El criterio para ambos paquetes es que sus copias de `game.bin` y `game.cue`
conserven los SHA-256 de esta revisión. Esta comprobación de formato no mide
tiempos de carga, tasas de estados nuevos, CDDA en salida analógica ni
rendimiento en MODE/SAROO. Tampoco amplía la cobertura de campañas de las
pruebas anteriores de R08.

## Fuentes primarias y revisión exacta

El código SAROO se leyó en el commit
`c31bf6192eff59533d7268dfdf6c791f11a1f7c9`, tag `v0.9`.
Las rutas siguientes están fijadas a ese commit; no dependen de cambios
posteriores de `master`. `device_format_audit.json` conserva los hashes,
offsets, metadatos y URLs en formato estructurado.

[mode-manual]: https://downloads.terraonion.com/mode_manual.pdf
[mode-product]: https://shop.terraonion.com/shop/product/terraonion-mode-dreamcast-saturn-ode/view
[saroo-repo]: https://github.com/tpunix/SAROO
[saroo-release]: https://github.com/tpunix/SAROO/releases/tag/v0.9
[saroo-cue]: https://github.com/tpunix/SAROO/blob/c31bf6192eff59533d7268dfdf6c791f11a1f7c9/Firm_MCU/Saturn/cdimg.c
[saroo-main]: https://github.com/tpunix/SAROO/blob/c31bf6192eff59533d7268dfdf6c791f11a1f7c9/Firm_MCU/Saturn/saturn_main.c
[saroo-load]: https://github.com/tpunix/SAROO/blob/c31bf6192eff59533d7268dfdf6c791f11a1f7c9/Firm_Saturn/game_load.c
[saroo-mcu]: https://github.com/tpunix/SAROO/blob/c31bf6192eff59533d7268dfdf6c791f11a1f7c9/Firm_MCU/Main/main.c
[saroo-config]: https://github.com/tpunix/SAROO/blob/c31bf6192eff59533d7268dfdf6c791f11a1f7c9/doc/saroocfg.txt
