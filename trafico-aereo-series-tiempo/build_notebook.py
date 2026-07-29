import nbformat as nbf

nb = nbf.v4.new_notebook()
cells = []

cells.append(nbf.v4.new_markdown_cell(
"""# Series de tiempo: tráfico aéreo real (réplica en Python)

Réplica en Python del análisis en R (`analisis_trafico_aereo.R`) de este mismo directorio — mismos datos reales, mismo resultado, para quien prefiera reproducir sin R.

**Datos reales:** pasajeros diarios reales en checkpoints de la TSA (Transportation Security Administration, EE.UU.), 1 enero 2019 - presente. Incluye el colapso real por COVID-19.
Fuente: https://www.tsa.gov/travel/passenger-volumes
"""))

cells.append(nbf.v4.new_code_cell(
"""import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import matplotlib.dates as mdates
from statsmodels.tsa.arima.model import ARIMA

pd.set_option('display.max_rows', 20)
plt.rcParams['figure.facecolor'] = '#f6f2e9'
plt.rcParams['axes.facecolor'] = '#f6f2e9'
plt.rcParams['savefig.facecolor'] = '#f6f2e9'

COL_ACCENT = '#1f6f6f'
COL_ACCENT2 = '#c0392b'
COL_GOLD = '#c9a24a'
COL_MUTED = '#6b6558'
FG = '#171b24'"""))

cells.append(nbf.v4.new_markdown_cell("## 1) Cargar datos reales\n\nSe reutiliza el mismo CSV real ya limpio que genera el script en R (`tsa_trafico_diario.csv`)."))

cells.append(nbf.v4.new_code_cell(
"""df = pd.read_csv("tsa_trafico_diario.csv", parse_dates=["fecha"]).sort_values("fecha").reset_index(drop=True)
df["dia_semana"] = df["fecha"].dt.day_name()

print(f"Días reales cargados: {len(df)} (de {df.fecha.min().date()} a {df.fecha.max().date()})")
df.head()"""))

cells.append(nbf.v4.new_markdown_cell("## 2) La serie completa real (con el colapso real de COVID)"))

cells.append(nbf.v4.new_code_cell(
"""fila_min = df.loc[df["pasajeros"].idxmin()]
promedio_2019 = df.loc[df["fecha"] < "2020-01-01", "pasajeros"].mean()
caida_pct = 100 * (1 - fila_min["pasajeros"] / promedio_2019)

fig, ax = plt.subplots(figsize=(11, 5.5))
ax.plot(df["fecha"], df["pasajeros"], color=COL_ACCENT, linewidth=0.4)
ax.scatter([fila_min["fecha"]], [fila_min["pasajeros"]], color=COL_ACCENT2, zorder=5, s=30)
ax.annotate(f"{fila_min['fecha'].strftime('%d %b %Y')}: {fila_min['pasajeros']:,.0f} pasajeros reales\\n(-{caida_pct:.0f}% vs. el promedio de 2019)",
            xy=(fila_min["fecha"], fila_min["pasajeros"]), xytext=(fila_min["fecha"] + pd.Timedelta(days=230), 1350000),
            fontsize=9, color=FG, arrowprops=dict(arrowstyle="-", color=COL_MUTED, lw=0.8))
ax.set_title("El colapso real del tráfico aéreo por COVID-19 (réplica Python)", fontsize=15, fontweight="bold", color=FG)
ax.set_ylabel("Pasajeros reales por día")
ax.xaxis.set_major_locator(mdates.YearLocator())
ax.xaxis.set_major_formatter(mdates.DateFormatter("%Y"))
ax.yaxis.set_major_formatter(lambda x, pos: f"{x:,.0f}")
for spine in ["top", "right"]:
    ax.spines[spine].set_visible(False)
plt.figtext(0.01, -0.02, "Fuente: TSA (Transportation Security Administration), datos públicos diarios", fontsize=8, color=COL_MUTED)
plt.tight_layout()
plt.savefig("graficas_python/01_serie_completa_python.png", dpi=150, bbox_inches="tight")
plt.show()

print(f"Mínimo real: {fila_min['fecha'].date()}, {fila_min['pasajeros']:,.0f} pasajeros ({caida_pct:.1f}% de caída real vs. 2019)")"""))

cells.append(nbf.v4.new_markdown_cell("## 3) Pronóstico real: ARIMA estacional (semanal) vs. ingenuo estacional\n\nEntrenado con un periodo real reciente y estable (2023-2025, fuera del shock de COVID), pronóstico real a 59 días (enero-febrero 2026) evaluado contra lo que realmente pasó — mismo periodo usado en la versión de R."))

