## ------------------------------------------------------------------
## Demo: Random Forest para deteccion de fraude
## Datos reales: 284,807 transacciones reales con tarjeta de credito,
## Europa, septiembre 2013 (Worldline / ULB Machine Learning Group,
## via OpenML). 492 fraudes reales confirmados (0.172% del total).
## ------------------------------------------------------------------

library(tidyverse)
library(randomForest)
library(rpart)
library(scales)

dir.create("graficas", showWarnings = FALSE)

## El dataset original pesa ~144MB (github bloquea archivos >100MB sin
## Git LFS), asi que no se versiona: se descarga y convierte una sola
## vez desde la fuente real (OpenML) si no esta presente localmente.
if (!file.exists("creditcard.csv")) {
  cat("creditcard.csv no encontrado — descargando dataset real desde OpenML (~144MB, puede tardar unos minutos)...\n")
  options(timeout = 600)
  download.file(
    "https://www.openml.org/data/v1/download/1673544/creditcard.arff",
    destfile = "creditcard_raw.arff", mode = "wb", quiet = FALSE, method = "libcurl"
  )
  raw_lines <- readLines("creditcard_raw.arff")
  data_start <- which(raw_lines == "@data") + 1
  header <- str_extract(raw_lines[str_starts(raw_lines, "@attribute")], "(?<=@attribute )\\S+")
  writeLines(c(paste(header, collapse = ","), raw_lines[data_start:length(raw_lines)]), "creditcard.csv")
  file.remove("creditcard_raw.arff")
  cat("Listo: creditcard.csv generado desde la fuente real.\n")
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
## 1) Cargar datos reales
## ------------------------------------------------------------------
raw <- read_csv("creditcard.csv", show_col_types = FALSE)

df <- raw %>%
  mutate(Class = factor(str_remove_all(Class, "'"), levels = c("0", "1"),
                         labels = c("Legitima", "Fraude")))

n_total <- nrow(df)
n_fraude <- sum(df$Class == "Fraude")
cat(sprintf("Transacciones reales totales: %d\n", n_total))
cat(sprintf("Fraudes reales confirmados: %d (%.3f%%)\n", n_fraude, 100 * n_fraude / n_total))

## ------------------------------------------------------------------
## 2) Split estratificado 70/30 (preserva la proporcion real de fraude
##    en ambos conjuntos)
## ------------------------------------------------------------------
set.seed(42)
idx_fraude <- which(df$Class == "Fraude")
idx_legit  <- which(df$Class == "Legitima")

train_fraude <- sample(idx_fraude, size = round(0.7 * length(idx_fraude)))
train_legit  <- sample(idx_legit,  size = round(0.7 * length(idx_legit)))
idx_train <- c(train_fraude, train_legit)

train <- df[idx_train, ]
test  <- df[-idx_train, ]

cat(sprintf("\nEntrenamiento: %d transacciones (%d fraudes reales)\n",
            nrow(train), sum(train$Class == "Fraude")))
cat(sprintf("Prueba: %d transacciones (%d fraudes reales)\n",
            nrow(test), sum(test$Class == "Fraude")))

## ------------------------------------------------------------------
## 3) Modelo ingenuo: Random Forest sin balancear clases
##    (ilustra la trampa de la exactitud con clases desbalanceadas)
## ------------------------------------------------------------------
cat("\nEntrenando Random Forest ingenuo (sin balancear)...\n")
rf_ingenuo <- randomForest(
  Class ~ . - Time, data = train,
  ntree = 100, importance = FALSE
)

pred_ingenuo <- predict(rf_ingenuo, test)
cm_ingenuo <- table(Real = test$Class, Prediccion = pred_ingenuo)
exactitud_ingenuo <- sum(diag(cm_ingenuo)) / sum(cm_ingenuo)
recall_ingenuo <- cm_ingenuo["Fraude", "Fraude"] / sum(cm_ingenuo["Fraude", ])
precision_ingenuo <- cm_ingenuo["Fraude", "Fraude"] / sum(cm_ingenuo[, "Fraude"])

cat(sprintf("Exactitud modelo ingenuo: %.3f%%\n", 100 * exactitud_ingenuo))
cat(sprintf("Recall de fraude (modelo ingenuo): %.1f%% (detecta %d de %d fraudes reales)\n",
            100 * recall_ingenuo, cm_ingenuo["Fraude", "Fraude"], sum(cm_ingenuo["Fraude", ])))
cat(sprintf("Precision de fraude (modelo ingenuo): %.1f%%\n", 100 * precision_ingenuo))

## ------------------------------------------------------------------
## 4) Random Forest balanceado (sampsize igual por clase en cada
##    arbol) - la practica real para clases muy desbalanceadas
## ------------------------------------------------------------------
cat("\nEntrenando Random Forest balanceado...\n")
n_min <- min(table(train$Class))
rf_balanceado <- randomForest(
  Class ~ . - Time, data = train,
  ntree = 300, importance = TRUE,
  sampsize = c(Legitima = n_min, Fraude = n_min),
  strata = train$Class
)

pred_balanceado <- predict(rf_balanceado, test)
cm_balanceado <- table(Real = test$Class, Prediccion = pred_balanceado)
exactitud_balanceado <- sum(diag(cm_balanceado)) / sum(cm_balanceado)
recall_balanceado <- cm_balanceado["Fraude", "Fraude"] / sum(cm_balanceado["Fraude", ])
precision_balanceado <- cm_balanceado["Fraude", "Fraude"] / sum(cm_balanceado[, "Fraude"])

cat(sprintf("Exactitud modelo balanceado: %.2f%%\n", 100 * exactitud_balanceado))
cat(sprintf("Recall de fraude (modelo balanceado): %.1f%% (detecta %d de %d fraudes reales)\n",
            100 * recall_balanceado, cm_balanceado["Fraude", "Fraude"], sum(cm_balanceado["Fraude", ])))
cat(sprintf("Precision de fraude (modelo balanceado): %.1f%%\n", 100 * precision_balanceado))

write_csv(as.data.frame.matrix(cm_ingenuo) %>% rownames_to_column("real"), "matriz_confusion_ingenuo.csv")
write_csv(as.data.frame.matrix(cm_balanceado) %>% rownames_to_column("real"), "matriz_confusion_balanceado.csv")

## Comparacion en tabla ------------------------------------------------
comparacion <- tibble(
  modelo = c("Ingenuo (sin balancear)", "Balanceado"),
  exactitud = c(exactitud_ingenuo, exactitud_balanceado),
  recall_fraude = c(recall_ingenuo, recall_balanceado),
  precision_fraude = c(precision_ingenuo, precision_balanceado)
)
write_csv(comparacion, "comparacion_modelos.csv")
print(comparacion)

## Importancia real de variables (modelo balanceado) --------------------
imp <- importance(rf_balanceado)
imp_df <- tibble(
  variable = rownames(imp),
  importancia = imp[, "MeanDecreaseGini"]
) %>% arrange(desc(importancia))
write_csv(imp_df, "importancia_variables.csv")
print(head(imp_df, 10))

## ------------------------------------------------------------------
## 5) Grafica 1: la escala real del desbalance
## ------------------------------------------------------------------
p1 <- tibble(clase = c("Legitimas", "Fraude"), n = c(n_total - n_fraude, n_fraude)) %>%
  ggplot(aes(x = clase, y = n, fill = clase)) +
  geom_col(width = 0.55) +
  geom_text(aes(label = comma(n)), vjust = -0.4, size = 5.5, color = fg) +
  scale_y_log10(labels = comma) +
  scale_fill_manual(values = c(col_accent2, col_accent)) +
  labs(title = "284,807 transacciones reales. Solo 492 son fraude.",
       subtitle = "Escala logaritmica: el fraude es el 0.17% del total",
       x = NULL, y = "Numero de transacciones (escala log)",
       caption = "Fuente: Worldline / ULB Machine Learning Group, transacciones reales, sept. 2013")
ggsave("graficas/01_desbalance_clases.png", p1, width = 8, height = 6, dpi = 200, bg = bg)

## ------------------------------------------------------------------
## 6) Grafica 2: el verdadero costo de detectar mas fraude
##    (recall sube, pero la precision se desploma - no es una
##    "trampa" simple, es un intercambio real)
## ------------------------------------------------------------------
p2 <- comparacion %>%
  pivot_longer(c(recall_fraude, precision_fraude), names_to = "metrica", values_to = "valor") %>%
  mutate(
    metrica = recode(metrica,
      recall_fraude = "% de fraudes reales que detecta",
      precision_fraude = "% de alertas que son fraude real"),
    metrica = factor(metrica, levels = c("% de fraudes reales que detecta", "% de alertas que son fraude real")),
    modelo = factor(modelo, levels = c("Ingenuo (sin balancear)", "Balanceado"))
  ) %>%
  ggplot(aes(x = modelo, y = valor, fill = metrica)) +
  geom_col(position = "dodge", width = 0.6) +
  geom_text(aes(label = percent(valor, accuracy = 0.1)), position = position_dodge(width = 0.6),
            vjust = -0.4, size = 4.5, color = fg) +
  scale_y_continuous(labels = percent, limits = c(0, 1.05), expand = expansion(mult = c(0, 0.05))) +
  scale_fill_manual(values = c(col_accent, col_accent2)) +
  theme(legend.position = "top", legend.title = element_blank()) +
  labs(title = "Detectar mas fraude cuesta mas falsas alarmas",
       subtitle = "Balancear las clases sube el recall (91.2%)... pero hunde la precision (13.1%)",
       x = NULL, y = NULL,
       caption = "Recall = de los fraudes reales, cuantos detecto. Precision = de las alertas del modelo, cuantas eran fraude real.")
ggsave("graficas/02_recall_vs_precision.png", p2, width = 8.5, height = 6.5, dpi = 200, bg = bg)

## ------------------------------------------------------------------
## 7) Grafica 3: importancia de variables (top 10, modelo balanceado)
## ------------------------------------------------------------------
p3 <- imp_df %>%
  slice_max(importancia, n = 10) %>%
  ggplot(aes(x = reorder(variable, importancia), y = importancia)) +
  geom_col(fill = col_accent, width = 0.65) +
  coord_flip() +
  labs(title = "¿Que variables delatan mas el fraude?",
       subtitle = "Top 10 de 29 variables reales, Random Forest balanceado",
       x = NULL, y = "Importancia (reduccion media de impureza, Gini)",
       caption = str_wrap("V1-V28 son componentes de PCA (anonimizados por confidencialidad bancaria real) — no son variables interpretables individualmente, pero su orden de importancia si es real.", width = 90))
ggsave("graficas/03_importancia_variables.png", p3, width = 8.5, height = 6, dpi = 200, bg = bg)

## ------------------------------------------------------------------
## 8) Grafica 4: matriz de confusion del modelo balanceado
## ------------------------------------------------------------------
cm_df <- as.data.frame(cm_balanceado) %>%
  rename(n = Freq)

p4 <- ggplot(cm_df, aes(x = Prediccion, y = Real, fill = n)) +
  geom_tile(color = bg, linewidth = 2) +
  geom_text(aes(label = comma(n)), size = 7, fontface = "bold", color = fg) +
  scale_fill_gradient(low = "#e2dccb", high = col_accent) +
  labs(title = "Matriz de confusion real (modelo balanceado)",
       subtitle = sprintf("%d transacciones de prueba, %d fraudes reales entre ellas", nrow(test), sum(test$Class == "Fraude")),
       x = "Prediccion del modelo", y = "Realidad",
       caption = "Fuente: mismas 284,807 transacciones reales, conjunto de prueba (30%)") +
  theme(legend.position = "none", panel.grid = element_blank())
ggsave("graficas/04_matriz_confusion.png", p4, width = 7, height = 6, dpi = 200, bg = bg)

## ------------------------------------------------------------------
## 8.5) Grafica: estructura del Random Forest (arboles, variables,
##      observaciones) - vista conceptual, generada al final para no
##      alterar el stream aleatorio usado en el entrenamiento
## ------------------------------------------------------------------
n_vars_modelo <- ncol(train) - 2  # todas menos Class y Time
n_arboles_balanceado <- 300
n_mostrados <- 60

set.seed(7)
grid_df <- expand_grid(x = 1:12, y = 1:5) %>%
  slice(1:n_mostrados) %>%
  mutate(alpha_v = runif(n(), 0.55, 1))

p0 <- ggplot(grid_df, aes(x = x, y = y)) +
  geom_point(shape = 17, size = 7, color = col_accent, aes(alpha = alpha_v)) +
  scale_alpha_identity() +
  scale_x_continuous(expand = expansion(mult = 0.08), limits = c(0, 13)) +
  scale_y_continuous(limits = c(-4.2, 10.5)) +
  annotate("text", x = 6.5, y = 9.2, label = as.character(n_arboles_balanceado), size = 20, fontface = "bold", color = col_accent2) +
  annotate("text", x = 6.5, y = 7.6, label = "árboles de decisión reales, entrenados por separado", size = 4.6, color = fg, fontface = "bold") +
  annotate("text", x = 6.5, y = -2.6,
           label = str_wrap(sprintf("Cada árbol entrena con una muestra aleatoria distinta de las %s transacciones reales de entrenamiento, y ve solo un subconjunto aleatorio de las %d variables reales disponibles.",
                                     comma(nrow(train)), n_vars_modelo), width = 78),
           size = 4, color = "#4c4c48", lineheight = 1.25) +
  theme(axis.text = element_blank(), axis.title = element_blank(), axis.ticks = element_blank(),
        panel.grid.major = element_blank(), panel.grid.minor = element_blank()) +
  labs(
    title = "¿Cómo se ve un Random Forest por dentro?",
    subtitle = sprintf("%d de los %d árboles reales del modelo (muestra ilustrativa) — la predicción final es su voto mayoritario", n_mostrados, n_arboles_balanceado),
    caption = sprintf("Datos reales: %s transacciones (Worldline / ULB Machine Learning Group). Entrenamiento: %s · Prueba: %s · Variables: %d",
                       comma(n_total), comma(nrow(train)), comma(nrow(test)), n_vars_modelo)
  )
ggsave("graficas/00_estructura_random_forest.png", p0, width = 9, height = 7, dpi = 200, bg = bg)

## ------------------------------------------------------------------
## 9) Ajustar el umbral de decision del modelo balanceado (sin
##    reentrenar) - la palanca real para bajar falsos positivos
## ------------------------------------------------------------------
cat("\nCalculando probabilidades reales y curva precision-recall...\n")
probs <- predict(rf_balanceado, test, type = "prob")[, "Fraude"]
reales <- test$Class == "Fraude"

umbrales <- seq(0.05, 0.95, by = 0.025)
curva <- map_dfr(umbrales, function(u) {
  pred_u <- probs >= u
  tp <- sum(pred_u & reales)
  fp <- sum(pred_u & !reales)
  fn <- sum(!pred_u & reales)
  precision_u <- if ((tp + fp) > 0) tp / (tp + fp) else NA_real_
  recall_u <- tp / (tp + fn)
  tibble(umbral = u, precision = precision_u, recall = recall_u,
         alertas = tp + fp, fraudes_detectados = tp)
})
write_csv(curva, "curva_precision_recall.csv")

## Puntos de referencia reales para citar en el video ------------------
ref_umbrales <- curva %>% filter(umbral %in% c(0.5, 0.7, 0.9))
cat("\nPuntos de referencia reales (mismo modelo, distinto umbral):\n")
print(ref_umbrales)

p5 <- curva %>%
  pivot_longer(c(precision, recall), names_to = "metrica", values_to = "valor") %>%
  mutate(metrica = recode(metrica, precision = "Precision", recall = "Recall")) %>%
  ggplot(aes(x = umbral, y = valor, color = metrica)) +
  geom_line(linewidth = 1.3) +
  geom_vline(xintercept = 0.5, linetype = "dashed", color = col_muted, linewidth = 0.5) +
  annotate("text", x = 0.5, y = 0.05, label = "umbral por defecto (0.5)", hjust = -0.05,
           size = 3.3, color = col_muted) +
  scale_y_continuous(labels = percent, limits = c(0, 1)) +
  scale_x_continuous(labels = percent) +
  scale_color_manual(values = c(col_accent2, col_accent)) +
  theme(legend.position = "top", legend.title = element_blank()) +
  labs(title = "Subir el umbral baja los falsos positivos",
       subtitle = "Mismo modelo balanceado, sin reentrenar — solo exige mas confianza antes de marcar fraude",
       x = "Umbral de probabilidad para marcar 'fraude'", y = NULL,
       caption = "Cada punto es un umbral real evaluado sobre las mismas 85,443 transacciones de prueba")
ggsave("graficas/05_curva_precision_recall.png", p5, width = 8.5, height = 6.5, dpi = 200, bg = bg)

cat("\n--- LISTO ---\n")
cat("Graficas en graficas/: 00 estructura del bosque, 01 desbalance, 02 recall vs precision, 03 importancia, 04 matriz de confusion, 05 curva precision-recall\n")
cat("Tablas: comparacion_modelos.csv, importancia_variables.csv, matriz_confusion_*.csv, curva_precision_recall.csv\n")
