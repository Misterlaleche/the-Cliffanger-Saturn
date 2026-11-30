# Revisión independiente final — kernels_contract

## Dictamen y alcance

**No encontré un bloqueo material de corrección en el delta seleccionado de diez archivos.** Se ha contrastado el código, sus generadores, sus inversas y los recibos asociados. El reensayo independiente del contrato recompiló y ejecutó siete configuraciones con salida 0, usando las expectativas originales de gateway y actor.

Base: R06 `9d0293255f759e2ef538429827c405714d16f093`. Selección: `variants/kernels_contract/identity.json`. Los diez archivos coinciden con sus hashes y con `work`. La revisión no editó `work`, el repositorio, fuentes originales ni fixtures; no lanzó emuladores. No se admite el experimento anterior de copias canónicas.

**Cierre nativo:** F5/F6/F7 cuentan con comparación estricta completa. El primer F6 interrumpido por ENOSPC está excluido; se usa únicamente el reintento cerrado.

## Contratos revisados

### Pertenencia exacta y sincronización de fallos

El bitmap exacto conserva 2.141 entradas pares reales. La prueba registrada recorre 524.293 selectores sin falsos positivos ni negativos. La comprobación nueva del generador confirma la equivalencia de presencia de los 26.688 buckets de 16 bytes. El acceso al array queda protegido por `pc < 0x68400`; los rechazos por presupuesto, PC impar, límite de ROM, entradas phase2, raster y polling continúan antes de la siguiente instrucción.

En un antiguo falso positivo, `er09_sync_fault(cpu.ppc,cpu.ir)` mantiene el latch bruto que producía la antigua salida del lote. Las siete posiciones `0xdb0..0xdbc` siguen saliendo al dispatcher para preservar la prioridad pública de colisión. El oráculo de 23.318 lotes compara CPU bruto, Board, dispositivos, dirty/raster y accesos ordenados; los siete casos de prioridad se comparan por separado. Los mutantes sin sincronización y sin prioridad fallan en los recibos inspeccionados.

La composición seleccionada se comprobó de nuevo byte por byte: formas locales `generated_inline`, frontera `generated_guarded` y ajuste de ruta de `fast_fault.inc` producen exactamente `er_local_fast.inc`. No hay un cambio adicional escondido entre los componentes probados.

### Filtro de llamada raster

Ambos dispatchers, normal y `GUEST_PROFILE`, usan `pc-0xb920u<0x2eu`. Es la misma región unsigned que el primer rechazo del callee: `pc<0xb920u || pc>=0xb94eu`. Fuera de esa región el callee devolvía 0 antes de consultar o modificar estado. El resto de `er_native_board.inc` se reconstruye exactamente desde la adaptación dedup mediante tres cambios de include y esos dos filtros.

### Instalación de confianza y API pública

`board_overlay_install` revoca primero la confianza aunque se reinstale el mismo puntero. `board_overlay_uninstall` también la revoca. La ruta pública del callback y el protocolo de stream/pending siguen presentes. Los únicos dos caminos que consultan `er_scale_resident_enabled()` son actor y scroll; su compilación depende de `ER_SCALE_RESIDENT_KERNELS` y se desactiva con `ER567_DISABLE_CPU`.

La función privada llama a la instalación pública antes de conceder la nueva confianza. El builder sólo remapea `project/assets.c`, después del flujo original de carga y validación y con el worker ya unido por el contrato existente. El recibo de producción contiene exactamente un comando con ese remap. El modo `--frozen-baseline` no añade la macro de confianza ni utiliza el adaptador nuevo. La API, loader, publisher, gateway phase34, fixtures originales y `assets.c` mantienen sus hashes de R06. La confianza sigue siendo una promesa interna sobre la imagen factory; el loader original valida su formato/ABI/CRC y no se ha convertido en una prueba general de identidad de cualquier overlay externo.

El reensayo independiente `contract_recheck/receipt.json` pasó `probe_default`, `probe_trusted`, `probe_disabled`, ambos gateways originales y ambos actor gateways originales. Los probes cubren 12+23+23 casos, incluyendo callback diferente, callback idéntico, uninstall, null, flag disable y pending. El RED histórico demuestra el bypass del callback antes de añadir este contrato.

### Deduplicación, actor, scroll y memoria

La inversa ejecutada en esta revisión restaura todo `translated.inc` original: 125 funciones compartidas vuelven a las 153 originales, con los 28 pares completos. Los helpers no calculan `base+offset` antes de comprobar `base`; el fallback conserva la dirección cruda. El recibo diferencial inspeccionado contiene 76.734 casos de página, 36 casos de helper, 28.063 entradas rechazadas y 734.763 eventos ordenados, sin diferencias y con tres mutantes detectados.

El actor seleccionado coincide con la revisión `pointer_split`: conserva grupos, umbrales, guardas y commits; cambia el acceso a punteros y la ubicación del selector. El recibo vigente registra 66.824 casos de grupos y 45.693 adversariales. El archivo antiguo `group_receipt.json` registra exit 2, la salida de error de apertura/lectura de ROM del fixture, sin declarar su cwd; no se cuenta como éxito ni se oculta. `validation_receipt.json` posterior registra la ejecución correcta desde el cwd R06 explícito, con exit 0 y el hash seleccionado.

