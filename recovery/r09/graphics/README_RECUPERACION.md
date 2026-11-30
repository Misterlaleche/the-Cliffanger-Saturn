# Recuperación literal de renderer y pruebas R09

Este directorio contiene material de recuperación, no una versión final R09 ni una compilación validada. Se copió la base R08 superviviente y se aplicaron únicamente los cambios literales escritos por el agente de gráficos en esta conversación. El árbol original `/workspace/scratch/8193d2d3004a/source` no se modificó.

## Contenido y alcance

- `r08_baseline/`: copias intactas de los tres archivos base usados para reconstruir el parche.
- `partial_owned_changes/project/render.c`: renderer parcial con la barrera de presentación por etiqueta VDP1, `draw_startup_art` y la fuente UI residente en0xf000. **Faltan los bloques finales de diagnóstico de root y el parche posterior de sombras.** No coincide con el renderer R09 final conocido.
- `partial_owned_changes/project/render.h`: declaraciones recuperadas de estos cambios, incluidas las dos declaraciones condicionadas por `ER_FLOW_DIAGNOSTICS`; sus implementaciones diagnósticas finales no se han recuperado aquí.
- `partial_owned_changes/tests/test_viewport.py`: adaptación exacta de dos declaraciones del harness, con SHA histórico confirmado. No se cambiaron sus expectativas.
- `patches/owned_renderer_and_viewport.patch`: diff contra R08 de los cambios recuperados; permite revisión y aplicación en una copia aislada.
- `recovered/tests/test_render_transitions.py`: versión literal de7 casos escrita por este agente. No es la versión final conocida de10 casos; faltan tres casos añadidos posteriormente cuyo texto no sobrevivió en este contexto.
- `historical_tests/test_render_transitions_6_cases.py`: antecesor de6 casos cuya identidad sí coincide exactamente con el SHA histórico registrado.
- `recovered/tests/test_startup_render.py`: transcripción literal de la prueba original de3 casos de comandos de apertura. Root recuperó del resultado final original el SHA 712f4d4b6228e770caa3afc50f95c782309fb83c24a0c5114c882916aedbf97d y comprobó ahora que coincide exactamente.
- `recovered/verification_tools/flow_r09/run_preserved_tests.py`: transcripción del runner de193 casos y su excepción exacta para las dos declaraciones de viewport. Requiere recuperar del repositorio R08 `verification_tools/run_engine_scale_tests.py` y `verification_tools/engine_scale_test_inventory.json`. Este último debe conservar SHA727c9dbac4d15d3a925771cf967a3f73bba96c15fabb0c287b46f6a15b868788; no se debe regenerar ni ajustar el inventario para hacer pasar pruebas.

## Pendientes conocidos para Codex

1. Revisar el parche en una copia separada de R08; no tratar `partial_owned_changes/` como un overlay final compilable con todas las funciones R09.
2. Recuperar o volver a desarrollar, con pruebas nuevas, los bloques de páginas diagnósticas y sus guardas que faltan. Una reimplementación futura sería trabajo nuevo, no rescate exacto del R09 perdido.
3. El agente startup conserva por separado `../startup/patches/diagnostic_visibility.patch`. Ese parche declara como base renderer SHA cb34b7cdf3a8c12652370c715c6deaae37df110171b97731c12e289a7efff244; **no se debe aplicar a ciegas sobre este renderer parcial**.
4. `main.c` final no fue escrito por este agente y no se reconstruye por inferencia. Su SHA conocido es cddb02211828c9d7bfff5aff9cc38a3dad090e15df7452fbcfad9792e9f81ef6 y su tamaño19415 bytes. Los cambios de integración solicitados fueron: usar `video_bank_begin` para F1→F2, mostrar menú de error en fallos y no mezclar comandos CARGANDO con el primer mundo; este listado no sustituye el texto fuente perdido.
5. Renderer final conocido: SHA b4c7511d64fb7cbb1680fe48e1f942210bb8d692626014175e9f080516bed3d9,43876 bytes. Prueba final de transiciones conocida: SHA bd355aca70d0d1b25119e78a1b7339862294e6dcd023398c5270ee77b47568eb,10 casos.
6. Recompilar y volver a ejecutar las pruebas y capturas nativas después de completar la integración. Las ejecuciones y evidencias históricas perdidas no se atribuyen a estos archivos parciales.

## Verificación de este rescate

`RECOVERY_SHA256.json` distingue SHA esperado, SHA actual y coincidencia exacta. `null` indica que no hay un digest independiente conocido; `false` indica una diferencia respecto a una versión final o histórica explícita. Solo se han comprobado identidades de bytes durante este rescate. No se ha generado ni validado un BIN R09 con estos archivos.
