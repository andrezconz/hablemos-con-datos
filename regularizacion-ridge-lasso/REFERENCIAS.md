# Referencias — ¿Por qué un ajuste sin regularizar puede mentir? Ridge y Lasso

## Datos primarios

- **Student Performance Data Set** — Paulo Cortez y Alice Silva, Universidade do Minho, Portugal (2008). Datos reales recolectados de dos escuelas secundarias portuguesas mediante reportes escolares y cuestionarios reales a estudiantes, cubriendo desempeño en Matemáticas (`student-mat.csv`, usado aquí: 395 estudiantes reales) y Portugués (`student-por.csv`, 649 estudiantes, no usado en este análisis).
  Descarga directa: `https://archive.ics.uci.edu/ml/machine-learning-databases/00320/student.zip`. Publicación original: Cortez, P., & Silva, A. (2008). "Using Data Mining to Predict Secondary School Student Performance." Dataset académico de acceso público, ampliamente usado en la literatura de machine learning educativo.
- **Variable objetivo**: `G3`, la nota final real del curso (escala 0-20, sistema portugués). El 9.6% de los estudiantes reales (38 de 395) tiene G3=0 — corresponde a estudiantes que no se presentaron al examen final, una característica real y documentada del dataset, no un error de captura.

## Metodología

- **Variables predictoras**: las 30 variables socioeconómicas y de hábitos del dataset (escuela, sexo, edad, dirección, tamaño de familia, educación de los padres, tiempo de estudio, fallas previas, apoyo educativo, actividades, consumo de alcohol, salud, ausencias, etc.). Se excluyeron deliberadamente `G1` y `G2` (notas parciales del mismo curso) — predecir la nota final a partir de notas parciales del mismo estudiante es un problema casi trivial (alta correlación directa); excluirlas deja un problema real y más interesante de predicción socioeducativa.
- **Codificación**: `model.matrix()` (dummy encoding de las variables categóricas), sin estandarizar explícitamente (glmnet estandariza internamente por defecto).
- **Split real**: 75% entrenamiento (296 estudiantes) / 25% prueba (99 estudiantes), `set.seed(42)`.
- **Selección de lambda**: `cv.glmnet` con validación cruzada real de 10 folds, sobre el conjunto de entrenamiento — mismo mecanismo de validación cruzada usado en `validacion-cruzada-knn/`.
- **Bootstrap de estabilidad**: 200 remuestreos reales (con reemplazo) del conjunto de entrenamiento; en cada uno se reentrena OLS, Ridge (con el lambda ya elegido por CV, fijo) y Lasso (idem), registrando el coeficiente real de la variable `Medu` (educación de la madre) cada vez. Mantener el lambda fijo en el bootstrap aísla el efecto de "tipo de modelo" del efecto de "lambda distinto".

## Notas de honestidad metodológica

- **La regularización no ganó en RMSE de holdout**: OLS (4.60) tuvo menor error real que Ridge (4.69) y Lasso (4.73) en el conjunto de prueba. Este es el resultado real de esta corrida — no se descartó ni se ajustó el análisis para que la regularización "ganara"; la razón variables/observaciones (39/296 ≈ 0.13) genera inestabilidad real en los coeficientes de OLS, pero no es tan extrema como para que OLS pierda en predicción pura sobre este holdout específico.
- El verdadero beneficio real observado de la regularización aquí es la **estabilidad de los coeficientes** (confirmada con bootstrap), no la precisión predictiva puntual — una distinción metodológica real que se declara explícitamente en vez de presentar la regularización como una mejora automática en todos los frentes.
- El coeficiente de Lasso para `Medu` fue exactamente cero en 56% de los remuestreos del bootstrap — un recordatorio de que la selección de variables de Lasso es sensible a la muestra específica, no una decisión "final" e inmutable sobre qué variables importan.
- El 9.6% de estudiantes con G3=0 (no presentados) se mantuvo en el análisis sin filtrar ni imputar — es un valor real, aunque introduce una asimetría real en la distribución de la variable objetivo que ningún modelo lineal captura perfectamente.
- La codificación dummy de 13 variables categóricas expande el problema a 39 columnas — un dataset de solo 395 estudiantes totales para 39 variables es precisamente el escenario de "pocos datos, muchas variables" donde la regularización suele ser más relevante en la práctica, aunque en esta corrida específica el beneficio se vio en estabilidad, no en RMSE.
