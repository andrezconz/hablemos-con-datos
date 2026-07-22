# Referencias — Imperios, fragmentación y empresas vs. estados

## Imperios y fragmentación

⚠️ **A diferencia de los demás análisis de este repositorio, esto NO es un dataset académico con fuente primaria única.** Son fechas de inicio/fin de consenso historiográfico mayoritario, compiladas a mano — el inicio/fin de un imperio es una decisión de interpretación histórica, no un hecho administrativo. Varios historiadores proponen fechas alternativas para varios de estos imperios (por ejemplo, el fin del Imperio español a veces se fecha en 1975-76 con la retirada del Sahara Occidental, no en 1898 como se usa aquí).

La fragmentación se limitó deliberadamente a 4 casos del siglo XX (Austria-Hungría 1918, Imperio ruso 1917, Unión Soviética 1991, Yugoslavia 1992) donde el conteo de estados sucesores es exacto y no está en disputa. Se excluyeron a propósito los colapsos graduales de siglos (Roma, Otomano), donde forzar un número único de "estados sucesores" habría sido una simplificación engañosa.

## Empresas vs. estados

- **PIB real por país**: Banco Mundial, indicador `NY.GDP.MKTP.CD` (PIB total, US$ corrientes), 2025. Mismo indicador y fuente que el análisis de desarrollo humano (`desarrollo-humano-lasso-randomforest/`). API pública: `https://api.worldbank.org/v2/country/all/indicator/NY.GDP.MKTP.CD`.
- **Ingresos corporativos reales**:
  - Walmart ($648.125 mil millones), Amazon ($574.785 mil millones), State Grid China (~$546 mil millones), Saudi Aramco ($494.890 mil millones) — Fortune Global 500 2025 (ranking oficial, publicado 29 de julio de 2025). Cifras exactas cruzadas contra cobertura de prensa especializada (rank order confirmado contra el comunicado oficial de Fortune).
  - Apple ($391.035 mil millones) — reporte 10-K FY2024 (año fiscal cerrado 28 de septiembre de 2024), presentado ante la SEC (Securities and Exchange Commission) de Estados Unidos. Fuente primaria: `https://www.sec.gov/Archives/edgar/data/320193/000032019324000123/aapl-20240928.htm`.

## Notas de honestidad metodológica

- La comparación empresas vs. estados es 100% real y verificable en ambos lados, pero mide una sola dimensión (tamaño económico por ingresos/PIB) — no equivale a "capacidad de incidencia política" en sentido pleno (tributación, fuerza militar, soberanía). Cualquier extensión futura de este análisis debe mantener esta distinción explícita, no generalizarla.
- El ranking de State Grid usa un valor aproximado (~$546 mil millones) por discrepancias menores entre fuentes secundarias sobre el valor exacto en dólares (rango observado: $545.9–548.4 mil millones según la fuente) — el rank order (#3 en Fortune Global 500 2025) sí está confirmado contra el comunicado oficial.
