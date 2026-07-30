# ¿Por qué un solo train/test split puede mentir? Validación cruzada con KNN

**Modelo:** K-Nearest Neighbors (`class::knn`, R), validación cruzada de 10 folds implementada a mano sobre una grilla de valores de *k* (número de vecinos).
**Datos:** 150 flores reales (Edgar Anderson, 1936 / R.A. Fisher, 1936) — el dataset `iris`, 4 medidas numéricas por flor, 3 especies.

## Resultado

- Con un valor de *k* fijo (k=5), repetir el mismo split entrenamiento/validación 30 veces con semillas distintas produjo una precisión real que varió entre **90.0% y 100.0%** (promedio 96.6%, desviación estándar 2.5 puntos porcentuales) — mismos datos, mismo modelo, solo cambia el azar del split.
- La validación cruzada real de 10 folds sobre una grilla de *k* (1 a 29, impares) eligió **k=3** como el mejor valor, con una precisión media de **96.7%**.
- Si solo se hubiera probado un split, el "mejor k" de ese split único varió entre **1 y 29** según la semilla; en el 40% de los 30 splits el ganador coincidió con el k=3 real de la validación cruzada, en el resto no.
- Evaluado una sola vez sobre un holdout final que nunca se tocó durante ningún split ni la validación cruzada: **90.0%** de precisión real con k=3.

## Datos de entrada

| Fuente | Qué mide | Acceso |
|---|---|---|
| `iris` — Edgar Anderson (1936), publicado por R.A. Fisher (1936) | 150 flores reales, 3 especies (*setosa*, *versicolor*, *virginica*), 4 medidas reales por flor (largo/ancho de sépalo y pétalo) | Incluido en R base (`datasets::iris`) |

Detalle completo en [REFERENCIAS.md](REFERENCIAS.md).

## Reproducir

```bash
LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 Rscript analisis_validacion_cruzada.R
```

## Contenido de esta carpeta

- `analisis_validacion_cruzada.R` — script completo: holdout final, variación entre 30 splits reales, validación cruzada de 10 folds hecha a mano sobre una grilla de *k*, comparación split-único vs. CV, evaluación final.
- `precision_por_split.csv`, `cv_por_k.csv`, `resumen_validacion_cruzada.csv` — resultados numéricos reales.
- `graficas/` — 3 gráficas: variación real de precisión entre 30 splits (k fijo), curva real de validación cruzada por *k*, y qué *k* se hubiera elegido con un solo split.

Ver [REFERENCIAS.md](REFERENCIAS.md) para citas completas y notas de honestidad metodológica.
