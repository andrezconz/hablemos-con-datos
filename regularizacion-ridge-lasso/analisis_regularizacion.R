## ------------------------------------------------------------------
## Demo: Regularizacion Ridge y Lasso -- por que un solo ajuste de
## regresion (OLS) puede mentir cuando hay variables correlacionadas.
## Datos reales: Student Performance (Cortez & Silva, 2008), 395
## estudiantes reales de matematicas, Portugal. Se predice la nota
## final (G3) SOLO con variables socio-academicas -- sin usar G1/G2
## (notas parciales), porque predecir con esas seria casi trivial.
## ------------------------------------------------------------------

library(tidyverse)
library(glmnet)
library(scales)

dir.create("graficas", showWarnings = FALSE)

col_accent  <- "#1f6f6f"
col_accent2 <- "#c0392b"
col_gold    <- "#c9a24a"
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
## 1) Cargar datos reales
## ------------------------------------------------------------------
raw <- read_csv2("student-mat.csv", show_col_types = FALSE)
cat(sprintf("Estudiantes reales totales: %d\n", nrow(raw)))
cat(sprintf("Estudiantes reales con nota final G3 = 0 (no presentaron): %d (%.1f%%)\n",
            sum(raw$G3 == 0), 100 * mean(raw$G3 == 0)))

predictoras <- setdiff(names(raw), c("G1", "G2", "G3"))
cat(sprintf("Variables predictoras reales usadas (sin G1/G2): %d\n", length(predictoras)))

cat(sprintf("\nCorrelacion real Medu (educ. madre) vs Fedu (educ. padre): %.3f\n",
            cor(raw$Medu, raw$Fedu)))
cat(sprintf("Correlacion real Dalc (alcohol entre semana) vs Walc (alcohol fin de semana): %.3f\n",
            cor(raw$Dalc, raw$Walc)))

## ------------------------------------------------------------------
## 2) Matriz de diseno real (dummy encoding de categoricas) + split
## ------------------------------------------------------------------
formula_completa <- as.formula(paste("G3 ~", paste(predictoras, collapse = " + ")))
X_completa <- model.matrix(formula_completa, data = raw)[, -1]  # sin intercepto
y_completa <- raw$G3

cat(sprintf("Variables reales tras dummy-encoding: %d\n", ncol(X_completa)))

set.seed(42)
n <- nrow(X_completa)
idx_train <- sample(seq_len(n), size = round(0.75 * n))
X_train <- X_completa[idx_train, ]; y_train <- y_completa[idx_train]
X_test  <- X_completa[-idx_train, ]; y_test  <- y_completa[-idx_train]
cat(sprintf("\nEntrenamiento: %d estudiantes | Prueba: %d estudiantes\n", nrow(X_train), nrow(X_test)))
cat(sprintf("Variables (%d) vs. observaciones de entrenamiento (%d): razon p/n = %.2f\n",
            ncol(X_train), nrow(X_train), ncol(X_train) / nrow(X_train)))

## ------------------------------------------------------------------
## 3) El problema real: OLS sin regularizar es inestable cuando hay
##    variables correlacionadas y pocas observaciones por variable.
##    Se repite el ajuste real 200 veces sobre bootstrap del
##    entrenamiento y se mide cuanto varia el coeficiente de Medu.
## ------------------------------------------------------------------
variable_foco <- "Medu"
B <- 200

coef_ols_boot <- map_dbl(1:B, function(b) {
  set.seed(b)
  idx_b <- sample(seq_len(nrow(X_train)), size = nrow(X_train), replace = TRUE)
  fit <- lm(y_train[idx_b] ~ X_train[idx_b, ])
  nombre_coef <- paste0("X_train[idx_b, ]", variable_foco)
  coefs <- coef(fit)
  if (nombre_coef %in% names(coefs)) coefs[[nombre_coef]] else NA_real_
})
coef_ols_boot <- coef_ols_boot[!is.na(coef_ols_boot)]
cat(sprintf("\nOLS bootstrap (%d remuestreos reales) -- coeficiente de %s:\n", length(coef_ols_boot), variable_foco))
cat(sprintf("  Media: %.3f | Desviacion estandar: %.3f | Rango: [%.3f, %.3f]\n",
            mean(coef_ols_boot), sd(coef_ols_boot), min(coef_ols_boot), max(coef_ols_boot)))

