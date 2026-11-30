# Regresión del candidato final `kernels_contract`

**PASS: 9.800 estados completos sin diferencias frente a R06.** Se repitieron las mismas 14 ventanas y la introducción BOOT del informe anterior sobre el candidato final identificado por root. No se transfirió el resultado de `kernels_exact` al nuevo binario.

## Identidad y admisión

| Elemento | SHA256 |
|---|---|
| Replay final, 14 ventanas | `31409cb7dbaf7e11e0893e27249a5217378999c83a82202b36296411a02ccfa7` |
| Recibo de compilación de ese replay | `69b50008c704533d237633c67acac72e4181216525a306758a3fd07a28ca136c` |
| Replay derivado para intro | `f596bc0a9df422d0ff9e5376968371289bd3a829d22b56f1cc725ac7fe9a83dc` |
| Baseline R06 de ventanas | `f876cb04aef977b277231f659571b38f08b5976a632bc2d25b142ca3d15853e5` |
| Baseline intro R06 reutilizado | `b92f1b9b9aafa1fa2925cad10fa65e29fdc454a063e549442542aa5a8535edfc` |

El replay final usa `ER_SCALE_RESIDENT_KERNELS` y llama a `er_scale_install_trusted(erov_entry)` después de completar `board_reset`, `board_restore_native` y la restauración del tick. `build_intro_from_replay.py` toma directamente ese fuente y su comando del recibo congelado: conserva el flag, la llamada, los includes y todos los argumentos de compilación. Sólo cambia la receta de inputs por la introducción original; su inversa reproduce exactamente el replay recibido.

El baseline intro se reutilizó byte por byte. Se compiló una sola copia host adicional para la introducción candidata. No se cambiaron inputs, RAM, gates, fuentes originales ni `work` para conseguir aceptación.

## Resultados

| Grupo | Comparaciones completas | Diferencias |
|---|---:|---:|
| Dos ventanas por fase F1–F4 | 5.120 | 0 |
| Transiciones F1→F2→F3→F4→F5 | 2.560 | 0 |
| Créditos y cierre lógico | 1.480 | 0 |
| BOOT t86…725 | 640 | 0 |
| **Total** | **9.800** | **0** |

Cada estado conserva los mismos 56.744 bytes: CPU, 17 campos extra de fallos sin normalización, Board, puertos, dispositivos, dirty, paleta, raster y filas visibles. Todas las ventanas de transición observaron actividad válida en ambas fases. El intro observó 572 jobs de F1 activa, con las 640 entradas contrastadas contra el registro original.

El cierre vuelve a observar escena `0x78` y, en tick 93.776, modo/selector/ordinal `0/0/0`. Los límites permanecen iguales a los del informe anterior: 223 jobs extienden la receta después de que el registro temprano termina en F5, y 64 jobs prolongan el core neutral después del cierre lógico. Esos 64 jobs no son FINISHED ni menú residente.

El ERB final del intro es idéntico en ambos ejecutables:

`a0385d716d72d4d5276e1b51e37af04c470938902b6ecff6361c22e0bb4fc640`

Recibos principales:

- `runs/kernels_contract/summary.json` y sus 14 `validation.json`.
- `boot/kernels_contract/validation/validation.json`.
- `boot/kernels_contract/candidate/build_receipt.json`.

## Incidente de espacio y preservación

El primer intento de crear el directorio de salida falló con ENOSPC, antes de ejecutar la comparación. Se ejecutaron las ventanas en una salida aislada de `/dev/shm`. Después de que root liberó sus propios discos reproducibles, los 100 archivos resultantes se copiaron al workspace y se comprobaron byte por byte. `contract_output_recovery.json` conserva la procedencia y los hashes. No se sobrescribieron ni cosieron resultados de una ejecución fallida.

## Alcance

Este informe acredita regresión lógica host por ventanas y la introducción portable del candidato final. No ejecuta el menú de `project/main.c`, la presentación dual-SH2, el reset de Views, el hardware de audio ni una campaña nativa continua. El original R06 conserva su aceptación de campaña separada; el combinado no la hereda de estos resultados. No hay afirmación de rendimiento Saturn en este informe.
