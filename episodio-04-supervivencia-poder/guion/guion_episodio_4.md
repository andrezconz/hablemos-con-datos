# Hablemos con Datos — Episodio 4
## "¿Cuánto dura un gobierno en el poder?" (+ estabilidad por país, imperios y fragmentación)
### Duración estimada: 15–17 min

**Nota de producción:** los números de las Escenas 1–8 salen de `analisis_supervivencia.R` y `analisis_estabilidad_por_pais.R`, corridos sobre Archigos v4.1 (Goemans, Gleditsch, Chiozza) — 3.402 episodios de liderazgo reales, 188 países, 1875–2015, descargado directo de la fuente académica (Universidad de Rochester). Los de las Escenas 9–10 salen de `imperios_y_empresas/analisis_imperios.R` — ver la nota de rigor evidencial distinta en la Escena 9, y las fuentes completas al final del guion.

**Nota de alcance:** este episodio se queda solo en el análisis del dataset de temporalidad (líderes, países, imperios). La comparación de empresas vs. estados, que originalmente iba al cierre de este video, se mueve a un episodio aparte — merece su propio desarrollo, no un cierre apurado.

---

## Escena 1 — El gancho (0:00–0:40)

**Visual:** pantalla en negro, texto que aparece palabra por palabra.

**Narración:**
> "¿Cuánto dura, en promedio, un líder en el poder? Piensa un número.
>
> La mayoría dice diez años, veinte, 'depende del país'. La respuesta real, calculada sobre 3.402 líderes de 188 países desde 1875, es mucho más chica de lo que crees. Hoy vamos a usar una técnica que casi nadie explica en español — análisis de supervivencia — para responder esto con datos reales, no con intuición."

---

## Escena 2 — Qué es 'supervivencia' aquí (0:40–1:50)

**Visual:** `graficas/01_supervivencia_global.png`

**Narración:**
> "El análisis de supervivencia se inventó para medicina — cuánto vive un paciente después de un diagnóstico —, pero funciona para cualquier cosa que tiene un inicio y, eventualmente, un final: un matrimonio, una empresa, un gobierno.
>
> Aquí cada línea es un líder real que empieza en el 100% —recién llegado al poder— y la curva baja cada vez que alguien, en algún país, deja el cargo. Hay un detalle técnico importante: algunos líderes seguían en el poder cuando termina el dataset, en 2015. A esos no los contamos como 'fracasos' ni les inventamos una fecha de salida — se los marca como 'censurados', y el modelo los usa parcialmente, hasta donde sí sabemos.
>
> Y el resultado: la mediana real de tiempo en el poder es de 2.2 años. La mitad de todos los líderes de los últimos 150 años no llegó a cumplir su segundo aniversario en el cargo."

**Dato en pantalla:** mediana real = 2.2 años · n = 3.402 episodios de liderazgo · 188 países.

---

## Escena 3 — ¿Cómo llegaste al poder define cuánto te quedas? (1:50–3:30)

**Visual:** `graficas/02_supervivencia_tipo_entrada.png`

**Narración:**
> "La hipótesis obvia: si tomas el poder por un golpe de Estado, deberías durar menos que alguien que llegó por la vía regular — elección, sucesión constitucional. Vamos a probarlo con los datos reales, no con la intuición.
>
> Estas son las tres curvas: entrada regular, entrada irregular —golpes de Estado y tomas de poder fuera de las reglas— e imposición por una potencia extranjera. Y aquí está el resultado incómodo: **no hay diferencia estadísticamente significativa entre las tres** — el test de log-rank da p=0.59, muy lejos de cualquier umbral convencional.
>
> Esto no significa que cómo llegas al poder no importe para nada. Significa que, solo mirando cuánto tiempo te quedas, el dato real no confirma la intuición fácil. Vamos a volver a esto con un modelo más completo."

---

## Escena 4 — Género: un no-hallazgo, mostrado sin maquillaje (3:30–4:40)

**Visual:** `graficas/03_supervivencia_genero.png`

