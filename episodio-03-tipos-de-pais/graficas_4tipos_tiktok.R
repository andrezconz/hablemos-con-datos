## ------------------------------------------------------------------
## Hablemos con Datos
## ------------------------------------------------------------------

library(tidyverse)

dir.create("graficas_kmeans_tiktok", showWarnings = FALSE)

col_accent  <- "#1f6f6f"   # teal
col_accent2 <- "#c0392b"   # terracota
col_gold    <- "#ab8321"
col_purple  <- "#6b5b95"
col_muted   <- "#6b6558"
bg <- "#f6f2e9"
fg <- "#171b24"

W <- 7.2; H <- 12.8; DPI <- 150

tema_card <- theme_void() +
  theme(plot.background = element_rect(fill = bg, color = NA),
        panel.background = element_rect(fill = bg, color = NA))

# datos reales de cada grupo (tomados de analisis_kmeans.R / kmeans_k4_*.csv)
GRUPOS <- list(
  list(num = "01", nombre = "Los\nconsolidados", color = col_accent,
       n = 50, hdi = "0.79 – 0.97", hdi_prom = "0.92",
       stats = c("Calidad regulatoria    z +1.31",
                 "Efectividad de gobierno    z +1.25",
                 "Control de corrupción    z +1.24",
                 "PIB per cápita    z +1.23"),
       paises = "Noruega · Alemania · Japón · Estados Unidos\nCorea del Sur · Chile · Costa Rica · EAU",
       nota = "8 de 50 países reales en este grupo"),
  list(num = "02", nombre = "Las economías\nemergentes", color = col_accent2,
       n = 60, hdi = "0.51 – 0.87", hdi_prom = "0.76",
       stats = c("Alfabetización adulta    z +0.52",
                 "Manufactura % PIB    z +0.43",
                 "Control de corrupción    z −0.54",
                 "Estado de derecho    z −0.53"),
       paises = "Brasil · China · India · México\nColombia · Indonesia · Turquía · Rusia",
       nota = "8 de 60 países reales en este grupo"),
  list(num = "03", nombre = "Los estables sin\nbase industrial", color = col_gold,
       n = 36, hdi = "0.55 – 0.86", hdi_prom = "0.73",
       stats = c("Estabilidad política    z +0.91",
                 "Manufactura % PIB    z −0.91",
                 "Gasto en educación    z +0.75",
                 "Voz y participación    z +0.58"),
       paises = "Jamaica · Mauricio · Mongolia · Botsuana\nFiyi · Bahamas · Seychelles · Namibia",
       nota = "8 de 36 países reales en este grupo"),
  list(num = "04", nombre = "Los rezagados\nestructurales", color = col_purple,
       n = 46, hdi = "0.39 – 0.69", hdi_prom = "0.53",
       stats = c("Uso de internet    z −1.49",
                 "Matrícula secundaria    z −1.39",
                 "Mortalidad infantil    z +1.39",
                 "Natalidad    z +1.38"),
       paises = "Nigeria · Etiopía · Afganistán · Yemen\nHaití · Chad · Somalia · Malí",
       nota = "8 de 46 países reales en este grupo")
)

hacer_tarjeta <- function(g, archivo) {
  stats_y <- seq(0.475, 0.40, length.out = length(g$stats))
  p <- ggplot() + xlim(0, 1) + ylim(0, 1) +
    # eyebrow
    annotate("text", x = 0.08, y = 0.955, label = "HABLEMOS CON DATOS · EPISODIO 3",
             hjust = 0, size = 4.2, color = col_muted, fontface = "bold") +
    # numero grande + nombre
    annotate("text", x = 0.08, y = 0.86, label = g$num, hjust = 0, size = 15,
             fontface = "bold", color = g$color) +
    annotate("text", x = 0.08, y = 0.70, label = g$nombre, hjust = 0, vjust = 1,
             size = 11, fontface = "bold", color = fg, lineheight = 0.95) +
    # linea divisoria
    annotate("segment", x = 0.08, xend = 0.92, y = 0.615, yend = 0.615,
             color = "#e2dccb", linewidth = 0.8) +
    # n paises + hdi
    annotate("text", x = 0.08, y = 0.585, hjust = 0, size = 6.3, color = fg, fontface = "bold",
             label = sprintf("%d países reales · HDI %s", g$n, g$hdi)) +
    annotate("text", x = 0.08, y = 0.548, hjust = 0, size = 5, color = col_muted,
             label = sprintf("HDI promedio real: %s", g$hdi_prom)) +
    theme_void() +
    theme(plot.background = element_rect(fill = bg, color = NA),
          panel.background = element_rect(fill = bg, color = NA))

  # stats chips (rectangulos + texto)
  for (i in seq_along(g$stats)) {
    y <- stats_y[i]
    p <- p +
      annotate("rect", xmin = 0.08, xmax = 0.92, ymin = y - 0.028, ymax = y + 0.028,
                fill = g$color, alpha = 0.12, color = NA) +
      annotate("text", x = 0.12, y = y, label = g$stats[i], hjust = 0, size = 4.6, color = fg)
  }

  p <- p +
    annotate("text", x = 0.08, y = 0.24, hjust = 0, vjust = 1, size = 4.1, color = col_muted,
             fontface = "bold", label = "PAÍSES REALES EN ESTE GRUPO") +
    annotate("text", x = 0.08, y = 0.205, hjust = 0, vjust = 1, size = 6.2, color = fg,
             lineheight = 1.35, label = g$paises) +
    annotate("text", x = 0.08, y = 0.075, hjust = 0, size = 3.9, color = col_muted,
             label = g$nota) +
    annotate("text", x = 0.08, y = 0.035, hjust = 0, size = 3.5, color = col_muted,
             label = "K-Means real, k=4 · Banco Mundial + PNUD · sin usar el HDI para agrupar")

  ggsave(archivo, p, width = W, height = H, dpi = DPI, bg = bg)
}

for (i in seq_along(GRUPOS)) {
  hacer_tarjeta(GRUPOS[[i]], sprintf("graficas_kmeans_tiktok/carrusel_%d_grupo%d.png", i, i))
}

cat("Listo. 4 tarjetas en graficas_kmeans_tiktok/:\n")
print(list.files("graficas_kmeans_tiktok", pattern = "carrusel"))
