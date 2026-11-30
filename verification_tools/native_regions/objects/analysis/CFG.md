# Regiones candidatas: CFG y contrato semántico

Análisis de lectura del checkpoint `808d2ea8141cf960d965a2dd16e493b5a01f7258`. Fuente completa: `/workspace/scratch/5ff592c17efa/performance_recovery/work`. ROM World v3: `project/cd/PROGRAM.BIN`, 1 MiB, SHA256 `899cda0a02f78a2adca384162d868a86c0523e904f99f68b64bcdab308538ffe`.

No se modificaron fuentes ni se compiló ni ejecutó Saturn/emuladores. Los archivos de este directorio son notas y disassembly obtenidos en memoria desde la ROM. `README_ENGINE_SCALE.md` y `evidence/engine_scale/experiments.json` fueron leídos: no se reabre caché, CPU on-chip, puerta genérica global, duplicación residente de overlay ni otro descarte anterior. La prioridad de rendimiento debe salir del perfil actual, que está obteniendo otro agente.

## 1. Puertas, presupuesto y latches: regla transversal

Estas regiones hoy ejecutan en el genérico residente, salvo las entradas legacy indicadas. El acceso útil a un kernel es **dentro de `er09_run`, antes de `ER09_FETCH16`**, no únicamente una nueva puerta en `er_fast`: una llamada pública suele comenzar antes y recorrer las regiones sin salir.

Conservar la cola de límites de `phase567/cpu/er_local_fast.inc` después de los retiros del kernel. Un grupo sólo puede retirarse si el presupuesto original permite empezar su última instrucción. La última puede dejar deuda; no cabe exigir presupuesto para su coste entero ni usar deuda para empezar otra instrucción. Si un grupo no cabe, devolver decline sin mutación y ejecutar la instrucción original. Si ya hubo progreso, publicar sólo ese progreso y dejar exactamente el siguiente PC pendiente.

### Latch bruto del genérico frente al core paso a paso

`er09_instruction` no reconstruye `fault_pc` en cada instrucción: `er09_run` llama a `er09_sync_fault` en los límites originales, antiguos buckets falsamente positivos y al final de lote. Copiar los commits por grupo de `er_scale_actor` cambiaría este contrato si un grupo escribe un latch que luego sobrevive a BRA/RTS.

* En objetos `60510..60d90`, no hay entradas legacy ni buckets no vacíos interiores. Un kernel interno debe dejar el latch bruto intacto hasta la misma sincronización de la cola original. PC/PPC/IR sí identifican la última instrucción retirada.
* En gráficos, `9b48` es legacy: todo `9b40..9b4f` es bucket no vacío. Después de `9b40 MOVE.L` el corte virtual a `9b42` fija raw `9b44`; después de `9b42 MOVE.W` el corte a `9b44` fija raw `9b46`; DBF invalida conservando raw `9b46`. Una fusión del bucle debe reproducir esos cortes.
* `fault_bus_word_valid` también merece oráculo bruto: los MOVE de memoria del core lo limpian en éxito; el genérico conservado no hace esa limpieza en sus helpers. Para comparación contra el baseline completo, conservar la conducta vigente o declinar estados artificiales con ese campo activo; no dar por hecho que equivalencia arquitectónica basta.

Admisión común: exact-PC; PC real igual; presupuesto positivo; modelo 68000; sin STOP/NMI/trace/pending IRQ superior a máscara; sin hooks/callbacks FC/PC/instrucción/wait-bus; sin estados de excepción, reentrada, fallos o `operand_program_space`. Mantener la compilación bajo `ER_SCALE_RESIDENT_KERNELS && !ER567_DISABLE_CPU` y la confianza `er_scale_resident_enabled()`. Public install revoca confianza, incluso con puntero idéntico; uninstall también. No crear nuevas autorizaciones basadas sólo en igualdad del puntero público.

Usar direcciones canónicas RAM alineadas como admisión inicial. Los aliases altos que el bus de 24 bits admite deben caer a fallback conservado si no se demuestra su tratamiento exacto. Las direcciones A5/A6/A7 pueden solaparse en RAM y las lecturas posteriores deben observar escrituras anteriores. No conservar puntero ROM entre accesos que puedan provocar expulsión del caché.

## 2. Objetos: cuerpo completo y llamadas

`objects.asm.txt` contiene 523 cabezas, excluyendo datos. Las tablas originales se enumeran aparte en `object_tables.txt`.

### 2.1 Flujo de la rutina pública `60510`

