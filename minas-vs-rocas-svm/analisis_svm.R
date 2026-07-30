## ------------------------------------------------------------------
## Demo: Support Vector Machines con el dataset Sonar
## Datos reales: Connectionist Bench (Sonar, Mines vs. Rocks), UCI ML
## Repository. 208 senales de sonar reales: 111 rebotadas en un
## cilindro metalico (mina), 97 rebotadas en una roca.
## ------------------------------------------------------------------

library(tidyverse)
library(e1071)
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
## 1) Cargar datos reales
## ------------------------------------------------------------------
nombres_banda <- paste0("banda_", sprintf("%02d", 1:60))
raw <- read_csv("sonar.csv", col_names = c(nombres_banda, "clase"), show_col_types = FALSE)

df <- raw %>%
  mutate(clase = factor(clase, levels = c("R", "M"), labels = c("Roca", "Mina")))

cat(sprintf("Senales reales totales: %d\n", nrow(df)))
cat(sprintf("Rocas: %d (%.1f%%)\n", sum(df$clase == "Roca"), 100 * mean(df$clase == "Roca")))
cat(sprintf("Minas: %d (%.1f%%)\n", sum(df$clase == "Mina"), 100 * mean(df$clase == "Mina")))

## ------------------------------------------------------------------
## 2) Particion entrenamiento / prueba
## ------------------------------------------------------------------
set.seed(42)
n <- nrow(df)
idx_train <- sample(seq_len(n), size = round(0.75 * n))
train <- df[idx_train, ]
test  <- df[-idx_train, ]

predictoras <- nombres_banda

## ------------------------------------------------------------------
## 3) SVM kernel lineal, con costo elegido por validacion cruzada (10-fold)
## ------------------------------------------------------------------
set.seed(42)
tune_lineal <- tune.svm(
  x = train[, predictoras], y = train$clase,
  kernel = "linear",
  cost = 2^(-3:5),
  tunecontrol = tune.control(cross = 10)
)
costo_lineal <- tune_lineal$best.parameters$cost
cat(sprintf("\nMejor costo (kernel lineal, CV 10-fold): %.3f\n", costo_lineal))

svm_lineal <- svm(clase ~ ., data = train[, c(predictoras, "clase")],
                   kernel = "linear", cost = costo_lineal, scale = TRUE)

pred_lineal <- predict(svm_lineal, test[, predictoras])
acc_lineal <- mean(pred_lineal == test$clase)
cat(sprintf("Precision real en prueba (kernel lineal): %.1f%%\n", 100 * acc_lineal))

## ------------------------------------------------------------------
## 4) SVM kernel radial (RBF), costo y gamma por validacion cruzada
## ------------------------------------------------------------------
set.seed(42)
tune_radial <- tune.svm(
  x = train[, predictoras], y = train$clase,
  kernel = "radial",
  cost = 2^(-3:5), gamma = 2^(-7:1),
  tunecontrol = tune.control(cross = 10)
)
costo_radial <- tune_radial$best.parameters$cost
gamma_radial <- tune_radial$best.parameters$gamma
cat(sprintf("\nMejor costo/gamma (kernel radial, CV 10-fold): cost=%.3f, gamma=%.4f\n", costo_radial, gamma_radial))

svm_radial <- svm(clase ~ ., data = train[, c(predictoras, "clase")],
                   kernel = "radial", cost = costo_radial, gamma = gamma_radial, scale = TRUE)

pred_radial <- predict(svm_radial, test[, predictoras])
acc_radial <- mean(pred_radial == test$clase)
cat(sprintf("Precision real en prueba (kernel radial/RBF): %.1f%%\n", 100 * acc_radial))

## ------------------------------------------------------------------
## Matrices de confusion y tabla comparativa
## ------------------------------------------------------------------
tabla_confusion_lineal <- table(Real = test$clase, Prediccion = pred_lineal)
tabla_confusion_radial <- table(Real = test$clase, Prediccion = pred_radial)
cat("\nMatriz de confusion, kernel lineal:\n"); print(tabla_confusion_lineal)
cat("\nMatriz de confusion, kernel radial:\n"); print(tabla_confusion_radial)

comparacion_kernels <- tibble(
  kernel = c("Lineal", "Radial (RBF)"),
  costo = c(costo_lineal, costo_radial),
  gamma = c(NA, gamma_radial),
  vectores_soporte = c(svm_lineal$tot.nSV, svm_radial$tot.nSV),
  precision_test = c(acc_lineal, acc_radial)
)
print(comparacion_kernels)

write_csv(comparacion_kernels, "comparacion_kernels.csv")
write_csv(as.data.frame.matrix(tabla_confusion_radial) %>% rownames_to_column("real"), "matriz_confusion.csv")

## ------------------------------------------------------------------
## 5) Grafica de apoyo: perfil de energia real por banda de frecuencia
## ------------------------------------------------------------------
perfil <- df %>%
  pivot_longer(all_of(nombres_banda), names_to = "banda", values_to = "energia") %>%
  mutate(banda_num = as.integer(str_remove(banda, "banda_"))) %>%
  group_by(clase, banda_num) %>%
  summarise(energia_media = mean(energia), .groups = "drop")

