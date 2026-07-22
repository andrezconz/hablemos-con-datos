# Hablemos con Datos — TikTok/Reel (carrusel de 4)
## "Los 4 tipos de país que encontró el algoritmo"
### Duración: ~65–75 seg · Vertical 9:16 · 4 slides, datos reales

**Cómo leer este guion:** una sola narración corrida, sincronizada con las 4 tarjetas del carrusel (`graficas_kmeans_tiktok/carrusel_1_grupo1.png` … `carrusel_4_grupo4.png`). Si lo publicas como carrusel deslizable sin voz, el mismo texto sirve como pie de foto por slide — están marcados abajo con **[slide N]**.

---

### Narración (léela seguida, en voz alta)

> "Le pedí a un algoritmo que agrupara 193 países reales, sin decirle nada sobre qué es 'desarrollo'. No encontró cinco tipos, ni siete. Encontró cuatro — y cada uno cuenta una historia distinta.

> [visual: `carrusel_1_grupo1.png`]

> **Grupo uno: los consolidados.** Cincuenta países. Noruega, Alemania, Japón, Estados Unidos — pero también Chile, Costa Rica y los países del Golfo. Lo que los une no es la región, es esto: la mejor calidad regulatoria, el mejor control de la corrupción y el PIB per cápita más alto de los cuatro grupos, sin excepción.

> [visual: `carrusel_2_grupo2.png`]

> **Grupo dos: las economías emergentes.** El grupo más grande, sesenta países — Brasil, China, India, México, Colombia. Alfabetización y manufactura por encima del promedio mundial, pero el Estado de derecho y el control de la corrupción, claramente por debajo del grupo uno.

> [visual: `carrusel_3_grupo3.png`]

> **Grupo tres, el que no esperaba: los estables sin base industrial.** Treinta y seis países — Jamaica, Mauricio, Mongolia, Botsuana, muchas islas pequeñas. Tienen la mayor estabilidad política de los cuatro grupos, pero la manufactura más baja, por lejos. No son ricos por producir — son estables por cómo se gobiernan.

> [visual: `carrusel_4_grupo4.png`]

> **Y grupo cuatro: los rezagados estructurales.** Cuarenta y seis países, casi todos en África subsahariana más algunos países en conflicto — Afganistán, Yemen, Haití. Menor acceso a internet y a educación secundaria, mayor mortalidad infantil.

> Cuatro grupos, encontrados sin que yo eligiera nada — solo dejé que los datos reales hablaran. Si quieres ver el análisis completo, con los 193 países y las 21 variables, el link está en mi bio."

---

## Textos por slide (si se publica como carrusel sin voz)

**[slide 1 — Los consolidados]**
> 50 países reales, HDI 0.79–0.97. Mejor calidad regulatoria, mejor control de la corrupción, mayor PIB per cápita — sin excepción. Noruega, Alemania, Japón, EE.UU., Corea del Sur, Chile, Costa Rica, EAU.

**[slide 2 — Las economías emergentes]**
> 60 países reales, HDI 0.51–0.87. El grupo más grande. Alfabetización y manufactura altas, pero instituciones más débiles que el grupo 1. Brasil, China, India, México, Colombia, Indonesia, Turquía, Rusia.

**[slide 3 — Los estables sin base industrial]**
> 36 países reales, HDI 0.55–0.86. La mayor estabilidad política de los 4 grupos, la manufactura más baja. Jamaica, Mauricio, Mongolia, Botsuana, Fiyi, Bahamas, Seychelles, Namibia.

**[slide 4 — Los rezagados estructurales]**
> 46 países reales, HDI 0.39–0.69. Menor acceso a internet y educación secundaria, mayor mortalidad infantil. Nigeria, Etiopía, Afganistán, Yemen, Haití, Chad, Somalia, Malí.

---

## Notas de producción
- **Ritmo:** cada grupo se anuncia con un cambio de tono ("Grupo uno...", "Grupo dos...") que funciona como el "corte" natural entre slides — no hace falta pausar la voz, el cambio de imagen cae solo en ese punto.
- **Jerarquía visual ya resuelta en las tarjetas:** el número grande + color por grupo (teal, terracota, dorado, púrpura) hace que el espectador identifique en qué parte del carrusel está sin necesidad de leer texto adicional en pantalla.
- **Duración real aproximada:** 65-75 segundos a ritmo natural — es más largo que los cortes de un solo hallazgo (episodios 1 y 3 "clásicos"), porque cubre 4 historias reales, no una. Si necesitas recortar a ~45 seg, la opción más segura es fusionar grupo 2 y 3 en una sola frase de transición ("a medio camino hay dos historias distintas: una de industrialización, otra de estabilidad sin industria") y mostrar ambas tarjetas rápido.
- **CTA final:** una sola vez, al cierre — no repetir "sígueme" entre cada grupo, se siente forzado.
- **Gráficas:** `graficas_kmeans_tiktok/carrusel_1_grupo1.png` a `carrusel_4_grupo4.png`. Regenéralas con `LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 Rscript graficas_4tipos_tiktok.R` (requiere haber corrido antes `analisis_kmeans.R`).

## Variante de hook (A/B, opcional)
> "193 países. Un algoritmo. Cero intuición mía. Esto fue lo que encontró — y el grupo 3 te va a sorprender."