| Bloque | Acción y sucesor |
|---|---|
| `60510..6051a` | Carga A3 desde `[A5+20]`; copia X/Y de A5 a A3+4/+6. |
| `60520` | JSR `6083c`, retorno literal `60524`. |
| `60524..6052a` | NOP/TST `[A5+14]`; si cero, `60532`; si no, `6052c`. |
| `6052c` | JSR `60724`, retorno `60530`. |
| `60532..60542` | BSET D7 del flag A5+11; si tipo `[A5+26]==24` o byte A5+25 cero, ir a `6055a`; si no, `60544`. |
| `60544..60558` | Copia posiciones absolutas A5+2e/+32 a +4/+8; escribe D7 long en A3+4, BCLR flag; salta `60576`. |
| `6055a..60572` | D0/D1 full cero, calcula diferencias word X/Y respecto a A3+4/+6, las escribe. |
| `60576..60582` | Copia X/Y finales a A3+0/+2; A1=A3; D1.w=A5+38. |
| `60586` | JSR `611ae`, retorno `6058a`. **611ae ya es traducción legacy; conservar primera oportunidad y salir del kernel.** |
| `6058a..60592` | Si tipo24, `60640`; otro tipo, `60596`. |
| `60596..605c0` | A0=60d92, A1=189000; si puntero A5+20=1941b0, sumar20 a A0 y c0 a A1; si además tipo1c, sumar otro20 a A0. |
| `605c6..605e0` | D0.w=[A3+c]; lee long ROM indexado y escribe A5+c; bit4[A3+d] decide A5+10=0 o20. |
| `605e6..605ec` | D0 full cero y byte[A5+24]; si cero, `60606 RTS`. |
| `605ee..60602` | Selecciona long de tabla60608 y escribe A6+4010, A1 en A6+4014, D7.w en A6+4018; limpia byteA5+24 con D7.b. **A6=194000 convierte esas escrituras en dispositivo198010..198019.** |
| `60606` | RTS al llamador; el observado es C4EE, pero no asumir target sin leer stack. |

La rutina normal no acaba en605fe: quedan el byte final y RTS, y existen la rama especial60640 y subrutinas6083c/60724. Un kernel que cubra el cuerpo normal puede separar grupos grandes RAM y salir antes de las escrituras a dispositivo.

### 2.2 Rama especial `60640..606f8`

`60640..6065a` lee tabla60dd6 con byteA5+25 y escribe A5+c, carga D1.b=A5+24 y prueba bit7. Si activo, JSR6121c en6065c; al volver, bit6 de D1 decide si escribe byte1 en A6+4001 (dispositivo198001) y llama110 con D5=63. Continúa60678.

`60678..6069c` selecciona atributoA5+10 según D0.w<30, prueba contadorA5+2c&1f, y ocasionalmente llama110 con D5=24. Después llama606fa.

`606a0..606c6` prueba flags A6+fd9/A5+38 y puede instalar animación73448, limpiar contador y flag, y llamar110(D5=6). `606c6` devuelve si A6+fd8 es cero. Si no, instala73580 o7345a según bit7, limpia contador/flag, llama110(D5=25), y RTS606f8.

`606fa` prueba bitD7 en byteA5+3f; si cero, RTS60700. Si activo, lee tabla60620 con `(byte[A6+21]&1c)`, escribe longD0 en A6+401a y long189000 en A6+401e, wordD7 en A6+4022 y RTS60722. Estas son escrituras DECO; el genérico ya tiene rechazos/prefix especial en60712/60716/6071e. No omitir ni reagrupar los efectos de dispositivo.

### 2.3 Despachador auxiliar `60724`

`60724`: A0=60736; D0.w=[A5+14]; A0=[A0+sign16(D0.w)]; JSR(A0); RTS60734. La tabla tiene cuatro destinos definidos tras la entrada nula:

| Índice | Función | Conducta |
|---|---|---|
| 4 | `6074a..6075a` | Incrementa estado+4; copia longX/Y a posiciones auxiliares+18/+1c; RTS. |
| 8 | `6075c..60780` | Si contador+38 cero, estado+4; si no, compara con A3+c, resta4, y puede limpiar contador con D7; RTS. |
| c | `60782..607bc` | Se ancla a actor194f40 con offsets(-1c,+18); integra velocidades en posiciones auxiliares+18/+1c, limpia+38; RTS. |
| 10 | `607be..6083a` | Integra auxiliares; converge X/Y de A5 hacia ellos con pasos8000; modifica bitsA5+16, limpia contador/estado si procede; RTS. |

