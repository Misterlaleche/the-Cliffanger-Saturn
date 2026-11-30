# Contrato de instalación para los kernels residentes

El candidato `variants/kernels_contract` conserva los kernels de actor y scroll de `kernels_exact` y exige una publicación privada de la imagen original antes de admitirlos. La instalación pública de cualquier callback, incluida la reinstalación del mismo puntero, revoca esa autorización. La desinstalación también la revoca.

Respecto a la variante experimental anterior `kernels_exact`, el arreglo afecta a tres archivos existentes y añade un include. El delta total respecto a R06 se describe en el informe principal. No hay copias canónicas del overlay, nuevas unidades de traducción, cambios del renderer ni ajustes de límites de memoria. La medición nativa y la suite completa del conjunto pertenecen a la integración principal; esta entrega acredita el contrato y su reproducción.

## Defecto demostrado y arreglo

Antes del arreglo, con fase 7 activa, A5/A6 válidos y 1.000 ciclos, instalar públicamente un callback en PC `0x62b56` permitía ejecutar nueve grupos del actor residente. El callback recibía después `0x62c66`. La prueba dirigida esperaba recibir el PC original y observar únicamente sus propios cuatro ciclos; falló antes del cambio. El RED original permanece en `resident_canonical/kernel_contract_checks/red/receipt.json` y `run.log`.

| Archivo | Cambio |
|---|---|
| `phase567/cpu/er567_board.c` | Actor/scroll requieren `ER_SCALE_RESIDENT_KERNELS`, ausencia de `ER567_DISABLE_CPU` y autorización del executor. Las llamadas normales al overlay siguen usando `er13_overlay_executor`. |
| `phase567/cpu/er_native_board.inc` | Un único include redirige al contexto derivado. Se conservan los otros despachadores y filtros. |
| `phase567/cpu/er_scale_overlay_context.inc` | Deriva del contexto R06: añade puntero autorizado, revocación en ambas funciones públicas, consulta de autorización y publicación privada. Conserva el inicializador CPU/Board/bus y la entrada de instrucciones pendientes. |
| `build_late_perf.py` | Define `ER_SCALE_RESIDENT_KERNELS` salvo en `--frozen-baseline`. Sólo para `project/assets.c` añade `-Dboard_overlay_install=er_scale_install_trusted`. |

Sin la opción de compilación, el adapter enlaza sin auxiliares nuevos y conserva el callback público original. Los prefijos residentes no interceptan esas llamadas. Con `--disable-stage567-cpu`, se conserva el macro tanto en Board como en el constructor del overlay y ambos prefijos permanecen inactivos. `--frozen-baseline` no define la opción ni remapea la instalación.

### Publicación y concurrencia

El publicador original de assets termina la validación del paquete y une el worker antes de publicar o liberar su almacenamiento. El remapeo se limita a esa unidad de traducción; assets, loader y header público permanecen originales.

`er_scale_install_trusted(entry)` llama primero a la instalación pública, conserva una barrera de compilador y publica después el puntero autorizado. La admisión exige que el executor actual sea no nulo y coincida con ese puntero. La instalación pública borra primero la autorización, incluso al recibir el mismo entry. La desinstalación también la borra.

La función privada expresa la precondición del constructor: el entry pertenece a la imagen original fijada y compatible con los kernels. No sustituye la validación original del loader ni añade un verificador de hash en tiempo de ejecución. No debe usarse para callbacks arbitrarios.

## Herramientas portables

Copiar juntos al repositorio:

- `contract_probe.c`: regresión dirigida con CPU/Board originales y contadores sólo de prueba.
- `run_tests.py`: siete combinaciones; requiere Python estándar, `cc` y fuentes del proyecto.
- `generate_context.py`: genera el único include derivado a partir del contexto R06 fijado.

El ejecutor no depende del workspace de recuperación, del SDK SH2, de un emulador ni de un archivo ROM. Para un checkout completo:

```sh
python3 verification_tools/engine_scale/kernel_contract/run_tests.py \
  --source /ruta/al/checkout --output /ruta/a/resultado-nuevo
```

Para una variante pequeña, añadir `--original /ruta/al/R06-completo`. Sólo escribe en `--output`; crea una copia aislada del adapter y guarda comandos, hashes y logs. El HARNESS de `test_stage567_gateway.py` y `actor_prefix_gateway.c` se usan íntegros, sin cambiar expectativas.

```sh
python3 verification_tools/engine_scale/kernel_contract/generate_context.py \
  --source /ruta/al/R06-completo --output /ruta/a/contexto-nuevo
```

Produce `phase567/cpu/er_scale_overlay_context.inc` y `generation.json`. Rechaza una fuente de contexto distinta de R06 y exige un directorio nuevo. La generación ejecutada produjo exactamente los bytes seleccionados.

`verify_host.py` es una utilidad adicional del workspace de recuperación para los tres replays completos; depende del comparador y control congelado existentes allí. Sus controles son `--untrusted`, `--overlay-uninstalled` y `--disable-stage567-cpu`. Sin ellos publica explícitamente el `erov_entry` original mediante la función privada. No es necesaria para las siete pruebas portables.

## Evidencia GREEN

| Binario | Cobertura |
|---|---|
| `probe_default` | 12 casos de callback público con budget 1.000 en actor y ambas direcciones de scroll. |
| `probe_trusted` | 23 casos: callbacks, sustitución tras autorización, reinstalación del mismo entry, admisión real de helpers, desinstalación, pending y publicación nula. |
| `probe_disabled` | Los mismos 23 casos con `ER567_DISABLE_CPU`; los helpers deben permanecer sin admisiones. |
| `gateway_default` / `gateway_trusted` | HARNESS original completo, sin y con la opción compilada. |
| `actor_gateway_default` / `actor_gateway_trusted` | Fixture original completo, sin y con la opción compilada. |

Las siete combinaciones terminaron con código cero. Recibo original: `resident_canonical/kernel_contract_checks/green/receipt.json`. La reproducción con el ejecutor portable también completó 7/7 en `kernel_contract/reproduction_complete/receipt.json`; una ejecución anterior quedó incompleta por agotamiento de disco y se conservó separada. La prueba dirigida verifica PC del callback, CPU, Board, ciclos y ausencia de grupos residentes cuando no existe autorización. Los fixtures originales mantienen precedencia, límites, desinstalación y las dos rutas pending. Los tiempos host no acreditan rendimiento Saturn.

## Identidades

Base protegida: `9d0293255f759e2ef538429827c405714d16f093`.

| Elemento | SHA-256 |
|---|---|
| Contexto original | `59a4ee6a0dd228fe8eadde18ca0fe0a63ce31655ce0d6bfdd086a7549b01af48` |
| Contexto derivado | `ed72d0dc1e517475187f37cc187aa62d25ff6a39d637cb1eb98fa8596b1cec25` |
| Constructor seleccionado | `63b2af73e002c76db5fa3bea9144aa446fe608c3173d9a717b6efd21d314f272` |
| Test original de gateway | `71a240be7e99a0df8b58ae0ea1803fc89a391f7f6029e516ae45e65f1e72418e` |
| Fixture original de actor gateway | `96d7be7f031135c53898724c904b3115ed121527ffd831742ec0bafe81e41768` |

`handoff.json` contiene todos los pins seleccionados, las fuentes protegidas relevantes y la comprobación de que `kernels_exact` no cambió. Los helpers actor y ROM-scroll conservan exactamente sus bytes anteriores.
