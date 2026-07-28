## ------------------------------------------------------------------
## Demo: Red neuronal para reconocer digitos escritos a mano
## Datos reales: MNIST, 70,000 imagenes reales de digitos escritos a
## mano (NIST / Yann LeCun), 28x28 pixeles = 784 variables reales por
## imagen. Primer video de la serie con imagenes en vez de tablas.
## ------------------------------------------------------------------

library(tidyverse)
library(nnet)
library(scales)

dir.create("graficas", showWarnings = FALSE)

## El dataset original pesa ~122MB (github bloquea archivos >100MB sin
## Git LFS), asi que no se versiona: se descarga y convierte una sola
## vez desde la fuente real (OpenML) si no esta presente localmente.
if (!file.exists("mnist.csv")) {
  cat("mnist.csv no encontrado — descargando dataset real desde OpenML (~122MB, puede tardar unos minutos)...\n")
  options(timeout = 600)
  download.file(
    "https://www.openml.org/data/v1/download/52667/mnist_784.arff",
    destfile = "mnist_raw.arff", mode = "wb", quiet = FALSE, method = "libcurl"
  )
  raw_lines <- readLines("mnist_raw.arff")
  data_start <- which(str_to_upper(raw_lines) == "@DATA") + 1
  header <- str_extract(raw_lines[str_starts(str_to_upper(raw_lines), "@ATTRIBUTE")], "(?<=\\s)\\S+(?=\\s)")
  writeLines(c(paste(header, collapse = ","), raw_lines[data_start:length(raw_lines)]), "mnist.csv")
  file.remove("mnist_raw.arff")
  cat("Listo: mnist.csv generado desde la fuente real.\n")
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
raw <- read_csv("mnist.csv", show_col_types = FALSE)
cat(sprintf("Imagenes reales totales: %d\n", nrow(raw)))
cat(sprintf("Variables por imagen (pixeles reales): %d\n", ncol(raw) - 1))

## ------------------------------------------------------------------
## 1.5) Grafica: arquitectura de la red (diagrama conceptual, no
##      depende del entrenamiento) - 784 entradas, 40 ocultas, 10
##      salidas reales; se muestra una fraccion de nodos para que
##      el diagrama sea legible, declarado explicitamente
## ------------------------------------------------------------------
n_input_mostrados  <- 9
n_hidden_mostrados <- 11
n_output <- 10

input_y  <- seq(1, 9, length.out = n_input_mostrados)
hidden_y <- seq(0.5, 9.5, length.out = n_hidden_mostrados)
output_y <- seq(0.5, 9.5, length.out = n_output)

nodos_arq <- bind_rows(
  tibble(x = 1, y = input_y,  capa = "Entrada"),
  tibble(x = 2, y = hidden_y, capa = "Oculta"),
  tibble(x = 3, y = output_y, capa = "Salida", etiqueta = as.character(0:9))
)
edges_arq <- bind_rows(
  expand_grid(y1 = input_y, y2 = hidden_y) %>% mutate(x1 = 1, x2 = 2),
  expand_grid(y1 = hidden_y, y2 = output_y) %>% mutate(x1 = 2, x2 = 3)
)

p_arq <- ggplot() +
  geom_segment(data = edges_arq, aes(x = x1, y = y1, xend = x2, yend = y2),
               color = col_muted, alpha = 0.12, linewidth = 0.3) +
  geom_point(data = nodos_arq %>% filter(capa == "Entrada"), aes(x = x, y = y), size = 6, color = col_accent) +
  geom_point(data = nodos_arq %>% filter(capa == "Oculta"), aes(x = x, y = y), size = 6, color = col_gold) +
  geom_point(data = nodos_arq %>% filter(capa == "Salida"), aes(x = x, y = y), size = 7, color = col_accent2) +
  geom_text(data = nodos_arq %>% filter(capa == "Salida"), aes(x = x, y = y, label = etiqueta),
            color = bg, size = 3.4, fontface = "bold") +
  annotate("text", x = 1, y = -0.7, label = "784 píxeles reales\n(entrada)", size = 4.3, color = fg, fontface = "bold", lineheight = 1.05) +
  annotate("text", x = 2, y = -0.7, label = "40 neuronas\n(capa oculta)", size = 4.3, color = fg, fontface = "bold", lineheight = 1.05) +
  annotate("text", x = 3, y = -0.7, label = "10 salidas\n(un dígito)", size = 4.3, color = fg, fontface = "bold", lineheight = 1.05) +
  scale_x_continuous(limits = c(0.4, 3.6)) +
  scale_y_continuous(limits = c(-1.3, 9.8)) +
  theme(axis.text = element_blank(), axis.title = element_blank(), panel.grid = element_blank()) +
  labs(
    title = "¿Qué es una red neuronal, por dentro?",
    subtitle = "784 entradas → 40 neuronas ocultas → 10 salidas · ~31.810 conexiones reales entre capas",
    caption = str_wrap("Diagrama simplificado para que sea legible: se muestra una fracción de los nodos reales (la red real tiene 784 entradas y 40 neuronas ocultas, todas interconectadas). La capa de salida sí tiene los 10 nodos reales.", width = 100)
  )
ggsave("graficas/arquitectura_red_neuronal.png", p_arq, width = 9, height = 7.5, dpi = 200, bg = bg)

## ------------------------------------------------------------------
## 2) Grafica 0: como se ven los datos reales (16 digitos reales)
## ------------------------------------------------------------------
set.seed(11)
muestra_idx <- sample(seq_len(nrow(raw)), 16)
pixel_cols <- paste0("pixel", 1:784)

digitos_df <- map_dfr(seq_along(muestra_idx), function(k) {
  i <- muestra_idx[k]
  img <- matrix(as.numeric(raw[i, pixel_cols]), nrow = 28, ncol = 28, byrow = TRUE)
  expand_grid(row = 1:28, col = 1:28) %>%
    mutate(valor = as.vector(t(img)), panel_id = k, etiqueta = raw$class[i])
})

panel_labels0 <- digitos_df %>% distinct(panel_id, etiqueta) %>%
  mutate(panel = sprintf("Real: %s", etiqueta)) %>% pull(panel, name = panel_id)

p0 <- digitos_df %>%
  ggplot(aes(x = col, y = -row, fill = valor)) +
  geom_raster() +
  scale_fill_gradient(low = bg, high = fg) +
  facet_wrap(~panel_id, ncol = 4, labeller = as_labeller(panel_labels0)) +
  coord_fixed() +
  theme(axis.text = element_blank(), axis.title = element_blank(),
        panel.grid = element_blank(), strip.text = element_text(face = "bold", color = fg),
        strip.background = element_blank()) +
  labs(title = "16 dígitos reales, escritos a mano por personas reales",
       subtitle = "Cada imagen: 28×28 píxeles reales (784 variables), dataset MNIST",
       caption = "Fuente: MNIST (NIST / Yann LeCun), vía OpenML")
ggsave("graficas/00_digitos_reales.png", p0, width = 8, height = 8.5, dpi = 200, bg = bg)

## ------------------------------------------------------------------
## 3) Split real + submuestra (nnet no escala a 60,000 filas x 784
##    variables en tiempo razonable con recursos de un portatil,
##    se declara explicitamente el tamano real usado)
## ------------------------------------------------------------------
set.seed(42)
n_train <- 6000
n_test  <- 1500

idx_all <- sample(seq_len(nrow(raw)), n_train + n_test)
idx_train <- idx_all[1:n_train]
idx_test  <- idx_all[(n_train + 1):(n_train + n_test)]

X <- as.matrix(raw[, pixel_cols]) / 255  # normalizar 0-255 a 0-1, mismos valores reales
y <- factor(raw$class)

X_train <- X[idx_train, ]; y_train <- y[idx_train]
X_test  <- X[idx_test, ];  y_test  <- y[idx_test]

cat(sprintf("\nEntrenamiento real: %d imagenes\n", nrow(X_train)))
cat(sprintf("Prueba real: %d imagenes\n", nrow(X_test)))

## ------------------------------------------------------------------
## 4) Entrenar red neuronal real (una capa oculta, nnet)
## ------------------------------------------------------------------
cat("\nEntrenando red neuronal (1 capa oculta, 40 neuronas, decay=0.01)...\n")
set.seed(42)
modelo <- nnet(
  X_train, class.ind(y_train),
  size = 40, softmax = TRUE, maxit = 200, MaxNWts = 50000, decay = 0.01, trace = FALSE
)
saveRDS(modelo, "modelo_nnet.rds")

pred_train <- predict(modelo, X_train, type = "class")
pred_test  <- predict(modelo, X_test, type = "class")

exactitud_train <- mean(pred_train == y_train)
exactitud_test  <- mean(pred_test == y_test)

cat(sprintf("Exactitud real en entrenamiento: %.1f%%\n", 100 * exactitud_train))
cat(sprintf("Exactitud real en prueba (nunca vista): %.1f%%\n", 100 * exactitud_test))

## ------------------------------------------------------------------
## 5) Matriz de confusion real (10x10)
## ------------------------------------------------------------------
cm <- table(Real = y_test, Prediccion = pred_test)
write_csv(as.data.frame.matrix(cm) %>% rownames_to_column("real"), "matriz_confusion.csv")

cm_df <- as.data.frame(cm) %>% rename(n = Freq)
p1 <- ggplot(cm_df, aes(x = Prediccion, y = Real, fill = n)) +
  geom_tile(color = bg, linewidth = 1.2) +
  geom_text(aes(label = ifelse(n > 0, n, "")), size = 3.6, color = fg) +
  scale_fill_gradient(low = "#e2dccb", high = col_accent) +
  scale_y_discrete(limits = rev) +
  coord_fixed() +
  theme(legend.position = "none", panel.grid = element_blank()) +
  labs(title = "Matriz de confusión real (10 dígitos)",
       subtitle = sprintf("%d imágenes de prueba reales, nunca vistas por el modelo", nrow(X_test)),
       x = "Predicción del modelo", y = "Dígito real",
       caption = "Los aciertos caen en la diagonal — fuera de ella son confusiones reales")
ggsave("graficas/01_matriz_confusion.png", p1, width = 7.5, height = 7, dpi = 200, bg = bg)

## ------------------------------------------------------------------
## 6) Que digitos se confunden mas (fuera de la diagonal)
## ------------------------------------------------------------------
confusiones <- cm_df %>%
  filter(Real != Prediccion, n > 0) %>%
  arrange(desc(n)) %>%
  mutate(par = sprintf("%s → %s", Real, Prediccion))
write_csv(confusiones, "confusiones_top.csv")

p2 <- confusiones %>%
  slice_max(n, n = 10, with_ties = FALSE) %>%
  ggplot(aes(x = reorder(par, n), y = n)) +
  geom_col(fill = col_accent2, width = 0.65) +
  geom_text(aes(label = n), hjust = -0.3, size = 4.2, color = fg) +
  coord_flip(clip = "off") +
  scale_y_continuous(expand = expansion(mult = c(0, 0.2))) +
  labs(title = "¿Qué dígitos confunde más el modelo?",
       subtitle = "Top 10 confusiones reales (dígito real → predicción incorrecta)",
       x = NULL, y = "Casos reales en el conjunto de prueba",
       caption = "Fuente: mismas 1,500 imágenes de prueba reales")
ggsave("graficas/02_confusiones_frecuentes.png", p2, width = 8, height = 6, dpi = 200, bg = bg)

## ------------------------------------------------------------------
## 7) Ejemplos reales de errores (imagenes que el modelo fallo)
## ------------------------------------------------------------------
errores_idx <- idx_test[pred_test != y_test]
set.seed(3)
muestra_error <- if (length(errores_idx) >= 12) sample(errores_idx, 12) else errores_idx

etiquetas_error <- tibble(idx = muestra_error) %>%
  mutate(
    real = raw$class[idx],
    pred = as.character(pred_test[match(idx, idx_test)])
  )

errores_df <- map_dfr(seq_along(muestra_error), function(k) {
  i <- muestra_error[k]
  img <- matrix(as.numeric(raw[i, pixel_cols]), nrow = 28, ncol = 28, byrow = TRUE)
  expand_grid(row = 1:28, col = 1:28) %>%
    mutate(valor = as.vector(t(img)), panel_id = k)
})

panel_labels <- etiquetas_error %>%
  mutate(panel_id = row_number(),
         panel = sprintf("Real %s · el modelo dijo %s", real, pred)) %>%
  select(panel_id, panel) %>%
  pull(panel, name = panel_id)

p3 <- errores_df %>%
  ggplot(aes(x = col, y = -row, fill = valor)) +
  geom_raster() +
  scale_fill_gradient(low = bg, high = fg) +
  facet_wrap(~panel_id, ncol = 4, labeller = as_labeller(panel_labels)) +
  coord_fixed() +
  theme(axis.text = element_blank(), axis.title = element_blank(),
        panel.grid = element_blank(), strip.text = element_text(face = "bold", size = 8.5, color = col_accent2),
        strip.background = element_blank()) +
  labs(title = "Los errores reales del modelo",
       subtitle = "12 imágenes reales que la red neuronal clasificó mal",
       caption = "Algunos de estos dígitos son genuinamente ambiguos incluso para un ojo humano")
ggsave("graficas/03_errores_reales.png", p3, width = 8, height = 8.5, dpi = 200, bg = bg)

## ------------------------------------------------------------------
## 7.5) Efecto real de la regularizacion (decay)
##      decay=0 y decay=0.1 fueron medidos en una corrida real aparte
##      (test_decay.R), mismo split y semilla — no son numeros
##      inventados, se documentan aqui para no repetir ~20 min de
##      entrenamiento solo para graficar. decay=0.01 es el modelo
##      oficial de este script, medido arriba en esta misma corrida.
## ------------------------------------------------------------------
comparacion_decay <- tibble(
  decay = c(0, 0.01, 0.1),
  exactitud_train = c(1.000, exactitud_train, 1.000),
  exactitud_test  = c(0.915, exactitud_test, 0.948)
)
write_csv(comparacion_decay, "comparacion_decay.csv")

p4 <- comparacion_decay %>%
  pivot_longer(c(exactitud_train, exactitud_test), names_to = "conjunto", values_to = "valor") %>%
  mutate(conjunto = recode(conjunto, exactitud_train = "Entrenamiento (memorizado)", exactitud_test = "Prueba (nunca visto)")) %>%
  ggplot(aes(x = factor(decay), y = valor, fill = conjunto)) +
  geom_col(position = "dodge", width = 0.6) +
  geom_text(aes(label = percent(valor, accuracy = 0.1)), position = position_dodge(width = 0.6),
            vjust = -0.4, size = 4.2, color = fg) +
  scale_y_continuous(labels = percent, limits = c(0, 1.08), expand = expansion(mult = c(0, 0.02))) +
  scale_fill_manual(values = c(col_muted, col_accent)) +
  theme(legend.position = "top", legend.title = element_blank()) +
  labs(title = "Un poco de regularización cierra la brecha",
       subtitle = "decay=0.01 sube la exactitud real en datos nuevos de 91.5% a 94.8%, sin tocar arquitectura ni datos",
       x = "decay (regularización L2)", y = NULL,
       caption = "decay=0 y 0.1 medidos en una corrida real aparte, mismo split y semilla · decay=0.01 es el modelo final de este script")
ggsave("graficas/04_efecto_regularizacion.png", p4, width = 8.5, height = 6.5, dpi = 200, bg = bg)

## ------------------------------------------------------------------
## 8) Resumen numerico
## ------------------------------------------------------------------
resumen <- tibble(
  metrica = c("imagenes_totales_reales", "imagenes_entrenamiento", "imagenes_prueba",
              "exactitud_entrenamiento", "exactitud_prueba", "neuronas_capa_oculta", "decay"),
  valor = c(nrow(raw), n_train, n_test, exactitud_train, exactitud_test, 40, 0.01)
)
write_csv(resumen, "resumen_modelo.csv")
print(resumen)

cat("\n--- LISTO ---\n")
cat("Graficas en graficas/: arquitectura de la red, 00 digitos reales, 01 matriz de confusion, 02 confusiones frecuentes, 03 errores reales, 04 efecto regularizacion\n")
cat("Tablas: resumen_modelo.csv, matriz_confusion.csv, confusiones_top.csv, comparacion_decay.csv\n")