**Narración:**
> "De los 3.402 líderes en el dataset, solo 76 son mujeres. Con una muestra así de chica, cualquier diferencia que aparezca en la curva hay que mirarla con desconfianza — y por eso las bandas de confianza de las mujeres son mucho más anchas.
>
> El test real da p=0.16 — no significativo. La curva de las mujeres parece estar un poco por encima en los primeros años, pero con este tamaño de muestra no podemos afirmar que sea un patrón real y no ruido estadístico. Lo mostramos así, sin forzar una conclusión que los datos no sostienen."

---

## Escena 5 — El modelo completo: qué sí importa (4:40–7:00)

**Visual:** `graficas/04_cox_hazard_ratios.png`

**Narración:**
> "Ahora juntamos todo en un solo modelo — regresión de Cox, el estándar para este tipo de preguntas — que controla varias variables al mismo tiempo. Cada punto es un 'hazard ratio': más de 1 significa mayor riesgo de dejar el poder antes; menos de 1, mayor probabilidad de aguantar.
>
> El hallazgo más fuerte del episodio: **repetir en el cargo aumenta 31% el riesgo de una salida temprana**, con altísima significancia estadística. Un líder que ya gobernó antes y vuelve, en promedio, dura menos la segunda vez que la primera — quizás porque vuelve en un momento de crisis, quizás porque ya gastó capital político. Los datos no dicen por qué, solo que pasa, consistentemente, en 150 años de historia.
>
> También confirmamos algo real sobre la época: haber asumido el poder después de 1945, sea en la Guerra Fría o después, reduce el riesgo de salida temprana comparado con antes de 1945 — los gobiernos del siglo XX y XXI, en promedio, duran más que los de finales del XIX y principios del XX."

---

## Escena 6 — La honestidad que casi nadie muestra (7:00–8:30)

**Visual:** vuelve a mostrar `graficas/04_cox_hazard_ratios.png`, esta vez con foco en el pie de página.

**Narración:**
> "Aquí viene el momento incómodo que la mayoría de los videos de estadística en YouTube se saltan. El modelo de Cox tiene un supuesto de fondo: que el efecto de cada variable es constante en el tiempo — 'riesgos proporcionales'. Lo probamos, formalmente, con una prueba llamada cox.zph.
>
> El resultado real: **el supuesto no se cumple, para ninguna de las variables del modelo.** ¿Qué significa esto en la práctica? Que los hazard ratios que acabas de ver no son un efecto fijo — son un promedio a lo largo del tiempo de un efecto que en realidad cambia. Repetir en el cargo puede pesar distinto en el año 1 que en el año 10 de vuelta al poder.
>
> No estamos escondiendo esto. Lo estamos mostrando porque es, literalmente, el tipo de matiz que separa un análisis real de un gráfico bonito con un número inventado de confianza."

---

## Escena 7 — ¿Los gobiernos duran más hoy? (8:30–9:45)

**Visual:** `graficas/05_supervivencia_por_era.png`

**Narración:**
> "Última pregunta: ¿el mundo se volvió más o menos estable? La mediana real antes de 1945 era de 1.5 años. En la Guerra Fría subió a 2.7. Después de 1991, 3 años. Los gobiernos de las últimas tres décadas, en promedio, duran el doble que los de hace cien años — un hallazgo que contradice la sensación de inestabilidad política constante que domina las noticias."

---

## Escena 8 — ¿Qué países tienen los gobiernos más estables? (9:45–12:15)

**Visual:** `graficas/06_paises_mas_estables.png`

**Narración:**
> "Bajemos del promedio mundial a países concretos. Si medimos estabilidad como 'cuántos años dura, en mediana, cada líder', el top histórico real —con al menos 6 líderes por país, para no confundir estabilidad con poca muestra— lo encabezan Kuwait, Rusia y Arabia Saudita, todos por encima de 11 años de mediana.
>
> Antes de celebrar esto: hay que leerlo con cuidado. La mayoría de los países en este top son monarquías o sistemas con baja alternancia real de poder. Mandatos largos no son lo mismo que instituciones sanas — a veces es exactamente lo contrario."

**Visual:** `graficas/07_paises_menos_estables.png`

> "En el otro extremo, mediana de un año o menos: Vietnam del Sur, Grecia, Azerbaiyán, España, Francia. Y aquí aparece algo que parece una contradicción y no lo es."

**Visual:** `graficas/09_transiciones_pacificas.png`

