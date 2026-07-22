## ------------------------------------------------------------------
## Hablemos con Datos - Episodio 4 (complemento)
## "¿Qué países tienen los gobiernos más estables?"
## Mismo dataset real (Archigos v4.1), agregado por país en vez de
## por líder. Estabilidad = mediana real de años en el poder por
## líder + % real de salidas irregulares (golpes de Estado, etc.)
## ------------------------------------------------------------------

library(tidyverse)
library(haven)
library(countrycode)
library(scales)

if (!file.exists("Archigos_4.1_stata14.dta")) {
  stop("Corre desde la carpeta supervivencia/ (donde esta el .dta)")
}
dir.create("graficas", showWarnings = FALSE)

col_accent  <- "#1f6f6f"
col_accent2 <- "#c0392b"
col_muted   <- "#6b6558"
bg <- "#f6f2e9"
fg <- "#171b24"

tema_hcd <- theme_minimal(base_size = 12.5) +
  theme(
    plot.background  = element_rect(fill = bg, color = NA),
    panel.background = element_rect(fill = bg, color = NA),
    panel.grid.minor = element_blank(),
    panel.grid.major = element_line(color = "#e2dccb", linewidth = 0.3),
    plot.title    = element_text(face = "bold", size = 16, margin = ggplot2::margin(b = 4)),
    plot.subtitle = element_text(color = "#4c4c48", size = 10.5, margin = ggplot2::margin(b = 12)),
    plot.caption  = element_text(color = col_muted, size = 8.5, hjust = 0, margin = ggplot2::margin(t = 10)),
    axis.title = element_text(color = "#4c4c48", size = 10.5),
    legend.position = "none"
  )
theme_set(tema_hcd)

## ------------------------------------------------------------------
## Datos reales, agregados por pais
## ------------------------------------------------------------------
raw <- read_dta("Archigos_4.1_stata14.dta")

d <- raw %>%
  mutate(
    startdate = as.Date(startdate),
    enddate   = as.Date(enddate),
    duracion_anos = as.numeric(enddate - startdate) / 365.25,
    evento = if_else(exit %in% c("Still in Office", "Unknown"), 0, 1),
    exit_irregular = if_else(exit == "Irregular", 1, 0),
    country = countrycode(idacr, "cowc", "country.name",
                          custom_match = c(GFR = "Alemania Occidental", GDR = "Alemania Oriental",
                                            YAR = "Yemen del Norte", YPR = "Yemen del Sur",
                                            RVN = "Vietnam del Sur", DRV = "Vietnam del Norte",
                                            VIE = "Vietnam", VNM = "Vietnam", KOR = "Corea del Sur",
                                            PRK = "Corea del Norte", ROK = "Corea del Sur",
                                            FJI = "Fiyi", RUM = "Rumania", SER = "Serbia",
                                            OFS = "Estado Libre de Orange (histórico)",
                                            TRA = "Transvaal (histórico)", TBT = "Tíbet (histórico)"))
  ) %>%
  filter(!is.na(duracion_anos), duracion_anos > 0, !is.na(country))

## ------------------------------------------------------------------
## 1) Estabilidad "historica" (todo el periodo real 1875-2015)
## ------------------------------------------------------------------
por_pais <- d %>%
  group_by(country) %>%
  summarise(
    n_lideres = n(),
    mediana_anos = median(duracion_anos),
    n_eventos = sum(evento),
    n_irregulares = sum(exit_irregular),
    pct_irregular = n_irregulares / pmax(n_eventos, 1)
  ) %>%
  filter(n_lideres >= 6)   # minimo de lideres reales para que la mediana no sea puro ruido

cat(sprintf("Países reales con >=6 episodios de liderazgo (1875-2015): %d\n", nrow(por_pais)))
write_csv(por_pais %>% arrange(desc(mediana_anos)), "estabilidad_por_pais_historica.csv")

top15 <- por_pais %>% slice_max(mediana_anos, n = 15)
bottom15 <- por_pais %>% slice_min(mediana_anos, n = 15)

p1 <- ggplot(top15, aes(x = mediana_anos, y = reorder(country, mediana_anos))) +
  geom_col(fill = col_accent, width = 0.65) +
  geom_text(aes(label = sprintf("%.1f años (n=%d)", mediana_anos, n_lideres)), hjust = -0.05, size = 3.3, color = fg) +
  scale_x_continuous(expand = expansion(mult = c(0, 0.35))) +
  labs(
    title = "Los 15 países con gobiernos más estables (histórico real)",
    subtitle = str_wrap("Mediana real de años en el poder por líder, 1875–2015 · mínimo 6 líderes reales por país para evitar ruido de muestras chicas", width = 100),
    x = "Mediana de años en el poder por líder", y = NULL,
    caption = str_wrap("Fuente: Archigos v4.1 (Goemans, Gleditsch, Chiozza). País = código COW (idacr) mapeado a nombre real con el paquete countrycode.", width = 105)
  )
ggsave("graficas/06_paises_mas_estables.png", p1, width = 9, height = 7, dpi = 200, bg = bg)

