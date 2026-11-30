# Perfil residual portable del motor compacto

Este paquete reproduce el perfil host del checkpoint
`808d2ea8141cf960d965a2dd16e493b5a01f7258`. Construye sus ejecutables desde
fuentes fijadas y compara cada estado con expectativas ya aceptadas. Los cinco
archivos de instrumentación conservan el diseño del perfil original; esta
variante cambia la localización de los inputs, la construcción del control y
la comprobación de procedencia.

El paquete contiene los cinco tools, `replay.template.c`, `pins.json` y esta
guía. Puede colocarse en cualquier carpeta, incluida una carpeta de herramientas
del repositorio. Sus únicos inputs externos son el árbol de fuentes reconstruido
y, opcionalmente, un control recién generado con su recibo. Los BIN de ROM y los
fixtures se leen desde ese árbol.

## Preparar los árboles de fuentes

Conservar tres árboles con identidad separada: la base R04 reconstruida, R06
original y el motor compacto de `808d2ea`. Los candidatos posteriores deben tener
su propio árbol. Para este perfil se pasa **el árbol del motor compacto** a
`--source`; el árbol R06 original queda disponible para los generadores y
oráculos del proyecto.

Los dos paquetes publicados de R04, también identificados por `BASE_R04.json`
en el repositorio, son:

| Paquete | Bytes | SHA256 |
|---|---:|---|
| Edward_Randy_R04_7_Fases_Fuentes.zip | 479489620 | `6f50cbaef0ded18bd04d507e45825b22bd573f27543caec2ef6e525ec63e2679` |
| Edward_Randy_R04_7_Fases_Referencias_y_Pruebas.zip | 344816512 | `f35988b22bcc23be2a0e9f6845cf246aa9de347f8aaa9787c734758d4ca1ab43` |

1. Verificar los dos ZIP y reunir su contenido respetando las rutas del árbol
   R04 descrito en `README_R06.md`.
2. Preparar una copia independiente de ese árbol y aplicar la unión `changes/`
   del commit R06 `9d0293255f759e2ef538429827c405714d16f093`. Conservarla como
   R06 original.
3. Preparar otra copia independiente del árbol R04 y aplicar la unión `changes/`
   del commit `808d2ea8141cf960d965a2dd16e493b5a01f7258`. Esa unión ya contiene
   R05, R06 y el motor compacto. Conservarla como la base actual del perfil.
4. Comprobar los archivos aplicados con `CHANGES_SHA256.json` del mismo commit.
   El constructor de este paquete vuelve a verificar los 57 archivos de fuente
   y ROM que necesita y los tres checkpoints, mediante `pins.json`.

Para obtener cada unión de cambios desde un clon del repositorio se puede usar
`git archive <commit> changes` y extraerla en una carpeta de preparación. Copiar
su contenido sobre el árbol correspondiente, conservando rutas. Los commits se
eligen por su hash; una rama que haya avanzado puede contener un candidato
posterior y el constructor lo rechazará.

El árbol completo de entrada debe contener estas rutas, fijadas individualmente
en `pins.json`:

| Input | Función |
|---|---|
| `project/logic/` | Board, intérprete 68000 y overlay congelado original |
| `phase567/cpu/` | Adaptador y kernels del motor compacto |
| `build_late_perf.py` | Identidad del constructor del checkpoint seleccionado |
| `tools/phase567_perf/replay.c` | Replay original cuya derivación se verifica por inversión |
| `project/cd/PROGRAM.BIN` | ROM de programa de 1 MiB usada por el replay |
| `evidence/r03/route/54382_active.erb` | Estado inicial F5 |
| `evidence/r03/route/68400_sample.erb` | Estado inicial F6 |
| `evidence/r03/route/76201_active.erb` | Estado inicial F7 |

Para este perfil host basta también un árbol reducido con las 57 rutas de
`source_files` y los tres ERB de `phases` enumerados en `pins.json`, conservando
sus rutas relativas. Esa reubicación se verificó con 60 archivos y 5.776.888
bytes, reconstruyendo ambos ejecutables desde cero.

## Dependencias host

La reproducción validada usa Linux x86_64 little endian, Python 3.9 o posterior,
un compilador C compatible con GNU C99 (`cc`) y GNU `objcopy`. El formato de
estados incluye el layout del host y el runner exige el esquema fijado de
56.744 bytes por estado. Una ABI distinta requiere una campaña de validación
propia; este paquete no cambia esas expectativas automáticamente.

Las salidas deben ser directorios nuevos y quedar fuera del árbol de fuentes.
El perfil se ejecuta en host y conserva sus contadores como cantidades de
eventos y ciclos guest.

## Construcción y reproducción autocontenidas

