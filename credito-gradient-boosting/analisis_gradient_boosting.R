## ------------------------------------------------------------------
## Demo: Gradient Boosting (XGBoost) vs. Random Forest, credito real
## Datos reales: German Credit Data (Prof. Hans Hofmann, Universitat
## Hamburg, 1994), 1.000 solicitudes reales de credito, via OpenML
## (credit-g). Clasificacion real: riesgo bueno / malo.
## ------------------------------------------------------------------

library(tidyverse)
library(randomForest)
library(xgboost)
library(scales)

dir.create("graficas", showWarnings = FALSE)

if (!file.exists("credit-g.arff")) {
  cat("credit-g.arff no encontrado — descargando dataset real desde OpenML...\n")
  download.file("https://www.openml.org/data/v1/download/31/credit-g.arff",
                 destfile = "credit-g.arff", mode = "wb", quiet = FALSE, method = "libcurl")
}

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
## 1) Cargar y parsear el ARFF real (nombres de variable + datos)
## ------------------------------------------------------------------
raw_lines <- readLines("credit-g.arff")
attr_lines <- raw_lines[str_starts(raw_lines, "@attribute")]
nombres <- str_match(attr_lines, "@attribute ['\"]?([^'\" ]+)['\"]?")[, 2]
data_start <- which(raw_lines == "@data") + 1
data_lines <- raw_lines[data_start:length(raw_lines)]

df <- read.csv(text = data_lines, header = FALSE, quote = "'", col.names = nombres,
                stringsAsFactors = TRUE)
df$class <- factor(df$class, levels = c("good", "bad"), labels = c("Buen riesgo", "Mal riesgo"))

n_total <- nrow(df)
n_malo <- sum(df$class == "Mal riesgo")
cat(sprintf("Solicitudes reales de credito: %d\n", n_total))
cat(sprintf("Riesgo malo real (moroso): %d (%.1f%%)\n", n_malo, 100 * n_malo / n_total))

## ------------------------------------------------------------------
## 2) Split real estratificado 70/30
## ------------------------------------------------------------------
set.seed(42)
idx_malo  <- which(df$class == "Mal riesgo")
idx_bueno <- which(df$class == "Buen riesgo")
train_malo  <- sample(idx_malo,  size = round(0.7 * length(idx_malo)))
train_bueno <- sample(idx_bueno, size = round(0.7 * length(idx_bueno)))
idx_train <- c(train_malo, train_bueno)

train <- df[idx_train, ]
test  <- df[-idx_train, ]
cat(sprintf("\nEntrenamiento: %d solicitudes (%d riesgo malo)\n", nrow(train), sum(train$class == "Mal riesgo")))
cat(sprintf("Prueba: %d solicitudes (%d riesgo malo)\n", nrow(test), sum(test$class == "Mal riesgo")))

## ------------------------------------------------------------------
## 3) Random Forest balanceado (sampsize igual por clase)
## ------------------------------------------------------------------
cat("\nEntrenando Random Forest balanceado (300 arboles)...\n")
n_min <- min(table(train$class))
t0 <- Sys.time()
rf_bal <- randomForest(
  class ~ ., data = train,
  ntree = 300, importance = TRUE,
  sampsize = c(`Buen riesgo` = n_min, `Mal riesgo` = n_min),
  strata = train$class
)
tiempo_rf <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
cat(sprintf("Tiempo real de entrenamiento (Random Forest): %.2f segundos\n", tiempo_rf))
probs_rf <- predict(rf_bal, test, type = "prob")[, "Mal riesgo"]

## ------------------------------------------------------------------
## 4) Gradient Boosting (XGBoost) -- one-hot encoding real de las
##    variables categoricas (model.matrix), scale_pos_weight real
##    para compensar el desbalance 70/30, early stopping real sobre
##    un recorte de validacion (15% del train).
## ------------------------------------------------------------------
mm <- model.matrix(class ~ . - 1, data = df)  # todas las filas, mismo esquema de columnas
y_todas <- as.integer(df$class == "Mal riesgo")