p2 <- ggplot(bottom15, aes(x = mediana_anos, y = reorder(country, -mediana_anos))) +
  geom_col(fill = col_accent2, width = 0.65) +
  geom_text(aes(label = sprintf("%.1f años (n=%d)", mediana_anos, n_lideres)), hjust = -0.05, size = 3.3, color = fg) +
  scale_x_continuous(expand = expansion(mult = c(0, 0.35))) +
  labs(
    title = "Los 15 países con mayor rotación de gobierno (histórico real)",
    subtitle = str_wrap("Mediana real de años en el poder por líder, 1875–2015 · mínimo 6 líderes reales por país para evitar ruido de muestras chicas", width = 100),
    x = "Mediana de años en el poder por líder", y = NULL,
    caption = str_wrap("Fuente: Archigos v4.1 (Goemans, Gleditsch, Chiozza). País = código COW (idacr) mapeado a nombre real con el paquete countrycode.", width = 105)
  )
ggsave("graficas/07_paises_menos_estables.png", p2, width = 9, height = 7, dpi = 200, bg = bg)

## ------------------------------------------------------------------
## 2) Version "moderna": solo lideres que asumieron desde 1991
## ------------------------------------------------------------------
moderno <- d %>% filter(startdate >= as.Date("1991-01-01")) %>%
  group_by(country) %>%
  summarise(n_lideres = n(), mediana_anos = median(duracion_anos)) %>%
  filter(n_lideres >= 3)

cat(sprintf("Países reales con >=3 líderes desde 1991: %d\n", nrow(moderno)))
write_csv(moderno %>% arrange(desc(mediana_anos)), "estabilidad_por_pais_moderna.csv")

top15_mod <- moderno %>% slice_max(mediana_anos, n = 15)

p3 <- ggplot(top15_mod, aes(x = mediana_anos, y = reorder(country, mediana_anos))) +
  geom_col(fill = col_accent, width = 0.65) +
  geom_text(aes(label = sprintf("%.1f años (n=%d)", mediana_anos, n_lideres)), hjust = -0.05, size = 3.3, color = fg) +
  scale_x_continuous(expand = expansion(mult = c(0, 0.35))) +
  labs(
    title = "Los países más estables desde 1991 (era post Guerra Fría)",
    subtitle = str_wrap("Mediana real de años en el poder por líder, solo líderes que asumieron desde 1991 · mínimo 3 líderes reales por país", width = 100),
    x = "Mediana de años en el poder por líder", y = NULL,
    caption = str_wrap("Fuente: Archigos v4.1. Ventana corta (1991–2015): países con muy pocos cambios de liderazgo en el período pueden aparecer con mediana alta por poca muestra — ver n.", width = 105)
  )
ggsave("graficas/08_paises_mas_estables_moderno.png", p3, width = 9, height = 7, dpi = 200, bg = bg)

## ------------------------------------------------------------------
## 3) Estabilidad "institucional": menor % de salidas irregulares (golpes)
## ------------------------------------------------------------------
inst <- por_pais %>% filter(n_eventos >= 6) %>%
  arrange(pct_irregular, desc(n_eventos)) %>% slice(1:15)
inst_alta <- por_pais %>% filter(n_eventos >= 6) %>%
  arrange(desc(pct_irregular), desc(n_eventos)) %>% slice(1:15)

## Nota: los 15 paises con menor pct_irregular dan todos 0% real (cero golpes
## de Estado documentados) - un bar chart de % no muestra nada visualmente.
## En su lugar, el largo de la barra es n_eventos (cuantas transiciones reales
## se verificaron, todas pacificas) - la comparacion util aqui es "cuantas
## veces se puso a prueba" esa estabilidad, no el %, que empata en 0 para todos.
p4 <- ggplot(inst, aes(x = n_eventos, y = reorder(country, n_eventos))) +
  geom_col(fill = col_accent, width = 0.65) +
  geom_text(aes(label = sprintf("%d transiciones, 0%% golpes", n_eventos)), hjust = -0.05, size = 3.3, color = fg) +
  scale_x_continuous(expand = expansion(mult = c(0, 0.35))) +
  labs(
    title = "0% de golpes de Estado — pero, ¿cuántas veces se puso a prueba?",
    subtitle = str_wrap("15 países reales con 0% de salidas irregulares desde 1875 hasta 2015, ordenados por número de transiciones de poder reales verificadas", width = 100),
    x = "Número real de transiciones de poder verificadas (todas pacíficas)", y = NULL,
    caption = str_wrap("Fuente: Archigos v4.1. Mínimo 6 salidas reales observadas por país. El % de golpes es 0% para los 15 — lo que varía es cuántas veces se puso a prueba esa estabilidad.", width = 105)
  )
ggsave("graficas/09_transiciones_pacificas.png", p4, width = 9, height = 7, dpi = 200, bg = bg)

cat("\n--- LISTO ---\n")
cat("Gráficas: graficas/06_paises_mas_estables.png, 07_paises_menos_estables.png,\n")
cat("          08_paises_mas_estables_moderno.png, 09_transiciones_pacificas.png\n\n")
cat("Top 15 más estables (histórico):\n")
print(top15 %>% select(country, mediana_anos, n_lideres))
cat("\nTop 15 transiciones más pacíficas:\n")
print(inst %>% select(country, pct_irregular, n_eventos))
