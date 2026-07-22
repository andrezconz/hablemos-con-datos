## ------------------------------------------------------------------
## Hablemos con Datos - Episodio 1/2
## "¿Cómo medirías el desarrollo de un país?"
## Analisis real: 193 paises, HDI real (UNDP via OWID) + 22 indicadores
## reales del Banco Mundial. Genera graficas + tabla de resultados.
## ------------------------------------------------------------------

library(tidyverse)
library(glmnet)
library(randomForest)
library(corrplot)
library(scales)
library(ggrepel)

set.seed(42)
# Corre este script desde la carpeta hablemos_con_datos (donde esta el CSV),
# p.ej.: cd hablemos_con_datos && Rscript analisis.R
if (!file.exists("desarrollo_paises_real.csv")) {
  stop("No se encontro desarrollo_paises_real.csv en el directorio actual. Corre: cd hablemos_con_datos && Rscript analisis.R")
}

dir.create("graficas", showWarnings = FALSE)

## Paleta / tema --------------------------------------------------------
col_accent <- "#1f6f6f"    # teal oscuro
col_accent2 <- "#c0392b"   # terracota
col_muted  <- "#8a8471"
bg <- "#fbfaf6"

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

## Datos ------------------------------------------------------------
df <- read_csv("desarrollo_paises_real.csv", show_col_types = FALSE)

FEATURES <- c(
  "gdp_per_capita_usd","gdp_per_capita_growth","life_expectancy",
  "secondary_enrollment_pct","tertiary_enrollment_pct","adult_literacy_pct",
  "gini_index","internet_users_pct","co2_per_capita","unemployment_pct",
  "urban_pop_pct","health_exp_pct_gdp","educ_exp_pct_gdp",
  "manufacturing_pct_gdp","fertility_rate","under5_mortality",
  "wgi_control_corruption","wgi_rule_of_law","wgi_govt_effectiveness",
  "wgi_regulatory_quality","wgi_political_stability","wgi_voice_accountability"
)
FEATURES <- intersect(FEATURES, names(df))

cat(sprintf("Paises: %d | Variables: %d\n", nrow(df), length(FEATURES)))

## ------------------------------------------------------------------
## 1) EL PIB NO BASTA: PIB per capita vs HDI real
## ------------------------------------------------------------------
df_plot <- df %>% filter(!is.na(gdp_per_capita_usd), !is.na(hdi))
r2_log <- cor(log10(df_plot$gdp_per_capita_usd), df_plot$hdi, use = "complete.obs")^2
r2_raw <- cor(df_plot$gdp_per_capita_usd, df_plot$hdi, use = "complete.obs")^2
r2_simple <- r2_log  # usado en el titulo del grafico (escala log, que es como se ve el plot)

etiquetas <- df_plot %>%
  filter(country %in% c("Colombia","United States","China","Norway","South Sudan",
                         "India","Costa Rica","Rwanda","Germany","Brazil"))

p1 <- ggplot(df_plot, aes(x = gdp_per_capita_usd, y = hdi)) +
  geom_point(color = col_accent, alpha = 0.55, size = 2.2) +
  geom_smooth(method = "loess", se = TRUE, color = col_accent2, fill = col_accent2,
              alpha = 0.12, linewidth = 1) +
  geom_text_repel(data = etiquetas, aes(label = country), size = 3.3,
                   color = "#171b24", fontface = "bold", max.overlaps = 20,
                   segment.color = col_muted, segment.size = 0.3) +
  scale_x_log10(labels = label_dollar(prefix = "US$")) +
  scale_y_continuous(labels = label_number(accuracy = 0.01)) +
  labs(
    title = "El PIB per cápita no basta para explicar el desarrollo",
    subtitle = sprintf("PIB per cápita (escala log) vs. Índice de Desarrollo Humano real · r² = %.3f · n = %d países", r2_simple, nrow(df_plot)),
    x = "PIB per cápita (US$, escala logarítmica)",
    y = "Índice de Desarrollo Humano (HDI real, PNUD)",
    caption = str_wrap(sprintf("Fuente: Banco Mundial (WDI, PIB per cápita) y PNUD vía Our World in Data (HDI). En escala cruda (sin log) r² baja a %.3f: la relación es de rendimientos decrecientes, no lineal.", r2_raw), width = 100)
  )
ggsave("graficas/01_pib_vs_hdi.png", p1, width = 9.5, height = 6.5, dpi = 200, bg = bg)

## ------------------------------------------------------------------
## 2) Matriz de correlacion (todas las variables reales + HDI)
## ------------------------------------------------------------------
mat <- df %>% select(hdi, all_of(FEATURES)) %>%
  rename(HDI = hdi) %>%
  as.matrix()
