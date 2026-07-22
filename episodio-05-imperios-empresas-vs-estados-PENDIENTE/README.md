# Episodio 5 (pendiente) — Imperios, fragmentación y empresas vs. estados

🔶 **Estado: análisis y gráficas listas, guion aún no escrito.** El material de imperios y fragmentación ya se usó como cierre del Episodio 4 (Escenas 9-10); la comparación de empresas vs. estados quedó fuera de ese guion a propósito, para desarrollarla en un episodio propio.

## Contenido ya construido

### Imperios y fragmentación (integrado al guion del Episodio 4)
- `analisis_imperios.R` — compilación histórica de 14 imperios + 4 casos de fragmentación del siglo XX.
- `imperios_compilacion_historica.csv`, `fragmentacion_casos_siglo_xx.csv`.
- `graficas/01_duracion_imperios.png`, `graficas/02_fragmentacion_casos.png`.

### Empresas vs. estados (sin guion todavía)
- `analisis_empresas_vs_estados.R` — ingresos reales de las 5 empresas más grandes del mundo (Fortune Global 500 2025 + SEC 10-K de Apple) insertados en el ranking mundial real de PIB (Banco Mundial, 211 países).
- `empresas_vs_paises_resumen.csv`, `ranking_combinado.json`, `gdp_total_real.json`.
- `graficas/01_empresas_en_ranking_pib.png`, `graficas/02_pct_paises_superados.png`.

## Hallazgos reales ya verificados

- **Walmart** ($648.1 mil millones en ingresos, Fortune Global 500 2025 #1) supera el PIB del **88% de los 211 países del mundo** (186 de 211) — se inserta en el puesto #26 del ranking combinado, entre Suecia e Israel.
- Incluso **Apple** (la más "chica" de las 5 medidas, $391 mil millones, según su 10-K FY2024 ante la SEC) supera al 81% de los países.
- Este hallazgo mide una sola dimensión —tamaño económico por ingresos/PIB— y no equivale a "capacidad de incidencia política" plena (sin impuestos, sin ejército, sin soberanía). El guion futuro debe mantener esta distinción explícita.

## Reproducir

```bash
LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 Rscript analisis_imperios.R
LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 Rscript analisis_empresas_vs_estados.R
```

## Pendiente para completar este episodio

1. Escribir el guion completo (estructura sugerida: hook con el hallazgo de Walmart → método → resultados → límites del hallazgo → cierre).
2. Generar variantes cortas (TikTok/YouTube) de las 2 gráficas de empresas vs. estados, siguiendo el mismo patrón visual de los episodios 1 y 3.
3. Decidir si se actualiza el PIB/ingresos con datos más recientes al momento de grabar (ambas fuentes son de 2025 y podrían tener una edición más nueva disponible).

Ver [REFERENCIAS.md](REFERENCIAS.md).
