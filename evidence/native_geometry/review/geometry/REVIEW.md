# Revisión independiente de geometría V1

No encontré un defecto semántico bloqueante en el header congelado y la puerta
activa revisados. Esta revisión es de lectura y comprobación estática; no
modifiqué geometría, el source activo ni sus pruebas, y no repetí matrices ni
corrí emuladores.

## Pines revisados

- `er_native_geometry_v1.inc`: `24924bfc390a50deb86096340d386028573e8e389af2c1b94110ff88489b406e`.
- `er_local_fast.inc` activo: `69425d32fb5bf48a7e4b716eac365b5f2104abf354dbb98d774415146a03f3e1`.
- Selector legacy: `ae451f00b34c96e279faec8f460f077b5306c6574752457a4a3137befa1bc78e`.
- `oracle.c` leído: `dab176e299c355385d3ee1e5d8b6ef93a2c2a655a107d8da1dfbfaf562e2cd12`.
- Copia de integración probada: `a1f497432a72bacc12f6fc5e5fb600139763708ace00ee4659157ff6b4309292`.

`STATIC_CHECKS.json` conserva los hashes y el resultado del contraste de puerta.

## Verificaciones concretas

**Cortes de fallo `2f10`.** La tabla real sólo contiene un bucket no nulo dentro
del intervalo: `2f10 = 0x20`, cuyo único bit exacto es `2f1a`. Ninguna de las 84
cabezas es una entrada legacy exacta. El límite exterior excluye `2f1a`.

En el grupo de `2f04`, el mínimo 43 permite que `2f0c` y `2f10` terminen con 5 y 1
ciclos respectivamente; por tanto ambos cortes virtuales se ejecutan aunque
la escritura final deje deuda −11. Los sync explícitos de `2f0c` y `2f10` son
correctos: el primero asigna raw fault_pc `2f0e` y el segundo lo conserva al
invalidar el latch. `COMMIT` sólo aplica el corte siguiente si queda presupuesto.
En `2f16`, `NEED(4)` garantiza presupuesto positivo tras MOVEQ antes del RTS y
justifica el sync intermedio. La repetición idempotente del mismo sync al volver
al tail del caller no introduce una asignación diferente. El negativo
`red_raw_fault` detecta precisamente la pérdida del raw `2f0e`.

**Orden y aliases.** Las preparaciones escriben actor+62/+66/+6a antes de leer
los globals que pueden quedar solapados. Los offsets de actor/global usan
`u16*` sin `restrict`; los accesos siguen en orden. En los probes, los writes de
resultado preceden las lecturas posteriores de globals, y la lectura de altura
precede el write del byte de resultado, también cuando las direcciones coinciden.
Las comprobaciones anticipadas sólo consultan registros o RAM canónica para
admisión; no adelantan un dato que pueda cambiar por un write anterior del grupo.
Los longs y la lectura de pila mantienen high-word y low-word en el orden original.

**Direcciones.** Los guards rechazan RAM no canónica, límites fuera del span y
word/long impares antes de cualquier efecto del grupo. Byte puede usar dirección
impar, como en el original. Los índices `.w` conservan signo y aritmética de 32
bits. En `2966/29f8`, aceptar las lecturas `178 + signed(D2/D3.w)` también prueba
la paridad de las lecturas ROM fijas `a6dae/a6d06 + signed(D2/D3.w)`; esas bases
más cualquier índice signed16 permanecen dentro del ROM de 1 MiB. No falta un
guard de ROM en ese recorrido.

**Flags, deuda e interiores.** Las macros word/byte conservan las porciones
altas de registros que el original no reemplaza. BCLR modifica sólo Z; LSL/LSR
actualizan X/C desde el último bit desplazado; MOVE y AND preservan X; las sumas
y restas usan los helpers originales con el ancho correcto. Los mínimos de
admisión protegen el último inicio de instrucción, permitiendo su deuda final.
Las cabezas compartidas se discriminan por `probe->finish` y por el intervalo,
de modo que los offsets que serían interiores de otro probe no se admiten por
coincidencia. Los RTS mantienen destino guest crudo y pila antes de devolver
el control al tail común.

**Puerta y confianza.** El helper no concede confianza. El caller comprueba
`er09_ready` y el rango, seguido de `er_scale_resident_enabled`, antes del fetch.
La inclusión requiere Saturn/host-test, resident kernels y CPU habilitada.
La API pública conserva su revocación incluso con el mismo callback. El callback
dummy sólo pertenece al harness. He comparado la versión habilitada del run
activo, retirando únicamente el hook de objetos y normalizando whitespace,
con `integrated_run.inc`: la puerta geométrica y el tail coinciden. Esta
comprobación consta en `STATIC_CHECKS.json`.

## Alcance de la evidencia, sin ampliar su atribución

El recibo `boundaries_v1` acredita 571.575 casos **acumulados**, que incluyen los
259.863 esenciales; no son dos poblaciones independientes para sumar. La matriz
barre cada byte y las 84 cabezas, pero no debe describirse como todos los posibles
estados arbitrarios ni como un replay completo de R06.

El oráculo integrado leído añade sólo geometría al control compacto. Su puerta
y tail coinciden con la parte geométrica activa, pero la composición simultánea
objetos+geometría debe seguir acreditándose mediante los replays y ventanas del
padre. Los resultados focalizados tampoco acreditan tamaño disponible ni ganancia
nativa. No encontré una razón en esta revisión para cambiar el header congelado
antes de esas comprobaciones.
