## ------------------------------------------------------------------
## "¿Existen tipos de países?"
## "¿Existen tipos de países?"
## K-Means real sobre 193 países, SIN usar el HDI para agrupar
## (el HDI se usa solo despues, para interpretar los grupos que salieron).
## ------------------------------------------------------------------

library(tidyverse)
library(cluster)
library(ggrepel)
library(scales)

set.seed(42)
if (!file.exists("desarrollo_paises_real.csv")) {
  stop("Corre desde la carpeta hablemos_con_datos: cd hablemos_con_datos && LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 Rscript analisis_kmeans.R")
}
dir.create("graficas_kmeans", showWarnings = FALSE)

## Paleta / tema (misma que analisis.R) ------------------------------
col_accent  <- "#1f6f6f"
col_accent2 <- "#c0392b"
col_muted   <- "#8a8471"
bg <- "#fbfaf6"
CLUSTER_COLORS <- c("#1f6f6f", "#c0392b", "#c9a24a", "#6b5b95", "#4c7a3f")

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
    legend.title = element_text(size = 10),
    legend.position = "bottom"
  )
theme_set(tema_hcd)

## Datos --------------------------------------------------------------
df <- read_csv("desarrollo_paises_real.csv", show_col_types = FALSE)

# variables reales para AGRUPAR paises. Deliberadamente NO incluye HDI:
# el objetivo es ver si emergen tipos de pais a partir de sus caracteristicas,
# no a partir del indice ya predicho en el analisis de desarrollo humano (Lasso + Random Forest).
FEATURES <- c(
  "gdp_per_capita_usd", "life_expectancy", "secondary_enrollment_pct",
  "tertiary_enrollment_pct", "adult_literacy_pct", "gini_index",
  "internet_users_pct", "co2_per_capita", "unemployment_pct", "urban_pop_pct",
  "health_exp_pct_gdp", "educ_exp_pct_gdp", "manufacturing_pct_gdp",
  "fertility_rate", "under5_mortality",
  "wgi_control_corruption", "wgi_rule_of_law", "wgi_govt_effectiveness",
  "wgi_regulatory_quality", "wgi_political_stability", "wgi_voice_accountability"
)
FEATURES <- intersect(FEATURES, names(df))

sub <- df %>% filter(!is.na(hdi))
sub$n_completas <- rowSums(!is.na(sub[FEATURES])) / length(FEATURES)
sub <- sub %>% filter(n_completas >= 0.6)
cat(sprintf("Países usados para el clustering (>=60%% de variables reales presentes): %d\n", nrow(sub)))

X_raw <- sub %>% select(all_of(FEATURES)) %>% as.matrix()
for (j in seq_len(ncol(X_raw))) {
  X_raw[is.na(X_raw[, j]), j] <- median(X_raw[, j], na.rm = TRUE)
}
X <- scale(X_raw)

## ------------------------------------------------------------------
## 1) ¿Cuántos grupos? Metodo del codo + silueta (real, no a ojo)
## ------------------------------------------------------------------
k_range <- 2:8
wss <- map_dbl(k_range, function(k) {
  kmeans(X, centers = k, nstart = 25, iter.max = 100)$tot.withinss
})
sil <- map_dbl(k_range, function(k) {
  km <- kmeans(X, centers = k, nstart = 25, iter.max = 100)
  mean(silhouette(km$cluster, dist(X))[, 3])
})

elbow_df <- tibble(k = k_range, wss = wss, silueta = sil)
write_csv(elbow_df, "kmeans_seleccion_k.csv")

p1 <- ggplot(elbow_df, aes(x = k, y = wss)) +
  geom_line(color = col_accent, linewidth = 1) +
  geom_point(color = col_accent, size = 3) +
  scale_x_continuous(breaks = k_range) +
  labs(
    title = "¿Cuántos grupos de países hay realmente?",
    subtitle = "Método del codo: varianza interna (WSS) según número de grupos (k)",
    x = "Número de grupos (k)", y = "Varianza dentro de los grupos (WSS)",
    caption = "193 países reales · 21 variables reales estandarizadas (sin usar el HDI)."
  )
