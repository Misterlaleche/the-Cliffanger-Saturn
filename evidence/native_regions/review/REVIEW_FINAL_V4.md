# Dictamen final independiente — V4

## Resultado

**Sin bloqueo semántico ni de identidad encontrado para la V4 fijada abajo.** El selector sólo evita invocar el helper en PCs donde éste entraba directamente en su salida sin progreso ni efectos. Conserva el permiso privado, la comprobación de CPU, la admisión por operandos y presupuesto, las continuaciones internas y el tail original de fallos y prioridades.

Este dictamen cubre revisión de código, reproducción del generador, correspondencia de entradas, identidad del build ligado y revisión del ensamblado. La aprobación de rendimiento y las matrices completas V4 en curso pertenecen a sus recibos separados. No ejecuté el emulador ni presento tiempo de host como tiempo Saturn.

## Identidad exacta

| Pieza de V4 | SHA‑256 |
|---|---|
| `er_native_objects.inc`, kernel V3 sin cambios | `79b6f2e3c352906a31982d231413d5c5574b825a4dcd7f2a2d1e9d230889a852` |
| `er_native_object_heads.inc`, selector nuevo | `2d5c7567279c03d6845d74c40f63df420860c7e3063eb9ea03ec8e2c5bd97776` |
| `er_local_fast.inc`, integración V4 | `951d8a544fa0c704bbd10e53cc8c6784d8afafd796b279028450b95d30526e9c` |
| Decodificador original conservado | `72c2c28092728e049f242e4afbcdf1065b048fa723cbb7eeaf9d1f42cf3b4ca1` |
| ELF F7 V4 ligado | `1ce3d1afdfc88f8eedb82603a11e267deb37517c8a9f6372b1e320361e4045ba` |
| Recibo del build F7 V4 | `08fa3c19ca89897573e138eee1bd32d5ccea3057c56b34ec7a01d44160b57b9d` |

Las tres fuentes coinciden con `compiled_source_identity` de `/tmp/cliffanger_region_8193/builds/objects_v4_f7/rebuild_receipt.json`. Las copias revisadas están en `independent_review/v4/`.

## Correspondencia del selector

El bitmap de 137 bytes contiene exactamente las mismas 78 direcciones que:

1. Los `case` del kernel V3 actual.
2. La lista de cabezas que esta revisión había congelado antes de la creación del selector V4.

La comprobación independiente no toma su lista esperada del generador nuevo. Además, reproducir el generador copiado contra el kernel fijado devuelve el header V4 byte a byte.

El rango va de `0x60510` a `0x60d92`, final excluido. El índice máximo admitido es 136, dentro de los 137 bytes. El último byte sólo tiene el bit de `0x60d90`; todos sus bits de padding son cero. El guard de paridad excluye entradas impares antes de acceder a la tabla. La resta unsigned no admite aliases altos: como el rango válido no cruza el límite de 32 bits, `pc - base < span` equivale a estar entre ambos límites canónicos.

Leí los recibos del oráculo de membresía del implementador: **2.399.100 casos GREEN**, con rechazo del stub siempre falso y de los mutantes que quitan `0x6090a` o añaden `0x60512`. Los tres controles negativos fallan por diferencias de comportamiento de membresía, no por errores de compilación. No volví a ejecutar esa matriz completa; la revisión independiente añade la comparación con la lista congelada y la comprobación de integración.

## Por qué la integración conserva la semántica

### Las llamadas omitidas no tenían efectos

Para un PC que no figura en ningún `case`, el helper anterior inicializa `progress=0` y termina por `default: goto done`. El bloque `done` sólo publica CPU si `progress` es distinto de cero. Los guards y la preparación anterior no ejecutan eventos guest ni escrituras. El selector puede suprimir esa llamada sin cambiar PC, registros, SR, deuda, latches, RAM ni accesos ordenados.

El caso de una cabeza real mantiene la misma llamada al mismo kernel V3. La comprobación de membresía no reemplaza ninguno de sus guards.

### El permiso privado permanece obligatorio

El orden del nuevo gate es:

```c
er_native_objects_entry(pc) && er_scale_resident_enabled() &&
er_native_objects(pc)
```

El selector sólo lee una tabla `static const`; no consulta ni modifica memoria guest. Ser miembro no otorga permiso. `er_scale_resident_enabled()` permanece obligatorio antes de ejecutar el kernel. El archivo `er_scale_overlay_context.inc` es idéntico al control, incluida la revocación por instalación pública del mismo puntero, por un puntero diferente o por desinstalación.

