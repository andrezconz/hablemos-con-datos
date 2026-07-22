# Episodio 1 — ¿Cómo medirías el desarrollo de un país?

**Técnica:** regresión Lasso (selección de variables) y Random Forest.
**Dataset:** 193 países reales, 22 variables reales (Banco Mundial + PNUD/OWID).

## Hallazgos reales

- El PIB per cápita, solo, explica el **44.5%** de la variación en el Índice de Desarrollo Humano (HDI) real (r² en escala cruda). En escala logarítmica sube a **90%** — pero esto es en parte circular, porque el propio HDI usa log(ingreso) en su fórmula oficial. Se explica el matiz en el guion, no se oculta.
- Un modelo Random Forest con 22 variables reales predice el HDI con **R²=0.957** en datos de prueba (0.924 en validación cruzada de 5 pliegues).
- Lasso selecciona 16 de 22 variables como relevantes; el PIB per cápita no es la más importante — internet y esperanza de vida lo superan.
- Advertencia metodológica incluida en el guion mismo: parte del poder explicativo es circular, porque ingreso y esperanza de vida son ingredientes de la fórmula del HDI.

## Reproducir

Todos los comandos se corren desde esta misma carpeta (`episodio-01-desarrollo-paises/`):

```bash
python3 fetch_wdi.py          # descarga indicadores reales del Banco Mundial (API pública)
python3 build_dataset.py      # fusiona con HDI real (PNUD vía Our World in Data)
python3 analisis.py           # prototipo: Lasso + Random Forest en Python
LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 Rscript analisis.R           # versión final: gráficas para el video largo
LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 Rscript graficas_tiktok.R    # versión vertical 9:16 para TikTok
```

*(El `LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8` evita que macOS rompa los acentos en las gráficas — es un requisito real, no opcional, verificado durante la producción.)*

## Contenido

- `guion/guion_episodio_1.md` — guion completo del video largo (~9-11 min).
- `guion/guion_tiktok_episodio_1.md` — recorte narrado fluido para TikTok (~50 seg).
- `fetch_wdi.py`, `build_dataset.py`, `analisis.py`, `analisis.R`, `graficas_tiktok.R` — pipeline completo, desde la descarga de datos hasta las gráficas finales.
- `desarrollo_paises_real.csv` — dataset final fusionado (193 países × 22 variables + HDI).
- `graficas/` — 6 gráficas para el video (formato horizontal/documento).
- `graficas_tiktok/` — 4 gráficas verticales (1080×1920) para redes.

Ver [REFERENCIAS.md](REFERENCIAS.md) para el detalle completo de fuentes.