ggsave("graficas_kmeans/01_metodo_codo.png", p1, width = 8.5, height = 6, dpi = 200, bg = bg)

p2 <- ggplot(elbow_df, aes(x = k, y = silueta)) +
  geom_line(color = col_accent2, linewidth = 1) +
  geom_point(color = col_accent2, size = 3) +
  scale_x_continuous(breaks = k_range) +
  labs(
    title = "Validación: ¿qué tan bien separados quedan los grupos?",
    subtitle = "Coeficiente de silueta promedio por número de grupos (k) · más alto es mejor",
    x = "Número de grupos (k)", y = "Silueta promedio",
    caption = "193 países reales. El k elegido es el que maximiza la silueta, no un número arbitrario."
  )
ggsave("graficas_kmeans/02_silueta.png", p2, width = 8.5, height = 6, dpi = 200, bg = bg)

K_ELEGIDO <- elbow_df$k[which.max(elbow_df$silueta)]
cat(sprintf("k elegido por silueta máxima: %d (silueta = %.3f)\n", K_ELEGIDO, max(elbow_df$silueta)))

## ------------------------------------------------------------------
## 2) K-Means final, parametrizado en k. Se corre 2 veces:
##    - k=K_ELEGIDO (el que maximiza la silueta: el resultado estadistico real)
##    - k=4 (mas granular, util para la narrativa, con su silueta mas baja
##      declarada explicitamente, no escondida)
## ------------------------------------------------------------------
analizar_k <- function(k, es_optimo, sub_base, X, FEATURES, elbow_df) {
  set.seed(42)
  km <- kmeans(X, centers = k, nstart = 50, iter.max = 200)
  d <- sub_base
  d$cluster <- factor(km$cluster)
  cat(sprintf("\n########## k = %d (%s) ##########\n", k,
              if (es_optimo) "óptimo por silueta" else "alternativo, más granular"))
  cat("Tamaño de cada grupo:\n"); print(table(d$cluster))

  sil_k <- elbow_df$silueta[elbow_df$k == k]
  etiqueta_optimo <- if (es_optimo) "óptimo por silueta" else "alternativo (silueta más baja que k óptimo, ver Escena 2)"
  pref <- sprintf("graficas_kmeans/k%d_", k)

  ## PCA 2D
  pca <- prcomp(X, center = FALSE, scale. = FALSE)
  var_exp <- summary(pca)$importance[2, 1:2] * 100
  d$pc1 <- pca$x[, 1]; d$pc2 <- pca$x[, 2]

  paises_clave <- c("Colombia","United States","China","Norway","South Sudan",
                     "India","Costa Rica","Rwanda","Germany","Brazil","Nigeria","Japan")
  etiquetas <- d %>% filter(country %in% paises_clave)

  p3 <- ggplot(d, aes(x = pc1, y = pc2, color = cluster)) +
    geom_point(size = 2.6, alpha = 0.75) +
    geom_text_repel(data = etiquetas, aes(label = country), size = 3.3, fontface = "bold",
                     show.legend = FALSE, max.overlaps = 20, segment.size = 0.3) +
    scale_color_manual(values = CLUSTER_COLORS, name = "Grupo") +
    labs(
      title = "¿Existen tipos de países?",
      subtitle = str_wrap(sprintf("K-Means (k=%d, %s) sobre 21 variables reales · silueta = %.3f · %.0f%% de la varianza en 2D",
                          k, etiqueta_optimo, sil_k, sum(var_exp)), width = 95),
      x = sprintf("Componente principal 1 (%.0f%%)", var_exp[1]),
      y = sprintf("Componente principal 2 (%.0f%%)", var_exp[2]),
      caption = "193 países reales. El HDI NO se usó para formar los grupos — solo las 21 variables base."
    )
  ggsave(paste0(pref, "pca_clusters.png"), p3, width = 9.5, height = 7, dpi = 200, bg = bg)

  ## Perfil de cada grupo (z-scores)
  perfil <- d %>%
    select(cluster, all_of(FEATURES)) %>%
    mutate(across(all_of(FEATURES), ~ as.numeric(scale(.x)))) %>%
    group_by(cluster) %>%
    summarise(across(everything(), \(x) mean(x, na.rm = TRUE))) %>%
    pivot_longer(-cluster, names_to = "variable", values_to = "z")

  orden_vars <- perfil %>% group_by(variable) %>% summarise(v = var(z)) %>%
    arrange(desc(v)) %>% pull(variable)
  perfil$variable <- factor(perfil$variable, levels = rev(orden_vars))

  p4 <- ggplot(perfil, aes(x = cluster, y = variable, fill = z)) +
    geom_tile(color = bg, linewidth = 0.6) +
    geom_text(aes(label = sprintf("%.1f", z)), size = 3, color = "#171b24") +
    scale_fill_gradient2(low = col_accent2, mid = "white", high = col_accent, midpoint = 0,
                          name = "z-score\npromedio") +
    labs(
      title = "El perfil real de cada grupo de países",
      subtitle = sprintf("k=%d · promedio estandarizado (z-score) de cada variable, por grupo", k),
      x = "Grupo", y = NULL,
      caption = "z > 0: por encima del promedio mundial · z < 0: por debajo. 193 países reales."
    ) +
    theme(legend.position = "right")
  ggsave(paste0(pref, "perfil_grupos.png"), p4, width = 8.5, height = 8.5, dpi = 200, bg = bg)

  ## HDI por grupo (chequeo posterior)
  p5 <- ggplot(d, aes(x = cluster, y = hdi, fill = cluster)) +
    geom_violin(alpha = 0.5, color = NA) +
    geom_boxplot(width = 0.15, fill = "white", outlier.size = 1.2) +
    scale_fill_manual(values = CLUSTER_COLORS) +
    theme(legend.position = "none") +
    labs(
      title = "¿Y el HDI? No lo usamos para agrupar — lo miramos después",
      subtitle = sprintf("k=%d · distribución del HDI real, por grupo encontrado sin usar el HDI", k),
      x = "Grupo", y = "HDI real",
      caption = "Chequeo honesto posterior: si los grupos importan, deberían separar bien el HDI aunque no se haya usado para crearlos."
    )
  ggsave(paste0(pref, "hdi_por_grupo.png"), p5, width = 8, height = 6.5, dpi = 200, bg = bg)

  ## Ejemplos reales por grupo
  dist_centroides <- as.matrix(dist(rbind(km$centers, X)))[-(1:k), 1:k]
  d$dist_a_su_centroide <- sapply(seq_len(nrow(d)), function(i) dist_centroides[i, d$cluster[i]])

  ejemplos <- d %>%
    group_by(cluster) %>%
    slice_min(dist_a_su_centroide, n = 6) %>%
    select(cluster, country, hdi, gdp_per_capita_usd, life_expectancy) %>%
    arrange(cluster)

  write_csv(ejemplos, sprintf("kmeans_k%d_ejemplos_por_grupo.csv", k))
  write_csv(d %>% select(country, region, income_level, hdi, cluster, all_of(FEATURES)),
            sprintf("kmeans_k%d_paises_asignados.csv", k))

  cat(sprintf("\n=== EJEMPLOS REALES POR GRUPO (k=%d, países más típicos) ===\n", k))
  print(ejemplos, n = 100)
  cat(sprintf("\n=== HDI promedio real por grupo (k=%d) ===\n", k))
  print(d %>% group_by(cluster) %>% summarise(n = n(), hdi_prom = round(mean(hdi), 3),
                                                hdi_min = round(min(hdi), 3), hdi_max = round(max(hdi), 3)))
  invisible(d)
}

analizar_k(K_ELEGIDO, TRUE, sub, X, FEATURES, elbow_df)
analizar_k(4, FALSE, sub, X, FEATURES, elbow_df)

cat("\n--- LISTO ---\n")
cat("Gráficas en graficas_kmeans/: 2 comunes (codo, silueta) + 3 por cada k analizado (k2_*, k4_*)\n")
cat("Tablas: kmeans_seleccion_k.csv, kmeans_k2_*.csv, kmeans_k4_*.csv\n")