X_train_full <- mm[idx_train, ]
y_train_full <- y_todas[idx_train]
X_test <- mm[-idx_train, ]

set.seed(42)
idx_val <- sample(seq_len(nrow(X_train_full)), size = round(0.15 * nrow(X_train_full)))
X_train <- X_train_full[-idx_val, ]; y_train <- y_train_full[-idx_val]
X_val   <- X_train_full[idx_val, ];  y_val   <- y_train_full[idx_val]

scale_pos_weight_real <- sum(y_train == 0) / sum(y_train == 1)
cat(sprintf("\nscale_pos_weight real (balance bueno:malo en entrenamiento): %.2f\n", scale_pos_weight_real))

dtrain <- xgb.DMatrix(data = X_train, label = y_train)
dval   <- xgb.DMatrix(data = X_val, label = y_val)
dtest  <- xgb.DMatrix(data = X_test)

parametros_xgb <- list(
  objective = "binary:logistic", eval_metric = "auc",
  max_depth = 4, eta = 0.05, scale_pos_weight = scale_pos_weight_real
)

cat("Entrenando Gradient Boosting (XGBoost, early stopping real)...\n")
t0 <- Sys.time()
xgb_bal <- xgb.train(
  params = parametros_xgb, data = dtrain, nrounds = 500,
  evals = list(entrenamiento = dtrain, validacion = dval),
  early_stopping_rounds = 20, verbose = 0
)
tiempo_xgb <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
cat(sprintf("Tiempo real de entrenamiento (XGBoost): %.2f segundos\n", tiempo_xgb))
cat(sprintf("Arboles reales usados (early stopping, maximo 500): %d\n", xgb_bal$best_iteration))

probs_xgb <- predict(xgb_bal, dtest)

## ------------------------------------------------------------------
## 5) Evaluacion real al umbral por defecto (0.5)
## ------------------------------------------------------------------
reales <- test$class == "Mal riesgo"
evaluar <- function(probs, reales, umbral = 0.5) {
  pred <- probs >= umbral
  tp <- sum(pred & reales); fp <- sum(pred & !reales); fn <- sum(!pred & reales); tn <- sum(!pred & !reales)
  list(recall = tp / (tp + fn), precision = if ((tp + fp) > 0) tp / (tp + fp) else NA_real_,
       exactitud = (tp + tn) / length(reales), tp = tp, fp = fp, fn = fn, tn = tn)
}
ev_rf  <- evaluar(probs_rf, reales)
ev_xgb <- evaluar(probs_xgb, reales)
cat(sprintf("\nRandom Forest — recall: %.1f%% | precision: %.1f%% | exactitud: %.1f%%\n",
            100*ev_rf$recall, 100*ev_rf$precision, 100*ev_rf$exactitud))
cat(sprintf("XGBoost       — recall: %.1f%% | precision: %.1f%% | exactitud: %.1f%%\n",
            100*ev_xgb$recall, 100*ev_xgb$precision, 100*ev_xgb$exactitud))

## ------------------------------------------------------------------
## 6) Curva ROC real (manual) y AUC real (trapezoidal)
## ------------------------------------------------------------------
curva_roc <- function(probs, reales, nombre) {
  umbrales <- sort(unique(c(0, probs, 1)), decreasing = TRUE)
  map_dfr(umbrales, function(u) {
    ev <- evaluar(probs, reales, u)
    tibble(modelo = nombre, umbral = u,
           tpr = ev$tp / (ev$tp + ev$fn), fpr = ev$fp / (ev$fp + ev$tn))
  })
}
roc_rf  <- curva_roc(probs_rf, reales, "Random Forest") %>% arrange(fpr)
roc_xgb <- curva_roc(probs_xgb, reales, "XGBoost") %>% arrange(fpr)
auc <- function(curva) sum(diff(curva$fpr) * (head(curva$tpr, -1) + tail(curva$tpr, -1)) / 2)
auc_rf  <- auc(roc_rf)
auc_xgb <- auc(roc_xgb)
cat(sprintf("\nAUC-ROC real — Random Forest: %.4f | XGBoost: %.4f\n", auc_rf, auc_xgb))

