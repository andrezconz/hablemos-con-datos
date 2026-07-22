# Imperios, fragmentación y empresas vs. estados

🔶 **Estado: análisis y gráficas completas; redacción narrativa en curso.**

## Contenido

### Duración de imperios y fragmentación
- `analisis_imperios.R` — compilación histórica de 14 imperios + 4 casos de fragmentación del siglo XX.
- `imperios_compilacion_historica.csv`, `fragmentacion_casos_siglo_xx.csv`.
- `graficas/01_duracion_imperios.png`, `graficas/02_fragmentacion_casos.png`.

### Empresas vs. estados
- `analisis_empresas_vs_estados.R` — ingresos reales de las 5 empresas más grandes del mundo (Fortune Global 500 2025 + SEC 10-K de Apple) insertados en el ranking mundial real de PIB (Banco Mundial, 211 países).
- `empresas_vs_paises_resumen.csv`, `ranking_combinado.json`, `gdp_total_real.json`.
- `graficas/01_empresas_en_ranking_pib.png`, `graficas/02_pct_paises_superados.png`.

## Resultado

- **Walmart** ($648.1 mil millones en ingresos, Fortune Global 500 2025 #1) supera el PIB del **88% de los 211 países del mundo** (186 de 211) — se inserta en el puesto #26 del ranking combinado, entre Suecia e Israel.
- Incluso **Apple** (la más "chica" de las 5 medidas, $391 mil millones, según su 10-K FY2024 ante la SEC) supera al 81% de los países.
- Este hallazgo mide una sola dimensión —tamaño económico por ingresos/PIB— y no equivale a "capacidad de incidencia política" plena (sin impuestos, sin ejército, sin soberanía) — distinción que se mantiene explícita en la interpretación.

## Datos de entrada

| Fuente | Qué mide | Acceso |
|---|---|---|
| Banco Mundial — PIB total (`NY.GDP.MKTP.CD`) | PIB de 211 países, 2025 | API pública, misma que en `desarrollo-humano-lasso-randomforest/` |
| Fortune Global 500 2025 | Ingresos anuales reales de Walmart, Amazon, State Grid, Saudi Aramco | Ranking oficial, publicado 29 jul. 2025 |
| SEC 10-K FY2024 de Apple | Ingresos anuales reales de Apple | Reporte oficial ante el regulador bursátil de EE.UU. |

Detalle completo en [REFERENCIAS.md](REFERENCIAS.md).

## Reproducir

```bash
LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 Rscript analisis_imperios.R
LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 Rscript analisis_empresas_vs_estados.R
```

## Pendiente

1. Redacción narrativa completa de la comparación empresas vs. estados.
2. Gráficas en formato vertical/horizontal para redes, siguiendo el mismo patrón visual del resto del repositorio.
3. Actualizar PIB/ingresos si aparece una edición más reciente de las fuentes al momento de publicar.