Por ejemplo, establecer estas rutas según la instalación:

```sh
PROFILE_TOOLS=/ruta/herramientas/perfil
ENGINE_BASE=/ruta/fuentes/motor-808d2ea
PROFILE_BUILD=/ruta/nueva/perfil-build
PROFILE_RESULTS=/ruta/nueva/perfil-resultados

python3 -B "$PROFILE_TOOLS/build_profile.py" \
  --source "$ENGINE_BASE" \
  --output "$PROFILE_BUILD"

python3 -B "$PROFILE_TOOLS/run_profile.py" \
  --profile "$PROFILE_BUILD/profile" \
  --output "$PROFILE_RESULTS"

python3 -B "$PROFILE_TOOLS/analyze_profile.py" \
  --results "$PROFILE_RESULTS"
```

El constructor realiza cuatro comandos registrados en `build_receipt.json`:

1. Compila `project/logic/phase34_overlay.c` como `frozen.o`.
2. Renombra `erov_entry` a `er567_frozen_overlay` mediante `objcopy`, siguiendo
   la receta de `tools/phase567_perf/host_build.py`.
3. Compila un control sin instrumentación enlazado a las fuentes originales
   del checkpoint, con publicación privada del ejecutor.
4. Compila el perfil utilizando copias diagnósticas aisladas y el mismo overlay
   congelado recién construido.

La fuente productiva permanece en su ubicación y se comprueba antes y después.
El template incluye exactamente el bucle y la serialización del replay original;
añade la publicación privada después del restore y las salidas de diagnóstico.
El constructor invierte esas adiciones y exige recuperar byte a byte el replay
original fijado.

El runner utiliza por defecto `baseline` y `baseline_receipt.json` generados por
el constructor. Si se traslada el build a otra instalación, `--source` permite
indicar allí una copia idéntica del árbol fijado; el recibo sigue conservando
la procedencia de la compilación.

## Usar el control de native_regions/build_replay.py

El runner admite un control construido por la herramienta del repositorio:

```sh
REPOSITORY=/ruta/repositorio
CONTROL_BUILD=/ruta/nueva/control-build
EXTERNAL_RESULTS=/ruta/nueva/perfil-control-externo

python3 -B "$REPOSITORY/verification_tools/native_regions/build_replay.py" \
  --source "$ENGINE_BASE" \
  --output "$CONTROL_BUILD"

python3 -B "$PROFILE_TOOLS/run_profile.py" \
  --profile "$PROFILE_BUILD/profile" \
  --baseline-replay "$CONTROL_BUILD/replay" \
  --baseline-receipt "$CONTROL_BUILD/build_receipt.json" \
  --output "$EXTERNAL_RESULTS"
```

Ambos argumentos de baseline se proporcionan juntos. Se exigen el hash del
ejecutable indicado en el recibo, compilación y preservación de fuentes
correctas, publicación privada activada, CPU tardía activada, los hashes de
fuente del checkpoint y los hashes de su snapshot. Un control construido con
`--disable-stage567-cpu`, desde R06 original o desde un candidato posterior
resulta rechazado. Sus estados también deben coincidir con las expectativas
fijas de cada ventana.

## Gates fijos

| Fase | Checkpoint | Estado inicial | Fin | Calentamiento | Medidos |
|---|---|---:|---:|---:|---:|
| F5 | `54382_active` | 54382 | 55022 | 40 | 600 |
| F6 | `68400_sample` | 68400 | 69040 | 40 | 600 |
| F7 | `76201_active` | 76201 | 76841 | 40 | 600 |

Cada ejecución exige:

- Los 640 estados completos de control y perfil iguales byte a byte.
- Hashes fijados de los 640 estados, los 600 medidos, el estado final y el ERB.
- Ejecutor activo al final y tick terminal exacto.
- Hashes fijados de las diez tablas TSV y el resumen JSON por fase: 33 archivos
  de conteos idénticos al perfil original.
- Fuentes y fixtures idénticos antes y después de la ejecución.

`pins.json` procede del perfil original del checkpoint y contiene sólo rutas
relativas y hashes. El paquete no genera expectativas nuevas durante una
reproducción ni depende de un ejecutable histórico para acreditarlas. Se puede
ejecutar una ventana concreta con `--phase 7`; para el informe de tres fases
se ejecutan las tres.

El comparador consume los estados por pipes y guarda sólo el estado final,
hashes y tablas. `analysis.json`, `REPORT.md`, los recibos de compilación y los
recibos de validación identifican la reproducción nueva. Las tablas cuentan
eventos host y ciclos guest; no asignan milisegundos nativos, fallos de caché
Saturn ni equivalencia de una campaña completa.
