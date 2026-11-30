# Run02: interrupción por falta de espacio

**Estado: INTERRUPTED_INCOMPLETE_ENOSPC. La campaña no quedó validada de extremo a extremo.**

El primer fallo explícito está en native/run.log, línea31152: Mednafen no pudo guardar State0 en native/mcs/checkpoint.mc0 por falta de espacio, tras la solicitud F5 id21681 a host4500.567973s. Aproximadamente20s después se entregaron las liberaciones y SDL_QUIT. Fallaron también escrituras de mednafen.cfg y controller_result.json quedó vacío; continuity_result.json no existe.

La última captura aceptada se completó a host4500.393657s y contiene tick87752, fase7, modo0x14/selector24/ordinal28, escena0x6c. latest_verified.mc0 conserva SHA6fce77bf0ab3145bfcf8878ce9b9533c982536d01d7395e82c2fb29f15c45667 y descomprime correctamente. Aunque el archivo MCS posterior también descomprime al leerlo ahora, no tiene captura completada y validada por el observador; no amplía el tramo acreditado. No se observó escena0x78, FINISHED ni nuevaF1.

El conjunto run02 ocupa aproximadamente135.725.056bytes por inodos regulares únicos. Desde la auditoría anterior, los dos journals principales crecieron17.135.353bytes hasta el corte incremental. No se atribuye aquí el consumo global restante a ningún proceso; root investiga ese ámbito.

Los prefijos anteriores siguen exactos. La ampliación revisada por el subauditor no encontró teclas prohibidas, cargas, reinicios, secuencias/ACK incompatibles ni regresiones de relojes. El clear original liberó controles de juego y no hubo nuevos keydown de START/A/B/Y durante la secuencia final.

RUN02_ENOSPC_DIAGNOSIS.json conserva los hashes y límites exactos. El intento de escribir incremental_ending_raw_checks.json en workspace también falló y dejó un archivo vacío: no es un recibo válido. No se modificó ni borró ningún archivo de run02, del juego, del harness o de Git.
