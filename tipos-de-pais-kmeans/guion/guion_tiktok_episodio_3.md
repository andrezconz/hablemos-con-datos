# Hablemos con Datos — TikTok/Reel
## "El mundo se parte en dos" (recorte del Episodio 3)
### Duración: ~50 seg · Vertical 9:16 · Datos reales, mismo dataset de 193 países

**Cómo leer este guion:** una sola narración corrida, igual que el corte del Episodio 1 — las imágenes cambian mientras sigues hablando, no entre frase y frase.

---

### Narración (léela seguida, en voz alta)

> "¿Existen tipos de países? Se lo pregunté a un algoritmo en vez de decidirlo yo — y la respuesta me sorprendió.

> [visual: `graficas_kmeans_tiktok/v1_pca_k2.png`]

> Agrupé 193 países reales por sus datos —economía, salud, educación, gobierno— sin decirle al algoritmo nada sobre desarrollo. Y la separación más limpia posible, la que dice la estadística, no fue en cinco grupos, ni en siete.

> [visual: `graficas_kmeans_tiktok/v2_stat_2grupos.png` — el número entra justo cuando lo dices]

> Fueron dos. El mundo institucional se parte, primero, en dos bloques bien definidos. Noruega, Alemania, Estados Unidos de un lado. Nigeria, India, Sudán del Sur, del otro.

> Ahora, si forzamos más matiz —cuatro grupos en vez de dos— aparece algo que no esperaba.

> [visual: `graficas_kmeans_tiktok/v3_paradoja_hdi.png`]

> Dos de esos cuatro grupos tienen casi el mismo nivel de desarrollo humano real. Pero uno es de economías emergentes industrializándose —Marruecos, Perú, Filipinas— y el otro son economías pequeñas, políticamente estables, sin industria —Jamaica, Mauricio, Mongolia. Llegan al mismo lugar por caminos completamente distintos, y el HDI, por sí solo, no te deja verlo.

> Si quieres ver cómo se calculan estos grupos, paso a paso, el video completo está en el canal."

---

## Notas de producción
- **Ritmo:** igual que el corte del Episodio 1 — sin pausas de corte marcadas, las imágenes entran mientras sigues hablando.
- **El "screenshot moment" de este corto es el "2"** — tiene que aparecer exactamente cuando dices la palabra "dos", no antes.
- **Duración real aproximada:** 48-55 segundos a ritmo natural de TikTok.
- **Gráficas:** las 3 imágenes verticales (1080×1920, fondo claro) están en `graficas_kmeans_tiktok/` — `v1_pca_k2.png`, `v2_stat_2grupos.png`, `v3_paradoja_hdi.png`. Regeneralas con `LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 Rscript graficas_kmeans_tiktok.R` (requiere haber corrido antes `analisis_kmeans.R`, del cual reusa los resultados).
- **Si necesitas recortar tiempo:** la frase más prescindible sin perder el argumento es "sin decirle al algoritmo nada sobre desarrollo" — puede omitirse si el corto va muy justo.

## Variante de hook (A/B, opcional)
> "Le pedí a un algoritmo que agrupara 193 países. No le dije qué es 'desarrollo'. Esto fue lo que encontró."
