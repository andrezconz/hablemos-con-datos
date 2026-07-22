# Hablemos con Datos — Episodio 3
## "¿Existen tipos de países?"
### Duración estimada: 9–11 min

**Nota de producción:** todos los números salen de `analisis_kmeans.R`, corrido sobre los mismos 193 países reales del Episodio 1 (Banco Mundial + PNUD). El HDI **no se usó** para formar los grupos — se agrupó a los países solo por sus 21 variables reales (economía, educación, salud, gobernanza, emisiones), y el HDI se miró *después*, como chequeo honesto de si los grupos encontrados significan algo. Esa distinción es el corazón del episodio.

---

## Escena 1 — El gancho (0:00–0:40)

**Visual:** mapa mudo del mundo, sin colorear todavía.

**Narración:**
> "En el episodio pasado vimos que el PIB no basta para medir el desarrollo. Hoy vamos un paso más allá: ¿existen, de verdad, 'tipos' de países? ¿O es una simplificación que nos inventamos para poder hablar del mundo sin volvernos locos?
>
> Para responder esto no voy a decidir yo cuántos tipos hay. Se lo voy a preguntar a los datos — 193 países reales, 21 variables — y voy a dejar que un algoritmo de clustering, K-Means, encuentre los grupos solo."

---

## Escena 2 — ¿Cuántos grupos hay, en serio? (0:40–2:15)

**Visual:** `graficas_kmeans/01_metodo_codo.png`, luego `graficas_kmeans/02_silueta.png`

**Narración:**
> "Antes de agrupar países hay que resolver algo que casi nadie explica bien: ¿cuántos grupos le pido al algoritmo? Si pido 2, obtengo 2. Si pido 8, obtengo 8. El número no lo elijo yo a ojo — lo valida un número: el coeficiente de silueta, que mide qué tan bien separados quedan los grupos entre sí.
>
> Y aquí viene el primer resultado incómodo del episodio: probé de 2 a 8 grupos, y la separación más limpia —la más alta en silueta— se da con solamente **dos grupos**. No cinco tipos de país. No siete. Dos.
>
> Esto no es un error ni una simplificación mía: es lo que dice la estructura real de los datos. El mundo, visto desde estas 21 variables, se parte primero en dos bloques muy distintos entre sí — y todo lo demás es matiz dentro de esos dos bloques."

---

## Escena 3 — El mundo en dos (2:15–3:45)

**Visual:** `graficas_kmeans/k2_pca_clusters.png`

**Narración:**
> "Esto es la proyección de los 193 países en dos dimensiones, coloreados por el grupo que encontró el algoritmo — sin que yo le dijera nada sobre desarrollo o ingreso. Un lado: Noruega, Alemania, Japón, Estados Unidos. El otro: Nigeria, Sudán del Sur, India, Ruanda.
>
> Colombia, Brasil, China, Costa Rica quedan del lado 'alto' — un dato que sorprende a algunos, pero es consistente con sus 21 variables reales, no con la percepción que tengamos de esos países."

**Visual:** `graficas_kmeans/k2_perfil_grupos.png`

> "¿Qué separa a un grupo del otro? Esencialmente todo lo institucional: efectividad del gobierno, Estado de derecho, control de la corrupción, esperanza de vida, acceso a internet — el grupo 2 está por encima del promedio mundial en las 21 variables casi sin excepción, y el grupo 1 por debajo. La única variable que se invierte es fertilidad y mortalidad infantil, más altas en el grupo 1."

**Visual:** `graficas_kmeans/k2_hdi_por_grupo.png`

> "Y el chequeo honesto: si miramos el HDI real de cada grupo —que no se usó para crearlos— quedan casi sin traslape. Un grupo promedia 0.84 de HDI, el otro 0.60. El algoritmo, sin saber nada de desarrollo humano, encontró casi la misma frontera que ya conocíamos."

---

## Escena 4 — Pero, ¿y si buscamos más matiz? (3:45–5:00)

**Visual:** de nuevo el gráfico de silueta, esta vez señalando k=4.

