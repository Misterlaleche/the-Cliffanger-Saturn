# Adenda de revisión: V3 con base local de palabras del actor

**V3 revisada:** `79b6f2e3c352906a31982d231413d5c5574b825a4dcd7f2a2d1e9d230889a852`.

No encontré una regresión semántica en el cambio de representación. El ensamblado ligado confirma que elimina el coste de preparación identificado en V1/V2. Hay una diferencia material de código generado que justifica medir V3 en el entorno nativo; esta adenda no declara una mejora de tiempo antes de esa medida.

## Cambio comprobado

V3 conserva el grafo, los grupos, las condiciones de admisión, los presupuestos, los costes, los CCR y el switch de V1. Añade un puntero **local**:

```c
u16 *actor_words = board.ram + ((actor - 0x194000u) >> 1);
```

Se construye después de validar que `actor` es par y que sus 64 bytes caben dentro de la RAM ordinaria. Los accesos del actor se expresan con offsets constantes; A0, A3 y pila siguen usando las funciones anteriores.

La comprobación independiente `check_actor_representation.py` revierte las sustituciones de representación sobre el cuerpo de grupos. El resultado es **idéntico byte a byte al cuerpo V1**. Comprueba 83 accesos directos al actor, todos dentro del span admitido, los offsets pares para word/long y que A5 no se escribe dentro del kernel. También reproduce V3 desde el generador copiado y la V1 fijada.

## Alias y orden

La nueva base y las funciones anteriores apuntan a elementos del mismo array `u16 board.ram[]`. No se usa `restrict`, por lo que no se promete ausencia de alias entre actor, A0, A3 o pila. La base sigue siendo válida durante todo el kernel porque A5 no cambia. Ninguno de estos punteros se conserva entre llamadas.

Para un actor par y un offset admitido, `actor_words[offset >> 1]` designa la misma palabra que `board.ram[(actor + offset - 0x194000) >> 1]`. No puede haber wrap en las sumas admitidas. La selección de byte por la paridad del offset equivale a la paridad de la dirección guest.

Las lecturas long conservan primero el word alto y luego el bajo. Las escrituras long conservan el mismo orden. Las operaciones de byte leen y modifican la palabra correspondiente como antes. Los eventos siguen registrando `actor + offset` y el mismo valor. No se adelantan las lecturas reales a las sondas de admisión, ni se reemplazan lecturas posteriores a una escritura alias por valores conservados. Las macros ADD/SUB/MASK mantienen el orden de evaluación de su fuente, lectura, escritura y flags.

## Resultado de generación SH‑2

| Medida estática | V1 | V2 directa | V3 actor_words |
|---|---:|---:|---:|
| Bytes de `_er_native_objects` ligado | 14.596 | 18.412 | **12.532** |
| Reserva local de pila | 248 | 248 | **20** |
| Marco total, incluyendo registros y PR | 280 | 280 | **52** |
| Instrucciones después del guard y antes del despacho | 421 | preparación extensa conservada | **11** |
| Margen de programa hasta `0x060e0000` | 7.872 | 4.096 | **9.920** |

Las 11 instrucciones V3 están entre `.L1530` y `.L166` en el ensamblado LTO preservado. Preparan el puntero del actor y los locales básicos; ya no calculan cada offset de actor por separado. El switch interno y sus costes de despacho siguen presentes. El filtro exterior por rango también sigue presente en esta versión, por lo que todavía puede llamar al helper para una entrada sin grupo; ese caso paga ahora una preparación mucho menor.

**ELF V3:** `/tmp/cliffanger_region_8193/builds/objects_actor_words_v3_f7/game.elf`, SHA‑256 `d972341f4ef4d3424b1bd94248e4c5aa0fdd98d27fb181a54e905ecbeedd86e9`.

**Código del símbolo:** SHA‑256 `a6990b7fe2dd70892b9e7a74906224f71c17c23b1e270fd00f29c137dac10fd0`.

## Evidencia y alcance

- `v3_representation_receipt.json`: inversión exacta de la representación y comprobación de spans/A5.
- `v3_generation_receipt.json`: reproducción byte a byte del generador.
- `sh2_v3/receipt.json`: símbolos, tamaños, marco de pila y listado exacto de las once instrucciones.
- `sh2_v3/cceScp5M.ltrans2.ltrans.s`: ensamblado LTO preservado.
- `sh2_v3/er_native_objects.asm.txt`: desensamblado de la función ligada. Incluye pools de literales, identificados como tales en la advertencia del archivo.

La evidencia semántica de 1.262.533 casos del informe anterior corresponde a V2. No se atribuye ese total a V3. Para V3 esta revisión comprobó el delta y el ensamblado; el coordinador informó de sus ejecuciones completas, presupuestos/alias y controles negativos propios. No se amplió el fuzz genérico después de este cambio ni se ejecutó un emulador.

```sh
python3 independent_review/check_actor_representation.py
PYTHONPATH=/workspace/scratch/6554353aa5e4/1944-work/recovery/hostdeps/results12 python3 independent_review/audit_native_elf.py --elf /tmp/cliffanger_region_8193/builds/objects_actor_words_v3_f7/game.elf --out independent_review/sh2_v3 --version v3 --assembly independent_review/sh2_v3/cceScp5M.ltrans2.ltrans.s
```
