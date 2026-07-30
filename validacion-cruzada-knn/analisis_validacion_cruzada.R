## ------------------------------------------------------------------
## Demo: por que un solo train/test split puede mentir --
## validacion cruzada real con K-Nearest Neighbors (KNN)
## Datos reales: iris (Edgar Anderson, 1936 / R.A. Fisher, 1936),
## 150 flores reales medidas a mano, 3 especies.
## ------------------------------------------------------------------

library(tidyverse)
library(class)
library(scales)

dir.create("graficas", showWarnings = FALSE)

col_accent  <- "#1f6f6f"
col_accent2 <- "#c0392b"
col_muted   <- "#6b6558"
bg <- "#f6f2e9"
fg <- "#171b24"

theme_set(
  theme_minimal(base_size = 14) +
    theme(
      plot.background  = element_rect(fill = bg, color = NA),
      panel.background = element_rect(fill = bg, color = NA),
      panel.grid.minor = element_blank(),
      panel.grid.major = element_line(color = "#e2dccb", linewidth = 0.3),
      plot.title    = element_text(face = "bold", size = 18, color = fg),
      plot.subtitle = element_text(color = "#4c4c48", size = 12),
      plot.caption  = element_text(color = col_muted, size = 9, hjust = 0),
      legend.position = "none"
    )
)

## ------------------------------------------------------------------
## 1) Cargar datos reales y separar un holdout final que no se toca
##    hasta el final del script (ni para split-variance ni para CV).
## ------------------------------------------------------------------
data(iris)
predictoras <- c("Sepal.Length", "Sepal.Width", "Petal.Length", "Petal.Width")

df <- iris %>%
  as_tibble() %>%
  mutate(across(all_of(predictoras), scale)) %>%
  mutate(across(all_of(predictoras), as.numeric))

cat(sprintf("Flores reales totales: %d (3 especies, %d de cada una)\n", nrow(df), nrow(df) / 3))

set.seed(42)
n <- nrow(df)
idx_holdout <- sample(seq_len(n), size = round(0.20 * n))
holdout <- df[idx_holdout, ]
dev     <- df[-idx_holdout, ]
cat(sprintf("Holdout final (nunca se toca hasta el paso 4): %d flores\n", nrow(holdout)))
cat(sprintf("Set de desarrollo (splits y CV se hacen aqui): %d flores\n", nrow(dev)))

evaluar_knn <- function(train, test, k) {
  pred <- knn(train = train[, predictoras], test = test[, predictoras],
              cl = train$Species, k = k)
  mean(pred == test$Species)
}

## ------------------------------------------------------------------
## 2) El peligro de un solo split: con k fijo, repetir el split
##    train/validacion 30 veces con semillas distintas y medir
##    cuanto varia la precision real solo por el azar del split.
## ------------------------------------------------------------------
k_fijo <- 5
n_dev <- nrow(dev)

precision_splits <- map_dbl(1:30, function(s) {
  set.seed(s)
  idx_train <- sample(seq_len(n_dev), size = round(0.75 * n_dev))
  evaluar_knn(dev[idx_train, ], dev[-idx_train, ], k = k_fijo)
})

cat(sprintf("\nPrecision real con k=%d, en 30 splits distintos:\n", k_fijo))
cat(sprintf("  Minima: %.1f%% | Maxima: %.1f%% | Promedio: %.1f%% | Desv. estandar: %.1f pp\n",
            100 * min(precision_splits), 100 * max(precision_splits),
            100 * mean(precision_splits), 100 * sd(precision_splits)))

splits_df <- tibble(split = 1:30, precision = precision_splits)
write_csv(splits_df, "precision_por_split.csv")

## ------------------------------------------------------------------
## 3) Validacion cruzada real de 10 folds, sobre una grilla de k,
##    hecha a mano (sin caja negra): se arman los folds una vez,
##    y para cada k se entrena en 9 y se evalua en el fold restante.
## ------------------------------------------------------------------
set.seed(123)
folds <- sample(rep(1:10, length.out = n_dev))

grilla_k <- seq(1, 29, by = 2)

cv_resultados <- map_dfr(grilla_k, function(k) {
  precision_folds <- map_dbl(1:10, function(f) {
    evaluar_knn(dev[folds != f, ], dev[folds == f, ], k = k)
  })
  tibble(k = k, precision_media = mean(precision_folds), precision_sd = sd(precision_folds))
})

k_cv <- cv_resultados$k[which.max(cv_resultados$precision_media)]
cat(sprintf("\nMejor k por validacion cruzada real (10-fold): k=%d (precision media %.1f%%)\n",
            k_cv, 100 * cv_resultados$precision_media[cv_resultados$k == k_cv]))

write_csv(cv_resultados, "cv_por_k.csv")

## ------------------------------------------------------------------
## 4) Que k hubieras elegido si solo hubieras probado un split?
##    Para cada uno de los mismos 30 splits del paso 2, buscar el
##    k "ganador" de ESE split unico, y comparar contra k_cv.
## ------------------------------------------------------------------
k_ganador_por_split <- map_dbl(1:30, function(s) {
  set.seed(s)
  idx_train <- sample(seq_len(n_dev), size = round(0.75 * n_dev))
  train_s <- dev[idx_train, ]; val_s <- dev[-idx_train, ]
  precisiones_k <- map_dbl(grilla_k, ~ evaluar_knn(train_s, val_s, k = .x))
  grilla_k[which.max(precisiones_k)]
})

