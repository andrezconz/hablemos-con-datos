## ------------------------------------------------------------------
## Hablemos con Datos - Episodio 3
## 4 tarjetas HORIZONTALES (16:9, 1920x1080) para YouTube / el video
## largo, una por cada tipo de pais encontrado por K-Means (k=4).
## Mismo contenido real que graficas_4tipos_tiktok.R, solo reformateado
## a formato horizontal.
## ------------------------------------------------------------------

library(tidyverse)

dir.create("graficas_kmeans_youtube", showWarnings = FALSE)

col_accent  <- "#1f6f6f"   # teal
col_accent2 <- "#c0392b"   # terracota
col_gold    <- "#ab8321"
col_purple  <- "#6b5b95"
col_muted   <- "#6b6558"
bg <- "#f6f2e9"
fg <- "#171b24"

# 1920x1080 a 150dpi = 12.8 x 7.2 in
W <- 12.8; H <- 7.2; DPI <- 150

GRUPOS <- list(
  list(num = "01", nombre = "Los consolidados", color = col_accent,
       n = 50, hdi = "0.79 – 0.97", hdi_prom = "0.92",
       stats = c("Calidad regulatoria    z +1.31",
                 "Efectividad de gobierno    z +1.25",
                 "Control de corrupción    z +1.24",
                 "PIB per cápita    z +1.23"),
       paises = "Noruega · Alemania · Japón · Estados Unidos · Corea del Sur\nChile · Costa Rica · Emiratos Árabes Unidos",
       nota = "8 de 50 países reales en este grupo"),
  list(num = "02", nombre = "Las economías emergentes", color = col_accent2,
       n = 60, hdi = "0.51 – 0.87", hdi_prom = "0.76",
       stats = c("Alfabetización adulta    z +0.52",
                 "Manufactura % PIB    z +0.43",
                 "Control de corrupción    z −0.54",
                 "Estado de derecho    z −0.53"),
       paises = "Brasil · China · India · México · Colombia\nIndonesia · Turquía · Rusia",
       nota = "8 de 60 países reales en este grupo"),
  list(num = "03", nombre = "Los estables sin base industrial", color = col_gold,
       n = 36, hdi = "0.55 – 0.86", hdi_prom = "0.73",
       stats = c("Estabilidad política    z +0.91",
                 "Manufactura % PIB    z −0.91",
                 "Gasto en educación    z +0.75",
                 "Voz y participación    z +0.58"),
       paises = "Jamaica · Mauricio · Mongolia · Botsuana · Fiyi\nBahamas · Seychelles · Namibia",
       nota = "8 de 36 países reales en este grupo"),
  list(num = "04", nombre = "Los rezagados estructurales", color = col_purple,
       n = 46, hdi = "0.39 – 0.69", hdi_prom = "0.53",
       stats = c("Uso de internet    z −1.49",
                 "Matrícula secundaria    z −1.39",
                 "Mortalidad infantil    z +1.39",
                 "Natalidad    z +1.38"),
       paises = "Nigeria · Etiopía · Afganistán · Yemen · Haití\nChad · Somalia · Malí",
       nota = "8 de 46 países reales en este grupo")
)

hacer_tarjeta <- function(g, archivo) {
  stats_y <- seq(0.72, 0.42, length.out = length(g$stats))

  p <- ggplot() + xlim(0, 1) + ylim(0, 1) +
    # eyebrow
    annotate("text", x = 0.045, y = 0.93, label = "HABLEMOS CON DATOS · EPISODIO 3",
             hjust = 0, size = 4.6, color = col_muted, fontface = "bold") +
    # linea vertical divisoria
    annotate("segment", x = 0.365, xend = 0.365, y = 0.12, yend = 0.85,
             color = "#e2dccb", linewidth = 0.8) +
    # columna izquierda: numero, nombre, hdi
    annotate("text", x = 0.045, y = 0.74, label = g$num, hjust = 0, size = 17,
             fontface = "bold", color = g$color) +
    annotate("text", x = 0.045, y = 0.50, label = str_wrap(g$nombre, 16), hjust = 0, vjust = 1,
             size = 9.2, fontface = "bold", color = fg, lineheight = 0.95) +
    annotate("text", x = 0.045, y = 0.28, hjust = 0, size = 5.6, color = fg, fontface = "bold",
             label = sprintf("%d países reales", g$n)) +
    annotate("text", x = 0.045, y = 0.225, hjust = 0, size = 5.0, color = fg,
             label = sprintf("HDI %s", g$hdi)) +
    annotate("text", x = 0.045, y = 0.175, hjust = 0, size = 4.3, color = col_muted,
             label = sprintf("promedio real: %s", g$hdi_prom)) +
    theme_void() +
    theme(plot.background = element_rect(fill = bg, color = NA),
          panel.background = element_rect(fill = bg, color = NA))

  # columna derecha: stat chips
  for (i in seq_along(g$stats)) {
    y <- stats_y[i]
    p <- p +
      annotate("rect", xmin = 0.40, xmax = 0.97, ymin = y - 0.038, ymax = y + 0.038,
                fill = g$color, alpha = 0.12, color = NA) +
      annotate("text", x = 0.425, y = y, label = g$stats[i], hjust = 0, size = 5.1, color = fg)
  }

  p <- p +
    annotate("text", x = 0.40, y = 0.30, hjust = 0, vjust = 1, size = 4.3, color = col_muted,
             fontface = "bold", label = "PAÍSES REALES EN ESTE GRUPO") +
    annotate("text", x = 0.40, y = 0.255, hjust = 0, vjust = 1, size = 5.6, color = fg,
             lineheight = 1.3, label = g$paises) +
    annotate("text", x = 0.40, y = 0.10, hjust = 0, size = 3.9, color = col_muted,
             label = g$nota) +
    annotate("text", x = 0.045, y = 0.06, hjust = 0, size = 3.7, color = col_muted,
             label = "K-Means real, k=4 · Banco Mundial + PNUD · sin usar el HDI para agrupar")

  ggsave(archivo, p, width = W, height = H, dpi = DPI, bg = bg)
}

for (i in seq_along(GRUPOS)) {
  hacer_tarjeta(GRUPOS[[i]], sprintf("graficas_kmeans_youtube/yt_%d_grupo%d.png", i, i))
}

cat("Listo. 4 tarjetas horizontales (1920x1080) en graficas_kmeans_youtube/:\n")
print(list.files("graficas_kmeans_youtube"))
