# Recuperación del entorno y relevo

La base compilable sigue siendo R08. El BIN R09 y sus capturas no sobrevivieron
al reinicio del entorno. Aquí se conservan textos recuperados, sus hashes y
fragmentos parciales; no constituyen una R09 integrada.

[Estado de la entrega](RECOVERY_STATUS.json), [guía del paquete completo](LEEME_PRIMERO.md)
y [prompt para Codex](PROMPT_PARA_CODEX.md). La guía describe el ZIP privado
completo: source/, SDK, recursos, BIOS, runtime y disco no se publican todos
en esta carpeta del repositorio. Los recursos derivados del ROM siguen
separados del código público.

El inventario startup contiene un INTROFX.BIN regenerado con hash exacto.
Ese binario solo está en el paquete privado; sus informes se conservan aquí.
Los manifiestos y los reportes anteriores no se reescriben como pruebas nuevas.
