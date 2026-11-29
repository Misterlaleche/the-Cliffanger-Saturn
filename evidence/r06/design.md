# R06: ampliar la ejecución especializada de actores

Base aceptada: R05, commit `9c562f32795bc307633048497ab1714c04797efb`.
El usuario ha autorizado continuar la optimización. El objetivo conserva el
comportamiento de R04 y reduce el coste real de las fases tardías; 53–55
estados nuevos/s sigue siendo el objetivo del proyecto, no una promesa de esta iteración.

## Decisión de implementación

El perfil identifica la rutina 0x62B56–0x62C66. Hay 77 límites estáticos y
74 ejecutados en la ventana observada. Se probará un ejecutor reanudable
con límites y ciclos originales. Una compactación independiente de las
tablas de colisión puede liberar aproximadamente 1.782 bytes de datos para
alojarlo dentro del bloque existente de 24.576 bytes.

Alternativas consideradas: ampliar únicamente el prefijo X/Y hasta 0x62BAC
requiere menos código pero cubre menos trabajo; trasladar código a otra área
de memoria introduce cambios de carga y reservas que no hacen falta para
este primer ensayo. La preferencia de implementación es el ejecutor más
amplio que pase espacio, equivalencia y medición. Si la rutina completa no
cabe, se delimitará explícitamente un subconjunto útil y se medirá como tal.

## Contratos

- Preservar el núcleo, renderer, audio, SDK, recursos y gates originales.
- Conservar exactamente lecturas/escrituras de datos, alias, CCR, registros,
  PC/PPC/IR, deuda y latches auxiliares de fallo en cada salida de lote.
- No iniciar una instrucción con presupuesto no positivo; la última puede
  consumir más que el presupuesto restante, igual que el intérprete.
- Rechazar PC no admitido, contexto, CPU o dirección inseguros antes de
  efectos de esa instrucción. Si hubo progreso, devolver el estado parcial.
- Usar estado real de A0/D0 al entrar en una cabeza interna; no suponer que
  se ejecutaron las instrucciones anteriores ni cachear RAM mutable.
- Mantener ABI3 y contexto48; overlay <=24.576 bytes; gate normal de WRAM
  aprobado, no sustituirlo por el margen del build diagnóstico.
- R05 permanece recuperable mediante originales independientes y hashes.

La ampliación del rango residente cambia qué PC llega al nuevo ejecutor.
La comprobación de gateway añadirá las nuevas cabezas y frontera; conservará
las aserciones de prioridad, fallback, pending y desinstalación anteriores.
Los oráculos de R04 y el contrato directo del prefijo de R05 no se relajan.

## Evidencia exigida

Pruebas diferenciales contra m68k_step original y fixtures independientes,
comparación completa de rutas con R04, suite por módulos, memoria normal y
comparaciones nativas contra R05 y R04. Las medidas usarán el ROOT original
para conservar literalmente las fuentes diagnósticas, con 600 trabajos y
40 de calentamiento, runtime/BIOS/observador fijados y cero estados omitidos.

La compactación se medirá también aislada para atribuir su coste. No se
adoptará una supuesta ganancia derivada de conteos de instrucciones ni de
tiempos host. El checkpoint final guardará cambios, fuentes, decisiones,
recibos y limitaciones en GitHub; no se solicita un nuevo disco jugable.