En un miss se omite también una lectura de los punteros privados que antes realizaba el guard por rango. Esa función no tiene efectos observables ni callbacks, por lo que la omisión no cambia el contrato.

### CPU, interrupciones, callbacks y fallos

`er09_ready(pc)` sigue ejecutándose antes del loop y antes del selector. Se conservan las condiciones originales sobre modelo de CPU, presupuesto, IRQ/NMI, trace, CPU detenida, bus y callbacks. El kernel sigue rechazando sus estados de fallo y de espacio de operandos.

Una comprobación textual independiente elimina únicamente los nuevos includes y los dos bloques del hook V4. El resultado es **el archivo `er_local_fast.inc` completo del control byte a byte**. Esto incluye el decodificador, el protocolo pending/reject, `er09_step`, las salidas del run y todas las llamadas y condiciones de `er09_sync_fault`.

El selector no llama a `er09_sync_fault`, no toca latches y no introduce una frontera. El tail conserva los bytes raw de fault PC bajo las mismas condiciones que antes; esta conclusión se apoya en conservar el código del tail, en que los misses omitidos no mutaban nada y en que el kernel V3 permanece intacto.

### Continuaciones y entradas interiores

Las continuaciones entre grupos dentro de `er_native_objects` siguen usando el switch V3. El selector exterior no se interpone entre esos grupos. Si el helper retorna tras progresar, la misma etiqueta `retired` entrega el estado al mismo tail. Si declina por presupuesto o por operandos, se ejecuta el mismo decodificador genérico.

Las entradas interiores sin grupo van directamente al decodificador genérico. Cuando éste alcanza después una cabeza real con presupuesto positivo, la próxima vuelta del loop puede admitirla como antes. Las 78 cabezas, incluidos RTS/JMP y continuaciones compartidas, están en el bitmap.

Los includes y el gate permanecen bajo el mismo guard de compilación: Saturn o host de prueba, kernels residentes habilitados y CPU de fase 567 no deshabilitada. Las configuraciones sin esa capacidad conservan la ruta anterior.

## Ensamblado y observación de coste

El kernel V4 ligado conserva **12.532 bytes** y el marco reducido de V3. El bitmap ocupa **137 bytes**. `er09_run` pasa de 6.758 a **6.830 bytes**. El recibo admite el programa hasta `0x060dda00`, con **9.728 bytes** hasta el inicio del trabajo del motor.

El ensamblado confirma que el selector se evalúa antes del permiso privado y antes de llamar al kernel. GCC implementa la consulta del bit variable con una llamada a `___lshrsi3_r0`; está en `.L3372` del `er09_run` preservado. **No es un defecto semántico ni bloquea esta revisión.** Es un coste localizado a tener en cuenta al comparar V4 con V3. Una tabla de ocho máscaras constantes, como la usada por el selector legacy, sería una hipótesis posterior si la medida lo justificase. Esta revisión no cambió el filtro congelado.

El perfil V1 independiente posterior confirma que existían muchos intentos sin case: en F7, 23.607 de 29.155 intentos del helper. El perfil no distingue el guard de rechazo, por lo que no se atribuyen automáticamente las antiguas 421 instrucciones de preparación a todos ellos. Son recuentos host estructurales y no tiempos SH‑2.

## Evidencia heredada y límites

- `REVIEW_V1_V2.md`: 1.262.533 casos adicionales de V2, 10.543.712 instrucciones originales, 78/78 grupos. Ese total **no se vuelve a atribuir a V4**.
- `REVIEW_V3.md`: inversión exacta de la representación `actor_words`, spans, alias y ensamblado reducido. V4 conserva ese kernel sin cambios.
- Los resultados de replay completo, contratos y medida nativa V4 se mantienen como gates separados del coordinador. Este dictamen no presume que una ejecución en curso haya terminado.

## Comandos y recibos finales

```sh
cd /workspace/scratch/8193d2d3004a
python3 independent_review/check_v4_integration.py
```

`v4_integration_receipt.json` registra todos los checks anteriores, las tres fuentes fijadas, la coincidencia con el build, el hash del ELF y la reproducción del generador. El ensamblado pertinente está preservado en `sh2_v4/ccvN6rxQ.ltrans2.ltrans.s`, con el cuerpo de `er09_run` extraído también en `sh2_v4/er09_run.asm.s`.

**Conclusión de revisión:** V4 es apta para pasar a la decisión final de adopción cuando sus gates completos de semántica, contratos y rendimiento terminen satisfactoriamente. No hay una corrección de código pendiente identificada por esta revisión.
