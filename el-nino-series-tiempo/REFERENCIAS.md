# Referencias — ¿Se puede pronosticar El Niño? Series de tiempo

## Datos primarios

- **Índice Oceánico El Niño (ONI)** — NOAA Physical Sciences Laboratory (PSL). Media móvil real de 3 meses de la anomalía de temperatura superficial del mar (SST) en la región Niño 3.4 (5°N-5°S, 120°-170°O), calculada sobre ERSST v5.
  Fuente: `https://psl.noaa.gov/data/correlation/oni.data`. Dataset oficial de acceso público, la misma métrica que usa el Climate Prediction Center de NOAA para declarar episodios de El Niño/La Niña.

## Metodología

- Limpieza: parseo de formato de ancho fijo (año + 12 valores mensuales), filtrando el código de valor faltante (-99.9) y una línea de encabezado que requiere manejo explícito para no mezclarse con los datos reales.
- Clasificación de episodios: regla oficial de NOAA — ONI ≥0.5°C (o ≤-0.5°C) durante 5 o más meses consecutivos, aplicada programáticamente sobre toda la serie (no seleccionada a mano).
- Pronóstico: `forecast::auto.arima` (R), selección de orden por AIC — resultado: ARIMA(3,0,5). Réplica en Python con `statsmodels.tsa.arima.model.ARIMA`, mismo orden fijado para comparación directa.
- Evaluación: split temporal real (no aleatorio) — entrenamiento hasta diciembre de 2015, prueba sobre los 24 meses reales siguientes (enero 2016 - diciembre 2017).

## Notas de honestidad metodológica

- La comparación ARIMA vs. pronóstico ingenuo se hizo sobre **un solo periodo de prueba real**, que además incluyó el final de un evento extremo (El Niño 2014-2016, el más fuerte desde 1950) — no es una validación cruzada exhaustiva sobre múltiples cortes de fecha. El resultado no se generaliza como "ARIMA siempre gana por 2°C de RMSE".
- El pronóstico ingenuo pierde tan claro en este caso porque el punto de partida (diciembre 2015) era un pico histórico — en periodos más estables la diferencia entre ambos sería menor.
- La réplica en Python (`statsmodels`) mostró una advertencia real de no convergencia (`ConvergenceWarning`) al ajustar el modelo ARIMA(3,0,5) — se declara explícitamente en el notebook en vez de ocultarla. El resultado (RMSE 0.79°C) es consistente con el de R (RMSE 0.82°C), pero la diferencia entre motores de optimización es real y se documenta.
- El orden ARIMA(3,0,5) fue elegido automáticamente por criterio AIC en R, y reutilizado igual en Python para que ambas implementaciones fueran comparables sobre el mismo caso — no se optimizó por separado en cada lenguaje para forzar un mejor resultado.