## ------------------------------------------------------------------
## 4) Ridge y Lasso reales, con lambda elegido por validacion
##    cruzada de 10 folds (el mismo mecanismo del bloque anterior)
## ------------------------------------------------------------------
set.seed(42)
cv_ridge <- cv.glmnet(X_train, y_train, alpha = 0, nfolds = 10)
set.seed(42)
cv_lasso <- cv.glmnet(X_train, y_train, alpha = 1, nfolds = 10)

lambda_ridge <- cv_ridge$lambda.min
lambda_lasso <- cv_lasso$lambda.min
cat(sprintf("\nLambda real elegido por CV (10-fold) -- Ridge: %.4f | Lasso: %.4f\n", lambda_ridge, lambda_lasso))

fit_ridge <- glmnet(X_train, y_train, alpha = 0, lambda = lambda_ridge)
fit_lasso <- glmnet(X_train, y_train, alpha = 1, lambda = lambda_lasso)

n_cero_lasso <- sum(coef(fit_lasso)[-1] == 0)
cat(sprintf("Lasso real: %d de %d coeficientes llevados exactamente a cero\n", n_cero_lasso, ncol(X_train)))

## ------------------------------------------------------------------
## 5) Estabilidad real de Ridge y Lasso (mismo bootstrap, mismo
##    lambda fijo elegido arriba -- para aislar el efecto de
##    "tipo de modelo" del efecto de "lambda distinto")
## ------------------------------------------------------------------
coef_ridge_boot <- map_dbl(1:B, function(b) {
  set.seed(b)
  idx_b <- sample(seq_len(nrow(X_train)), size = nrow(X_train), replace = TRUE)
  fit <- glmnet(X_train[idx_b, ], y_train[idx_b], alpha = 0, lambda = lambda_ridge)
  coef(fit)[variable_foco, 1]
})
coef_lasso_boot <- map_dbl(1:B, function(b) {
  set.seed(b)
  idx_b <- sample(seq_len(nrow(X_train)), size = nrow(X_train), replace = TRUE)
  fit <- glmnet(X_train[idx_b, ], y_train[idx_b], alpha = 1, lambda = lambda_lasso)
  coef(fit)[variable_foco, 1]
})
cat(sprintf("\nRidge bootstrap -- coeficiente de %s: media %.3f | sd %.3f\n", variable_foco, mean(coef_ridge_boot), sd(coef_ridge_boot)))
cat(sprintf("Lasso bootstrap -- coeficiente de %s: media %.3f | sd %.3f | %% de veces exactamente 0: %.0f%%\n",
            variable_foco, mean(coef_lasso_boot), sd(coef_lasso_boot), 100 * mean(coef_lasso_boot == 0)))

estabilidad <- tibble(
  metodo = c("OLS (sin regularizar)", "Ridge", "Lasso"),
  sd_coeficiente = c(sd(coef_ols_boot), sd(coef_ridge_boot), sd(coef_lasso_boot)),
  media_coeficiente = c(mean(coef_ols_boot), mean(coef_ridge_boot), mean(coef_lasso_boot))
)
write_csv(estabilidad, "estabilidad_coeficientes.csv")

## ------------------------------------------------------------------
## 6) Desempeno real en el conjunto de prueba (holdout nunca tocado)
## ------------------------------------------------------------------
fit_ols_completo <- lm(y_train ~ X_train)
pred_ols <- cbind(1, X_test) %*% coef(fit_ols_completo)
pred_ridge <- predict(fit_ridge, newx = X_test)
pred_lasso <- predict(fit_lasso, newx = X_test)

rmse <- function(pred, real) sqrt(mean((pred - real)^2))
rmse_ols   <- rmse(pred_ols, y_test)
rmse_ridge <- rmse(pred_ridge, y_test)
rmse_lasso <- rmse(pred_lasso, y_test)

