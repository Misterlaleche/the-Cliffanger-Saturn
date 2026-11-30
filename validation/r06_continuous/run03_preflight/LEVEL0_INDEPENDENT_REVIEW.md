# Revisión independiente del harness para run03

**Dictamen: APTO PARA UN NUEVO ARRANQUE FRÍO. No es un resultado de campaña nativa.**

La entrega congelada tiene SHA256 `ebe359f4266290babca441535d7a0c3c1dad3e12097d9fd21c9403c87bfd20e8`. Se comprobaron los hashes de sus 32 archivos. La comparación independiente confirma que el único cambio efectivo del runtime respecto a run02 es `filesys.state_comp_level 1 → 0`. El launcher, controlador, monitor, lector, transporte, backend de teclas, cadencia y criterios conservan sus bytes.

Se regeneraron independientemente las seis fuentes derivadas desde los pins originales R06: coinciden exactamente con los archivos congelados y con la prueba de inversión de `derivation.json`. El runtime revisado tiene SHA256 `55da7ad7b1232c341c35ec3452aa6a9c68f26ce47ceeaf38847046e1f5223737`.

El nivel 0 conserva gzip y usa DEFLATE sin compresión. La descripción incluida en el Mednafen exacto confirma que eliminar también el contenedor requiere el valor −1, que no se seleccionó. El lector original admite ambas representaciones. La evidencia de la muestra existente acredita igualdad de bytes, 18 secciones, 776 campos y 1 MiB de WorkRAMH para raw y gzip 0/1/6. Son representaciones de prueba de una captura previa, no capturas de una nueva ejecución nativa.

Se revisaron el código de pruebas y el recibo/log de las 32 pruebas frescas aprobadas, sin fallos, errores ni casos omitidos. Por instrucción del padre no se repitió esa suite ya cerrada; la revisión añadió la comparación de bytes y la regeneración/inversión independiente. No se ejecutó Mednafen, compilador ni juego desde esta revisión.

El plan apunta a `/dev/shm/cliffhanger-continuity/run03`, con temporales separados en `/dev/shm/cliffhanger-continuity/run03_tmp`, y mantiene el disco/ELF de run02. Se comprobó que el destino tmpfs admite ejecución. El traslado del output evita depender del espacio disponible de workspace durante las capturas; no demuestra por sí mismo que una campaña vaya a terminar ni ofrece una garantía de duración.

El contenido gzip de nivel 0 de la muestra ocupa 5.001.903 bytes frente a 2.278.359 bytes en nivel 1. La reducción del trabajo de compresión modifica el coste del observador; no supone un cambio de FPS emulados ni garantiza que los botones lleguen en idénticos ticks entre intentos.

`LEVEL0_INDEPENDENT_REVIEW.json` contiene las identidades exactas y el alcance. El manifiesto de la entrega permanece intacto; este recibo externo satisface su revisión pendiente. La aceptación de campaña requiere el futuro `continuity_result.json`, evidencia raw de los hitos y comprobación de procedencia posterior, con las mismas condiciones que los intentos anteriores.