cor_mat <- cor(mat, use = "pairwise.complete.obs")

png("graficas/02_correlaciones.png", width = 2000, height = 2000, res = 200, bg = bg)
corrplot(cor_mat, method = "color", type = "upper", order = "hclust",
         col = colorRampPalette(c(col_accent2, "white", col_accent))(200),
         tl.col = "#171b24", tl.cex = 0.7, tl.srt = 45,
         addCoef.col = "#171b24", number.cex = 0.45,
         title = "Correlaciones reales entre HDI y 22 indicadores (Banco Mundial + PNUD)",
         mar = c(0,0,3,0))
dev.off()

## ------------------------------------------------------------------
## 3) LASSO: seleccion de variables (glmnet)
## ------------------------------------------------------------------
sub <- df %>% filter(!is.na(hdi))
sub$n_completas <- rowSums(!is.na(sub[FEATURES])) / length(FEATURES)
sub <- sub %>% filter(n_completas >= 0.5)
cat(sprintf("Paises usados en el modelo (HDI real + >=50%% variables): %d\n", nrow(sub)))

X_raw <- sub %>% select(all_of(FEATURES)) %>% as.matrix()
# imputacion simple por mediana (mismo criterio que el prototipo en Python)
for (j in seq_len(ncol(X_raw))) {
  X_raw[is.na(X_raw[, j]), j] <- median(X_raw[, j], na.rm = TRUE)
}
X <- scale(X_raw)
y <- sub$hdi

cv_lasso <- cv.glmnet(X, y, alpha = 1, nfolds = 5)
lasso_fit <- glmnet(X, y, alpha = 1, lambda = cv_lasso$lambda.min)
coefs <- as.matrix(coef(lasso_fit))[-1, 1]  # sin intercepto
coefs_df <- tibble(variable = names(coefs), coef = coefs) %>%
  filter(coef != 0) %>%
  arrange(desc(abs(coef)))

p3 <- ggplot(coefs_df, aes(x = reorder(variable, abs(coef)), y = coef,
                            fill = coef > 0)) +
  geom_col(width = 0.7) +
  coord_flip() +
  scale_fill_manual(values = c(`TRUE` = col_accent, `FALSE` = col_accent2)) +
  labs(
    title = "LASSO: qué variables sobreviven la selección",
    subtitle = sprintf("%d de %d variables con coeficiente distinto de cero · lambda (CV) = %.5f",
                        nrow(coefs_df), length(FEATURES), cv_lasso$lambda.min),
    x = NULL, y = "Coeficiente (variables estandarizadas)",
    caption = "Regresión Lasso con validación cruzada de 5 pliegues sobre datos reales estandarizados."
  )
ggsave("graficas/03_lasso_coeficientes.png", p3, width = 8.5, height = 6, dpi = 200, bg = bg)

## ------------------------------------------------------------------
## 4) RANDOM FOREST: importancia de variables + poder predictivo
## ------------------------------------------------------------------
rf_data <- as.data.frame(X_raw)
rf_data$hdi <- y

set.seed(42)
train_idx <- sample(seq_len(nrow(rf_data)), size = floor(0.8 * nrow(rf_data)))
rf_train <- rf_data[train_idx, ]
rf_test  <- rf_data[-train_idx, ]

rf_model <- randomForest(hdi ~ ., data = rf_train, ntree = 500, maxnodes = 32,
                          importance = TRUE)
pred_test <- predict(rf_model, rf_test)
r2_test <- 1 - sum((rf_test$hdi - pred_test)^2) / sum((rf_test$hdi - mean(rf_test$hdi))^2)

# validacion cruzada manual de 5 pliegues (para reportar un R2 mas robusto)
k <- 5
folds <- sample(rep(1:k, length.out = nrow(rf_data)))
r2_cv <- numeric(k)
for (i in 1:k) {
  tr <- rf_data[folds != i, ]
  te <- rf_data[folds == i, ]
  m  <- randomForest(hdi ~ ., data = tr, ntree = 500, maxnodes = 32)
  p  <- predict(m, te)
  r2_cv[i] <- 1 - sum((te$hdi - p)^2) / sum((te$hdi - mean(te$hdi))^2)
}
cat(sprintf("Random Forest R2 test (holdout 20%%): %.3f\n", r2_test))
cat(sprintf("Random Forest R2 promedio (5-fold CV): %.3f (+/- %.3f)\n", mean(r2_cv), sd(r2_cv)))