cells.append(nbf.v4.new_code_cell(
"""corte = pd.Timestamp("2025-12-31")
horizonte = 59

train = df[(df["fecha"] >= "2023-01-01") & (df["fecha"] <= corte)].reset_index(drop=True)
test = df[(df["fecha"] > corte) & (df["fecha"] <= corte + pd.Timedelta(days=horizonte))].reset_index(drop=True)

print(f"Entrenamiento real: {len(train)} días ({train.fecha.min().date()} a {train.fecha.max().date()})")
print(f"Prueba real: {len(test)} días ({test.fecha.min().date()} a {test.fecha.max().date()})")

# Mismo orden ARIMA(3,0,2)(0,1,1)[7] que selecciono auto.arima() en R,
# para que ambas implementaciones sean comparables sobre el mismo caso real.
modelo = ARIMA(train["pasajeros"].values, order=(3, 0, 2),
               seasonal_order=(0, 1, 1, 7)).fit()
print(modelo.summary().tables[0])"""))

cells.append(nbf.v4.new_code_cell(
"""pronostico_arima = modelo.forecast(steps=horizonte)

# Ingenuo estacional real: repetir el valor real de exactamente 7 dias antes
ultimos_7 = train["pasajeros"].values[-7:]
pronostico_naive = np.resize(ultimos_7, horizonte)

comparacion = pd.DataFrame({
    "fecha": test["fecha"].values,
    "real": test["pasajeros"].values,
    "arima": pronostico_arima,
    "naive": pronostico_naive
})

rmse_arima = np.sqrt(np.mean((comparacion["real"] - comparacion["arima"])**2))
rmse_naive = np.sqrt(np.mean((comparacion["real"] - comparacion["naive"])**2))

print(f"RMSE real ARIMA ({horizonte} días): {rmse_arima:,.0f} pasajeros")
print(f"RMSE real ingenuo estacional ({horizonte} días): {rmse_naive:,.0f} pasajeros")
comparacion.to_csv("comparacion_pronostico_python.csv", index=False)
comparacion.head()"""))

cells.append(nbf.v4.new_markdown_cell("## 4) El pronóstico real vs. lo que realmente pasó"))

cells.append(nbf.v4.new_code_cell(
"""fig, ax = plt.subplots(figsize=(11, 6.5))
reciente = df[(df["fecha"] >= corte - pd.Timedelta(days=60)) & (df["fecha"] <= corte)]

ax.plot(reciente["fecha"], reciente["pasajeros"], color=FG, linewidth=1.2, label="_nolegend_")
ax.plot(comparacion["fecha"], comparacion["real"], color=FG, linewidth=1.2, label="Lo que realmente pasó")
ax.plot(comparacion["fecha"], comparacion["arima"], color=COL_ACCENT2, linestyle="--", linewidth=1.3, label="Pronóstico ARIMA")
ax.plot(comparacion["fecha"], comparacion["naive"], color=COL_GOLD, linestyle=":", linewidth=1.1, label="Pronóstico ingenuo (repite la semana anterior)")
ax.axvline(corte, color=COL_MUTED, linestyle="--", linewidth=0.8)

ax.set_title("¿Qué tan bien se puede pronosticar el tráfico aéreo real? (réplica Python)", fontsize=13.5, fontweight="bold", color=FG, pad=45)
ax.set_ylabel("Pasajeros reales por día")
ax.yaxis.set_major_formatter(lambda x, pos: f"{x:,.0f}")
ax.legend(loc="upper center", bbox_to_anchor=(0.5, 1.10), ncol=1, frameon=False, fontsize=9)
for spine in ["top", "right"]:
    ax.spines[spine].set_visible(False)
ganador = "el modelo real sí le gana al ingenuo" if rmse_arima < rmse_naive else "el ingenuo estacional real le gana al modelo"
plt.figtext(0.01, -0.03, f"RMSE real: ARIMA {rmse_arima:,.0f} · ingenuo estacional {rmse_naive:,.0f} pasajeros/día — {ganador}",
            fontsize=8.5, color=COL_MUTED)
plt.tight_layout()
plt.savefig("graficas_python/02_pronostico_vs_real_python.png", dpi=150, bbox_inches="tight")
plt.show()"""))

cells.append(nbf.v4.new_markdown_cell(
"""## Nota de honestidad metodológica

- El orden ARIMA(3,0,2)(0,1,1)[7] se fijó igual al que seleccionó `auto.arima()` en R (por AIC), para que ambas implementaciones fueran comparables sobre el mismo caso — no se optimizó por separado en Python para forzar un mejor resultado.
- Ni el modelo ARIMA ni el ingenuo anticiparon la caída puntual real de principios de febrero de 2026 (probablemente una tormenta u otro evento puntual que canceló vuelos) — ningún modelo estadístico entrenado con el pasado puede anticipar un choque puntual así. Se muestra la trayectoria completa, no solo el número final de error.
- La comparación se hace sobre un solo periodo de prueba real (enero-febrero de 2026). No es una validación cruzada exhaustiva — se declara explícitamente.
- Todos los números de este notebook son reales, calculados sobre los mismos datos públicos de TSA — no se copiaron los resultados de la versión en R."""))

nb['cells'] = cells
nb['metadata'] = {
    "kernelspec": {"display_name": "Python 3", "language": "python", "name": "python3"},
    "language_info": {"name": "python", "version": "3"}
}

with open("notebook_replicabilidad.ipynb", "w") as f:
    nbf.write(nb, f)

print("Notebook creado: notebook_replicabilidad.ipynb")
