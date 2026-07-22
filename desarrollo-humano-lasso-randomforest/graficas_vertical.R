## ------------------------------------------------------------------
## Version vertical (9:16) para redes
## "¿Cómo medirías el desarrollo de un país?"
## Reusa el mismo dataset real de 193 paises. No recalcula nada nuevo,
## solo reformatea para formato movil.
## ------------------------------------------------------------------

library(tidyverse)
library(scales)
library(ggrepel)
library(jsonlite)

if (!file.exists("desarrollo_paises_real.csv")) {
  stop("Corre este script desde la carpeta desarrollo-humano-lasso-randomforest/")
}

dir.create("graficas_vertical", showWarnings = FALSE)

df <- read_csv("desarrollo_paises_real.csv", show_col_types = FALSE)
res <- fromJSON("resultados_ml.json")

## Paleta (misma que analisis.R) ------------------------------------
col_accent  <- "#1f6f6f"
col_accent2 <- "#c0392b"
col_muted   <- "#6b6558"
bg          <- "#f6f2e9"     # fondo claro, tono cálido (crema)
fg          <- "#171b24"

# dimensiones verticales estandar 1080x1920px -> a 150dpi = 7.2 x 12.8 in
W <- 7.2; H <- 12.8; DPI <- 150

tema_vertical <- theme_minimal(base_size = 26) +
  theme(
    plot.background  = element_rect(fill = bg, color = NA),
    panel.background = element_rect(fill = bg, color = NA),
    panel.grid.minor = element_blank(),
    panel.grid.major = element_line(color = "#e2dccb", linewidth = 0.4),
    plot.title    = element_text(face = "bold", size = 34, color = fg, lineheight = 1.05,
                                  margin = ggplot2::margin(b = 10)),
    plot.subtitle = element_text(color = "#4c4c48", size = 20, lineheight = 1.2,
                                  margin = ggplot2::margin(b = 18)),
    plot.caption  = element_text(color = col_muted, size = 15, hjust = 0, lineheight = 1.2,
                                  margin = ggplot2::margin(t = 14)),
    axis.title = element_text(color = "#4c4c48", size = 19),
    axis.text  = element_text(color = "#4c4c48", size = 17),
    legend.position = "none",
    plot.margin = ggplot2::margin(40, 30, 30, 30)
  )
theme_set(tema_vertical)

## ------------------------------------------------------------------
## 1) Scatter PIB vs HDI, vertical, pocos paises etiquetados
## ------------------------------------------------------------------
df_plot <- df %>% filter(!is.na(gdp_per_capita_usd), !is.na(hdi))
etiquetas <- df_plot %>% filter(country %in% c("Colombia","Norway","South Sudan","United States"))

p1 <- ggplot(df_plot, aes(x = gdp_per_capita_usd, y = hdi)) +
  geom_point(color = col_accent, alpha = 0.6, size = 3.2) +
  geom_smooth(method = "loess", se = TRUE, color = col_accent2, fill = col_accent2,
              alpha = 0.15, linewidth = 1.4) +
  geom_text_repel(data = etiquetas, aes(label = country), size = 6.2,
                   color = fg, fontface = "bold", max.overlaps = 20,
                   segment.color = col_muted, segment.size = 0.4) +
  scale_x_log10(labels = label_dollar(prefix = "US$", scale_cut = cut_short_scale())) +
  scale_y_continuous(labels = label_number(accuracy = 0.1)) +
  labs(
    title = "¿El PIB mide el\ndesarrollo?",
    subtitle = str_wrap("193 países reales · Índice de Desarrollo Humano (HDI) vs. PIB per cápita", width = 26),
    x = "PIB per cápita (log)", y = "HDI real",
    caption = str_wrap("Fuente: Banco Mundial + PNUD (Our World in Data)", width = 44)
  )
ggsave("graficas_vertical/v1_pib_vs_hdi.png", p1, width = W, height = H, dpi = DPI, bg = bg)

## ------------------------------------------------------------------
## 2) Tarjeta de estadistica: 44.5%
## ------------------------------------------------------------------
stat_card <- function(numero, linea1, linea2, color_num, archivo) {
  p <- ggplot() +
    xlim(0, 1) + ylim(0, 1) +
    annotate("text", x = 0.5, y = 0.60, label = numero, size = 34, fontface = "bold",
              color = color_num, family = "") +
    annotate("text", x = 0.5, y = 0.42, label = linea1, size = 8.5, color = fg,
              lineheight = 1.15, fontface = "bold") +
    annotate("text", x = 0.5, y = 0.34, label = linea2, size = 5.8, color = "#4c4c48",
              lineheight = 1.2) +
    theme_void() +
    theme(plot.background = element_rect(fill = bg, color = NA),
          panel.background = element_rect(fill = bg, color = NA))
  ggsave(archivo, p, width = W, height = H, dpi = DPI, bg = bg)
}

stat_card("44.5%",
          "de por qué un país se\ndesarrolla más que otro",
          "lo explica el PIB per cápita,\nsolo, sin nada más",
          col_accent2, "graficas_vertical/v2_stat_445.png")

stat_card("91.2%",
          "de precisión al predecir\nel desarrollo real",
          "con 22 variables reales y\nun modelo de Random Forest",
          col_accent, "graficas_vertical/v3_stat_912.png")

## ------------------------------------------------------------------
## 3) Importancia de variables (Random Forest), vertical, top 8
## ------------------------------------------------------------------
imp_df <- read_csv("rf_importancia_R.csv", show_col_types = FALSE) %>%
  slice_max(pct, n = 8) %>%
  mutate(variable_es = recode(variable,
    gdp_per_capita_usd = "PIB per cápita",
    life_expectancy = "Esperanza de vida",
    internet_users_pct = "Uso de internet",
    co2_per_capita = "Emisiones CO2",
    fertility_rate = "Natalidad",
    under5_mortality = "Mortalidad infantil",
    wgi_govt_effectiveness = "Efectividad de gobierno",
    wgi_regulatory_quality = "Calidad regulatoria",
    .default = variable
  ))

p4 <- ggplot(imp_df, aes(x = reorder(variable_es, pct), y = pct)) +
  geom_col(fill = col_accent, width = 0.68) +
  geom_text(aes(label = sprintf("%.0f%%", pct)), hjust = -0.2, size = 6.5, color = fg) +
  coord_flip(clip = "off") +
  scale_y_continuous(expand = expansion(mult = c(0, 0.25))) +
  labs(
    title = "¿Qué importa\nrealmente?",
    subtitle = str_wrap("Top 8 de 22 variables reales, según un modelo de Random Forest", width = 26),
    x = NULL, y = "Importancia relativa (%)",
    caption = str_wrap("193 países · analisis.R · Banco Mundial + PNUD", width = 44)
  )
ggsave("graficas_vertical/v4_top_variables.png", p4, width = W, height = H, dpi = DPI, bg = bg)

cat("Listo. Graficas verticales en graficas_vertical/:\n")
print(list.files("graficas_vertical"))
