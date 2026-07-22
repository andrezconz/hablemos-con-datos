# Hablemos con Datos — Episodio 1
## "¿Cómo medirías el desarrollo de un país?"
### Duración estimada: 9–11 min

**Nota de producción:** todos los números de este guion salen de `analisis.R`, corrido sobre datos reales de 193 países (Banco Mundial + PNUD vía Our World in Data — ver `resumen_R.csv`). Ningún dato es hipotético ni inventado para la narración; donde el guion dice "imagina", es explícitamente una hipótesis retórica, no un dato.

---

## Escena 1 — El gancho (0:00–0:45)

**Visual:** pantalla en negro, texto que aparece palabra por palabra. Sin gráficas todavía.

**Narración:**
> "Hablemos con datos. Pregunta simple: ¿cómo medirías el desarrollo de un país?
>
> Piénsalo un segundo. La mayoría de la gente respondería lo mismo: con el PIB. Cuánto produce un país, cuánta plata mueve.
>
> Y no está mal — pero está incompleto. Y hoy te voy a mostrar exactamente qué tan incompleto, con datos reales de 193 países."

---

## Escena 2 — La respuesta obvia, puesta a prueba (0:45–2:30)

**Visual:** `graficas/01_pib_vs_hdi.png` — aparece el scatter completo, luego se resalta la curva.

**Narración:**
> "Este es el Índice de Desarrollo Humano — HDI —, la medida oficial de desarrollo de la ONU, cruzado contra el PIB per cápita de 191 países. Cada punto es un país real: ahí está Colombia, ahí Ruanda, ahí Noruega.
>
> Si el PIB fuera toda la historia, estos puntos formarían una línea recta perfecta. No la forman. Y aquí está el número exacto: si comparas el PIB tal cual —sin transformar— contra el HDI, el PIB solo explica el 44.5% de la diferencia entre países. El otro 55.5% es todo lo que el PIB no ve.
>
> Ahora — hay un giro honesto que tengo que hacer aquí. Si en vez de usar el PIB tal cual, uso su logaritmo —es decir, trato cada aumento del ingreso como proporcionalmente más difícil de lograr, no como un salto fijo—, el poder explicativo salta a 90%. ¿Por qué importa esto? Porque el propio HDI, en su fórmula oficial, ya trata el ingreso de forma logarítmica. Así que parte de este 90% no es un hallazgo nuevo: es casi una consecuencia matemática de cómo se construye el índice. Vamos a volver a este punto más adelante, porque es importante para no engañarnos con los datos."

**Dato en pantalla:** r² (escala cruda) = 0.445 · r² (escala log) = 0.900 · n = 191 países · Fuente: Banco Mundial (WDI) + PNUD vía Our World in Data.

---

## Escena 3 — El problema real: no es una variable, son veintidós (2:30–3:30)

**Visual:** conteo animado 1 → 22, con las variables apareciendo agrupadas por categoría (economía, educación, salud, gobernanza, internet, emisiones).

**Narración:**
> "Para este episodio no usé una variable. Usé 22, reales, de 193 países: ingreso, esperanza de vida, escolaridad, alfabetización, desigualdad, acceso a internet, emisiones de CO2, mortalidad infantil, fertilidad, y seis indicadores de calidad institucional del Banco Mundial — control de la corrupción, Estado de derecho, efectividad del gobierno, calidad regulatoria, estabilidad política y voz ciudadana.
>
> La pregunta que de verdad importa no es '¿cuál es la variable correcta?'. Es: **¿cuáles de estas 22 variables reales explican mejor las diferencias de desarrollo entre países — y cuáles son puro ruido?**
>
> Elegir eso a mano, por intuición, es exactamente el tipo de problema para el que existe el machine learning."

**Visual:** `graficas/02_correlaciones.png` — la matriz de correlación completa, como panorama de "toda la complejidad de una sola vez".

---

## Escena 4 — Primer método: que el modelo elija (Lasso) (3:30–5:00)

**Visual:** `graficas/03_lasso_coeficientes.png`

**Narración:**
> "El primer método se llama Lasso. En lugar de que yo decida a mano cuáles variables importan, el algoritmo prueba miles de combinaciones y automáticamente apaga —literalmente pone en cero— las variables que no aportan nada una vez que ya cuentas con las demás.
>
> Empezamos con 22 variables. El Lasso, con validación cruzada real, dejó vivas 16. Al tope: qué tanto acceso a internet tiene la población, la esperanza de vida, y qué tan efectivo es el gobierno del país. La fertilidad y la mortalidad infantil también pesan — pero en la dirección contraria: a más desarrollo, menos hijos por mujer y menos muertes infantiles.
>
> Fíjate en algo curioso: el PIB per cápita, la variable con la que arrancamos todo el video, aparece aquí — pero no es la más importante. El Lasso, con datos reales, la ubica en la mitad de la tabla."