> "Suiza tiene una mediana de apenas 1 año en el poder — de las rotaciones más rápidas del planeta. Pero también tiene 140 transiciones de poder documentadas, y ninguna, ni una sola, fue un golpe de Estado. ¿Cómo es posible? Porque la presidencia de la Confederación Suiza rota cada año por diseño constitucional — el país cambia de presidente constantemente, pero siempre de la misma manera, prevista, aburrida, pacífica.
>
> Ese es el punto real del episodio en una sola imagen: 'estabilidad' no es una sola cosa. Puede significar 'el mismo líder se queda mucho tiempo', o puede significar 'el poder cambia todo el tiempo, pero siempre en paz'. Suiza y Francia —también con cero golpes en más de cien transiciones— son el ejemplo perfecto de la segunda definición, no la primera."

---

## Escena 9 — Zoom out: ¿y los imperios? (12:15–14:00)

**Visual:** `imperios_y_empresas/graficas/01_duracion_imperios.png`

**Narración:**
> "Todo lo que vimos hasta ahora son líderes individuales. Démosle un zoom out: ¿y los imperios, las estructuras de poder que duran varias generaciones?
>
> Aquí hay que ser honestos sobre el tipo de dato distinto que estamos usando. Archigos, la base que usamos toda la primera mitad del episodio, tiene fechas administrativas exactas — el día en que alguien asumió, el día en que salió. Un imperio no tiene eso. Cuándo 'empieza' o 'termina' el Sacro Imperio Romano Germánico es, en buena parte, una decisión de interpretación histórica, no un hecho. Por eso esto es una compilación de consenso historiográfico mayoritario — catorce imperios bien documentados —, no un dataset académico único como el de antes. Te lo decimos explícitamente para que sepas exactamente qué tan sólido es cada número que ves.
>
> Con esa salvedad: el imperio bizantino duró 1.123 años. El Sacro Imperio Romano Germánico, 844. En el otro extremo, Yugoslavia, apenas 47. La escala de tiempo de las estructuras de poder es completamente distinta a la de un solo líder — pero, igual que los líderes, todas terminan."

---

## Escena 10 — El proceso de fragmentación (14:00–15:30)

**Visual:** `imperios_y_empresas/graficas/02_fragmentacion_casos.png`

**Narración:**
> "¿Y cuando un imperio colapsa, en cuántos países se parte? Aquí también hay que ser cuidadosos: para colapsos graduales de siglos —Roma, el Otomano— no existe un número único y verificable de 'estados sucesores', porque el proceso tomó generaciones y se mezcló con otras potencias.
>
> Pero hay cuatro casos del siglo veinte donde el conteo sí es exacto y bien documentado. La Unión Soviética, en 1991, se partió en 15 repúblicas de un día para otro. Yugoslavia, en 6. Austria-Hungría, en 4, tras perder la Primera Guerra Mundial. El patrón real: cuando la fragmentación es rápida y política —no un declive lento de siglos—, el número de países nuevos se puede contar, y es sorprendentemente alto en relación con lo que era, en el papel, un solo Estado."

---

## Escena 11 — Cierre (15:30–16:15)

**Visual:** vuelve el logo/marca. Índice de próximos episodios.

**Narración:**
> "¿Cuánto dura un gobierno? En mediana, 2.2 años. ¿Qué país es más estable? Depende de qué pregunta le hagas al dato — Suiza es, a la vez, uno de los de mayor rotación y uno de los más pacíficos del mundo. ¿Un imperio? Depende del imperio, y depende de qué historiador le preguntes.
>
> La próxima vez que veas un modelo estadístico sin que te digan si sus supuestos se cumplen, o un dato histórico sin que te digan qué tan sólida es la fuente, pregúntate qué te están escondiendo. Nosotros no escondemos nada — por eso hablamos con datos.
>
> En el próximo episodio: si un país tiene un gobierno, y una empresa tiene un balance, ¿quién pesa más? Comparamos robustez económica real entre estados y las corporaciones más grandes del mundo."

---

