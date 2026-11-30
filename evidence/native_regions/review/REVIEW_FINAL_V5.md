# Dictamen independiente del delta V4 → V5

**Sin bloqueo semántico ni de identidad encontrado.** V5 elimina la llamada a `___lshrsi3_r0` del selector de cabezas, como se pretendía. El kernel y su integración con el run son idénticos a V4. La adopción sigue dependiendo de los gates completos y de la comparación nativa con V3; este dictamen no sustituye esa medida.

## Identidades exactas verificadas

| Pieza | SHA‑256 |
|---|---|
| Kernel `er_native_objects.inc`, sin cambios | `79b6f2e3c352906a31982d231413d5c5574b825a4dcd7f2a2d1e9d230889a852` |
| Selector V5 `er_native_object_heads.inc` | `0b2810c7b51e5a7c665988a154fa60fc908ae9fd4d686ba9aae182c21379e4f3` |
| Integración `er_local_fast.inc`, sin cambios | `951d8a544fa0c704bbd10e53cc8c6784d8afafd796b279028450b95d30526e9c` |
| ELF F7 V5 | `c9aa003defc5ed5eb9f94bc98029b342e66457d765fc28615994498ac90839ff` |
| Recibo del build F7 V5 | `cd3206a329988e31d7729f685676903a4d3782049fff6beef8abebe4b19180c8` |

Las tres fuentes coinciden con `compiled_source_identity` de `/tmp/cliffanger_region_8193/builds/objects_v5_f7/rebuild_receipt.json`. El build estaba completo al fijar estos hashes. Las copias están en `independent_review/v5/`.

## Revisión semántica

El único delta funcional del header es sustituir:

```c
1u << ((pc >> 1) & 7u)
```

por:

```c
er_native_object_head_masks[(pc >> 1) & 7u]
```

La tabla contiene exactamente `{1, 2, 4, 8, 16, 32, 64, 128}`. La expresión del índice siempre está entre 0 y 7; para todos sus valores, la consulta equivale a la expresión original. No se modifica el bitmap de 137 bytes, el rango, la paridad ni ninguna de las 78 cabezas.

La comprobación independiente retira el comentario nuevo, la declaración de las máscaras y revierte esa expresión. El resultado recupera **el header V4 byte a byte**. También compara el kernel y `er_local_fast.inc` contra las copias V4 y reproduce el generador con el selector V4 fijado. Todas las comparaciones pasan.

La consulta nueva sólo lee datos constantes propios del ejecutable. No introduce eventos guest, callbacks, estado persistente ni cambios de flags. Se conservan íntegramente las conclusiones de V4 sobre el permiso privado, las continuaciones, los rechazos por presupuesto, la prioridad y los fault latches.

El recibo GREEN del oráculo de membresía usa el hash V5 exacto y contiene **2.399.100 casos**, con las mismas 78 cabezas y los mismos 1.096 accesos seguros a la tabla de bits dentro de esa matriz. Los controles missing (`0x6090a`) y extra (`0x60512`) fallan por las diferencias de comportamiento esperadas. Esta revisión leyó y comprobó sus identidades y resultados; no volvió a ejecutar la matriz completa.

## Confirmación en SH‑2

En el ensamblado LTO ligado, el bloque del selector `.L3361` ya no contiene `jsr`, `bsr` ni `bsrf`. Resuelve la consulta con dos cargas de byte, una de máscaras y otra del bitmap, seguidas de `tst`. Después conserva las mismas llamadas a `er_scale_resident_enabled` y `er_native_objects`.

Las referencias a helpers de desplazamiento que siguen existiendo en otras partes de `er09_run` pertenecen al decodificador genérico. **La eliminación verificada se refiere al selector de cabezas.**

| Medida ligada V5 | Valor |
|---|---:|
| `_er_native_objects` | 12.532 bytes |
| `er09_run` | 6.830 bytes |
| Bitmap | 137 bytes |
| Símbolo de máscaras | 8 bytes |
| Fin del programa | `0x060dda00` |
| Margen hasta trabajo del motor | 9.728 bytes |

El fin del programa y el tamaño del run coinciden con V4. Eliminar una llamada del selector es evidencia de generación de código; no se transforma aquí en una afirmación de mejora de tiempo.

## Reproducción y archivos

```sh
cd /workspace/scratch/8193d2d3004a
python3 independent_review/check_v5_delta.py
```

- `v5_delta_receipt.json`: resultados de identidad, inversión exacta, generador, controles de membresía y selector ligado.
- `sh2_v5/cco561Ka.ltrans2.ltrans.s`: ensamblado LTO preservado.
- `sh2_v5/er09_run.asm.s`: cuerpo del run extraído para inspección.
- `REVIEW_FINAL_V4.md`: revisión de integración que V5 mantiene íntegra.

No modifiqué fuentes productivas ni ejecuté el emulador. No atribuí a V5 los totales de pruebas independientes de versiones anteriores.
