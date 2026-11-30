# The Cliffanger / Edward Randy — paquete completo de recuperación para Codex

## Estado exacto de esta entrega

La base ejecutable y compilable de este paquete es **R08**, commit publicado
`a687ad396d78c8fc5dd50f3ed2b84970feebbfcc`, con F1–F7 y los recursos del final.
Los archivos temporales de la R09 probada se perdieron al reiniciarse el entorno
antes de que se publicaran el código y el disco. El registro de aquella sesión
se conserva en `R09_RECOVERY_CHECKPOINT.md`; sus resultados son antecedentes de
la versión perdida, no una certificación del contenido R08 de este ZIP.

Se han rescatado textos R09 de las transcripciones anteriores. Están separados
en `recovery_r09/`, con la procedencia y la comparación de hashes que aporte cada
inventario. Un hash coincidente acredita esos bytes concretos. Un archivo sin
coincidencia o sin hash anterior necesita revisión y pruebas nuevas. No aplicar
indiscriminadamente esa carpeta sobre `source/`: la R09 completa y sus capturas
originales aún requieren recuperación o reconstrucción.

La introducción Data East nueva, las correcciones de transición y el diagnóstico
ampliado de R09 no forman parte del BIN de referencia R08 incluido. Las
incidencias comunicadas sobre R08 deben tratarse como tareas pendientes.

## Contenido

| Carpeta o archivo | Uso |
|---|---|
| `source/` | Árbol completo R08: código C/SH-2, SDK, toolchain, objetos de bootstrap, recursos, músicas, generadores, pruebas y referencias originales. |
| `repo/` | Copia legible del repositorio publicado y del material de recuperación. |
| `repo_history.bundle` | Historial Git autónomo para clonar sin conexión. |
| `reference_disc/` | BIN/CUE histórico R08, ELF, mapa y manifiesto originales. |
| `original_inputs/` | ROM y BIOS aportados por el usuario, y AppImage de Mednafen aportada. Material privado para continuar este trabajo. |
| `runtime_mednafen/AppDir/` | Runtime Linux ya extraído utilizado por las herramientas de observación nativa. |
| `validation/` | Auditoría de recuperación, compilación desde una ruta nueva, comparación de recursos y verificación histórica R08. |
| `recovery_r09/` | Textos y fragmentos rescatados, posibles recursos deterministas y documentación de lo que falta. |
| `device_format_audit.md` | Fuentes primarias y alcance del empaquetado MODE/SAROO. |
| `PROMPT_PARA_CODEX.md` | Instrucción de continuación preparada para Codex. |
| `MANIFEST_SHA256.json` | Inventario de esta entrega completa, con tamaños, hashes y modos de archivo. |
| `verificar_paquete.py` | Comprueba ese inventario y puede restaurar los permisos ejecutables del kit. |

Se ha conservado íntegro `source/`, salvo cachés Python regenerables. **Los
objetos `.o` de bootstrap son necesarios**: no borrarlos ni excluirlos por
extensión. También deben mantenerse `evidence/`, los bancos generados y el audio.
Los README antiguos y algunos identificadores internos conservan etiquetas
R04/R07 por procedencia histórica; la identidad de esta base la fijan el commit
R08 y los hashes, no esos rótulos antiguos.

## Comprobaciones realizadas al preparar este ZIP

1. Los cuatro archivos principales del disco histórico coinciden con su
   manifiesto, y el ZIP original pasa CRC.
2. Las 47 entradas de la unión acumulada publicada coinciden con `source/`.
3. Se compiló la copia de `source/` desde la nueva ubicación de este paquete.
   Pasaron las puertas de memoria, recursos, capacidad ISO, CDDA y lectura real
   del BIN generado. No se debilitaron las puertas para aceptar la reubicación.
4. Los **60 archivos de datos** leídos del BIN histórico coinciden exactamente
   con los del disco de esa reconstrucción. El CUE también es idéntico.
5. La imagen entregada sigue siendo el BIN histórico R08 verificado en su
   sesión original. La reconstrucción actual demuestra portabilidad de la
   compilación; no se presenta como una nueva ejecución nativa del juego.

Los ELF y mapas pueden reflejar rutas de construcción distintas; la imagen ISO
puede incorporar fechas diferentes. Consultar `validation/rebuild_portability.json`
para la comparación por contenidos, sin exigir un hash completo idéntico cuando
la diferencia está en esos metadatos.

No se ha realizado una prueba física nueva en MODE o SAROO ni una campaña
continua nueva de siete fases. El objetivo de 53–55 estados nuevos/s sigue abierto.

## Entorno de compilación

El toolchain incluido contiene ejecutables **Linux x86_64**, GCC SH-2 8.2.0.
La reconstrucción de esta entrega se ejecutó con Python 3.12. Las pruebas host
necesitan además un compilador C del anfitrión y binutils. La receta incluida
documenta sus dependencias; `validation/toolchain_host_dependencies.json` registra
las bibliotecas dinámicas observadas en esta preparación.

En macOS, ejecutar este toolchain dentro de una VM o contenedor Linux x86_64.
No se ha probado una compilación nativa de este kit con herramientas de macOS.
El SDK recuperado ya está dentro de `source/sdk/`; no hace falta descargar de
nuevo el adjunto de JoEngine para reproducir esta compilación.

Desde la raíz del paquete:

```sh
python3 -B verificar_paquete.py --restore-executables
python3 -B source/build_late_perf.py --output "$PWD/build_r08" --disc
```

La carpeta `build_r08` debe ser nueva. El constructor prepara su entorno de
compilador, preserva los inputs y escribe los recibos en la salida. El resultado
jugable es `build_r08/game.cue` junto a `game.bin`.

Para trabajar con Git sin depender de la conexión:

```sh
git clone repo_history.bundle trabajo_git
```

`trabajo_git` contiene código y documentación publicados; `source/` contiene el
árbol completo con SDK y recursos privados. Los binarios derivados del ROM y la
BIOS no deben añadirse al repositorio público.

## Pruebas y observación nativa

Suite histórica:

```sh
python3 -B repo/verification_tools/run_engine_scale_tests.py --source source --output "$PWD/pruebas_r08"
```

Preparar un recorrido nativo sin arrancar el emulador:

```sh
python3 -B source/tools/phase567_native/run_route.py --cue reference_disc/game.cue --elf reference_disc/game.elf --runtime runtime_mednafen/AppDir --bios original_inputs/mpr-17933.bin --output "$PWD/preparacion_nativa" --maximum-host-seconds 300 --stop-after-tick 300 --prepare-only
```

Para ejecutar el recorrido acotado, usar otra carpeta de salida y retirar
`--prepare-only`. El runtime requiere una sesión gráfica Linux o una pantalla
virtual configurada. El controlador usa entradas normales y capturas originales;
no cambiar sus observadores, comparadores ni hashes para obtener un resultado.

Las instrucciones más amplias están en
`repo/verification_tools/native_geometry/README.md`. Las rutas absolutas de
recibos antiguos identifican su procedencia; las herramientas activas reciben
rutas nuevas como argumentos.

## Continuación prioritaria

Entregar a Codex `PROMPT_PARA_CODEX.md` junto con la carpeta extraída. Empezar por
validar la base R08 y clasificar el material R09 rescatado. Restaurar después la
apertura original, la visibilidad de las transiciones y el diagnóstico, con
recursos y pruebas nuevas donde falten los originales. Conservar el control
global de rendimiento `808d2ea8141cf960d965a2dd16e493b5a01f7258` y R06 semántico
`9d0293255f759e2ef538429827c405714d16f093`.
