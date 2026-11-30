# R08: geometría compartida y camino especial de objetos

## Objetivo autorizado

Continuar el trabajo de rendimiento del port completo de Edward Randy, acercando la cadencia a 53–55 estados nuevos/s mediante sustituciones de cuerpos completos. El usuario ha autorizado continuar tras el hito R07; las restricciones y los criterios de adopción de su solicitud original siguen vigentes.

R07 publicado: `d15d754d6fb802a9703c6a3c571736f228ae7560`. Control de rendimiento global: `808d2ea8141cf960d965a2dd16e493b5a01f7258`. Referencia semántica de replays/oráculos existentes: R06 `9d0293255f759e2ef538429827c405714d16f093`. Una mejora nueva debe superar R07 además de compararse con 808d2ea.

## Decisiones de implementación

Se investigan dos cuerpos independientes en paralelo y se integran sólo tras sus oráculos:

1. Geometría desde `0x2902`/`0x2994`, que converge en seis sondas similares hasta los retornos `0x2ec2`/`0x2f18`. El perfil existente de la selección R07 conserva el trabajo genérico observado en F6/F7. Se prefiere un cuerpo parametrizado compartido para limitar código SH-2 y preparación de direcciones.
2. Camino especial de objetos desde `0x60640`, especialmente relevante en la ventana F7. Se amplía el helper V3 existente; llamadas externas y MMIO no admitidos mantienen la continuación original.

Una traducción duplicada de las seis sondas consumiría el margen enlazado y repetiría preparación. Un cambio global de caché/despacho/overlay no está justificado por esta investigación. La elección del cuerpo compartido es una decisión técnica de esta implementación, basada en la estructura observada, no una nueva preferencia atribuida al usuario.

El disco ordinario R07 tiene 7.744 bytes de margen antes de `engine_work_start`; no se suman los 22.444 bytes auxiliares a ese margen de código. Todos los prototipos se comprobarán en el SH-2 ligado.

## Invariantes

Preservar presupuestos y deuda, flags, entradas interiores, alias y orden de memoria, dispositivos, interrupciones, fault latches y las fronteras originales del lote. El bucket legacy `0x2f10` requiere atención: contiene la entrada real `0x2f1a` fuera de geometría y genera fronteras observables para PCs interiores.

La API pública seguirá revocando la autorización privada al instalar cualquier callback, incluido el mismo puntero. No cambia la propiedad de lógica/render entre los dos SH-2.

Las matrices compararán CPU/Board crudos y accesos ordenados con el ejecutor original. Las pruebas de integración comprobarán también las sincronizaciones que no se observan ejecutando una instrucción aislada. El modo desactivado debe conservar cero admisiones.

## Evaluación y entrega

Cada candidato debe pasar equivalencia host y una ventana nativa F7 antes de adoptar su composición. Los candidatos prometedores se contrastan en F5/F6; las comparaciones usan el diagnóstico original de 600 estados tras 40 de calentamiento y controles con identidad verificada.

La selección final exige 193 pruebas originales, regresión host pertinente, contratos de permiso, revisión independiente y disco ordinario con gates originales de memoria/recursos. El nuevo arranque frío y la campaña continua se reportarán exclusivamente según lo ejecutado. No se atribuyen tiempos host ni proporciones de instrucciones a milisegundos Saturn.

El código y la evidencia textual se conservan en Git; los discos/artefactos binarios aceptados se entregan con hashes. Los experimentos rechazados quedan diferenciados de la selección final.
