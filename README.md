# Hablemos con Datos

Repositorio de referencia de análisis de machine learning y estadística aplicados a datos públicos reales — pensado para que cualquiera pueda revisar **qué modelo se usó, de dónde salieron los datos, y cómo reproducir el resultado exacto**, sin tener que confiar en la palabra de nadie.

## Principio del proyecto

Todo resultado presentado como real es reproducible desde este repositorio con datos públicos citados. Nada se presenta como hallazgo firme si no lo es: cuando un resultado no es estadísticamente significativo, se reporta igual; cuando un supuesto de un modelo no se cumple, se declara explícitamente; cuando una fuente es una compilación propia en vez de un dataset con una única fuente primaria, se dice y se explica la diferencia de rigor.

## Qué hay en este repositorio

| Carpeta | Modelo / técnica | Datos | Estado |
|---|---|---|---|
| [`desarrollo-humano-lasso-randomforest/`](desarrollo-humano-lasso-randomforest/) | Regresión Lasso (`glmnet`), Random Forest | 193 países, 22 indicadores del Banco Mundial + HDI del PNUD | Completo |
| [`tipos-de-pais-kmeans/`](tipos-de-pais-kmeans/) | K-Means (validado con silueta), PCA | Los mismos 193 países, 21 variables | Completo |
| [`supervivencia-gobiernos-cox/`](supervivencia-gobiernos-cox/) | Kaplan-Meier, regresión de Cox | Archigos v4.1 — 3.402 episodios de liderazgo, 188 países, 1875–2015 | Completo |
| [`imperios-y-empresas-vs-estados/`](imperios-y-empresas-vs-estados/) | Comparación de rankings reales (PIB vs. ingresos corporativos) | Banco Mundial (PIB) + Fortune Global 500 / SEC 10-K | Análisis y datos completos; redacción narrativa en curso |
| [`titanic-arbol-decision/`](titanic-arbol-decision/) | Árbol de decisión (`rpart`) | 1.309 pasajeros reales del Titanic (`titanic3`, Vanderbilt Biostat) | Completo |
| [`fraude-random-forest/`](fraude-random-forest/) | Random Forest (`randomForest`), balanceo de clases, ajuste de umbral | 284.807 transacciones reales con tarjeta de crédito (Worldline / ULB Machine Learning Group) | Completo |
| [`digitos-red-neuronal/`](digitos-red-neuronal/) | Red neuronal (`nnet`) | 70.000 dígitos reales escritos a mano (MNIST, NIST / Yann LeCun) | Completo |
| [`trafico-aereo-series-tiempo/`](trafico-aereo-series-tiempo/) | Series de tiempo, ARIMA estacional (`forecast`, R y `statsmodels`, Python) | 2.766 días reales de tráfico aéreo, 2019-2026 (TSA) | Completo |
| [`minas-vs-rocas-svm/`](minas-vs-rocas-svm/) | Support Vector Machine, kernel lineal y radial/RBF (`e1071`) | 208 señales reales de sonar, 60 bandas de frecuencia (UCI, Gorman & Sejnowski) | Completo |
| [`validacion-cruzada-knn/`](validacion-cruzada-knn/) | K-Nearest Neighbors (`class`), validación cruzada de 10 folds hecha a mano | 150 flores reales (`iris`, Anderson 1936 / Fisher 1936) | Completo |
| [`rostros-nuevos-vae/`](rostros-nuevos-vae/) | Autoencoder Variacional (VAE), Keras/TensorFlow (Python) | 400 fotos reales de 40 personas (Olivetti Faces, AT&T Laboratories Cambridge) | Completo |
| [`credito-gradient-boosting/`](credito-gradient-boosting/) | Random Forest vs. Gradient Boosting (`xgboost`) | 1.000 solicitudes reales de crédito (German Credit Data, Prof. Hofmann, UCI/OpenML) | Completo |
| [`regularizacion-ridge-lasso/`](regularizacion-ridge-lasso/) | Ridge y Lasso (`glmnet`), estabilidad de coeficientes por bootstrap | 395 estudiantes reales (Student Performance, Cortez & Silva 2008, UCI) | Completo |

Cada carpeta es autocontenida: trae el script que genera el resultado desde cero, los datos de entrada y salida en CSV/JSON, las gráficas generadas, y un `REFERENCIAS.md` con la fuente exacta de cada dato (enlace, licencia, fecha de descarga).

## Cómo reproducir cualquier análisis

Los scripts son R (algunos con un prototipo o réplica en Python). Instala las dependencias de R una vez:

```r
install.packages(c("tidyverse", "glmnet", "randomForest", "rpart", "rpart.plot", "nnet",
                    "forecast", "corrplot", "scales", "ggrepel", "cluster", "haven",
                    "survival", "broom", "countrycode", "e1071", "xgboost"))
```

Para las carpetas que incluyen un notebook de Jupyter como réplica en Python:

```bash
pip install pandas numpy matplotlib statsmodels jupyter nbclient
```

`rostros-nuevos-vae/` es la única carpeta Python-primero del repositorio (no tiene script en R): requiere `pip install tensorflow scikit-learn matplotlib numpy`. El motivo se explica en su propio README.

Corre cada script **desde la carpeta correspondiente** (usan rutas relativas a los datos y gráficas de esa misma carpeta), con encoding UTF-8 explícito para evitar que macOS rompa los acentos en las gráficas:

```bash
cd tipos-de-pais-kmeans
LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 Rscript analisis_kmeans.R
```

Cada carpeta trae su propio README con el orden exacto en que correr los scripts cuando hay más de uno.

## Criterios para nuevo contenido

Antes de agregar un nuevo análisis a este repositorio, ver [CRITERIOS_DE_CONTENIDO.md](CRITERIOS_DE_CONTENIDO.md).

## Licencia

- **Código** (scripts `.R`/`.py`, estructura del repositorio): MIT — ver [LICENSE](LICENSE).
- **Datos**: cada `REFERENCIAS.md` documenta la licencia/términos de uso de la fuente original. Los datasets redistribuidos aquí (Banco Mundial, PNUD/OWID, Archigos) son de acceso público con reutilización permitida citando la fuente — ver el detalle exacto en cada carpeta antes de redistribuir a terceros.
