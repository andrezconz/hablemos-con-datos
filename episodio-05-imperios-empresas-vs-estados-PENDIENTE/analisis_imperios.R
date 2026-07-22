## ------------------------------------------------------------------
## Hablemos con Datos - Episodio 4 (cierre ampliado)
## "Cuanto duran los imperios" + "el proceso de fragmentacion"
##
## IMPORTANTE (leer antes de usar): a diferencia de Archigos (episodio 4,
## parte 1), esto NO es un dataset academico estructurado con una sola
## fuente primaria. Son fechas de inicio/fin de consenso historiografico
## MAYORITARIO, compiladas a mano - el inicio/fin de un imperio es una
## decision de interpretacion historica, no un hecho administrativo like
## la fecha de asuncion de un lider. Se declara explicitamente en el
## guion que esta pieza tiene menor rigor evidencial que el resto del
## episodio, y no se presenta con el mismo nivel de certeza.
## ------------------------------------------------------------------

library(tidyverse)
library(scales)

dir.create("graficas", showWarnings = FALSE)

col_accent  <- "#1f6f6f"
col_accent2 <- "#c0392b"
col_gold    <- "#ab8321"
col_purple  <- "#6b5b95"
col_muted   <- "#6b6558"
bg <- "#f6f2e9"
fg <- "#171b24"

tema_hcd <- theme_minimal(base_size = 13) +
  theme(
    plot.background  = element_rect(fill = bg, color = NA),
    panel.background = element_rect(fill = bg, color = NA),
    panel.grid.minor = element_blank(),
    panel.grid.major = element_line(color = "#e2dccb", linewidth = 0.3),
    plot.title    = element_text(face = "bold", size = 16, margin = ggplot2::margin(b = 4)),
    plot.subtitle = element_text(color = "#4c4c48", size = 11, margin = ggplot2::margin(b = 12)),
    plot.caption  = element_text(color = col_muted, size = 8.5, hjust = 0, margin = ggplot2::margin(t = 10)),
    axis.title = element_text(color = "#4c4c48", size = 10.5),
    legend.position = "none"
  )
theme_set(tema_hcd)

## ------------------------------------------------------------------
## Compilacion historica de imperios (consenso mayoritario, no dataset unico)
## ------------------------------------------------------------------
imperios <- tribble(
  ~imperio, ~inicio, ~fin, ~nota,
  "Imperio bizantino (romano de Oriente)", 330, 1453, "Caída de Constantinopla",
  "Imperio otomano", 1299, 1922, "Abolición del sultanato",
  "Sacro Imperio Romano Germánico", 962, 1806, "Disolución napoleónica",
  "Imperio portugués", 1415, 1999, "Devolución de Macao",
  "Imperio romano (Occidente)", -27, 476, "Deposición de Rómulo Augústulo",
  "Imperio británico", 1583, 1997, "Devolución de Hong Kong",
  "Imperio español", 1492, 1898, "Guerra hispano-estadounidense",
  "Dinastía Qing (China imperial)", 1644, 1912, "Revolución Xinhai",
  "Imperio mongol (unificado)", 1206, 1368, "Caída de la dinastía Yuan",
  "Imperio ruso", 1721, 1917, "Revolución de febrero",
  "Imperio francés (2do, colonial)", 1830, 1962, "Independencia de Argelia",
  "Austria-Hungría", 1867, 1918, "Derrota en la Primera Guerra Mundial",
  "Unión Soviética", 1922, 1991, "Disolución formal",
  "Yugoslavia (RFS)", 1945, 1992, "Inicio de las guerras de disolución"
) %>%
  mutate(duracion = fin - inicio) %>%
  arrange(desc(duracion))

write_csv(imperios, "imperios_compilacion_historica.csv")

p1 <- ggplot(imperios, aes(x = duracion, y = reorder(imperio, duracion))) +
  geom_col(fill = col_accent, width = 0.65) +
  geom_text(aes(label = paste0(duracion, " años")), hjust = -0.1, size = 3.4, color = fg) +
  scale_x_continuous(expand = expansion(mult = c(0, 0.18))) +
  labs(
    title = "¿Cuánto duran los imperios?",
    subtitle = str_wrap("Compilación histórica de 14 imperios — consenso historiográfico mayoritario, no un dataset académico único", width = 95),
    x = "Años de existencia (fin − inicio, por consenso mayoritario)", y = NULL,
    caption = str_wrap("Nota: a diferencia de los datos de Archigos usados antes en este episodio, estas fechas son interpretaciones historiográficas, no hechos administrativos — distintos historiadores proponen inicios/fines alternativos para varios de estos imperios.", width = 105)
  )
ggsave("graficas/01_duracion_imperios.png", p1, width = 9.5, height = 7, dpi = 200, bg = bg)

## ------------------------------------------------------------------
## Fragmentacion: casos del siglo XX con conteo de estados sucesores
## bien documentado (evitamos forzar un numero para colapsos graduales
## de siglos, como Roma u Otomano, donde "cuantos estados sucesores"
## no tiene una respuesta unica y verificable)
## ------------------------------------------------------------------
fragmentacion <- tribble(
  ~imperio, ~anio_colapso, ~n_estados_sucesores, ~ejemplos,
  "Austria-Hungría", 1918, 4, "Austria, Hungría, Checoslovaquia, Yugoslavia (+ territorio a Polonia, Rumania, Italia)",
  "Imperio ruso", 1917, 3, "Rusia (RSFSR), Ucrania, Bielorrusia declaran independencia (proceso, no todas se consolidan de inmediato)",
  "Unión Soviética", 1991, 15, "Rusia, Ucrania, Bielorrusia, Kazajistán, Uzbekistán... (15 repúblicas, conteo exacto y documentado)",
  "Yugoslavia (RFS)", 1992, 6, "Eslovenia, Croacia, Bosnia, Serbia, Montenegro, Macedonia del Norte (+ Kosovo en 2008)"
)
write_csv(fragmentacion, "fragmentacion_casos_siglo_xx.csv")

p2 <- ggplot(fragmentacion, aes(x = n_estados_sucesores, y = reorder(imperio, n_estados_sucesores))) +
  geom_col(fill = col_accent2, width = 0.6) +
  geom_text(aes(label = paste0(n_estados_sucesores, " estados · ", anio_colapso)), hjust = -0.08, size = 3.5, color = fg) +
  scale_x_continuous(expand = expansion(mult = c(0, 0.35)), breaks = pretty_breaks()) +
  labs(
    title = "Cuando un imperio colapsa, ¿en cuántos países se parte?",
    subtitle = str_wrap("4 casos del siglo XX con conteo de estados sucesores bien documentado (no todos los colapsos históricos tienen un número único y verificable)", width = 95),
    x = "Número de estados sucesores directos", y = NULL,
    caption = "Se excluyen colapsos graduales de siglos (Roma, Otomano) donde 'cuántos estados sucesores' no admite una única respuesta verificable."
  )
ggsave("graficas/02_fragmentacion_casos.png", p2, width = 9.5, height = 5.5, dpi = 200, bg = bg)

cat("Listo. Ver graficas/01_duracion_imperios.png y 02_fragmentacion_casos.png\n")
print(imperios %>% select(imperio, inicio, fin, duracion))