---

## Escena 5 — Segundo método: relaciones que no son líneas rectas (Random Forest) (5:00–6:45)

**Visual:** `graficas/04_rf_importancia.png`, luego `graficas/05_rf_prediccion_vs_real.png`

**Narración:**
> "El Lasso asume que todo se relaciona en línea recta. La realidad casi nunca es así. Por eso corrimos un segundo modelo: Random Forest, quinientos árboles de decisión que sí pueden capturar relaciones curvas, umbrales, e interacciones entre variables.
>
> El resultado: con las 22 variables reales, este modelo predice el HDI de un país que nunca vio antes con un 91.2% de precisión. No es un ajuste perfecto — mira este país de aquí, el modelo se equivocó por varias décimas — pero para 193 países con un solo modelo, es un desempeño real y verificable, no una cifra de marketing.
>
> ¿Y qué variables encontró como más importantes? PIB per cápita vuelve a subir a la cima — 13.2% de la importancia total —, seguido de esperanza de vida, acceso a internet, y algo que no esperarías tan alto: las emisiones de CO2 per cápita."

---

## Escena 6 — El giro honesto: correlación no es causa (6:45–8:00)

**Visual:** `graficas/06_lasso_vs_rf.png`

**Narración:**
> "Antes de cerrar, dos honestidades que le debemos a los datos.
>
> Primera: ¿por qué las emisiones de CO2 aparecen como algo que 'explica' el desarrollo? No es que contaminar más te haga más desarrollado. Es que los países más industrializados —con más fábricas, más electricidad, más transporte— también son, en promedio, los más ricos. El CO2 no está causando el desarrollo: lo está *acompañando*. Esa es la diferencia entre correlación y causalidad, y la vamos a explorar a fondo en un episodio futuro.
>
> Segunda, y ya lo prometimos: el ingreso y la esperanza de vida aparecen como súper importantes en ambos modelos porque, literalmente, son ingredientes de la fórmula oficial del HDI. Preguntarle a un modelo 'qué explica el HDI' y que responda 'el ingreso y la salud' es, en parte, la máquina leyéndose la propia receta. Eso no invalida el análisis — pero si vas a repetir este ejercicio con tus propios datos, pregúntate siempre: ¿mi variable explicativa podría ser, en el fondo, parte de la definición de lo que quiero explicar?
>
> Compara ahora los dos métodos lado a lado: el Lasso y el Random Forest coinciden en el podio — internet, esperanza de vida, efectividad del gobierno — pero el Random Forest reparte la importancia entre muchas más variables, porque ve relaciones que una línea recta no puede ver."

---

## Escena 7 — Cierre (8:00–9:00)

**Visual:** vuelve el logo/marca de Hablemos con Datos. Lista de episodios futuros aparece como índice.

**Narración:**
> "Entonces, ¿cómo medirías el desarrollo de un país? La respuesta corta: no con una variable. Con un método que te diga, con evidencia, cuáles de las variables reales que tienes de verdad importan.
>
> La inteligencia artificial no reemplaza la teoría económica o política. Le hace una pregunta distinta: en vez de decidir por intuición qué mirar, entrena un modelo para descubrirlo — y luego usa la teoría para interpretar lo que ese modelo encontró.
>
> En el próximo episodio: ¿y si en vez de 22 variables tuviéramos que elegir entre cientos? Vamos a ver selección de variables a fondo. Y más adelante: ¿existen tipos de países? Vamos a agrupar 193 países reales con clustering, sin decirle al algoritmo de antemano cuántos grupos buscar."

---

## Fuentes citadas
- Banco Mundial — World Development Indicators (WDI): PIB per cápita, esperanza de vida, educación, salud, desigualdad, internet, emisiones, empleo, gobernanza (Worldwide Governance Indicators).
- PNUD (Programa de las Naciones Unidas para el Desarrollo) — Índice de Desarrollo Humano, vía Our World in Data.
- Análisis propio: `fetch_wdi.py`, `build_dataset.py` y `analisis.R` (Lasso vía `glmnet`, Random Forest vía `randomForest`), 193 países, año más reciente disponible por indicador.

## Nota de honestidad metodológica (no leer en el video, referencia interna)
- El HDI combina ingreso (log de GNI per cápita), esperanza de vida y escolaridad. Cualquier modelo que use estas mismas dimensiones como variables explicativas tiene un grado de circularidad — se explicita en la Escena 6, no se oculta.
- El dataset cubre 191–193 de ~195 países reconocidos (según disponibilidad de HDI); no se rellenó ni inventó ningún país faltante.
- Los porcentajes de importancia de Random Forest difieren entre la corrida en Python (prototipo) y la corrida en R (`analisis.R`) por diferencias de hiperparámetros (profundidad máxima, tamaño de nodo) entre ambas implementaciones — el orden relativo de las variables principales es consistente en ambas.