**Narración:**
> "Dos grupos es la respuesta estadísticamente más limpia. Pero 'limpia' no siempre es la más útil para contar una historia. Si forzamos 4 grupos —una granularidad más parecida a como el Banco Mundial clasifica países por nivel de ingreso—, la silueta baja de 0.27 a 0.19. Es una peor separación matemática, y lo digo explícitamente, no lo escondo. Pero es más rica para ver matices reales que el corte binario se come."

---

## Escena 5 — Los cuatro perfiles reales (5:00–7:30)

**Visual:** `graficas_kmeans/k4_pca_clusters.png`

**Narración:**
> "Con 4 grupos, el bloque 'alto' del corte binario se divide en dos historias distintas, y el bloque 'bajo' también. Veamos quién es quién, con países reales, no inventados."

**Visual:** `graficas_kmeans/k4_perfil_grupos.png`

> "Grupo 1: Canadá, Reino Unido, Italia, Austria — arriba en absolutamente todo: ingreso, instituciones, salud, educación.
>
> Grupo 2: Marruecos, Serbia, Perú, Filipinas — ingresos medios, instituciones medias, nada extremo.
>
> Grupo 3 es el más interesante: Dominica, Jamaica, Santa Lucía, Mauricio, Belice, Mongolia. Fíjate en su perfil — tienen la mayor estabilidad política de los cuatro grupos y el mayor gasto en educación como porcentaje del PIB, pero el manufacturing más bajo, por lejos. Son economías pequeñas, muchas insulares, orientadas a servicios y turismo más que a industria — un patrón que el algoritmo encontró solo, sin que yo se lo sugiriera.
>
> Grupo 4: Togo, Camerún, Madagascar, Pakistán, Comoras, Costa de Marfil — el más rezagado en casi toda variable institucional y de ingreso."

**Visual:** `graficas_kmeans/k4_hdi_por_grupo.png`

> "Y aquí está el hallazgo que más vale la pena del episodio: los grupos 2 y 3 tienen un HDI casi idéntico —alrededor de 0.73-0.76— a pesar de tener perfiles reales completamente distintos. Un país puede llegar al mismo nivel de desarrollo humano por rutas muy diferentes: industrializándose, o apostándole a estabilidad política y servicios. El HDI, por sí solo, no distingue esas dos historias. El clustering, sí."

---

## Escena 6 — Cierre y honestidad metodológica (7:30–9:00)

**Visual:** vuelve el logo/marca. Índice de próximos episodios.

**Narración:**
> "Entonces, ¿existen tipos de países? La respuesta honesta tiene dos capas. Estadísticamente, el corte más fuerte es binario: el mundo institucional se parte en dos. Pero si aceptas una separación un poco menos perfecta, emergen historias más ricas — y una de ellas, la de las economías pequeñas y políticamente estables sin base industrial, no aparece en ninguna clasificación tradicional de 'países ricos vs. pobres'.
>
> Ese es el valor real del clustering: no te dice qué historia contar. Te muestra qué historias son posibles de contar sin traicionar los datos — y te obliga a elegir cuál, explícitamente, en vez de asumir que ya la sabías."

---

## Fuentes citadas
- Banco Mundial — World Development Indicators (WDI) y Worldwide Governance Indicators.
- PNUD — Índice de Desarrollo Humano, vía Our World in Data (usado solo para el chequeo posterior, no para formar los grupos).
- Análisis propio: `analisis_kmeans.R` — K-Means (`stats::kmeans`), validación con coeficiente de silueta (`cluster::silhouette`), proyección con Análisis de Componentes Principales (`stats::prcomp`). 193 países reales, 21 variables reales estandarizadas.

## Nota de honestidad metodológica (no leer en el video, referencia interna)
- El k=2 óptimo por silueta (0.272) y el k=4 alternativo (0.192) están ambos documentados en `kmeans_seleccion_k.csv` — ningún número fue elegido después de ver el resultado que "se veía mejor".
- Los países de ejemplo por grupo (`kmeans_k2_ejemplos_por_grupo.csv`, `kmeans_k4_ejemplos_por_grupo.csv`) son los más cercanos al centroide real de cada grupo, no casos seleccionados a mano para que la narrativa funcione.
- El HDI se excluyó deliberadamente de las variables de clustering para evitar circularidad (mismo cuidado metodológico que en el Episodio 1) — se usó únicamente como variable de validación posterior.
