# Referencias — ¿Qué explica el desarrollo humano de un país?

## Datos primarios

- **Banco Mundial — World Development Indicators (WDI)**. Indicadores usados: PIB per cápita (`NY.GDP.PCAP.CD`), crecimiento del PIB per cápita, esperanza de vida, matrícula secundaria/terciaria, alfabetización adulta, índice de Gini, usuarios de internet, emisiones de CO2 (`EN.GHG.CO2.PC.CE.AR5`), desempleo, población urbana, gasto en salud/educación, manufactura (% PIB), fertilidad, mortalidad infantil, población.
  API pública: `https://api.worldbank.org/v2/country/all/indicator/{código}?format=json`. Sin autenticación requerida. Licencia: CC BY-4.0 (Banco Mundial).
- **Banco Mundial — Worldwide Governance Indicators (WGI)**. Control de corrupción, Estado de derecho, efectividad de gobierno, calidad regulatoria, estabilidad política, voz y participación. Códigos `GOV_WGI_*_EST`. Misma API, misma licencia.
- **PNUD — Índice de Desarrollo Humano (HDI)**, vía Our World in Data: `https://ourworldindata.org/grapher/human-development-index.csv`. Licencia de OWID: CC BY 4.0 (datos subyacentes del PNUD, de acceso público).

## Metodología

- Selección de variables: `glmnet::cv.glmnet` (Lasso, validación cruzada 5 pliegues), R.
- Modelo predictivo: `randomForest` (R) y `sklearn.ensemble.RandomForestRegressor` (prototipo Python), 500 árboles.
- Imputación de valores faltantes: mediana por variable (declarado explícitamente, no oculto).

## Notas de honestidad metodológica

- El HDI combina ingreso (log de GNI per cápita), esperanza de vida y escolaridad — cualquier variable explicativa que toque estas dimensiones tiene un grado de circularidad, declarada explícitamente en el resultado.
- Los resultados de importancia de variables en Random Forest difieren levemente entre la corrida en Python (prototipo) y R (versión final) por diferencias de hiperparámetros (profundidad máxima, tamaño mínimo de nodo) entre ambas implementaciones — el orden relativo de las variables principales es consistente en ambas.
