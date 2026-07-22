# ¿Existen tipos de países?

**Modelo:** K-Means, validado con coeficiente de silueta; PCA para visualización.
**Datos:** los mismos 193 países de `desarrollo-humano-lasso-randomforest/`, agrupados por 21 variables reales — **sin usar el HDI** para formar los grupos (se usa solo después, como chequeo de validez).

## Resultado

- La separación estadísticamente más limpia es con **k=2** (silueta 0.272): el mundo institucional se parte primero en un bloque "alto" y uno "bajo" — no en muchos tipos.
- Con k=4 (silueta más baja, 0.192, declarado explícitamente) emergen 4 perfiles reales: *consolidados* (50 países), *economías emergentes* (60), *estables sin base industrial* (36 — Jamaica, Mauricio, Mongolia, muchas islas pequeñas) y *rezagados estructurales* (46).
- Hallazgo central: los grupos "economías emergentes" y "estables sin base industrial" tienen **HDI real casi idéntico** (~0.73-0.76) pese a perfiles económicos opuestos — el HDI no distingue estas dos rutas al desarrollo.
- El listado completo y verificado de los 193 países por grupo está en `artifact/cuatro_tipos_de_pais.html`.

## Datos de entrada

Mismo dataset de `desarrollo_paises_real.csv` (incluido también en esta carpeta) — ver [REFERENCIAS.md](../desarrollo-humano-lasso-randomforest/REFERENCIAS.md) del análisis de desarrollo humano para el detalle completo de fuentes.

## Reproducir

```bash
LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 Rscript analisis_kmeans.R          # K-Means k=2 y k=4, PCA, perfiles
LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 Rscript graficas_kmeans_tiktok.R   # 3 gráficas verticales (hallazgo k=2)
LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 Rscript graficas_4tipos_tiktok.R   # carrusel de 4 tarjetas verticales (k=4)
LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 Rscript graficas_4tipos_youtube.R  # mismas 4 tarjetas, horizontal 16:9
```

Corre siempre `analisis_kmeans.R` primero — genera los CSV que usan los otros tres scripts.

## Contenido de esta carpeta

- `analisis_kmeans.R`, `graficas_kmeans_tiktok.R`, `graficas_4tipos_tiktok.R`, `graficas_4tipos_youtube.R` — scripts de clustering y de generación de gráficas por formato.
- `kmeans_*.csv` — resultados de la selección de k, ejemplos por grupo y la asignación completa de los 193 países (k=2 y k=4).
- `graficas_kmeans/` — 8 gráficas del análisis completo (codo, silueta, PCA, perfil, HDI por grupo — para k=2 y k=4).
- `graficas_kmeans_tiktok/`, `graficas_kmeans_youtube/` — versiones vertical y horizontal para redes.
- `artifact/cuatro_tipos_de_pais.html` — página independiente con los 4 perfiles y la lista completa de los 193 países.
- `guion/` — guion narrativo con el que se presentó este análisis (material complementario).

Ver [REFERENCIAS.md](REFERENCIAS.md).