cat(sprintf("\nRMSE real en holdout -- OLS: %.3f | Ridge: %.3f | Lasso: %.3f\n", rmse_ols, rmse_ridge, rmse_lasso))
cat(sprintf("(La nota final G3 va de 0 a 20 -- un RMSE de %.1f equivale a errar por %.1f puntos en promedio)\n", rmse_ols, rmse_ols))

resumen <- tibble(
  metodo = c("OLS", "Ridge", "Lasso"),
  rmse_holdout = c(rmse_ols, rmse_ridge, rmse_lasso),
  lambda_cv = c(NA, lambda_ridge, lambda_lasso),
  variables_no_cero = c(ncol(X_train), ncol(X_train), ncol(X_train) - n_cero_lasso)
)
write_csv(resumen, "resumen_regularizacion.csv")
print(resumen)

## ------------------------------------------------------------------
## 7) Grafica principal: estabilidad real de los coeficientes
## ------------------------------------------------------------------
boot_df <- bind_rows(
  tibble(metodo = "OLS (sin regularizar)", coeficiente = coef_ols_boot),
  tibble(metodo = "Ridge", coeficiente = coef_ridge_boot),
  tibble(metodo = "Lasso", coeficiente = coef_lasso_boot)
) %>% mutate(metodo = factor(metodo, levels = c("OLS (sin regularizar)", "Ridge", "Lasso")))

p1 <- ggplot(boot_df, aes(x = metodo, y = coeficiente, color = metodo)) +
  geom_jitter(width = 0.12, alpha = 0.35, size = 1.6) +
  geom_boxplot(width = 0.35, fill = NA, linewidth = 0.9, outlier.shape = NA) +
  geom_hline(yintercept = 0, linetype = "dashed", color = col_muted, linewidth = 0.4) +
  scale_color_manual(values = c(col_accent2, col_accent, col_gold)) +
  labs(title = "Un ajuste sin regularizar puede mentir sobre sus coeficientes",
       subtitle = sprintf("Coeficiente real de '%s' (educacion de la madre) en 200 remuestreos reales del mismo entrenamiento", variable_foco),
       x = NULL, y = "Coeficiente estimado",
       caption = sprintf("Desviacion estandar real: OLS %.2f vs. Ridge %.2f vs. Lasso %.2f. Fuente: Student Performance (Cortez & Silva, 2008)",
                          sd(coef_ols_boot), sd(coef_ridge_boot), sd(coef_lasso_boot)))
ggsave("graficas/01_estabilidad_coeficientes.png", p1, width = 8.5, height = 6.5, dpi = 200, bg = bg)

## ------------------------------------------------------------------
## 8) Grafica: caminos reales de coeficientes (Ridge y Lasso) segun
##    la fuerza de regularizacion -- la visualizacion clasica
## ------------------------------------------------------------------
camino_glmnet <- function(alpha, nombre) {
  fit <- glmnet(X_train, y_train, alpha = alpha)
  coefs <- as.matrix(t(as.matrix(coef(fit))))[, -1]  # sin intercepto
  as_tibble(coefs) %>%
    mutate(lambda = fit$lambda, metodo = nombre) %>%
    pivot_longer(-c(lambda, metodo), names_to = "variable", values_to = "coeficiente")
}
caminos <- bind_rows(camino_glmnet(0, "Ridge"), camino_glmnet(1, "Lasso"))

## Solo se colorean las 8 variables con mayor |coeficiente| real en el
## lambda elegido por CV, para no saturar la grafica con 40+ lineas
top_vars <- estabilidad$metodo  # placeholder, reemplazado abajo
coefs_lasso_cv <- coef(fit_lasso)[-1, 1]
top8 <- names(sort(abs(coefs_lasso_cv), decreasing = TRUE))[1:8]
caminos_destacadas <- caminos %>% mutate(destacada = variable %in% top8)