p_perfil <- ggplot(perfil, aes(x = banda_num, y = energia_media, color = clase)) +
  geom_line(linewidth = 1.1) +
  scale_color_manual(values = c("Roca" = col_accent, "Mina" = col_accent2)) +
  theme(legend.position = "top", legend.title = element_blank()) +
  labs(title = "Como se ve una mina frente a una roca, en sonar",
       subtitle = "Energia real promedio por banda de frecuencia (60 bandas), 208 senales",
       x = "Banda de frecuencia (1-60)", y = "Energia promedio (0-1)",
       caption = "Fuente: Sonar, Mines vs. Rocks (Gorman & Sejnowski / UCI ML Repository)")
ggsave("graficas/01_perfil_energia_por_banda.png", p_perfil, width = 9, height = 6, dpi = 200, bg = bg)

## ------------------------------------------------------------------
## 6) Grafica principal: frontera de decision real, en 2 componentes
##    principales. Se reentrena un SVM radial SOLO sobre PC1/PC2 para
##    poder dibujar la frontera en 2D -- este modelo 2D es solo para
##    visualizar la idea del kernel trick; la precision real reportada
##    arriba usa las 60 variables originales, no estas 2 componentes.
## ------------------------------------------------------------------
pca <- prcomp(df[, predictoras], scale. = TRUE)
var_explicada <- summary(pca)$importance[2, 1:2] * 100

pc_df <- tibble(
  PC1 = pca$x[, 1], PC2 = pca$x[, 2], clase = df$clase
)

set.seed(42)
svm_2d <- svm(clase ~ PC1 + PC2, data = pc_df, kernel = "radial", cost = costo_radial, gamma = gamma_radial)

rango_pc1 <- seq(min(pc_df$PC1) - 1, max(pc_df$PC1) + 1, length.out = 200)
rango_pc2 <- seq(min(pc_df$PC2) - 1, max(pc_df$PC2) + 1, length.out = 200)
malla <- expand_grid(PC1 = rango_pc1, PC2 = rango_pc2)
malla$clase_pred <- predict(svm_2d, malla)

p_frontera <- ggplot() +
  geom_tile(data = malla, aes(x = PC1, y = PC2, fill = clase_pred), alpha = 0.35) +
  geom_point(data = pc_df, aes(x = PC1, y = PC2, color = clase), size = 2.2) +
  scale_fill_manual(values = c("Roca" = col_accent, "Mina" = col_accent2)) +
  scale_color_manual(values = c("Roca" = col_accent, "Mina" = col_accent2)) +
  theme(legend.position = "top", legend.title = element_blank()) +
  labs(title = "La frontera que dibuja un SVM con kernel radial",
       subtitle = sprintf("Proyeccion en 2 componentes principales (%.0f%%+%.0f%% varianza), solo para visualizar",
                           var_explicada[1], var_explicada[2]),
       x = sprintf("Componente principal 1 (%.0f%% varianza)", var_explicada[1]),
       y = sprintf("Componente principal 2 (%.0f%% varianza)", var_explicada[2]),
       caption = sprintf("El modelo real (%.1f%% de precision) usa las 60 variables originales, no estas 2 componentes.\nFuente: Sonar, Mines vs. Rocks (Gorman & Sejnowski / UCI ML Repository)", 100 * acc_radial))
ggsave("graficas/02_frontera_decision_pca.png", p_frontera, width = 9, height = 7, dpi = 200, bg = bg)

## ------------------------------------------------------------------
## 7) Grafica: comparacion de precision entre kernels
## ------------------------------------------------------------------
p_comparacion <- comparacion_kernels %>%
  ggplot(aes(x = kernel, y = precision_test)) +
  geom_col(fill = col_accent, width = 0.5) +
  geom_text(aes(label = sprintf("%.1f%%", precision_test * 100)), vjust = -0.3, size = 5, color = fg) +
  scale_y_continuous(labels = label_percent(), limits = c(0, 1), expand = expansion(mult = c(0, 0.15))) +
  labs(title = "¿Vale la pena el kernel radial frente al lineal?",
       subtitle = "Precision real en prueba (holdout 25%), hiperparametros por CV 10-fold",
       x = NULL, y = "Precision en prueba",
       caption = "Fuente: Sonar, Mines vs. Rocks (Gorman & Sejnowski / UCI ML Repository)")
ggsave("graficas/03_comparacion_kernels.png", p_comparacion, width = 7, height = 6, dpi = 200, bg = bg)

cat("\n--- LISTO ---\n")
cat("Grafica principal: graficas/02_frontera_decision_pca.png\n")
cat("Graficas de apoyo: graficas/01, 03\n")
cat("Tablas: comparacion_kernels.csv, matriz_confusion.csv\n")
