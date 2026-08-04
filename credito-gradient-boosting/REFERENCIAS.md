# Referencias — ¿Riesgo de crédito? Random Forest vs. Gradient Boosting (XGBoost)

## Datos primarios

- **German Credit Data (Statlog)** — contribuido por el Prof. Dr. Hans Hofmann, Institut für Statistik und Ökonometrie, Universität Hamburg (1994). 1.000 solicitudes reales de crédito con 20 variables (7 numéricas, 13 categóricas: estado de cuenta corriente, historial crediticio, propósito, monto, ahorros, empleo, edad, propiedad, etc.) y el desenlace real de riesgo (bueno/malo).
  Versión usada: `credit-g` en el UCI/OpenML Machine Learning Repository, con nombres de atributo legibles (a diferencia del `german.data` original codificado como A11-A410). Descarga directa: `https://www.openml.org/data/v1/download/31/credit-g.arff`. Dataset académico clásico de acceso público, ampliamente usado en la literatura de scoring crediticio y clasificación con costos asimétricos.

## Metodología

- **Random Forest**: `randomForest` (R), 300 árboles, balanceado con `sampsize` igual por clase y `strata` — mismo enfoque usado en `fraude-random-forest/`.
- **Gradient Boosting**: `xgboost` (R), profundidad máxima 4, `eta=0.05`, `scale_pos_weight` real (calculado del desbalance de entrenamiento, 2.27), número de árboles elegido por *early stopping* real (20 rondas sin mejora) sobre un recorte de validación (15% del entrenamiento) — nunca sobre el conjunto de prueba.
- **Codificación**: Random Forest usa las variables categóricas tal cual (maneja factores nativamente); XGBoost requiere codificación one-hot (`model.matrix`) — declarado explícitamente porque afecta cómo se lee la importancia de variables de cada modelo (RF ve la variable completa, XGBoost ve cada categoría por separado).
- **Split real**: 70% entrenamiento / 30% prueba, estratificado por clase, `set.seed(42)` — igual metodología que `fraude-random-forest/`, para mantener comparabilidad de enfoque entre videos del canal, aunque el dataset es distinto.
- **Métricas**: recall y precisión al umbral por defecto (0.5), curva ROC real y AUC-ROC (cálculo manual, trapezoidal, sobre todos los umbrales reales observados) — se usó ROC en vez de precision-recall porque el desbalance aquí es moderado (30% de mal riesgo), a diferencia del fraude (0.17%).
- **Costo real de negocio**: la documentación original del dataset (Prof. Hofmann) declara una matriz de costos explícita — dar crédito a un mal riesgo (falso negativo) cuesta 5 veces más que negar crédito a un buen riesgo (falso positivo). Se usa esa matriz real, no una inventada, para calcular el costo total de cada modelo.

## Notas de honestidad metodológica

- **Ningún modelo domina limpiamente**: XGBoost tiene mejor AUC-ROC (0.763 vs. 0.750) pero peor costo de negocio real al umbral por defecto (220 vs. 217) — se reportan ambas métricas explícitamente en vez de elegir la que favorezca una conclusión más limpia.
- Con solo 300 casos de prueba (90 de mal riesgo), la diferencia de 3 unidades de costo entre modelos (217 vs. 220) es pequeña en términos absolutos — no se presenta como una diferencia decisiva.
- La comparación de importancia de variables entre modelos es solo indicativa, no una prueba estadística formal: Random Forest mide importancia por reducción media de Gini, XGBoost por ganancia (`Gain`) — son escalas distintas, por lo que se comparan por *ranking* (cuáles variables aparecen arriba en cada uno), no por el valor numérico directo.
- El tiempo de entrenamiento (0.017s XGBoost vs. 0.365s Random Forest) es real pero sobre un dataset pequeño (700 filas de entrenamiento) — la diferencia relativa (~22x) es la que suele generalizar a datasets más grandes, pero la diferencia absoluta aquí es irrelevante en la práctica.
