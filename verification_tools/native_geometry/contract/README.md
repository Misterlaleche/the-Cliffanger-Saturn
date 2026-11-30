# R08 — contrato de objetos y geometría

Este probe ejecuta ambos helpers a través de la ruta real `er_fast → er567_frozen_fast → er34_overlay_run → er09_run`. No llama a los helpers directamente. En esta fuente no existe `er11_front`; la entrega de opcodes pendientes utiliza `er11_stream` y la API pública existente.

Los resultados de la selección geométrica están en `/dev/shm/cliffanger_r08_8193/final_geometry_validation/native_regions_contract/receipt.json`: **default, trusted y disabled pasan**, con los registros stdout esperados fijados por el runner. El objeto R07 en 6090a y la geometría en 2a1c se activan sólo por publicación privada válida. La ampliación especial de objetos no es parte de esa selección.

## Expectativas conservadas

El runner exige los dos probes anteriores por SHA256 y los copia intactos:

| Probe | SHA256 |
|---|---|
| Contrato original | `c26b9f6c55ca591a6a9027c5cc456cc2bc0be48db76d376bb8fe70293774050f` |
| Contrato R07 de objetos | `017dabcd71d42872e84b28b55f91524bc76828d08fa764aa6823b5b7226cbaf9` |
| Extensión R08 | `3e36ccdf64722ced4067f6370a359c9a901a52abae3ee4366085972bf4e6076b` |

Para encadenar el main R07 con el nuevo main se genera un include que cambia únicamente el identificador de la función principal. La reversión de ese único reemplazo debe reconstruir exactamente el probe R07. Todas sus aserciones, sus fixtures y el probe original incluido permanecen intactos; los registros stdout anteriores también se comparan contra expectativas fijas.

## Qué se comprueba

Ambas regiones recorren las mismas transiciones: instalación pública, concesión privada, reinstalación pública del mismo callback o de uno distinto, uninstall, publicación pública nula, publicación privada nula y nueva concesión privada. Cada fixture autorizado retira exactamente un grupo; cada transición no autorizada retira cero. En default no existe la API privada; en disabled se comprueba que una concesión privada tampoco habilita el código excluido.

Se comparan los bytes completos de CPU y Board contra el cuerpo genérico original. La nueva referencia llama `er09_instruction` y sincroniza el latch de fault una vez en la frontera del batch. Usar `er09_step` por instrucción actualizaría el valor raw de un latch inválido en fronteras adicionales: esa no es la semántica del batch original. La referencia y las expectativas R07 ya existentes se conservan dentro de su propio probe.

| Fixture | Inicio / presupuesto | Resultado fijado |
|---|---|---|
| Objeto R07 | PC6090a / 145 | 10 instrucciones, PC6092c, deuda−19, un grupo6090a cuando autorizado |
| Geometría | PC2a1c / 33; SR271f; A5=195200; A6=194000; A4=196000; RAM[196000]=8000; RAM[196002]=1234 | 6 instrucciones, PC2ae8, PPC2a28, IR6700, deuda−9, SR2714, A4=196004, D4=8000, D5=1234, Board intacto |

El fixture geométrico también exige que el último branch deje `fault_pc_valid=false` conservando el PC raw previo. En el caso autorizado se observan exactamente dos eventos DATA word de lectura y un grupo geométrico.

Además, cada configuración verifica:

- 28 casos de readiness para ambas regiones: presupuesto agotado/negativo, stopped, NMI, trace pendiente/SR, IRQ sin enmascarar, hooks de instrucción/PC/FC/waitbus, modelo distinto, PC impar y PC fuera de ROM. La puerta declina sin cambiar CPU/Board ni retirar grupos.
- 2 casos en los que el core real ejecuta el hook de instrucción después de que la puerta ceda el control.
- 21 casos de prioridad de callbacks en puertas públicas existentes, conservando las aserciones originales.
- 10 rutas pending en default y 16 en trusted/disabled, sin admisiones de ninguno de los dos helpers.

Los números y claves exactos de los tres registros stdout de cada configuración están fijados en `expected_records()`; no se ajustaron a los resultados de un candidato.

## Ejecución portable

Se requiere una fuente con los dos headers integrados, el core original, PROGRAM.BIN fijado, Python 3 y `cc`. Los argumentos de ambos probes históricos son explícitos:

```bash
repo_root=/ruta/al/repositorio
contract_tools=/ruta/al/contrato_r08
selected_source=/ruta/a/fuente_seleccionada
validation_out=/ruta/a/salida_nueva

python3 -B "$contract_tools/run_native_regions_contract.py" \
  --source "$selected_source" \
  --original-probe "$repo_root/verification_tools/engine_scale/kernel_contract/contract_probe.c" \
  --r07-object-probe "$repo_root/verification_tools/native_regions/contract/object_contract_probe.c" \
  --output "$validation_out/native_regions_contract"
```

El runner escribe sólo el output, crea una copia independiente de CPU, conserva el core original como input verificado y fija todos los hashes antes/después. Los core dumps de procesos de prueba están deshabilitados. No modifica código de producto ni lanza emuladores.

## Control negativo y antecedentes

`geometry_activation_red/receipt.json` demuestra que un stub geométrico no admitente falla únicamente la activación trusted. Default y disabled siguen pasando todas las expectativas y trusted falla en `publication=1,groups=0,expected=1`. El runner devuelve `expected_red_only_trusted_geometry_activation_verified=true` y **passed=false**: este resultado no se presenta como PASS del producto. `RED_SOURCE_IDENTITY.json` identifica el único header sustituido dentro de una copia diagnóstica separada. El stub no se aplica a la fuente productiva.

Para reproducir ese control con una fuente explícita que contenga el stub se añade `--expect-red-geometry`. Esta opción no cambia por sí misma ninguna fuente ni expectativa.

`combined_v1_green_02/` conserva el experimento de la composición: también pasó las tres configuraciones, pero esa composición no es la selección final. `combined_v1_green/` conserva el primer ensayo del harness, que descubrió una preparación incorrecta de su presupuesto de core: `m68k_execute` suma ciclos a los pendientes. Se corrigió poniendo el presupuesto previo a cero antes de pedir un ciclo. No se cambiaron las expectativas de ninguna prueba existente.

Los 193 tests originales, el contrato original de siete configuraciones, el contrato R07 ejecutado por su runner original y el replay disabled se conservan por separado en `final_geometry_validation/`. Este contrato no hace afirmaciones de tiempos nativos ni decide la adopción.