roc_todas <- bind_rows(roc_rf, roc_xgb)
write_csv(roc_todas, "curvas_roc.csv")

## ------------------------------------------------------------------
## 7) El costo real de negocio: la documentacion original de este
##    dataset (Prof. Hofmann / StatLog) declara una matriz de costos
##    real: dar credito a alguien que resulta mal riesgo cuesta 5
##    veces mas que negar credito a alguien que era buen riesgo.
##    Se usa para comparar los modelos con una vara mas honesta que
##    la exactitud simple.
## ------------------------------------------------------------------
costo_falso_negativo <- 5  # predecir "buen riesgo" siendo real "mal riesgo"
costo_falso_positivo <- 1  # predecir "mal riesgo" siendo real "buen riesgo"

costo_real <- function(ev) ev$fn * costo_falso_negativo + ev$fp * costo_falso_positivo
costo_rf  <- costo_real(ev_rf)
costo_xgb <- costo_real(ev_xgb)
cat(sprintf("\nCosto real de negocio (umbral 0.5, FN=5x FP=1x) — Random Forest: %d | XGBoost: %d\n", costo_rf, costo_xgb))

comparacion <- tibble(
  modelo = c("Random Forest (balanceado)", "XGBoost (balanceado)"),
  recall = c(ev_rf$recall, ev_xgb$recall),
  precision = c(ev_rf$precision, ev_xgb$precision),
  exactitud = c(ev_rf$exactitud, ev_xgb$exactitud),
  auc_roc = c(auc_rf, auc_xgb),
  costo_negocio = c(costo_rf, costo_xgb),
  tiempo_entrenamiento_seg = c(tiempo_rf, tiempo_xgb),
  arboles = c(300, xgb_bal$best_iteration)
)
write_csv(comparacion, "comparacion_rf_vs_xgboost.csv")
print(comparacion)

## ------------------------------------------------------------------
## 8) Grafica principal: curvas ROC reales
## ------------------------------------------------------------------
p1 <- ggplot(roc_todas, aes(x = fpr, y = tpr, color = modelo)) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", color = col_muted, linewidth = 0.5) +
  geom_line(linewidth = 1.3) +
  scale_x_continuous(labels = percent, limits = c(0, 1)) +
  scale_y_continuous(labels = percent, limits = c(0, 1)) +
  scale_color_manual(values = c("Random Forest" = col_accent, "XGBoost" = col_accent2)) +
  theme(legend.position = "top", legend.title = element_blank()) +
  labs(title = "Misma tarea, mismos datos: ¿quien distingue mejor?",
       subtitle = "Curva ROC real, cada punto es un umbral distinto, mismas 300 solicitudes de prueba",
       x = "Falsos positivos (buen riesgo marcado como malo)", y = "Verdaderos positivos (mal riesgo real detectado)",
       caption = sprintf("AUC-ROC real: Random Forest %.3f vs. XGBoost %.3f. Linea punteada = azar.", auc_rf, auc_xgb))
ggsave("graficas/01_curvas_roc.png", p1, width = 8.5, height = 7, dpi = 200, bg = bg)

## ------------------------------------------------------------------
## 9) Grafica: el costo real de negocio (matriz de costos original)
## ------------------------------------------------------------------
p2 <- comparacion %>%
  ggplot(aes(x = modelo, y = costo_negocio)) +
  geom_col(fill = col_accent2, width = 0.5) +
  geom_text(aes(label = costo_negocio), vjust = -0.4, size = 6, color = fg) +
  labs(title = "El costo real de negocio, no solo la exactitud",
       subtitle = "Dar credito a mal riesgo cuesta 5x negar credito a buen riesgo (matriz de costos original)",
       x = NULL, y = "Costo total (unidades de la matriz original)",
       caption = "Mismo umbral (0.5), mismas 300 solicitudes de prueba. Costo = 5 x falsos negativos + 1 x falsos positivos.")