El índice es word firmado y no está enmascarado: fuera de esos valores la ROM se sigue leyendo y el target puede ser otro/fault. Conservar fallback en casos no admitidos. Las escrituras de stack de JSR y los RTS deben seguir el orden real, especialmente si A7 solapa campos del actor.

### 2.4 Animación `6083c` y movimiento completo

`6083c` prueba contador wordA5+2c. No cero → `6090a`. Cero → A0=[A5+28], lee word(A0)+ al contador. Si el word era cero, carga un nuevo puntero desde(A0) a A5+28 y vuelve6083c; este bucle no tiene límite lógico aparte de presupuesto/entrada válida. Con contador no cero, `60854..60866` consume byte+39, byteD0, long+24, word+2e, word+32, y publica A0 avanzado en+28.

Después prueba estado+14==10 y contador+38 cero, modifica bit2A5+16; limpia y prueba sucesivamente bits6,5,4,7 de A5+26. Las ramas activas llaman110,62996 y/o61eea. Los retornos siguen dentro608xx. Un kernel puede ejecutar la mayoría RAM/ROM de esta secuencia y dejar llamadas externas al dispatcher.

`6090a..60926` hace decremento de contador e integración de ambas velocidades. `6092c..6093e` carga tipoA5+26, enmascaraD0.w con3c, A0=60940, lee long de tabla y JMP(A0). **El mask admite16 índices, pero sólo hay10 punteros definidos antes de que comience código60968. No inventar validación tipo<10 como conducta del juego; se puede declinar y dejar fallback.**

| Índice | Destino y fin | Cuerpo principal |
|---|---|---|
| 00 | `60968..609a6 RTS` | ÍndiceA5+36, incremento4/mask1ff; seno5fa4c: X<<4, Y<<7 reducido a la mitad siA3+c!=0; ambas coordenadas mask1ff. |
| 04 | `60a3a..60aaa RTS` | Tabla60aac añade offsetswordX/Y; índice+36 incrementa4/mask3ff; segunda muestra seno<<8 y dos decisiones de signo para X. |
| 08 | `60aec..60b2e RTS` | Tabla60b88, índice+36 incrementa4/mask1fc; offsetsword y resta globalA6+1e40 aX. |
| 0c | `60b30..60b86 RTS` | Variante tabla60b88, mask1ff; puede JSR110 segúnA6+1e28 con D5=27/29. |
| 10 | `609a8..609d6 RTS` | Una muestra seno<<7 se suma aX eY; máscaras. |
| 14 | `609d8..60a06 RTS` | Una muestra seno<<7 se suma aX y resta aY; máscaras. |
| 18 | `60a08..60a38 RTS` | Muestra seno<<5 aY; luego D0<<4 aX; máscaras. |
| 1c | `60ba8..60c1c RTS` | Deriva amplitud deA6+1e59, integra X/Y; tabla5b676 indexA6+1e5c; resta globalA6+1e40 aX. |
| 20 | `60c1e..60cbc RTS` | Misma base que60ba8; converge Y a90 y X a80 con pasos18000. |
| 24 | `60cbe..60d90` | Seno con índice+36; variantebit7A5+3f; convergenciaX; siA3+a cero, segundo índice+3a y seno X/Y, RTS60d74; si no, X±4000 segúnbit4A5+d, RTS60d90. |

Las lecturas de tabla ocurren después de sus escrituras previas en actor; A5/A6/A3 pueden solaparse. D0/D1/D2/D3 contienen valores intermedios reales al retornar; no basta actualizar coordenadas. Los tipos 10/14/18 son candidatos a compartir cuerpo nativo parametrizado, conservando cada secuencia de ADD/SUB/máscaras y sus flags finales.

### 2.5 Forma viable de kernel amplio de objetos

Un executor regional con exact-head dispatch interno puede entrar en60510,60524,60532,60558/6055a,60576,6058a,6083c,6090a y cabezas de las10 funciones. Ejecuta grupos completos y continúa mientras presupuesto/admisión lo permitan. Se corta antes de llamadas externas y dispositivos; las llamadas locales pueden ejecutarse con guardas del stack y proseguir en el mismo executor. Salir siempre en611ae legacy. Interior no incluido o grupo corto: fallback genérico, no salto a cabeza.

