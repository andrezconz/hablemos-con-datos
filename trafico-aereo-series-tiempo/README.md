# ¿Se puede pronosticar el tráfico aéreo? Series de tiempo

**Modelo:** ARIMA estacional con selección automática de orden (`forecast::auto.arima`, R), estacionalidad semanal, comparado contra un pronóstico ingenuo estacional. Réplica completa en Python (`statsmodels`) incluida como notebook de Jupyter.
**Datos:** pasajeros diarios reales en checkpoints de TSA (EE.UU.), 2.766 días desde el 1 de enero de 2019 hasta el 28 de julio de 2026.

## Resultado

- **Colapso real por COVID-19:** mínimo histórico el 14 de abril de 2020, con 113.147 pasajeros reales — una caída del 95.1% frente al promedio de 2019.
- **Patrón semanal real** (2022-2026): domingo y viernes son los días con más tráfico real; martes es el más bajo.
- **Pronóstico real a 59 días** (entrenado hasta dic-2025, evaluado contra ene-feb 2026 real): el modelo ARIMA estacional obtiene un error real (RMSE) de **495.766 pasajeros/día**, frente a **636.063** de un pronóstico ingenuo estacional.
- Ni el modelo ni el ingenuo anticiparon una caída puntual real a inicios de febrero de 2026 (probablemente clima severo) — se muestra la trayectoria completa, no solo el número de error.

## Datos de entrada

| Fuente | Qué mide | Acceso |
|---|---|---|
| TSA (Transportation Security Administration, EE.UU.) | Pasajeros diarios reales en checkpoints de seguridad | `https://www.tsa.gov/travel/passenger-volumes` (+ páginas por año) |

Detalle completo en [REFERENCIAS.md](REFERENCIAS.md).

## Reproducir

**En R:**
```bash
LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 Rscript analisis_trafico_aereo.R
```

**En Python (notebook de Jupyter):**
```bash
pip install pandas numpy matplotlib statsmodels jupyter nbclient
jupyter nbconvert --to notebook --execute --inplace notebook_replicabilidad.ipynb
```

`tsa_trafico_diario.csv` (el dataset real ya limpio) sí está versionado en este repositorio — pesa poco. El script lo regenera automáticamente desde las páginas públicas de TSA si no está presente.

## Contenido de esta carpeta

- `tsa_trafico_diario.csv` — dataset real limpio (2.766 días), scrapeado de las páginas públicas de TSA.
- `analisis_trafico_aereo.R` — script completo en R: limpieza, patrón semanal, pronóstico, gráficas.
- `notebook_replicabilidad.ipynb` — réplica completa en Python, con outputs reales ya ejecutados.
- `build_notebook.py` — script que genera el notebook (transparencia sobre cómo se construyó).
- `trafico_limpio.csv` — serie diaria real con día de la semana.
- `comparacion_pronostico.csv` / `comparacion_pronostico_python.csv`, `resumen_pronostico.csv` — resultados numéricos reales (R y Python).
- `graficas/` — 3 gráficas (versión R): serie completa, patrón semanal, pronóstico vs. realidad.
- `graficas_python/` — mismas gráficas clave, generadas por el notebook en Python.

Ver [REFERENCIAS.md](REFERENCIAS.md) para citas completas y notas de honestidad metodológica.
