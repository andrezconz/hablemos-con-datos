## ------------------------------------------------------------------
## Hablemos con Datos - Episodio 4 (cierre)
## "Empresas vs. estados: robustez economica"
## Datos reales: ingresos de las 5 empresas mas grandes del mundo por
## ingresos (Fortune Global 500 2025 / SEC 10-K de Apple) contra el PIB
## total real de 211 paises (Banco Mundial, mismo indicador NY.GDP.MKTP.CD
## usado en el episodio 1).
## ------------------------------------------------------------------

library(tidyverse)
library(scales)
library(jsonlite)

if (!file.exists("ranking_combinado.json")) {
  stop("Corre primero el fetch de PIB total real (ver historial: gdp_total_real.json / ranking_combinado.json)")
}

dir.create("graficas", showWarnings = FALSE)

col_accent  <- "#1f6f6f"
col_accent2 <- "#c0392b"
col_gold    <- "#ab8321"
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

combinado <- fromJSON("ranking_combinado.json")

## ------------------------------------------------------------------
## 1) Donde caen las 5 empresas mas grandes en el ranking mundial de PIB
## ------------------------------------------------------------------
combinado <- combinado %>% arrange(desc(valor)) %>% mutate(rank = row_number())

ventana <- combinado %>% filter(rank >= 20, rank <= 55)

p1 <- ggplot(ventana, aes(x = valor, y = reorder(nombre, valor), fill = tipo)) +
  geom_col(width = 0.7) +
  geom_text(aes(label = sprintf("#%d", rank)), hjust = -0.15, size = 2.6, color = col_muted) +
  scale_fill_manual(values = c("país" = "#c9c2ad", "empresa" = col_accent2), name = NULL) +
  scale_x_continuous(labels = label_dollar(suffix = "B", accuracy = 1), expand = expansion(mult = c(0, 0.08))) +
  labs(
    title = "5 empresas reales, insertadas en el ranking mundial de PIB",
    subtitle = str_wrap("Ingresos anuales reales de empresas (barras rojas) vs. PIB total real de 211 países (barras grises), posiciones #20 a #55", width = 95),
    x = "Miles de millones de USD", y = NULL,
    caption = str_wrap("Fuente: PIB — Banco Mundial (NY.GDP.MKTP.CD, 2025). Ingresos — Fortune Global 500 2025 (Walmart, Amazon, State Grid, Saudi Aramco) y SEC 10-K FY2024 (Apple).", width = 110)
  )
ggsave("graficas/01_empresas_en_ranking_pib.png", p1, width = 9.5, height = 9, dpi = 200, bg = bg)

## ------------------------------------------------------------------
## 2) Cuantos paises reales supera cada empresa
## ------------------------------------------------------------------
empresas <- combinado %>% filter(tipo == "empresa")
n_total_paises <- sum(combinado$tipo == "país")
empresas <- empresas %>%
  mutate(paises_superados = n_total_paises - (rank - row_number()),
         pct_paises = paises_superados / n_total_paises)

# recalculo directo y mas simple: paises reales con PIB menor a la empresa
empresas$paises_superados <- sapply(empresas$valor, function(v) sum(combinado$tipo == "país" & combinado$valor < v))
empresas$pct_paises <- empresas$paises_superados / n_total_paises

p2 <- ggplot(empresas, aes(x = pct_paises, y = reorder(nombre, pct_paises))) +
  geom_col(fill = col_accent2, width = 0.6) +
  geom_text(aes(label = sprintf("%.0f%% (%d de %d países)", pct_paises*100, paises_superados, n_total_paises)),
            hjust = -0.05, size = 3.6, color = fg) +
  scale_x_continuous(labels = percent_format(), limits = c(0, 1), expand = expansion(mult = c(0, 0.35))) +
  labs(
    title = "¿A cuántos países supera cada empresa?",
    subtitle = str_wrap("% de los 211 países con datos reales de PIB cuyo PIB total es menor a los ingresos anuales de la empresa", width = 95),
    x = "% de países reales superados", y = NULL,
    caption = "Fuente: Banco Mundial (PIB, 2025) y Fortune Global 500 2025 / SEC 10-K (ingresos corporativos)."
  )
ggsave("graficas/02_pct_paises_superados.png", p2, width = 8.5, height = 5, dpi = 200, bg = bg)

write_csv(empresas %>% select(nombre, valor, rank, paises_superados, pct_paises), "empresas_vs_paises_resumen.csv")

cat("Listo. Resumen:\n")
print(empresas %>% select(nombre, valor, rank, paises_superados, pct_paises))