cat(sprintf("\nSi solo hubieras probado UN split, el k 'ganador' varia entre %d y %d (moda: %d).\n",
            min(k_ganador_por_split), max(k_ganador_por_split),
            as.numeric(names(sort(table(k_ganador_por_split), decreasing = TRUE))[1])))
cat(sprintf("En %d de 30 splits (%.0f%%), el k ganador de ESE split coincide con el de CV (k=%d).\n",
            sum(k_ganador_por_split == k_cv), 100 * mean(k_ganador_por_split == k_cv), k_cv))

## ------------------------------------------------------------------
## 5) Evaluacion final real: entrenar con k_cv sobre TODO el set de
##    desarrollo, evaluar UNA sola vez en el holdout que nunca se toco.
## ------------------------------------------------------------------
precision_holdout <- evaluar_knn(dev, holdout, k = k_cv)
cat(sprintf("\nPrecision real en el holdout final (nunca visto, k=%d elegido por CV): %.1f%%\n",
            k_cv, 100 * precision_holdout))

resumen <- tibble(
  metrica = c("k fijo (paso 2)", "k elegido por CV", "precision media CV (k_cv)",
              "precision holdout final (k_cv)", "sd precision entre 30 splits (k fijo)"),
  valor = c(k_fijo, k_cv, cv_resultados$precision_media[cv_resultados$k == k_cv],
            precision_holdout, sd(precision_splits))
)
write_csv(resumen, "resumen_validacion_cruzada.csv")

## ------------------------------------------------------------------
## 6) Grafica principal: cuanto varia la precision real segun el
##    split, con un solo k fijo -- el peligro de confiar en un split.
## ------------------------------------------------------------------
p_splits <- ggplot(splits_df, aes(x = "", y = precision)) +
  geom_boxplot(width = 0.3, fill = NA, color = col_accent, linewidth = 0.9, outlier.shape = NA) +
  geom_jitter(width = 0.08, size = 2.8, color = col_accent2, alpha = 0.8) +
  scale_y_continuous(labels = label_percent(),
                      limits = c(min(precision_splits) - 0.03, max(precision_splits) + 0.02)) +
  labs(title = "Un solo split puede mentir",
       subtitle = sprintf("Precision real con k=%d, en 30 splits reales distintos (mismo modelo, mismos datos)", k_fijo),
       x = NULL, y = "Precision en el split",
       caption = sprintf("Rango real: %.1f%% a %.1f%% -- Fuente: iris (Anderson 1936 / Fisher 1936)",
                          100 * min(precision_splits), 100 * max(precision_splits)))
ggsave("graficas/01_variacion_entre_splits.png", p_splits, width = 7, height = 6.5, dpi = 200, bg = bg)

## ------------------------------------------------------------------
## 7) Grafica: la curva real sesgo-varianza de validacion cruzada
## ------------------------------------------------------------------
p_cv <- ggplot(cv_resultados, aes(x = k, y = precision_media)) +
  geom_ribbon(aes(ymin = pmax(0, precision_media - precision_sd), ymax = pmin(1, precision_media + precision_sd)),
              fill = col_accent, alpha = 0.18) +
  geom_line(color = col_accent, linewidth = 1.1) +
  geom_point(color = col_accent, size = 2.4) +
  geom_vline(xintercept = k_cv, linetype = "dashed", color = col_accent2) +
  annotate("text", x = k_cv, y = min(cv_resultados$precision_media) - 0.01,
           label = sprintf("k elegido: %d", k_cv), color = col_accent2, hjust = -0.1, size = 4) +
  scale_x_continuous(breaks = grilla_k) +
  scale_y_continuous(labels = label_percent()) +
  labs(title = "La curva real de validacion cruzada (10-fold)",
       subtitle = "Precision media +/- 1 desviacion estandar entre folds, por numero de vecinos (k)",
       x = "k (numero de vecinos en KNN)", y = "Precision media (10-fold CV)",
       caption = "Fuente: iris (Anderson 1936 / Fisher 1936)")
ggsave("graficas/02_curva_validacion_cruzada.png", p_cv, width = 8.5, height = 6.5, dpi = 200, bg = bg)

## ------------------------------------------------------------------
## 8) Grafica: que k hubieras elegido con un solo split, 30 veces
## ------------------------------------------------------------------
k_split_df <- tibble(k_elegido = k_ganador_por_split)

p_k_splits <- ggplot(k_split_df, aes(x = factor(k_elegido, levels = grilla_k))) +
  geom_bar(fill = col_accent, width = 0.6) +
  geom_vline(xintercept = which(grilla_k == k_cv), linetype = "dashed", color = col_accent2, linewidth = 0.8) +
  labs(title = "¿Que k hubieras elegido con un solo split?",
       subtitle = sprintf("k 'ganador' en cada uno de 30 splits reales distintos -- la linea punteada es el k real de CV (%d)", k_cv),
       x = "k elegido como mejor en ESE split", y = "Cuantos de los 30 splits lo eligieron",
       caption = "Fuente: iris (Anderson 1936 / Fisher 1936)")
ggsave("graficas/03_inestabilidad_eleccion_k.png", p_k_splits, width = 8.5, height = 6, dpi = 200, bg = bg)

cat("\n--- LISTO ---\n")
cat("Grafica principal: graficas/02_curva_validacion_cruzada.png\n")
cat("Graficas de apoyo: graficas/01, 03\n")
cat("Tablas: precision_por_split.csv, cv_por_k.csv, resumen_validacion_cruzada.csv\n")
