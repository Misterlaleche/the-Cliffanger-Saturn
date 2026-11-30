# Contrato independiente del kernel de objetos

Este runner está preparado para ejecutarse **después** de integrar `er_native_objects.inc` y su gate en `er09_run`. No modifica las fuentes de producto ni inicia emuladores. Compila tres probes host sobre una copia aislada de los headers CPU; usa el core original y registra sus hashes antes y después.

```sh
python3 -B /workspace/scratch/8193d2d3004a/audit_base/contract/run_object_contract.py \
  --source /workspace/scratch/8193d2d3004a/source \
  --output /tmp/cliffanger_region_8193/object_contract_01
```

El directorio de salida debe ser nuevo. Las configuraciones son default, `ER_SCALE_RESIDENT_KERNELS`, y la misma opción con `ER567_DISABLE_CPU`. Cada binario incluye sin cambios el probe anterior fijado por SHA256 y ejecuta sus 12/23/23 expectativas antes de las nuevas.

Para el stub que sólo devuelve cero, `--expect-red` exige que default y disabled pasen y que trusted falle exactamente al exigir la primera admisión real. El recibo mantiene `passed:false` y registra aparte `expected_red_only_trusted_activation_verified:true`; no convierte el stub en una implementación aprobada.

## Pruebas nuevas

- Entra por `er_fast(0x6090a)` y por el gate real de `er09_run`; nunca llama directamente al helper.
- La ROM sintética contiene únicamente la secuencia original de 34 bytes en `[0x6090a,0x6092c)`. El runner contrasta el fixture con PROGRAM.BIN fijado. A5 es RAM canónica 0x195200; el presupuesto de 145 termina la secuencia de diez instrucciones en 0x6092c con deuda -19.
- El contador `ER_NATIVE_OBJECT_GROUP(id)` debe demostrar admisión real tras publicación privada y tras revocar/reconceder confianza. No basta un retorno de éxito sin hook.
- Instalación pública inicial, reinstalación del mismo puntero, callback diferente, uninstall, publicación pública nula y publicación privada nula producen cero admisiones. Default y disabled también deben producir cero.
- En cada transición se compara CPU bruto y Board con la ejecución genérica independiente, una instrucción por vez mediante `er09_step`. Se comparan los mismos bytes ROM, estado inicial y presupuesto; las diez instrucciones de referencia no usan `er09_run` ni el nuevo helper.
- Se mantienen las expectativas originales de callback para actor/scroll y se agregan puertas de colisión, incluidos 0xdb0 y 0xdbc, con cero admisiones de objetos.
- Se comprueban ambas entradas pending originales, 0x68716 y 0x6b82e, bajo todas las transiciones: llamada y PC exactos cuando hay executor; fallback genérico idéntico cuando no lo hay.

Los PCs de objetos nunca fueron una puerta pública del callback anterior. La expectativa correcta tras revocar la confianza es ejecutar el fallback genérico sin el nuevo kernel. La prioridad del callback se acredita en sus puertas originales, no inventando otra API en el rango de objetos.

La prueba acredita el contrato de despacho/publicación y la composición de una secuencia real con el fallback. El diferencial semántico amplio del kernel pertenece al trabajo del implementador. Esta prueba no mide rendimiento Saturn ni reemplaza la batería original.
