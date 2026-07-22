# Episodio 4 — ¿Cuánto dura un gobierno en el poder?

**Técnica:** análisis de supervivencia (Kaplan-Meier, regresión de Cox), agregación real por país.
**Dataset:** Archigos v4.1 — 3.402 episodios de liderazgo reales, 188 países, 1875–2015.

## Hallazgos reales

- La mediana global de tiempo en el poder es de solo **2.2 años**.
- Cómo llegaste al poder (regular, golpe de Estado, imposición extranjera) **no predice** significativamente cuánto duras (log-rank p=0.59) — un resultado contraintuitivo, mostrado sin maquillar.
- Repetir en el cargo aumenta **31%** el riesgo de una salida temprana (Cox, p<0.001) — el hallazgo más fuerte del episodio.
- El supuesto de riesgos proporcionales del modelo de Cox **no se cumple** (cox.zph, p<0.05 en las 4 covariables) — declarado explícitamente en el guion, no oculto.
- Por país: Suiza es simultáneamente uno de los países con **mayor rotación** de líderes (mediana 1 año, por diseño constitucional) y uno de los más **institucionalmente estables** (140 transiciones documentadas, 0% golpes de Estado) — la misma paradoja se repite en Francia.
- Zoom out histórico (compilación, no dataset único): 14 imperios reales, de 1.123 años (bizantino) a 47 (Yugoslavia). Fragmentación: 4 casos del siglo XX con conteo exacto de estados sucesores (URSS → 15, Yugoslavia → 6, Austria-Hungría → 4).

## Reproducir

Todos los comandos se corren desde esta misma carpeta:

```bash
LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 Rscript analisis_supervivencia.R          # KM global, por tipo de entrada, género, Cox
LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 Rscript analisis_estabilidad_por_pais.R   # ranking real de estabilidad por país
```

Los datos de imperios y fragmentación (compilación histórica, distinto rigor evidencial — ver nota abajo) están en `episodio-05-imperios-empresas-vs-estados-PENDIENTE/`.

## Contenido

- `guion/guion_episodio_4.md` — guion completo (~15-17 min, 11 escenas).
- `Archigos_4.1_stata14.dta` — dataset original (Stata), descargado directo de la fuente académica.
- `analisis_supervivencia.R`, `analisis_estabilidad_por_pais.R` — scripts de análisis.
- `lideres_supervivencia_real.csv`, `cox_modelo_real.csv`, `cox_zph_check.csv` — resultados del modelo de Cox y su chequeo de supuestos.
- `estabilidad_por_pais_historica.csv`, `estabilidad_por_pais_moderna.csv` — ranking real por país.
- `graficas/` — 9 gráficas (curvas KM, forest plot de Cox, rankings por país).

## Nota de rigor evidencial

Las Escenas 1–8 del guion (líderes individuales y su agregación por país) usan Archigos, un dataset académico con fuente primaria única y fechas administrativas exactas. Las Escenas 9–10 (imperios, fragmentación) usan una **compilación histórica propia de consenso mayoritario** — ver `episodio-05-imperios-empresas-vs-estados-PENDIENTE/REFERENCIAS.md` — con menor rigor evidencial, declarado explícitamente en el guion mismo.

Ver [REFERENCIAS.md](REFERENCIAS.md).
