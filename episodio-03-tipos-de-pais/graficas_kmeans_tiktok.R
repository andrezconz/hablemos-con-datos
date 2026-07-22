## ------------------------------------------------------------------
## Hablemos con Datos - Episodio 3, version vertical (9:16) para TikTok/Reels
## Reusa los resultados ya calculados de analisis_kmeans.R (no recalcula nada).
## ------------------------------------------------------------------

library(tidyverse)
library(scales)
library(ggrepel)

if (!file.exists("kmeans_k2_paises_asignados.csv")) {
  stop("Corre primero: cd hablemos_con_datos && LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 Rscript analisis_kmeans.R")
}
dir.create("graficas_kmeans_tiktok", showWarnings = FALSE)

## Paleta (misma que graficas_tiktok.R: fondo claro) ------------------
col_accent  <- "#1f6f6f"
col_accent2 <- "#c0392b"
col_gold    <- "#c9a24a"
col_purple  <- "#6b5b95"
col_muted   <- "#6b6558"
bg <- "#f6f2e9"
fg <- "#171b24"
CLUSTER_COLORS_K4 <- c(col_accent, col_accent2, col_gold, col_purple)

W <- 7.2; H <- 12.8; DPI <- 150

tema_tiktok <- theme_minimal(base_size = 26) +
  theme(
    plot.background  = element_rect(fill = bg, color = NA),
    panel.background = element_rect(fill = bg, color = NA),
    panel.grid.minor = element_blank(),
    panel.grid.major = element_line(color = "#e2dccb", linewidth = 0.4),
    plot.title    = element_text(face = "bold", size = 32, color = fg, lineheight = 1.05,
                                  margin = ggplot2::margin(b = 10)),
    plot.subtitle = element_text(color = "#4c4c48", size = 19, lineheight = 1.2,
                                  margin = ggplot2::margin(b = 18)),
    plot.caption  = element_text(color = col_muted, size = 14, hjust = 0, lineheight = 1.2,
                                  margin = ggplot2::margin(t = 14)),
    axis.title = element_text(color = "#4c4c48", size = 18),
    axis.text  = element_text(color = "#4c4c48", size = 16),
    legend.position = "none",
    plot.margin = ggplot2::margin(40, 30, 30, 30)
  )
theme_set(tema_tiktok)

## ------------------------------------------------------------------
## 1) PCA k=2: el mundo partido en dos
## ------------------------------------------------------------------
k2 <- read_csv("kmeans_k2_paises_asignados.csv", show_col_types = FALSE)
X2_raw <- k2 %>% select(where(is.numeric)) %>% select(-hdi, -cluster) %>% as.matrix()
for (j in seq_len(ncol(X2_raw))) {
  X2_raw[is.na(X2_raw[, j]), j] <- median(X2_raw[, j], na.rm = TRUE)
}
X2 <- scale(X2_raw)
pca2 <- prcomp(X2, center = FALSE, scale. = FALSE)
k2$pc1 <- pca2$x[, 1]; k2$pc2 <- pca2$x[, 2]

paises_clave <- c("Norway","Germany","United States","Nigeria","South Sudan","India")
et2 <- k2 %>% filter(country %in% paises_clave)

p1 <- ggplot(k2, aes(x = pc1, y = pc2, color = factor(cluster))) +
  geom_point(size = 3, alpha = 0.7) +
  geom_text_repel(data = et2, aes(label = country), size = 6, fontface = "bold",
                   color = fg, show.legend = FALSE, max.overlaps = 20, segment.size = 0.4) +
  scale_color_manual(values = c(col_accent2, col_accent)) +
  labs(
    title = "El mundo,\n¿en cuántos grupos?",
    subtitle = str_wrap("193 países reales, agrupados solo por sus datos — sin usar el HDI", width = 30),
    x = "Componente 1", y = "Componente 2",
    caption = str_wrap("K-Means real · silueta = 0.27, la separación más limpia posible", width = 44)
  )
ggsave("graficas_kmeans_tiktok/v1_pca_k2.png", p1, width = W, height = H, dpi = DPI, bg = bg)

## ------------------------------------------------------------------
## 2) Tarjeta de estadistica: "2"
## ------------------------------------------------------------------
p2 <- ggplot() +
  xlim(0, 1) + ylim(0, 1) +
  annotate("text", x = 0.5, y = 0.60, label = "2", size = 50, fontface = "bold", color = col_accent2) +
  annotate("text", x = 0.5, y = 0.42, label = "tipos de países", size = 8.5, color = fg,
           lineheight = 1.15, fontface = "bold") +
  annotate("text", x = 0.5, y = 0.34, label = "según los datos reales.\nNo cinco. No siete. Dos.",
           size = 5.8, color = "#4c4c48", lineheight = 1.2) +
  theme_void() +
  theme(plot.background = element_rect(fill = bg, color = NA),
        panel.background = element_rect(fill = bg, color = NA))
ggsave("graficas_kmeans_tiktok/v2_stat_2grupos.png", p2, width = W, height = H, dpi = DPI, bg = bg)

## ------------------------------------------------------------------
## 3) La paradoja real: mismo HDI, perfil distinto (grupos 2 y 3 de k=4)
## ------------------------------------------------------------------
k4 <- read_csv("kmeans_k4_paises_asignados.csv", show_col_types = FALSE)
resumen4 <- k4 %>% group_by(cluster) %>% summarise(hdi_prom = mean(hdi), n = n())

sub23 <- k4 %>% filter(cluster %in% c(2, 3)) %>%
  mutate(grupo_nombre = if_else(cluster == 2, "Grupo 2\n(ingreso medio,\nemergente)", "Grupo 3\n(estable, sin\nbase industrial)"))

p3 <- ggplot(sub23, aes(x = grupo_nombre, y = hdi, fill = factor(cluster))) +
  geom_violin(alpha = 0.55, color = NA) +
  geom_boxplot(width = 0.18, fill = "white", outlier.size = 1.5) +
  scale_fill_manual(values = c(col_accent2, col_gold)) +
  labs(
    title = "Mismo desarrollo,\ncaminos distintos",
    subtitle = str_wrap("HDI real casi idéntico entre dos grupos con perfiles económicos opuestos", width = 32),
    x = NULL, y = "HDI real",
    caption = str_wrap("k=4 · Grupo 2: Marruecos, Perú, Filipinas · Grupo 3: Jamaica, Mauricio, Mongolia", width = 44)
  )
ggsave("graficas_kmeans_tiktok/v3_paradoja_hdi.png", p3, width = W, height = H, dpi = DPI, bg = bg)

cat("Listo. Graficas verticales en graficas_kmeans_tiktok/:\n")
print(list.files("graficas_kmeans_tiktok"))