imp <- importance(rf_model)
imp_df <- tibble(variable = rownames(imp), IncMSE = imp[, "%IncMSE"]) %>%
  mutate(pct = 100 * pmax(IncMSE, 0) / sum(pmax(IncMSE, 0))) %>%
  arrange(desc(pct))

p4 <- ggplot(imp_df, aes(x = reorder(variable, pct), y = pct)) +
  geom_col(fill = col_accent, width = 0.7) +
  geom_text(aes(label = sprintf("%.1f%%", pct)), hjust = -0.15, size = 3.2, color = "#171b24") +
  coord_flip(clip = "off") +
  scale_y_continuous(expand = expansion(mult = c(0, 0.18))) +
  labs(
    title = "Random Forest: qué variables realmente importan",
    subtitle = sprintf("Importancia relativa (%%IncMSE) · R² en test = %.3f · R² promedio 5-fold CV = %.3f",
                        r2_test, mean(r2_cv)),
    x = NULL, y = "Importancia relativa (%)",
    caption = "Bosque aleatorio de 500 árboles sobre datos reales imputados por mediana. Ver nota metodológica sobre circularidad del HDI."
  )
ggsave("graficas/04_rf_importancia.png", p4, width = 8.5, height = 6.5, dpi = 200, bg = bg)

## Prediccion vs valor real (para mostrar que tan bueno es el modelo)
rf_test$pred <- pred_test
p5 <- ggplot(rf_test, aes(x = hdi, y = pred)) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", color = col_muted) +
  geom_point(color = col_accent, size = 2.6, alpha = 0.75) +
  labs(
    title = "Random Forest: predicción vs. HDI real (20% de países no vistos)",
    subtitle = sprintf("R² = %.3f · línea punteada = predicción perfecta", r2_test),
    x = "HDI real", y = "HDI predicho por el modelo",
    caption = "Conjunto de prueba: 20% de los países, no usados para entrenar el modelo."
  )
ggsave("graficas/05_rf_prediccion_vs_real.png", p5, width = 7.5, height = 6.5, dpi = 200, bg = bg)

## ------------------------------------------------------------------
## 5) Lasso vs Random Forest, lado a lado (top 10 cada uno)
## ------------------------------------------------------------------
lasso_top <- coefs_df %>% mutate(score = abs(coef) / max(abs(coef)) * 100, metodo = "Lasso") %>%
  select(variable, score, metodo) %>% slice_max(score, n = 10)
rf_top <- imp_df %>% mutate(score = pct, metodo = "Random Forest") %>%
  select(variable, score, metodo) %>% slice_max(score, n = 10)
comp <- bind_rows(lasso_top, rf_top)

p6 <- ggplot(comp, aes(x = reorder(variable, score), y = score, fill = metodo)) +
  geom_col(position = position_dodge(width = 0.75), width = 0.65) +
  coord_flip() +
  scale_fill_manual(values = c("Lasso" = col_accent2, "Random Forest" = col_accent)) +
  theme(legend.position = "top", legend.title = element_blank()) +
  labs(
    title = "Dos métodos, ¿el mismo diagnóstico?",
    subtitle = "Top variables según Lasso (selección lineal) vs. Random Forest (no lineal)",
    x = NULL, y = "Importancia relativa (normalizada, 0-100)",
    caption = "Comparación directa de dos técnicas de machine learning sobre el mismo dataset real de 193 países."
  )
ggsave("graficas/06_lasso_vs_rf.png", p6, width = 9, height = 6.5, dpi = 200, bg = bg)

## ------------------------------------------------------------------
## Resumen numerico (para el guion)
## ------------------------------------------------------------------
resumen <- tibble(
  metrica = c("n_paises_total","n_paises_modelo","n_variables",
              "r2_pib_hdi_escala_log","r2_pib_hdi_escala_cruda",
              "lasso_lambda","lasso_n_variables_no_cero",
              "rf_r2_test_holdout","rf_r2_cv_promedio","rf_r2_cv_sd"),
  valor = c(nrow(df), nrow(sub), length(FEATURES),
            round(r2_log, 3), round(r2_raw, 3),
            round(cv_lasso$lambda.min, 5), nrow(coefs_df),
            round(r2_test, 3), round(mean(r2_cv), 3), round(sd(r2_cv), 3))
)
write_csv(resumen, "resumen_R.csv")
write_csv(coefs_df, "lasso_coeficientes_R.csv")
write_csv(imp_df, "rf_importancia_R.csv")

cat("\n--- LISTO ---\n")
cat("Graficas guardadas en graficas/ (6 PNG)\n")
cat("Tablas: resumen_R.csv, lasso_coeficientes_R.csv, rf_importancia_R.csv\n")
print(resumen)
