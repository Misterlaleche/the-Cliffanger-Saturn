# Contrato independiente de confianza del kernel de objetos

El probe atraviesa la ruta real `er_fast`/`er09_run`. Comprueba admisión trusted, revocación por reinstalación pública del mismo o distinto callback, restitución privada, uninstall/null/disable, prioridad de callbacks y rutas pending. Compara CPU/Board raw con una referencia genérica.

El probe mantiene SHA `017dabcd71d42872e84b28b55f91524bc76828d08fa764aa6823b5b7226cbaf9`, y exige el original `c26b9f6c55ca591a6a9027c5cc456cc2bc0be48db76d376bb8fe70293774050f`. Las expectativas usadas en RED, GREEN V1, V4 y final V3 permanecen intactas.

Pasar siempre el probe original de manera explícita al ejecutar desde este layout:

```bash
python3 -B "$repo_root/verification_tools/native_regions/contract/run_object_contract.py" \
  --source "$selected_source" \
  --original-probe "$repo_root/verification_tools/engine_scale/kernel_contract/contract_probe.c" \
  --output "$validation_out/object_contract"
```

Las variables, la fuente completa y los comandos del contrato original de siete configuraciones están en el [índice final](../../../evidence/native_regions/final_validation/README.md). Este runner compila tres configuraciones —default/trusted/disabled— en un output nuevo. Los resultados finales y antecedentes están en `evidence/native_regions/contracts/`. El flag `--expect-red` pertenece sólo a la verificación histórica del stub no admitente; el cierre seleccionado no lo utiliza.
