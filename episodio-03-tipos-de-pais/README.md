# Episodio 3 — ¿Existen tipos de países?

**Técnica:** K-Means, validación con coeficiente de silueta, PCA para visualización.
**Dataset:** los mismos 193 países del Episodio 1, agrupados por 21 variables reales — **sin usar el HDI** para formar los grupos (se usa solo después, como chequeo honesto).

## Hallazgos reales

- La separación estadísticamente más limpia es con **k=2** (silueta 0.272): el mundo institucional se parte primero en un bloque "alto" y uno "bajo" — no en muchos tipos.
- Con k=4 (silueta más baja, 0.192, declarado explícitamente) emergen 4 perfiles reales: *los consolidados* (50 países), *las economías emergentes* (60), *los estables sin base industrial* (36 — Jamaica, Mauricio, Mongolia, muchas islas pequeñas) y *los rezagados estructurales* (46).
- Hallazgo central: los grupos "economías emergentes" y "estables sin base industrial" tienen **HDI real casi idéntico** (~0.73-0.76) pese a perfiles económicos opuestos — el HDI no distingue estas dos rutas al desarrollo distintas.
- El listado completo y verificado de los 193 países por grupo está en el artifact HTML (`artifact/cuatro_tipos_de_pais.html`).

## Reproducir

Todos los comandos se corren desde esta misma carpeta (`episodio-03-tipos-de-pais/`):

```bash
LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 Rscript analisis_kmeans.R          # K-Means k=2 y k=4, PCA, perfiles
LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 Rscript graficas_kmeans_tiktok.R   # 3 gráficas verticales (hallazgo k=2)
LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 Rscript graficas_4tipos_tiktok.R   # carrusel de 4 tarjetas verticales (k=4)
LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 Rscript graficas_4tipos_youtube.R  # mismas 4 tarjetas, horizontal 16:9
```

`analisis_kmeans.R` depende de `desarrollo_paises_real.csv` (ya incluido en este repo, es el mismo archivo del Episodio 1). Corre siempre `analisis_kmeans.R` primero — genera los CSV que usan los otros tres scripts.

## Contenido

- `guion/` — guion del video largo + 2 variantes cortas (el hallazgo k=2, y el carrusel de 4 tipos).
- `analisis_kmeans.R`, `graficas_kmeans_tiktok.R`, `graficas_4tipos_tiktok.R`, `graficas_4tipos_youtube.R` — scripts de clustering y de generación de gráficas por formato.
- `kmeans_*.csv` — resultados de la selección de k, ejemplos por grupo y la asignación completa de los 193 países (k=2 y k=4).
- `graficas_kmeans/` — 8 gráficas para el video largo (codo, silueta, PCA, perfil, HDI por grupo — para k=2 y k=4).
- `graficas_kmeans_tiktok/` — versión vertical del hallazgo k=2 + carrusel de 4 tipos.
- `graficas_kmeans_youtube/` — carrusel de 4 tipos en horizontal.
- `artifact/cuatro_tipos_de_pais.html` — página independiente con los 4 perfiles y la lista completa de los 193 países.

Ver [REFERENCIAS.md](REFERENCIAS.md).