Esto captura el trabajo de la función por cada entrada pública60510 sin añadir una puerta global ajena al rango. El subconjunto de10 instrucciones6090a no basta por sí solo para justificar el diseño. Para prototipo intermedio, cubrir6090a + selector + las10 funciones de movimiento ofrece cuerpos sustanciales y evita la mayor parte de dispositivos de605xx.

Grupo aritmético exacto útil como unidad de prueba: `6090a..60926` → PC6092c, 164 ciclos, última instrucción empieza tras144, presupuesto>=145. A5 canónica par con span34. Lee/escribecontador+2c; carga ambas velocidades **antes** de escribir X/Y; ADD.L sin máscara seguido de ANDI.W deY. D0/D1=sign16(vel)<<8 mediante unsigned; Xflag del ADD.L Y; NZVC de highwordY&1ff. PPC60926,IR026d; si la cola sincroniza aquí, fault_pc6092a válido. SHA bytes `db652127d91e74e93ecaee407c8e29f657d832b5e689647799889365d96ec820`.

## 3. Gráficos `9ae6..9b48`: kernel regional claro

La preparación previa9a66 fijaA2=A6+200 y añade una primera entrada. Un bit de dispositivo leído en9a6e elige la ruta9ae6. El kernel regional no debe tomar posesión del dispositivo previo ni del legacy9b48.

| Grupo | Instrucciones/flujo | Costes del genérico conservado |
|---|---|---|
| `9ae6..9aea` | A0+=36; D3=10; sigue9aec. | 8+4=12. |
| `9aec..9afa` | LeeW[A0+4] aD1. No cero→9afc. Cero→A0-=6,D3.w--,vuelve9aec. **D3 no limita búsqueda.** | No cero22; cero50. ÚltimoBRA de rama cero empieza tras40 (min41); primer MOVE/BNE juntos min13. |
| `9afc..9b0e` | D4.w=D3.w; emite tresword: W[A0], W[A0+2]-W[A0+4], 9; A2+=6. |64; últimoMOVE empieza tras56 (min57). |
| `9b10` | MOVE.W D1 a1a4002, registro raster. | **Dejar en core/bus original y terminar región antes.** |
| `9b16..9b1e` | A0-=6; D3.w--; cero→9b3c, otro→9b20. |30 siBEQ tomado,28 si no; min21. |
| `9b20..9b3a` | Emite W[A0], W[A0+2]-W[A0+4], W[A0+a]; A2+=6,A0-=6,D3.w--; vuelve9b20 o sale9b3c. |94 por vuelta,92 por salida; últimoBNE empieza tras84 (min85). Esta ruta ya tiene `er11_stream`, pero aún retira/carga CPU por instrucción. |
| `9b3c..9b3e` | D3full=10; D3.w-=D4.w; sigue9b40. |8, min5. |
| `9b40..9b44` | MOVE.L D7,(A2)+; MOVE.W D7,(A2)+; DBF D3→9b40 o9b48. |30 por vuelta,34 terminal; min21 para grupo entero. |
| `9b48` | Traducción legacy de escrituras de control. |Salir y conservar prioridad. |

Admisión inicial simple: A0 fuente canónica RAM par y span12 para la transformación (span6 en cabecera); A2 destino RAM par y span6. El escaneo puede comprobar sólo su lectura deA0+4 en cada vuelta. Si una resta lleva A0 fuera, publicar la resta ya retirada y declinar el siguiente acceso. Mantener las lecturas y stores en orden: el primer store de cada fila puede solaparse con A0+2/+4/+a, así que **no precargar toda la fila**.

Para el fill, D7 puede ser distinto de cero. El patrón por iteración es `[D7.high16,D7.low16,D7.low16]`, y los flags finales vienen deD7.low16 (X preservada). D3.high16 se conserva en entrada9b40; D3.w llega aFFFF en terminación. Si B>=21, caben `floor((B+9)/30)` grupos completos por presupuesto, limitados por `D3.w+1` y capacidadRAM/6; cargo30*n+4 si n agota el contador. Si quedan1..20 ciclos, volver al genérico para que ejecute el prefijo parcial original. No tratar D3=FFFF como cero iteraciones: son65536 antes del límite de presupuesto.

Una fusión no debe reemplazar el fill por `memset(0)` ni imponer que D7==0. Salida tras grupo: PPC9b44, IR51cb, PC9b40/9b48; fault_valid0 y raw9b46 por los buckets virtuales detallados arriba. SHA de los8bytes `7572ea05dd8033a600a65ffe5cc12081834e7d6513abc790134f35a7d127b4e9`.

