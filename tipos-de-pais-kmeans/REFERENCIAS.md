# Referencias — ¿Existen tipos de países?

## Datos primarios

Mismo dataset base del análisis de desarrollo humano (`desarrollo_paises_real.csv`): Banco Mundial (WDI + Worldwide Governance Indicators) y PNUD/HDI vía Our World in Data. Ver `../desarrollo-humano-lasso-randomforest/REFERENCIAS.md` para el detalle completo de indicadores y licencias.

## Metodología

- Clustering: `stats::kmeans` (R), `nstart=25-50`, probado para k=2 a k=8.
- Selección de k: coeficiente de silueta promedio (`cluster::silhouette`) — el k reportado como "óptimo" es el que maximiza la silueta, no un número elegido a priori.
- Visualización: Análisis de Componentes Principales (`stats::prcomp`) sobre las mismas 21 variables estandarizadas usadas para el clustering.
- El HDI se excluyó deliberadamente de las variables de entrada al K-Means, para evitar circularidad con el análisis de desarrollo humano — se usa únicamente como variable de validación posterior.

## Notas de honestidad metodológica

- k=2 es el óptimo estadístico real (silueta 0.272); k=4 es una alternativa menos óptima (silueta 0.192) elegida por su valor interpretativo, declarado explícitamente en las gráficas.
- Los países de ejemplo por grupo son los más cercanos al centroide real de cada grupo (distancia euclidiana), no una selección manual conveniente.
