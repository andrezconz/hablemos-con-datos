# Hablemos con Datos

Serie de divulgación de machine learning y estadística en español, donde cada episodio introduce una técnica (regresión, selección de variables, clustering, análisis de supervivencia...) usando **siempre datos reales, verificables y citados** — nunca ejemplos de juguete ni cifras inventadas.

## Principio no negociable del proyecto

> Solo se presenta como real lo que efectivamente lo es. Todo lo hipotético, proyectado, estimado o compilado con menor rigor evidencial se etiqueta explícitamente como tal, dentro del guion mismo — no solo en notas internas.

Esto se aplica de forma consistente en los cuatro episodios de este repositorio: cuando un resultado no es significativo, se muestra igual; cuando un supuesto estadístico no se cumple, se declara en pantalla; cuando una fuente es una compilación histórica en vez de un dataset académico único, se dice explícitamente y se explica la diferencia.

## Estructura del repositorio

Cada carpeta `episodio-NN-*` es autocontenida y reproducible, con la misma organización interna:

```
episodio-NN-tema/
├── README.md              ← resumen del episodio, hallazgos reales y cómo reproducir
├── REFERENCIAS.md          ← todas las fuentes de datos citadas, con enlaces y notas de licencia
├── guion/                  ← guion completo (video largo) y variantes cortas (TikTok/Reels)
├── analisis/               ← scripts R/Python que generan los resultados desde cero
├── datos/                  ← datasets reales usados y tablas de resultados (CSV/JSON)
└── graficas*/              ← gráficas generadas, en los formatos usados (video, TikTok vertical, YouTube horizontal)
```

## Episodios

| # | Título | Técnica | Estado |
|---|---|---|---|
| [01](episodio-01-desarrollo-paises/) | ¿Cómo medirías el desarrollo de un país? | Regresión Lasso, Random Forest | ✅ Completo |
| [03](episodio-03-tipos-de-pais/) | ¿Existen tipos de países? | K-Means, PCA | ✅ Completo |
| [04](episodio-04-supervivencia-poder/) | ¿Cuánto dura un gobierno en el poder? | Análisis de supervivencia (Kaplan-Meier, Cox) | ✅ Completo |
| [05](episodio-05-imperios-empresas-vs-estados-PENDIENTE/) | Empresas vs. estados: robustez económica | Comparación de rankings reales | 🔶 Análisis listo, guion pendiente |

*(No hay episodio 02 publicado como pieza propia — el contenido de selección de variables se cubrió dentro del episodio 01.)*

## Cómo reproducir cualquier episodio

Todos los scripts en `analisis/` son R (algunos con un prototipo previo en Python), y todos declaran explícitamente sus fuentes en la cabecera del archivo. Requisitos generales:

```r
install.packages(c("tidyverse", "glmnet", "randomForest", "corrplot", "scales",
                    "ggrepel", "cluster", "haven", "survival", "broom", "countrycode"))
```

Corre cada script **desde la carpeta del episodio correspondiente** (los scripts usan rutas relativas a `datos/` y `graficas/`), y con encoding UTF-8 explícito para evitar problemas de acentos en macOS:

```bash
cd episodio-04-supervivencia-poder
LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 Rscript analisis/analisis_supervivencia.R
```

## Licencia

- **Código** (scripts `.R`/`.py`, guiones, este repositorio en general): MIT — ver [LICENSE](LICENSE).
- **Datos**: cada `REFERENCIAS.md` de episodio documenta la licencia/términos de uso de la fuente original. Los datasets redistribuidos aquí (Banco Mundial, PNUD/OWID, Archigos) son de acceso público y reutilización permitida citando la fuente; ver el detalle exacto en cada episodio antes de redistribuir a terceros.
