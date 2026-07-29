# ¿Se puede pronosticar El Niño? Series de tiempo

**Modelo:** ARIMA con selección automática de orden (`forecast::auto.arima`, R), comparado contra un pronóstico ingenuo (persistencia). Réplica completa en Python (`statsmodels`) incluida como notebook de Jupyter.
**Datos:** Índice Oceánico El Niño (ONI) real, NOAA Physical Sciences Laboratory, 917 meses desde 1950 hasta 2026.

## Resultado

- **42 episodios reales** identificados desde 1950 (regla oficial NOAA: ONI ≥0.5°C o ≤-0.5°C durante 5+ meses consecutivos): 24 El Niño, 18 La Niña.
- El evento más fuerte real: **El Niño 2014-2016** (pico de 2.75°C) — más fuerte que el histórico "súper Niño" de 1997-98 (2.40°C).
- **Pronóstico real a 24 meses** (entrenado solo hasta dic-2015, evaluado contra lo que realmente pasó en 2016-2017): el modelo ARIMA obtiene un error real (RMSE) de **0.82°C**, frente a **2.75°C** de un pronóstico ingenuo — el modelo predice correctamente que un extremo histórico revierte hacia el promedio.
- La réplica en Python, mismo orden ARIMA, mismos datos: RMSE real de **0.79°C** — resultado consistente entre ambos lenguajes.

## Datos de entrada

| Fuente | Qué mide | Acceso |
|---|---|---|
| NOAA Physical Sciences Laboratory | Índice ONI mensual real (media móvil de 3 meses, anomalía SST región Niño 3.4) | Descarga directa: `https://psl.noaa.gov/data/correlation/oni.data` |

Detalle completo en [REFERENCIAS.md](REFERENCIAS.md).

## Reproducir

**En R:**
```bash
LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 Rscript analisis_series_tiempo.R
```

**En Python (notebook de Jupyter):**
```bash
pip install pandas numpy matplotlib statsmodels jupyter nbclient
jupyter nbconvert --to notebook --execute --inplace notebook_replicabilidad.ipynb
```

El archivo de datos original (`oni_raw.data`, ~7KB) sí está versionado en este repositorio — a diferencia de otros análisis de esta colección, pesa lo suficientemente poco.

## Contenido de esta carpeta

- `oni_raw.data` — dataset original real (formato NOAA, ancho fijo).
- `analisis_series_tiempo.R` — script completo en R: limpieza, clasificación de episodios, pronóstico, gráficas.
- `notebook_replicabilidad.ipynb` — réplica completa en Python, con outputs reales ya ejecutados.
- `build_notebook.py` — script que genera el notebook (transparencia sobre cómo se construyó).
- `oni_limpio.csv`, `episodios_historicos.csv` — datos reales limpios y episodios clasificados.
- `comparacion_pronostico.csv` / `comparacion_pronostico_python.csv`, `resumen_pronostico.csv` — resultados numéricos reales (R y Python).
- `graficas/` — 3 gráficas (versión R): serie completa, eventos más fuertes, pronóstico vs. realidad.
- `graficas_python/` — mismas gráficas clave, generadas por el notebook en Python.

Ver [REFERENCIAS.md](REFERENCIAS.md) para citas completas y notas de honestidad metodológica.
