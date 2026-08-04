# ¿Por qué un ajuste sin regularizar puede mentir? Ridge y Lasso

**Modelo:** Regresión lineal sin regularizar (OLS) vs. Ridge (`alpha=0`) vs. Lasso (`alpha=1`), `glmnet` (R), lambda elegido por validación cruzada real de 10 folds.
**Datos:** 395 estudiantes reales de matemáticas (Cortez & Silva, 2008, Portugal), 30 variables socioeconómicas y de hábitos — **sin usar las notas parciales (G1/G2)**, para que el problema sea real y no trivial.

## Resultado

- Con el mismo entrenamiento, remuestreado 200 veces (bootstrap), el coeficiente real de `Medu` (educación de la madre) en un modelo OLS sin regularizar varió con una desviación estándar de **0.37** — Ridge lo estabilizó a **0.08** (4.5 veces más estable) y Lasso a **0.12** (con 56% de las veces llevándolo exactamente a cero).
- Lasso, con el lambda elegido por CV, llevó **33 de 39** variables (tras codificación dummy) exactamente a cero — solo **6** sobreviven: menos materias reprobadas antes, querer estudiar educación superior, la madre trabajando en salud o servicios, la educación de la madre, y la edad.
- **Matiz honesto y central:** en el conjunto de prueba (holdout real, nunca visto), el modelo OLS sin regularizar obtuvo el **menor** error real (RMSE 4.60), seguido de Ridge (4.69) y Lasso (4.73) — la regularización no ganó en este holdout específico. Su ventaja real aquí es la estabilidad de los coeficientes, no necesariamente la precisión predictiva puntual.
- La razón variables/observaciones de entrenamiento es 0.13 (39 variables para 296 estudiantes) — suficientemente alta para generar inestabilidad real en OLS, pero no tan extrema como para que OLS colapse en predicción.

## Datos de entrada

| Fuente | Qué mide | Acceso |
|---|---|---|
| Student Performance — Cortez & Silva (2008), Univ. Minho, Portugal | 395 estudiantes reales de matemáticas, 30 variables socioeconómicas/académicas + nota final real (G3, 0-20) | `https://archive.ics.uci.edu/ml/machine-learning-databases/00320/student.zip` (`student-mat.csv`) |

Detalle completo en [REFERENCIAS.md](REFERENCIAS.md).

## Reproducir

```bash
LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 Rscript analisis_regularizacion.R
```

## Contenido de esta carpeta

- `student-mat.csv` — dataset original, descargado directo de UCI.
- `analisis_regularizacion.R` — carga de datos, bootstrap de estabilidad, CV real para elegir lambda, caminos de coeficientes, evaluación en holdout, gráficas.
- `estabilidad_coeficientes.csv`, `resumen_regularizacion.csv`, `lasso_coeficientes_finales.csv` — resultados numéricos reales.
- `graficas/01_estabilidad_coeficientes.png` — gráfica principal: cuánto varía el coeficiente de una variable real en 200 remuestreos, OLS vs. Ridge vs. Lasso.
- `graficas/02_caminos_coeficientes.png` — cómo se encogen los coeficientes reales según la fuerza de regularización.
- `graficas/03_rmse_holdout.png` — error real de predicción en datos nunca vistos.
- `graficas/04_lasso_variables_finales.png` — qué variables sobreviven la selección de Lasso.

Ver [REFERENCIAS.md](REFERENCIAS.md) para citas completas y notas de honestidad metodológica.
