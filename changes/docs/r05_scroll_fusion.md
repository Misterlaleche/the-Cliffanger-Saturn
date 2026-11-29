# R05: fusión exacta de los grupos de scroll largo

Esta nota conserva las medidas de la etapa intermedia con colisiones y
scroll. La entrega final también incluye el prefijo de actores y requiere
23.972 bytes; sus resultados finales están en `README_R05.md`.

El bloque original de ROM `0x5D38E–0x5DD8C` contiene grupos de tres
instrucciones: lectura de un long en D1, suma de D1 al destino y aplicación de
la máscara `0x003FFFFF` al destino. Hay 128 grupos directos y 128 inversos.

R05 conserva los accesos originales y calcula una sola vez el estado de CPU
que sobrevive al grupo. Se mantiene el camino individual de R04 para entradas
parciales, presupuestos cortos y destinos no admitidos.

## Admisión y semántica

La rama rápida se decide después de la lectura de fuente, la actualización de
A0 y la asignación de D1. Usa el presupuesto y A1 vigentes después del callback
de fuente. Se admite con más de 32 ciclos en sentido directo o más de 34 en
sentido inverso, y con un destino completo de cuatro bytes en Work RAM.

Estos umbrales no exigen que quepan los 60/62 ciclos del grupo: el intérprete
original puede iniciar la última instrucción con saldo positivo y terminar
con deuda. R05 reproduce ese comportamiento. Si la guarda falla, el MOVE
válido sigue retirándose por el camino anterior antes de una posible salida.

Se preservan las dos lecturas de destino, ambas escrituras y el incremento de
A1 entre la lectura y escritura de ANDI. Esto incluye direcciones alineadas a
dos bytes, alias de fuente/destino y cruces entre los grupos directos e
inversos. El carry de la suma determina X; el valor realmente releído y
enmascarado determina Z; N/V/C se limpian y los bits superiores de SR se
conservan. PC, PPC, IR, fault PC y deuda finales coinciden con los originales.

El callback de fuente observa el estado original en el límite de cada grupo.
Las trazas de datos comprueban accesos, valores y A0/A1. Los metadatos
intermedios de PC/SR/deuda/fallo se difieren durante el grupo: no se promete
equivalencia para un observador de depuración arbitrario que inspeccione o
modifique esos campos entre las escrituras. Ese observador no forma parte del
camino de producción admitido.

## Prueba portable y control independiente

El fixture `tools/phase567_perf/fixtures/er567_scroll_r04.inc` es la copia de
4.990 bytes de la construcción R04 `production01`, con SHA256:

```text
68f8688338b47d2eaa4f1868ddc4646b7743b92ac3e3e197e126096cadbc0d19
```

El test no reconstruye el control desde el código optimizado. Incluye sin
cambios `differential.c`, utiliza el intérprete 68000 original como oráculo de
estado final y bus, y enlaza el pequeño wrapper del kernel R04 para comprobar
los callbacks. Sólo los productos de compilación van al directorio temporal.

```sh
python3 -m unittest discover -s tests -p test_stage567_scroll_fusion.py -v
```

El ensayo inicial con el código sin optimizar pasó las comprobaciones
semánticas y falló, como se esperaba, al exigir un grupo fusionado con
presupuesto directo 33. La versión final supera:

| Comprobación | Resultado |
| --- | ---: |
| Casos del diferencial original coincidentes | 45.811 |
| Rechazos seguros / guardas / parejas de fase originales | 15 / 25 / 4 |
| Casos dirigidos de presupuesto, alias, límites y admisión | 243 |
| Casos de valores y las 32 combinaciones de CCR | 512 |
| Comparaciones de callback, incluidos presupuestos 32/33/34/35 | 28 |
| Grupos fusionados ejercitados | 10.964 |

La fusión añade 420 bytes al candidato de dispatch. El paquete combinado
requiere 23.412 bytes de los 24.576 reservados, con 1.164 bytes libres. La
imagen de memoria ocupa 23.256 bytes; ABI3 y el contexto de 48 bytes permanecen
iguales. El SHA256 del paquete final es:

```text
9e9119e7a7709a4c945b72085f0b9242f43ebb78387e3d4862e117db681d5376
```

La decisión se apoya en el A/B nativo: frente al candidato sólo de colisiones,
F7 reduce 0,6283 ms por actualización; F5 añade 0,0933 ms y F6 añade 0,0350 ms
en sus ventanas. Se conserva la fusión por la mejora de la fase más lenta.
Los tres resultados combinados siguen siendo mejores que R04. Las cifras
completas y sus límites están en `README_R05.md`.
