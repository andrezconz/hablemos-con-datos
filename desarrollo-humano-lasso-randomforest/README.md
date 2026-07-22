# ¿Qué explica el desarrollo humano de un país?

**Modelo:** regresión Lasso (selección de variables) + Random Forest.
**Datos:** 193 países reales, 22 indicadores reales (Banco Mundial + PNUD/HDI), año más reciente disponible por indicador.

## Resultado

- El PIB per cápita, solo, explica el **44.5%** de la variación real en el Índice de Desarrollo Humano (HDI) — r² en escala cruda. En escala logarítmica sube a 90%, pero ese salto es en parte circular: el HDI oficial ya usa log(ingreso) en su propia fórmula. Se documenta el matiz, no se oculta.
- Un Random Forest con las 22 variables reales predice el HDI con **R²=0.957** en datos de prueba (0.924 en validación cruzada de 5 pliegues) — muy por encima del PIB solo.
- Lasso selecciona 16 de 22 variables como relevantes; el PIB per cápita no es la más importante — internet y esperanza de vida lo superan.

## Datos de entrada

| Fuente | Indicadores | Acceso |
|---|---|---|
| Banco Mundial — World Development Indicators | PIB per cápita, esperanza de vida, educación, desigualdad, internet, CO2, empleo, salud, manufactura, fertilidad, mortalidad | API pública, sin auth: `api.worldbank.org/v2/country/all/indicator/{código}` |
| Banco Mundial — Worldwide Governance Indicators | Control de corrupción, Estado de derecho, efectividad de gobierno, calidad regulatoria, estabilidad política, voz y participación | Misma API |
| PNUD — Índice de Desarrollo Humano | HDI | Vía Our World in Data: `ourworldindata.org/grapher/human-development-index.csv` |

Detalle completo de indicadores, códigos y licencias en [REFERENCIAS.md](REFERENCIAS.md).

## Reproducir

```bash
python3 fetch_wdi.py          # descarga los indicadores del Banco Mundial
python3 build_dataset.py      # fusiona con el HDI real
python3 analisis.py           # prototipo en Python (Lasso + Random Forest)
LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 Rscript analisis.R           # versión final, genera las 6 gráficas
LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 Rscript graficas_tiktok.R    # versión vertical 1080×1920
```

*(El `LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8` evita que macOS rompa los acentos en las gráficas — verificado durante la producción, no es opcional.)*

## Contenido de esta carpeta

- `fetch_wdi.py`, `build_dataset.py` — pipeline de descarga y construcción del dataset.
- `desarrollo_paises_real.csv` — dataset final (193 países × 22 variables + HDI).
- `analisis.py` / `analisis.R` — Lasso + Random Forest (prototipo y versión final).
- `graficas/` — 6 gráficas del análisis completo.
- `graficas_tiktok/` — 4 gráficas en formato vertical.
- `guion/` — guion narrativo con el que se presentó este análisis (material complementario, no necesario para reproducir el resultado).

Ver [REFERENCIAS.md](REFERENCIAS.md) para citas completas y notas de honestidad metodológica.
