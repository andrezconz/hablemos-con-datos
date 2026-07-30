# Referencias — ¿Roca o mina? Clasificación con Support Vector Machines

## Datos primarios

- **Connectionist Bench (Sonar, Mines vs. Rocks)** — contribuido por Terry Sejnowski (Salk Institute / UC San Diego) en colaboración con R. Paul Gorman (Allied-Signal Aerospace Technology Center), mantenido en el UCI Machine Learning Repository. 208 patrones reales de sonar: 111 obtenidos al rebotar una señal de sonar (chirp modulado en frecuencia) contra un cilindro metálico en distintos ángulos, y 97 contra rocas en condiciones similares. Cada patrón trae 60 variables (energía integrada en una banda de frecuencia, 0.0-1.0) y la etiqueta real (R = roca, M = mina).
  Descarga directa: `https://archive.ics.uci.edu/ml/machine-learning-databases/undocumented/connectionist-bench/sonar/sonar.all-data`. Descripción original: `https://archive.ics.uci.edu/ml/machine-learning-databases/undocumented/connectionist-bench/sonar/sonar.names`. Dataset académico de acceso público (Gorman, R.P., and Sejnowski, T.J., "Analysis of Hidden Units in a Layered Network Trained to Classify Sonar Targets", Neural Networks, 1988), ampliamente usado en la literatura de machine learning como caso de estudio de clasificación binaria en alta dimensión con pocas observaciones.

## Metodología

- Support Vector Machine: `e1071::svm` (R), dos kernels comparados: lineal y radial (RBF).
- Variables predictoras: las 60 bandas de energía originales, escaladas internamente por `svm` (`scale=TRUE`).
- Selección de hiperparámetros: `e1071::tune.svm` con validación cruzada de 10 folds sobre el conjunto de entrenamiento. Grilla explorada: `cost` en potencias de 2 de 2^-3 a 2^5 (ambos kernels); `gamma` en potencias de 2 de 2^-7 a 2^1 (solo radial).
- Evaluación: split 75% entrenamiento / 25% prueba (`set.seed(42)`), precisión medida solo sobre el 25% que el modelo no vio durante el entrenamiento ni la validación cruzada.
- Gráfica de frontera de decisión: por ser 60 variables, la frontera no se puede dibujar directamente. Se proyectan los datos a sus 2 primeras componentes principales (PCA, 20%+19% de varianza explicada) y se reentrena un SVM radial *solo* sobre esas 2 componentes, exclusivamente para fines de visualización. La precisión reportada (82.7%) corresponde siempre al modelo real de 60 variables, no al modelo 2D de la gráfica.

## Notas de honestidad metodológica

- Con 208 casos totales y un split 75/25, el conjunto de prueba tiene apenas 52 observaciones — la precisión reportada (78.8% lineal, 82.7% radial) es una estimación real de esta corrida con `seed=42`, no una cifra universal; con otra semilla varía varios puntos porcentuales.
- El modelo de la gráfica de frontera de decisión (proyección PCA en 2D) es una simplificación visual: al usar solo 2 de las 60 variables originales (39% de la varianza total), su frontera no es la frontera real del modelo de 60 dimensiones — se declara explícitamente en la propia gráfica y en este documento.
- El dataset es pequeño (208 casos) y con solo 90 grados de variación angular para las minas frente a 180 grados para las rocas (ver `sonar.names`), lo cual el estudio original ya señala como una asimetría en el muestreo del espacio de ángulos — no se presenta como una limitación oculta.
- El kernel radial usa más del doble de vectores de soporte que el lineal (134 vs. 66 de 156 casos de entrenamiento): es un modelo más flexible y con más riesgo de sobreajuste a este split específico, lo cual se reporta junto con la ganancia de precisión, no en lugar de ella.