ggsave("graficas/02_costo_negocio.png", p2, width = 7.5, height = 6.5, dpi = 200, bg = bg)

## ------------------------------------------------------------------
## 10) Grafica: recall/precision al umbral por defecto
## ------------------------------------------------------------------
p3 <- comparacion %>%
  pivot_longer(c(recall, precision), names_to = "metrica", values_to = "valor") %>%
  mutate(metrica = recode(metrica, recall = "Recall (detecta mal riesgo real)", precision = "Precision (alertas reales)")) %>%
  ggplot(aes(x = modelo, y = valor, fill = metrica)) +
  geom_col(position = "dodge", width = 0.6) +
  geom_text(aes(label = percent(valor, accuracy = 0.1)), position = position_dodge(width = 0.6),
            vjust = -0.4, size = 4.5, color = fg) +
  scale_y_continuous(labels = percent, limits = c(0, 1.05), expand = expansion(mult = c(0, 0.05))) +
  scale_fill_manual(values = c(col_accent, col_accent2)) +
  theme(legend.position = "top", legend.title = element_blank()) +
  labs(title = "Al umbral por defecto (0.5), mismo test real",
       subtitle = "Random Forest vs. XGBoost, ambos balanceados para el desbalance real de clases",
       x = NULL, y = NULL,
       caption = "Mismo split real (semilla 42): 300 solicitudes de prueba, 90 de mal riesgo real")
ggsave("graficas/03_comparacion_umbral_defecto.png", p3, width = 8.5, height = 6.5, dpi = 200, bg = bg)

## ------------------------------------------------------------------
## 11) Importancia de variables real, cada modelo por su cuenta.
##    Nota real: RF ve cada variable categorica completa; XGBoost ve
##    una variable dummy por categoria (one-hot) -- no son
##    directamente comparables variable-a-variable, asi que se
##    muestran lado a lado en vez de forzar un ranking conjunto.
## ------------------------------------------------------------------
imp_rf <- importance(rf_bal) %>%
  as.data.frame() %>% rownames_to_column("variable") %>%
  transmute(variable, importancia = MeanDecreaseGini, modelo = "Random Forest") %>%
  slice_max(importancia, n = 10)
write_csv(imp_rf, "importancia_random_forest.csv")

imp_xgb <- xgb.importance(model = xgb_bal) %>%
  transmute(variable = Feature, importancia = Gain, modelo = "XGBoost") %>%
  slice_max(importancia, n = 10)
write_csv(imp_xgb, "importancia_xgboost.csv")

p4a <- ggplot(imp_rf, aes(x = reorder(variable, importancia), y = importancia)) +
  geom_col(fill = col_accent, width = 0.65) + coord_flip() +
  labs(title = "Random Forest: top 10 variables reales",
       x = NULL, y = "Importancia (reduccion media de Gini)")
ggsave("graficas/04a_importancia_random_forest.png", p4a, width = 7.5, height = 5.5, dpi = 200, bg = bg)

p4b <- ggplot(imp_xgb, aes(x = reorder(variable, importancia), y = importancia)) +
  geom_col(fill = col_accent2, width = 0.65) + coord_flip() +
  labs(title = "XGBoost: top 10 (categorias dummy)",
       subtitle = "Cada barra es 1 categoria (one-hot)",
       x = NULL, y = "Importancia (ganancia real)")
ggsave("graficas/04b_importancia_xgboost.png", p4b, width = 9, height = 5.5, dpi = 200, bg = bg)

cat("\n--- LISTO ---\n")
cat("Grafica principal: graficas/01_curvas_roc.png\n")
cat("Graficas de apoyo: graficas/02, 03\n")
cat("Tablas: comparacion_rf_vs_xgboost.csv, curvas_roc.csv\n")
