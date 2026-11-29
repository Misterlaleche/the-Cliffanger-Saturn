# Evidencia histórica del prefijo de actores

Estos archivos documentan etapas anteriores a la integración y a la decisión
final de adopción. Los dos recibos originales y el informe se conservan
literalmente, incluidos sus estados y títulos de aquel momento.

| Archivo | Etapa documentada | Interpretación histórica |
| --- | --- | --- |
| [actor_prefix/results.json](actor_prefix/results.json) | Ensayo aislado del prefijo, previo a la integración y a la decisión nativa. | `native_decision: "pending parent"` indica que el ensayo había terminado sus comprobaciones locales y esperaba la evaluación del trabajo principal. |
| [actor_prefix/integration_manifest.json](actor_prefix/integration_manifest.json) | Preparación de los archivos del candidato aislado, anterior a los recorridos y al A/B final. | `native_decision: "pending parent route and native A/B decision"` registra las verificaciones que seguían pendientes en esa etapa. |
| [profile/profile02/actor_groups_review.md](profile/profile02/actor_groups_review.md) | Revisión del perfil y de los candidatos antes de la adopción final. | El título `Candidate currently being evaluated separately` describe la evaluación aislada que estaba en curso cuando se escribió el informe. |

La decisión vigente de la entrega está registrada en
[validation/adoption_decision.json](validation/adoption_decision.json), con
`accepted: true` y las tres optimizaciones seleccionadas. Ese recibo reúne
las comprobaciones finales y explicita el compromiso del prefijo frente a
dos optimizaciones en las ventanas medidas: +0,0950 ms en F5, sin cambio en
F6 y −0,3033 ms en F7.
