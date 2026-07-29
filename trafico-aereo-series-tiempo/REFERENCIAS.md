# Referencias — ¿Se puede pronosticar el tráfico aéreo? Series de tiempo

## Datos primarios

- **Pasajeros diarios en checkpoints de la TSA** (Transportation Security Administration, EE.UU.). Conteo real y público del número de viajeros que pasaron por controles de seguridad de aeropuertos de EE.UU. cada día.
  Fuente: `https://www.tsa.gov/travel/passenger-volumes` (año en curso) y `https://www.tsa.gov/travel/passenger-volumes/{año}` para 2019-2025. Datos públicos oficiales, publicados y actualizados por la propia agencia.

## Metodología

- Extracción: las tablas HTML públicas de cada página anual se leen directamente (sin necesidad de archivo descargable separado), se deduplican por fecha y se ordenan cronológicamente.
- Patrón semanal: promedio real por día de la semana, calculado sobre 2022-2026 — se excluye deliberadamente 2020 por ser un año atípico (COVID), para no mezclar un choque excepcional con el comportamiento normal.
- Pronóstico: `forecast::auto.arima` (R) con estacionalidad semanal (`frequency=7`), selección de orden por AIC — resultado: ARIMA(3,0,2)(0,1,1)[7]. Réplica en Python con `statsmodels.tsa.arima.model.ARIMA`, mismo orden fijado para comparación directa.
- Evaluación: split temporal real — entrenamiento con 2023-01-01 a 2025-12-31 (periodo estable, fuera del shock de COVID), prueba sobre los 59 días reales siguientes (enero-febrero de 2026).
- Pronóstico ingenuo: estacional (repetir el valor real de exactamente 7 días antes), no un persistence simple — es el ingenuo correcto para datos con estacionalidad semanal fuerte; usar un ingenuo más débil habría exagerado artificialmente la ventaja de ARIMA.

## Por qué este dominio y no un fenómeno climático

Este bloque de la serie iba a usar originalmente el índice El Niño/La Niña (NOAA) como caso de series de tiempo. Se decidió cambiar de dominio: presentar un pronóstico climático con un modelo casero conlleva una autoridad que no corresponde reclamar en un canal educativo, incluso con todas las salvedades metodológicas declaradas. El tráfico aéreo mantiene la misma técnica y el mismo rigor, sobre un caso de negocio real de bajo riesgo si el pronóstico falla.

## Notas de honestidad metodológica

- La comparación ARIMA vs. ingenuo se hizo sobre un solo periodo de prueba real (enero-febrero de 2026) — no es una validación cruzada exhaustiva sobre múltiples cortes de fecha.
- Ni el modelo ARIMA ni el ingenuo anticiparon una caída puntual real observada a inicios de febrero de 2026 (posible clima severo u otro evento puntual) — se declara explícitamente: ningún modelo entrenado solo con el pasado puede anticipar un choque puntual de este tipo.
- El orden ARIMA(3,0,2)(0,1,1)[7] fue elegido automáticamente por criterio AIC en R, y reutilizado igual en Python para que ambas implementaciones fueran comparables sobre el mismo caso — no se optimizó por separado en cada lenguaje.
- La réplica en Python obtiene un RMSE real de 538.739 (vs. 495.766 en R) — diferencia esperable entre motores de optimización distintos, ambos resultados reales y consistentes en la conclusión (ARIMA supera al ingenuo).