## Fuentes citadas
- Archigos: A Data Set on Leaders 1875–2015, versión 4.1 — H. E. Goemans, Kristian Skrede Gleditsch, Giacomo Chiozza. Universidad de Rochester (https://www.rochester.edu/college/faculty/hgoemans/data.htm).
- Análisis propio: `analisis_supervivencia.R` — Kaplan-Meier y regresión de Cox (paquete `survival` de R), validación con `cox.zph`. 3.402 episodios de liderazgo reales, 188 países.
- Estabilidad por país (Escena 8): `analisis_estabilidad_por_pais.R` — agregación real de Archigos v4.1 por país (código COW/idacr, mapeado a nombre real con el paquete `countrycode`). Ver `estabilidad_por_pais_historica.csv` y `estabilidad_por_pais_moderna.csv`.
- Duración de imperios (Escena 9): compilación histórica propia de consenso historiográfico mayoritario, 14 casos — ver `imperios_y_empresas/imperios_compilacion_historica.csv` para las fechas exactas usadas y su justificación (evento de inicio/fin de cada imperio).
- Fragmentación (Escena 10): `imperios_y_empresas/fragmentacion_casos_siglo_xx.csv` — 4 casos del siglo XX con conteo de estados sucesores documentado.
- **Pendiente para el próximo episodio:** comparación empresas vs. estados — ya construida y verificada (`imperios_y_empresas/analisis_empresas_vs_estados.R`, PIB real del Banco Mundial vs. ingresos reales de Fortune Global 500 2025 / SEC 10-K de Apple), pero se retira de este guion por decisión del equipo — merece su propio episodio, no un cierre apurado.

## Nota de honestidad metodológica (no leer en el video, referencia interna)
- El evento se define como "salida real del cargo" (cualquier tipo: regular, irregular, muerte natural, etc.); la censura aplica solo a quienes seguían en el cargo al cierre del dataset (2015) o cuyo desenlace es "Unknown" (2 casos, excluidos).
- El log-rank test de tipo de entrada (p=0.59) y de género (p=0.16) son resultados reales de no-significancia — no se ocultaron ni se intentó forzar un p<0.05 probando variantes de la variable.
- El supuesto de riesgos proporcionales del modelo de Cox se viola para las 4 covariables (cox.zph, p<0.05 en todas, incluyendo GLOBAL p=4.4e-16) — esto se comunica explícitamente en el guion (Escena 6), no se omite pese a debilitar la limpieza narrativa del hallazgo.
- Los hazard ratios reportados deben leerse, por tanto, como efectos promedio en el tiempo de seguimiento, no como efectos constantes — matiz que se explica en la Escena 6.
- **Estabilidad por país (Escena 8):** la mediana por país usa TODOS los episodios de liderazgo observados 1875–2015 (o desde 1991 en el corte "moderno"), incluyendo censurados — no es una curva de Kaplan-Meier por país (con n=6-15 líderes por país, un KM individual sería demasiado ruidoso). Se aplicó un mínimo de 6 líderes reales (histórico) o 3 (corte moderno) para evitar que países con muy pocos casos dominen el ranking por azar. El corte "moderno" (Escena 8, gráfica 08) tiene el problema explícito de que una ventana de 24 años con el mínimo de 3 líderes produce medianas mecánicamente altas (~8 años) para casi cualquier país — se usa con ese caveat, no como hallazgo fuerte.
- El hallazgo de Suiza/Francia (mayor rotación + cero golpes) no es una selección conveniente: son los dos países con más transiciones de poder documentadas en todo el dataset (140 y 117 respectivamente) y ambos con 0% de salidas irregulares — el patrón es robusto, no un caso aislado de muestra chica.
- **Imperios (Escena 9):** a diferencia de Archigos, esto NO es un dataset académico con una fuente primaria única. Son fechas de inicio/fin de consenso historiográfico mayoritario, compiladas a mano por el equipo del canal — el guion lo declara explícitamente en pantalla, no solo en esta nota interna. Varios historiadores proponen fechas alternativas para varios de estos imperios (p. ej., el fin del Imperio español a veces se fecha en 1975-76 con la retirada del Sahara Occidental, no 1898).
- **Fragmentación (Escena 10):** se limitó deliberadamente a 4 casos del siglo XX donde el conteo de estados sucesores es exacto y no está en disputa. Se excluyeron a propósito los colapsos graduales (Roma, Otomano) donde forzar un número único de "estados sucesores" habría sido una simplificación engañosa.
