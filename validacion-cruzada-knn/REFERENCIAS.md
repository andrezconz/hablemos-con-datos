# Referencias — ¿Por qué un solo train/test split puede mentir? Validación cruzada con KNN

## Datos primarios

- **`iris`** — medidas reales de 150 flores de lirio, tomadas por el botánico Edgar Anderson en 1936 en la península de Gaspé (Quebec), y publicadas por Ronald A. Fisher el mismo año ("The use of multiple measurements in taxonomic problems", *Annals of Eugenics*). 50 flores reales de cada una de 3 especies (*Iris setosa*, *Iris versicolor*, *Iris virginica*), con 4 medidas reales por flor: largo y ancho de sépalo, largo y ancho de pétalo, en centímetros.
  Incluido como dataset base de R (`datasets::iris`), sin descarga externa necesaria. Es el dataset más usado en la historia de la enseñanza de machine learning — se eligió aquí deliberadamente por ser pequeño, real y ya conocido, para que el video se enfoque en el concepto de validación cruzada y no compita por atención con un caso de negocio nuevo.

## Metodología

- Modelo: K-Nearest Neighbors (`class::knn`, R), con las 4 variables predictoras escaladas (media 0, desviación estándar 1) antes de calcular distancias.
- Holdout final: 20% de las 150 flores (30 flores) separado con `set.seed(42)` **antes** de cualquier split o validación cruzada, y usado exactamente una vez, al final del script.
- Paso 1 — variación entre splits: con *k*=5 fijo, se repite el split entrenamiento (75%) / validación (25%) sobre el 80% restante (set de desarrollo, 120 flores), 30 veces, con semillas 1 a 30. Se mide la precisión real en cada split.
- Paso 2 — validación cruzada real: sobre el mismo set de desarrollo, se arman 10 folds una sola vez (`set.seed(123)`) y, para cada valor de *k* en una grilla (1, 3, 5, ..., 29), se entrena en 9 folds y se evalúa en el fold restante, 10 veces por valor de *k*. Se reporta la precisión media y la desviación estándar entre folds.
- Paso 3 — comparación: para cada uno de los mismos 30 splits del paso 1, se busca cuál *k* de la misma grilla habría sido el "ganador" en ESE split único, y se compara contra el *k* elegido por validación cruzada.
- Paso 4 — evaluación final: se entrena un único modelo con el *k* elegido por validación cruzada, sobre las 120 flores del set de desarrollo completo, y se evalúa una sola vez sobre las 30 flores del holdout final.

## Notas de honestidad metodológica

- La validación cruzada de 10 folds se implementó manualmente (asignación de folds + bucle de entrenamiento/evaluación), sin usar un paquete de alto nivel tipo `caret`, para que el mecanismo quede visible en el código en vez de escondido detrás de una función genérica.
- Con solo 150 flores en total, tanto el holdout final (30 flores) como cada fold de la validación cruzada (~12 flores) son muestras pequeñas — la variabilidad real observada entre splits (90.0% a 100.0% de precisión con el mismo *k*) es justamente el fenómeno que este análisis busca demostrar, no un defecto del método.
- La precisión en el holdout final (90.0%) es más baja que la precisión media de validación cruzada (96.7%) — un recordatorio real de que ni siquiera la validación cruzada garantiza que el holdout final replique exactamente el número esperado; con 30 observaciones, un par de flores mal clasificadas mueven el porcentaje varios puntos.
- La comparación "split único vs. CV" (paso 3) usa las mismas 30 semillas que el paso 1, por diseño, para que ambos análisis sean directamente comparables — no se reporta como una validación adicional independiente.
