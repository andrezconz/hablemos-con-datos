# Hablemos con Datos — TikTok/Reel
## "El PIB no basta" (recorte del Episodio 1)
### Duración: ~50 seg · Vertical 9:16 · Datos reales, mismo dataset de 193 países

**Cómo leer este guion:** es una sola narración corrida, pensada para grabarse de un tirón sin cortes de ritmo. Los corchetes `[visual]` marcan cuándo cambia la imagen en pantalla — el corte visual no tiene que sentirse como un corte en la voz.

---

### Narración (léela seguida, en voz alta, para sentir el ritmo)

> "¿Cómo medirías el desarrollo de un país? Seguro pensaste en el PIB — yo también lo hubiera dicho — así que agarré datos reales de 193 países y lo comprobé.

> [visual: `graficas_tiktok/v1_pib_vs_hdi.png`]

> Esto es el PIB de cada país contra su desarrollo humano real, medido por la ONU. Y si el PIB fuera toda la historia, esto sería una línea perfecta. No lo es.

> [visual: `graficas_tiktok/v2_stat_445.png` — el número entra justo cuando lo dices]

> De hecho, el PIB solo explica el 44.5% de por qué un país se desarrolla más que otro. Más de la mitad de la historia — el PIB ni la toca.

> Entonces entrené un modelo con 22 variables reales: educación, salud, internet, corrupción, emisiones.

> [visual: `graficas_tiktok/v3_stat_912.png`]

> Y ahí sí: 91.2% de precisión. Casi el doble, sin inventar nada — solo mirando más variables a la vez.

> [visual: `graficas_tiktok/v4_top_variables.png`]

> ¿Y qué fue lo que más pesó? El ingreso, sí, pero seguido de cerca por esperanza de vida y acceso a internet — variables que nadie mencionó cuando te pregunté al inicio.

> Ahora, un dato honesto antes de que te vayas: parte de este resultado es porque el propio índice de desarrollo ya incluye el ingreso en su fórmula. No es magia — es la variable correcta, no la variable de moda.

> Si quieres ver cómo se entrena esto paso a paso, el video completo está en el canal."

---

## Notas de producción
- **Ritmo:** no hay pausas "de corte" marcadas en el texto — las imágenes cambian mientras sigues hablando, no entre frase y frase. Eso es lo que lo hace sentir fluido en vez de una serie de tarjetas.
- **Los números en pantalla (44.5% / 91.2%) deben aparecer sincronizados con la palabra exacta** en que los dices, no antes ni después — ese es el "screenshot moment" del video.
- **Duración real aproximada:** leído a ritmo natural de TikTok (rápido pero no apurado), esto cae en 48-55 segundos. Si necesitas más corto, la frase que más se puede recortar sin perder el argumento es la de "educación, salud, internet, corrupción, emisiones" — puede resumirse a "22 variables reales" a secas.
- **Gráficas:** las 4 imágenes verticales (1080×1920, fondo oscuro) están en `graficas_tiktok/` — `v1_pib_vs_hdi.png`, `v2_stat_445.png`, `v3_stat_912.png`, `v4_top_variables.png`. Genéralas/regeneralas con `Rscript graficas_tiktok.R` (requiere `LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8` antes del comando por un tema de locale del sistema).
- **CTA final:** decirlo de corrido con la última idea, no como un cambio de tono publicitario — que se sienta como el cierre natural de la explicación, no como un anuncio aparte.

## Variante de hook (A/B, opcional)
> "191 países. Un solo número que 'todo el mundo' usa para medir el desarrollo. Está mal la mitad de las veces."