p2 <- ggplot(caminos_destacadas, aes(x = log(lambda), y = coeficiente, group = variable)) +
  geom_line(data = filter(caminos_destacadas, !destacada), color = "#d8d2c2", linewidth = 0.3) +
  geom_line(data = filter(caminos_destacadas, destacada), aes(color = variable), linewidth = 1) +
  geom_vline(data = tibble(metodo = c("Ridge", "Lasso"), lam = c(log(lambda_ridge), log(lambda_lasso))),
             aes(xintercept = lam), linetype = "dashed", color = col_muted, linewidth = 0.4) +
  facet_wrap(~metodo, scales = "free_x") +
  theme(legend.position = "right", legend.title = element_blank(), legend.text = element_text(size = 8)) +
  labs(title = "Como se encogen los coeficientes reales",
       subtitle = "Ridge encoge todo hacia cero sin llegar; Lasso apaga variables por completo. Linea punteada = lambda elegido por CV",
       x = "log(lambda) -- mas regularizacion a la derecha", y = "Coeficiente",
       caption = "8 variables reales con mayor coeficiente Lasso destacadas; el resto en gris. Fuente: Student Performance (Cortez & Silva, 2008)")
ggsave("graficas/02_caminos_coeficientes.png", p2, width = 11, height = 6.5, dpi = 200, bg = bg)

## ------------------------------------------------------------------
## 9) Grafica: RMSE real en holdout, los tres metodos
## ------------------------------------------------------------------
p3 <- resumen %>%
  mutate(metodo = factor(metodo, levels = c("OLS", "Ridge", "Lasso"))) %>%
  ggplot(aes(x = metodo, y = rmse_holdout, fill = metodo)) +
  geom_col(width = 0.5) +
  geom_text(aes(label = sprintf("%.2f", rmse_holdout)), vjust = -0.4, size = 5.5, color = fg) +
  scale_fill_manual(values = c(col_accent2, col_accent, col_gold)) +
  labs(title = "¿La regularizacion mejora la prediccion real?",
       subtitle = "Error real (RMSE) en estudiantes de prueba nunca vistos (nota final: 0 a 20)",
       x = NULL, y = "RMSE en holdout (puntos de nota)",
       caption = sprintf("%d estudiantes de prueba, %d variables (dummy-encoded), sin usar notas parciales (G1/G2).", nrow(X_test), ncol(X_train)))
ggsave("graficas/03_rmse_holdout.png", p3, width = 7.5, height = 6.5, dpi = 200, bg = bg)

## ------------------------------------------------------------------
## 10) Grafica: que variables sobreviven en Lasso
## ------------------------------------------------------------------
coefs_lasso_df <- tibble(variable = names(coefs_lasso_cv), coeficiente = coefs_lasso_cv) %>%
  filter(coeficiente != 0) %>%
  arrange(desc(abs(coeficiente)))
write_csv(coefs_lasso_df, "lasso_coeficientes_finales.csv")

p4 <- ggplot(coefs_lasso_df, aes(x = reorder(variable, abs(coeficiente)), y = coeficiente, fill = coeficiente > 0)) +
  geom_col(width = 0.7) +
  coord_flip() +
  scale_fill_manual(values = c(`TRUE` = col_accent, `FALSE` = col_accent2)) +
  labs(title = "Lasso: que variables sobreviven la seleccion real",
       subtitle = sprintf("%d de %d variables con coeficiente distinto de cero, lambda elegido por CV = %.4f", nrow(coefs_lasso_df), ncol(X_train), lambda_lasso),
       x = NULL, y = "Coeficiente real (Lasso)",
       caption = "Fuente: Student Performance (Cortez & Silva, 2008), sin usar notas parciales G1/G2.")
ggsave("graficas/04_lasso_variables_finales.png", p4, width = 8.5, height = 7, dpi = 200, bg = bg)

cat("\n--- LISTO ---\n")
cat("Grafica principal: graficas/01_estabilidad_coeficientes.png\n")
cat("Graficas de apoyo: graficas/02, 03, 04\n")
cat("Tablas: estabilidad_coeficientes.csv, resumen_regularizacion.csv, lasso_coeficientes_finales.csv\n")
