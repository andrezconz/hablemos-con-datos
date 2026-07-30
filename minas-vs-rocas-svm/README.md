# ¿Roca o mina? Clasificación con Support Vector Machines

**Modelo:** Support Vector Machine, kernel lineal y kernel radial/RBF (`e1071::svm`, R), con costo y gamma seleccionados por validación cruzada 10-fold.
**Datos:** 208 señales de sonar reales — 111 rebotadas en un cilindro metálico (mina) y 97 rebotadas en una roca, cada una descrita por la energía en 60 bandas de frecuencia.

## Resultado

- El kernel radial (RBF) alcanzó **82.7%** de precisión real en datos de prueba que nunca vio (holdout 25%), frente a **78.8%** del kernel lineal — una mejora real de ~4 puntos porcentuales por usar una frontera no lineal.
- El modelo radial usa **134 vectores de soporte** de 156 casos de entrenamiento, frente a 66 del lineal: la frontera no lineal es más compleja y se apoya en muchos más puntos cercanos al margen.
- El perfil de energía promedio por banda de frecuencia muestra una diferencia real y visible entre minas y rocas concentrada en las bandas 18-35 (frecuencias medias): las minas devuelven más energía en ese rango.
- Los hiperparámetros óptimos por validación cruzada fueron `cost=0.25` (lineal) y `cost=2, gamma=0.03125` (radial).

## Datos de entrada

| Fuente | Qué mide | Acceso |
|---|---|---|
| Connectionist Bench (Sonar, Mines vs. Rocks) — Gorman & Sejnowski, UCI Machine Learning Repository | 208 señales reales de sonar (60 variables de energía por banda de frecuencia + clase real: roca o mina) | Descarga directa: `https://archive.ics.uci.edu/ml/machine-learning-databases/undocumented/connectionist-bench/sonar/sonar.all-data` |

Detalle completo en [REFERENCIAS.md](REFERENCIAS.md).

## Reproducir

```bash
LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 Rscript analisis_svm.R
```

## Contenido de esta carpeta

- `sonar.csv` — dataset original (renombrado desde `sonar.all-data`), descargado directo de la fuente, sin encabezado (60 columnas de energía + clase).
- `analisis_svm.R` — carga de datos, ajuste de SVM lineal y radial con validación cruzada, evaluación en holdout y generación de gráficas.
- `comparacion_kernels.csv`, `matriz_confusion.csv` — resultados numéricos del modelo.
- `graficas/` — 3 gráficas: perfil de energía real por banda (roca vs. mina), frontera de decisión del SVM radial proyectada en 2 componentes principales, y comparación de precisión entre kernels.

Ver [REFERENCIAS.md](REFERENCIAS.md) para citas completas y notas de honestidad metodológica.
