# Referencias — ¿Puede un modelo detectar fraude sin generar demasiadas falsas alarmas?

## Datos primarios

- **Credit Card Fraud Detection** — Andrea Dal Pozzolo, Olivier Caelen, Gianluca Bontempi (Machine Learning Group, Université Libre de Bruxelles), en colaboración con Worldline.
  Fuente: `https://www.openml.org/data/v1/download/1673544/creditcard.arff` (OpenML, dataset id 1597). Dataset académico de acceso público.
  Citar: Dal Pozzolo, Caelen, Johnson & Bontempi (2015), "Calibrating Probability with Undersampling for Unbalanced Classification", IEEE Symposium on Computational Intelligence and Data Mining (CIDM).
- **Cobertura real:** 284.807 transacciones reales con tarjeta de crédito, titulares europeos, dos días de septiembre de 2013. 492 fraudes reales confirmados (0.173%).
- **Anonimización:** por confidencialidad bancaria real, las variables originales fueron transformadas con PCA — `V1`...`V28` no tienen significado individual conocido, solo `Time` (segundos desde la primera transacción) y `Amount` (monto real) quedaron sin transformar.

## Metodología

- Random Forest de clasificación: `randomForest` (R). Dos versiones: `ntree=100` sin ajuste de clases; `ntree=300` con `sampsize` igual por clase (`strata`) en cada árbol.
- Split estratificado 70% entrenamiento / 30% prueba (`set.seed(42)`), preservando la proporción real de fraude en ambos conjuntos.
- Ajuste de umbral: probabilidades reales del modelo balanceado (`predict(..., type="prob")`), evaluadas en 37 umbrales reales entre 0.05 y 0.95 sobre el mismo conjunto de prueba.

## Notas de honestidad metodológica

- La "exactitud" del modelo sin balancear (99.96%) es engañosa si se mira sola: un modelo que predijera "nunca hay fraude" tendría 99.83% de exactitud sin detectar un solo caso. Por eso se reportan recall y precisión, no solo exactitud.
- La comparación entre el modelo sin balancear y el balanceado no busca declarar un ganador — muestra el intercambio real (trade-off) entre recall y precisión, la decisión de negocio detrás de cualquier sistema real de detección de fraude.
- El ajuste de umbral (0.5 → 0.7) se reporta con su costo real: la precisión sube de 12.8% a 50.0%, pero se pierden 3 fraudes reales de 148 (recall 91.2% → 89.2%) — no se presenta como una mejora sin costo.
