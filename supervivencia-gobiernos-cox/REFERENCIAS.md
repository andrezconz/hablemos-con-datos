# Referencias — ¿Cuánto dura un gobierno en el poder?

## Datos primarios

- **Archigos: A Data Set on Leaders, 1875–2015, versión 4.1.** H. E. Goemans, Kristian Skrede Gleditsch, Giacomo Chiozza.
  Fuente: Universidad de Rochester, `https://www.rochester.edu/college/faculty/hgoemans/data.htm` (archivo `Archigos_4.1_stata14.dta`).
  Artículo original: Goemans, Gleditsch & Chiozza (2009), "Introducing Archigos: A Dataset of Political Leaders", *Journal of Peace Research*. Premio Lijphart/Przeworski/Verba Dataset Award 2014 (APSA, sección de Política Comparada).
  Uso: dataset académico de acceso público, provisto para investigación; se cita a los autores y la fuente original en cada uso.
- **Mapeo de códigos de país**: paquete `countrycode` (R), estándar COW (`cowc`) → nombre real de país. Algunos códigos históricos (Alemania Occidental/Oriental, Yemen del Norte/Sur, Vietnam del Norte/Sur, Tíbet, Transvaal, Estado Libre de Orange) se mapearon manualmente (`custom_match`) por no tener equivalente directo en el estándar ISO moderno.

## Metodología

- Estimador de Kaplan-Meier y regresión de Cox: paquete `survival` (R).
- Validación del supuesto de riesgos proporcionales: `survival::cox.zph`.
- Extracción de resultados para graficar: paquete `broom` (`tidy()`).
- Definición de evento: salida real del cargo (cualquier tipo); censura solo para quienes seguían en el cargo al cierre del dataset (2015) o cuyo desenlace es "Unknown" (2 casos, excluidos del análisis).
- Estabilidad por país: mediana simple (no ajustada por censura) de duración por país, con mínimo de 6 líderes reales (corte histórico 1875–2015) o 3 líderes (corte moderno, desde 1991) para evitar que muestras muy chicas dominen el ranking.

## Notas de honestidad metodológica

- Los resultados de no-significancia (tipo de entrada, p=0.59; género, p=0.16) se reportan tal cual, sin buscar variantes de la variable que dieran p<0.05.
- El supuesto de riesgos proporcionales del modelo de Cox se viola para las 4 covariables (cox.zph, p<0.05 en todas) — los hazard ratios reportados son, por tanto, un promedio en el tiempo de seguimiento, no un efecto constante. Ver `cox_zph_check.csv`.
- El corte "moderno" (líderes desde 1991) tiene una ventana corta (24 años) con mínimo de 3 líderes por país — esto produce medianas mecánicamente altas para casi cualquier país con pocos cambios de liderazgo en el período. Se usa con ese caveat explícito, no como hallazgo fuerte.
- El hallazgo de Suiza/Francia (mayor rotación + cero golpes) no es una selección conveniente: son los dos países con más transiciones de poder documentadas en todo el dataset (140 y 117 respectivamente).
