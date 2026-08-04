# ¿Riesgo de crédito? Random Forest vs. Gradient Boosting (XGBoost)

**Modelo:** Random Forest balanceado (`randomForest`) vs. Gradient Boosting (`xgboost`) con `scale_pos_weight` real y early stopping — misma tarea, mismos datos, mismo split.
**Datos:** 1.000 solicitudes reales de crédito (German Credit Data, Prof. Hans Hofmann, Universität Hamburg, 1994), 20 variables reales, clasificación real: buen riesgo / mal riesgo.

## Resultado

- Al umbral por defecto (0.5): Random Forest obtuvo **62.2%** de recall y **54.4%** de precisión; XGBoost obtuvo **64.4%** de recall pero solo **49.2%** de precisión — ningún modelo domina limpiamente al otro.
- XGBoost tuvo un AUC-ROC real ligeramente mejor (**0.763** vs. **0.750** de Random Forest) — mejor capacidad general de ordenar casos por riesgo.
- Usando la matriz de costos real declarada en la documentación original del dataset (dar crédito a mal riesgo cuesta **5 veces** más que negar crédito a buen riesgo), el costo total real fue **217** para Random Forest vs. **220** para XGBoost — Random Forest resultó ligeramente más barato en este split específico, a pesar de tener menor AUC.
- XGBoost entrenó **~22 veces más rápido** que Random Forest en esta corrida (0.017s vs. 0.365s) — con solo 1.000 filas la diferencia absoluta es mínima, pero la proporción anticipa lo que pasa con datasets más grandes.
- Ambos modelos coinciden en sus 4 variables más importantes reales: estado de la cuenta corriente, monto del crédito, edad y duración del crédito.

## Datos de entrada

| Fuente | Qué mide | Acceso |
|---|---|---|
| German Credit Data (Statlog) — Prof. Hans Hofmann, Universität Hamburg | 1.000 solicitudes reales de crédito, 20 variables (7 numéricas, 13 categóricas), riesgo real (bueno/malo) | `credit-g` vía OpenML: `https://www.openml.org/data/v1/download/31/credit-g.arff` |

Detalle completo en [REFERENCIAS.md](REFERENCIAS.md).

## Reproducir

```bash
LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 Rscript analisis_gradient_boosting.R
```

## Contenido de esta carpeta

- `credit-g.arff` — dataset original, descargado directo de OpenML.
- `analisis_gradient_boosting.R` — carga y parseo del ARFF, split real, entrenamiento de ambos modelos, evaluación y gráficas.
- `comparacion_rf_vs_xgboost.csv`, `curvas_roc.csv`, `importancia_random_forest.csv`, `importancia_xgboost.csv` — resultados numéricos reales.
- `graficas/01_curvas_roc.png` — gráfica principal: curvas ROC reales de ambos modelos.
- `graficas/02_costo_negocio.png` — costo real de negocio usando la matriz de costos original del dataset.
- `graficas/03_comparacion_umbral_defecto.png` — recall y precisión al umbral por defecto.
- `graficas/04a_importancia_random_forest.png`, `graficas/04b_importancia_xgboost.png` — importancia real de variables en cada modelo.

Ver [REFERENCIAS.md](REFERENCIAS.md) para citas completas y notas de honestidad metodológica.