El helper de scroll coincide con la revisión independiente de 292 casos. El límite de página de 2.048 bytes evita capturar un long que cruza página; la dirección cálida inversa se decrementa antes del acceso y la fría se captura después del callback. El puntero no sale de la llamada. La comprobación de destino se hace después de recortar el lote. Las seis formas locales conservan el finish compartido y sólo especializan registros y WRAM admitida; los rechazos continúan por el cuerpo anterior. El generador local se comprobó nuevamente, incluida su tabla de verdad de 65.536 opcodes.

El gate de enlace de producción pasó con `program_end=0x60db000`, 4.096 bytes de hueco intermedio y 66.128 bytes auxiliares; tras la reserva de snapshot quedan 38.828 bytes auxiliares. La revisión no cambia reservas, límites, juego, inputs, gates ni política de presentación. El `.c` de scroll se incluye desde la TU existente; no se introduce una TU nueva ni copias de overlays canónicos.

## Evidencia integrada

| Evidencia | Alcance | Estado revisado |
| --- | --- | --- |
| Contrato recompilado independientemente | 7 configuraciones; fuentes y expectativas intactas | PASS |
| Originales | 42 módulos, 193 pruebas; hashes de todos los logs y 307 fuentes comprobados | 193/193, logs OK |
| Host seleccionado con confianza | F5/F6/F7, 640 estados por ventana | 1.920 estados, cero diferencias |
| Host con kernels desactivados | F5/F6/F7, 640 estados por ventana | 1.920 estados, cero diferencias |
| Pin de fuentes host | 21 entradas en cada snapshot y binario asociado | Coinciden |
| Fuente seleccionada | 10 hashes, también contra `work` | Coinciden |

Se revisó el comparador host: enfrenta procesos separados, compara cada estado completo, exige EOF exacto y salidas 0, conserva hashes de streams completos y medidos, y verifica ERB final. En esta revisión también se recomputaron los hashes de los binarios, snapshots y estados finales retenidos. No se volvieron a ejecutar los oráculos largos para producir un segundo conjunto redundante.

### Ventanas nativas completas disponibles

| Fase | R06 lógica ms | Candidato lógica ms | Reducción lógica | Aumento de presentaciones/s |
| --- | ---: | ---: | ---: | ---: |
| F5 | 44.76333 | 43.74000 | 2.2861% | 2.3111% |
| F6 | 41.77500 | 41.27667 | 1.1929% | 1.2541% |
| F7 | 53.70333 | 49.29833 | 8.2025% | 8.8284% |

Cada fila procede de 600 estados nuevos después de 40 de warmup, con comparación estricta aprobada, ERB final coincidente, cero estados omitidos y flags de medición en cero. Son ventanas limitadas sobre Saturn emulada; no son medias de fase completa ni estimaciones con intervalos estadísticos. No se extrapola el rendimiento de `kernels_exact` al contrato final.

## Límites que siguen vigentes

- No hay prueba en Saturn física ni una nueva campaña continua cerrada en esta revisión.
- El estado completo por frame se comprobó en host. El ERB nativo final cubre arquitectura y Board, pero no toda la máquina SH2, voces SCSP vivas ni el historial raster anterior al checkpoint.
- Las pruebas de selectores son exhaustivas para su dominio de PCs; las pruebas semánticas no enumeran todo el producto cartesiano de CPU, RAM, CCR, presupuesto y fases.
- La evidencia de rendimiento pertenece a la imagen y ventanas con hashes registrados. Una imagen distinta, un overlay externo o un cambio en el contrato de concurrencia requeriría nueva validación.

## Identidad de la selección

| Archivo | SHA-256 |
| --- | --- |
| `build_late_perf.py` | `63b2af73e002c76db5fa3bea9144aa446fe608c3173d9a717b6efd21d314f272` |
| `phase567/cpu/er567_board.c` | `8cf1a97f3afddf08a5d12421017b6062247c862d0b4147ce0725f3182b6c021c` |
| `phase567/cpu/er567_scroll_bulk.c` | `9dc302bba48e1c4d2d29eaffe10df9bc2a6abe9d251374e6555cb4bc27902820` |
| `phase567/cpu/er_exact_legacy_membership.inc` | `ae451f00b34c96e279faec8f460f077b5306c6574752457a4a3137befa1bc78e` |
| `phase567/cpu/er_local_fast.inc` | `9d42686109db83e4fbb3f60816a2896d82785296dcf265134c7ddefba2af579f` |
| `phase567/cpu/er_local_forms.inc` | `9de87e8716123b96435d1d5fce4d4b1a2721d5ea50b1eff9530f16daa7e06eb0` |
| `phase567/cpu/er_native_board.inc` | `dc5e3a3a8d73e9aa3a4555a85f96697a34a9affd76032aa258ad359903663504` |
| `phase567/cpu/er_native_pages.inc` | `3f2000f5c90f225f6d41371a7465914cfed273913bcbedde08fa686e8a5953be` |
| `phase567/cpu/er_scale_actor.inc` | `a0e50def81bc185cc0a3eaffcbe1370019e99efb5533c5d1bad68e3ac717e1f8` |
| `phase567/cpu/er_scale_overlay_context.inc` | `ed72d0dc1e517475187f37cc187aa62d25ff6a39d637cb1eb98fa8596b1cec25` |

`receipt.json` contiene los hashes de evidencia revisada, comandos de las comprobaciones nuevas, datos de memoria, resultados del contrato y la lista de fases nativas pendientes. `write_review.py` sólo actualiza esta carpeta de revisión al volver a comprobar las fuentes y los recibos cerrados.
