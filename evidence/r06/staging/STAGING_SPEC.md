# Contrato del staging textual R06

Script: `/tmp/cliffhanger-r06/github_final/stage_checkpoint.py`.
Árbol preparado: `/tmp/cliffhanger-r06/github_final/prepared_tree`.
Informe único de esta etapa: `/tmp/cliffhanger-r06/github_final/staging_report.md`.

## Fuentes y precedencia

1. Verificar y copiar los 107 archivos del árbol R05 aceptado
   `199a991e5bb3768433ccded2c3b1b65af13fc9d8`, commit
   `9c562f32795bc307633048497ab1714c04797efb`.
2. Verificar y conservar sin cambios los 42 archivos `r06_working/` del
   checkpoint experimental `e5a8485086ee47545f51ed9bb100ace317a29281`, usando
   el recibo de descarga y verificación remota ya obtenido.
3. Incorporar a `changes/` los 14 archivos integrados que fijan
   `compact_integration.json` y `actor_integration.json`, más la documentación
   compacta. Los cambios R05 restantes siguen formando parte de la unión.
4. Archivar el contenido original de todo archivo R05 sustituido bajo
   `evidence/r06/preserved_r05/<ruta original>` antes de reemplazarlo.
5. Añadir evidencia textual R06, documentos finales y manifiestos nuevos.

El script verifica que los 149 archivos protegidos por la suite final siguen
coincidiendo con sus hashes. No vuelve a ejecutar pruebas ni builds.

## Documentos del coordinador

| Fuente | Destino en el árbol |
|---|---|
| `final_documents/README.md` | `README.md` |
| `final_documents/README_R06.md` | `README_R06.md` y `changes/README_R06.md` |
| `final_documents/adoption_decision.json` | `evidence/r06/validation/adoption_decision.json` |
| `final_documents/final_summary.json` | `evidence/r06/final_summary.json` |

Todas las fuentes anteriores son relativas a `/tmp/cliffhanger-r06`.
Sin ellas se puede generar un staging parcial señalado como pendiente.
`--require-complete` rechaza la preparación mientras falte alguna entrada.
Los documentos JSON deben ser objetos válidos. La decisión de adopción
permanece en el documento del coordinador; el script no la inventa.

## Rutas de evidencia

- `evidence/r06/native/{actor_f5,actor_f6,actor_f7,compact_f5,compact_f7}`:
  contenido textual de cada carpeta `bench/<nombre>_native`, capturado solo
  después de que existan y pasen el resumen y ambos comparadores R04/R05.
- `evidence/r06/builds/{actor_production,actor_f5,actor_f6,actor_f7,compact_f5,compact_f7}`:
  recibos, logs y mapas del nivel superior y de `resources/` y `diagnostic/`.
  No se recorren directorios temporales ni de objetos del compilador.
- `evidence/r06/validation/final_tests`: suite final, comandos, 42 logs,
  recibos y hashes antes/después; se añade el runner utilizado.
- `evidence/r06/routes`: comparaciones de las seis ventanas y recibo de fuentes.
- `evidence/r06/actor_review`: revisión final independiente, recibos de ABI,
  identidades y código/logs de su sonda final.
- `evidence/r06/actor_full`: RED original, RED de ABI, GREEN final y regresiones.
- `evidence/r06/collision_compact`: RED, oráculo, GREEN y recibos compactos.
- `evidence/r06/baseline_audit`: informe completo de auditoría R05.
- `evidence/r06/validation/r06_identity_audit.json`: auditoría del candidato
  integrado frente al manifiesto original R04.
- `evidence/r06/validation/final_build_review.{md,json}`: revisión final de
  las construcciones. `evidence/r06/attachments_restored.json` fija las
  dependencias restauradas mencionadas por la documentación.
- `verification_tools/package_r06.py` y
  `evidence/r06/validation/write_final_documents.py`: scripts exactos del
  coordinador para el ZIP y los documentos finales.

La evidencia R05 previa permanece en sus rutas originales `evidence/native/`,
`evidence/builds/`, etc. Sus documentos y recibos históricos no se reescriben.
El staging conserva el recibo de limpieza local de BIN/ISO F7 cuando exista.

## Criterio textual

Se incluyen archivos UTF-8 sin bytes NUL con extensiones explícitas:
JSON, JSONL, logs, TXT, CSV, TSV, CFG, INI, Markdown, mapas, Python, C,
cabeceras, includes, diffs y parches. La selección se limita a las rutas
anteriores. No se incluyen BIOS, ROM completa, ejecutables de runtime,
objetos, ELF, BIN, ISO, estados nativos binarios, ERB, imágenes ni ZIP.
Las rutas y hashes de insumos binarios dentro de recibos textuales se conservan.

Cada fuente se vuelve a comprobar al terminar la captura. Un cambio durante
la captura aborta la preparación. Los archivos se copian, no se enlazan a
ROOT ni a artefactos históricos.

## Verificaciones y actualización

```text
python /tmp/cliffhanger-r06/github_final/stage_checkpoint.py
python /tmp/cliffhanger-r06/github_final/stage_checkpoint.py --require-complete
python /tmp/cliffhanger-r06/github_final/stage_checkpoint.py --verify-only --require-complete
```

El primer comando permite inspeccionar un staging pendiente. El segundo
exige los cuatro documentos y todos los grupos nativos completos. El tercero
solo lee el árbol preparado y verifica sus manifiestos, la recuperación
de R05 y la identidad del histórico experimental.

La identidad del árbol se deriva exclusivamente de sus rutas y bytes.
Con fuentes y documentos idénticos se obtiene el mismo contenido. Cada
regeneración mueve el staging anterior a `github_final/history/`, sin tocar
los directorios históricos originales. Se ofrecen opciones `--root`,
`--work`, `--r05-tree` y `--r05-receipt` para restaurar el mismo esquema de
fuentes en otro entorno.

El script no publica. Para una publicación posterior, el padre esperado es
`e5a8485086ee47545f51ed9bb100ace317a29281`; el coordinador deberá verificar
de nuevo el remoto y efectuar exclusivamente una actualización no forzada.
`upload_plan.json` prepara lotes de elementos de árbol de como máximo 1 MiB.
Se encadenan secuencialmente mediante `create_tree`; las referencias por SHA
solo usan blobs del padre o de lotes ya completados. El árbol Git final se
calcula localmente y se contrasta además con ambos árboles históricos.
La carga, el commit y la actualización del ref son pasos posteriores que
requieren la instrucción expresa de publicación; este script no los ejecuta.