### Zona B000

`b002/b004` y `b0dc/b0de` son MOVE.W (A0)+,(A1)+ + DBF hacia mapas de pantalla, no RAM ordinaria. `b0ce..b190` convierte cuatro bytes BCD en8tiles, con lectura de dispositivos A6+43b2/+43b3/+4440/+4441 y escrituras mapa144e10+. No fusionar como RAM ni agrupar dirty/palette por intuición. `b0c4`, `b190`, `b198`, `b1b8`, `b1ce` son legacy. En particularb1c4 polling y b1d4 RTE deben seguir fuera; RTE cambia SR/IRQ. El bucle9b40 es semánticamente mucho más acotado que una puerta general B000.

## 4. Geometría `2902..2f18`

Es una función completa de6 sondas, con dos preámbulos `2902` y `2994` convergiendo en `2a1c`. En ambos: máscara posicionesA5+14/+16, limpieza de12bytes A5+62..6d conD7 real; cálculo de4 offsetsA6+172..178 desde1a0/1a2/1b0/1b2; flags de reflejo enD6/D7; resolución de tablas ROM y A4=[A5+c]-18. La diferencia es la tablaA0 (a6dae frente aa6d06). Los punteros de máscara A2/A3 se leen de ROM absoluta178+índice. No confundir178 conA6+178.

Las6 sondas empiezan `2a1c`, `2ae8`, `2bb4`, `2c8c`, `2d64`, `2e3c`. Cada una consume2words(A4)+, omite la sonda siX=8000, puede negarX segúnbit5A5+10, suma posiciónactor, consulta primer planoA0 y fallbacksegundoA1, y obtiene una altura byte por tablaA2/A3. Las2primeras producenD0/D1; las4últimas escriben camposA5+62/+64/+66/+68 y flagsA5+6a/+6b. Retornos2ec2 o2f18 trasD7=0. No hay llamadas internas; sí muchos accesos ROM indexados y aliases RAM.

Es buen candidato a executor regional con un helper de sonda parametrizado en direcciónbase, registrodestino/campo y dirección de salida, **si el perfil actual justifica tamaño/tiempo de prueba**. Mantener cuerpos completos y estados en cada frontera de presupuesto; no vectorizar las6sondas suponiendo independencia: A5 puede solaparseA6 y A4 puede apuntar aRAM que se modifica durante una sonda.

Unidad inicial más simple: `2902..2944` →2948 y variante2994..29d6→29da, sin ROM indexada. Coste212, últimoMOVE inicia tras200, min201. A5 span6e parcanónica, A6=194000. D0/D1full0; D2/D3 sólo lowwords reemplazados; X de últimaSUB, NZVC de últimoMOVE. Lecturasglobales después de storesactor, sin hoist por alias. Esta unidad es menor que la función completa y no basta para prometer una mejora regional.

## 5. Verificación dirigida recomendada si se elige una región

No se ejecutó aún: esperar al perfil y elección. El test debe comparar contra `er09_run` conservado en el mismo límite lógico y, para instrucciones/grupos admitidos, contra el core original donde el baseline ya exige ese contrato. CPU bruto incluye latches inválidos, operand_program_space, ciclos/target_cycles, PC/PPC/IR; Board incluye dispositivos, dirty/paleta/raster; observar orden byte/word de cada acceso.

Casos discriminantes: todos CCR; deuda mínima y límites una unidad antes/en/después de cada comienzo de instrucción; cada cabeza/interior/extensión; D3=0/1/FFFF y highword no cero; D7 no cero con lowwordcero/highwordno cero; RAMfinales y alineaciónlongmod4=2; aliases A0/A2 que cambian lecturas posteriores; A5/A6/A7 solapados; punterosROM cerca de fronteras/expulsión; índice de objeto fuera de los10tipos; stack target impar/inesperado; interrupción/trace/hooks activados; publicinstallcallbackidéntico/diferente/uninstall y ER567_DISABLE_CPU. Tras cualquier decline inicial, cero mutaciones observables.

Referencias del contrato leído: `phase567/cpu/er_local_fast.inc`, `project/logic/fast_fault.inc`, `phase567/cpu/er_scale_overlay_context.inc`, `phase567/cpu/er_scale_actor.inc`, `project/logic/core/src/m68k/ops_move.c`, `project/logic/core/src/m68k/m68k.c`, `verification_tools/engine_scale/exact_membership/batch_driver.inc` del repositorio.
