## ------------------------------------------------------------------
## Demo: Arboles de decision con el Titanic
## Datos reales: titanic3 (Vanderbilt Biostat / Encyclopedia Titanica),
## 1309 pasajeros reales del RMS Titanic, hundimiento del 15 abr 1912.
## ------------------------------------------------------------------

library(tidyverse)
library(rpart)
library(rpart.plot)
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
## 1) Cargar y limpiar datos reales
## ------------------------------------------------------------------
raw <- read_csv("titanic3.csv", show_col_types = FALSE)

df <- raw %>%
  transmute(
    survived = factor(survived, levels = c(0, 1), labels = c("No sobrevivio", "Sobrevivio")),
    pclass   = factor(pclass, levels = c(1, 2, 3), labels = c("1ra clase", "2da clase", "3ra clase")),
    sex      = factor(sex, levels = c("male", "female"), labels = c("Hombre", "Mujer")),
    age      = age,
    sibsp    = sibsp,
    parch    = parch,
    fare     = fare,
    embarked = embarked
  )

cat(sprintf("Pasajeros reales totales: %d\n", nrow(df)))
cat(sprintf("Con edad registrada: %d (%.1f%%)\n", sum(!is.na(df$age)), 100 * mean(!is.na(df$age))))
cat(sprintf("Sobrevivientes reales: %d (%.1f%%)\n", sum(df$survived == "Sobrevivio"), 100 * mean(df$survived == "Sobrevivio")))

## ------------------------------------------------------------------
## 2) Arbol de decision real (rpart), sin imputar edad artificialmente:
##    rpart maneja NA en variables predictoras via "surrogate splits",
##    no se inventan edades.
## ------------------------------------------------------------------
set.seed(42)
n <- nrow(df)
idx_train <- sample(seq_len(n), size = round(0.75 * n))
train <- df[idx_train, ]
test  <- df[-idx_train, ]

arbol <- rpart(
  survived ~ pclass + sex + age + sibsp + parch + fare,
  data = train,
  method = "class",
  control = rpart.control(maxdepth = 4, minsplit = 20, cp = 0.01)
)

## Precision real en datos de prueba (holdout) -----------------------
pred_test <- predict(arbol, test, type = "class")
acc <- mean(pred_test == test$survived, na.rm = TRUE)
cat(sprintf("\nPrecision real en datos de prueba (holdout 25%%): %.1f%%\n", 100 * acc))

tabla_confusion <- table(Real = test$survived, Prediccion = pred_test)
print(tabla_confusion)

## Importancia real de variables --------------------------------------
importancia <- arbol$variable.importance
importancia_df <- tibble(
  variable = names(importancia),
  importancia = as.numeric(importancia)
) %>% arrange(desc(importancia))
print(importancia_df)

write_csv(importancia_df, "importancia_variables.csv")
write_csv(as.data.frame.matrix(tabla_confusion) %>% rownames_to_column("real"), "matriz_confusion.csv")

## ------------------------------------------------------------------
## 3) Grafica principal: el arbol de decision
## ------------------------------------------------------------------
png("graficas/01_arbol_decision.png", width = 11, height = 8, units = "in", res = 200, bg = bg)
rpart.plot(
  arbol,
  type = 2, extra = 104, under = TRUE,
  box.palette = list(col_accent2, col_accent),
  shadow.col = "#00000022",
  main = "Quien sobrevivio al Titanic: arbol de decision real",
  cex = 0.95
)
dev.off()

## ------------------------------------------------------------------
## 4) Graficas de apoyo: la intuicion antes del arbol
## ------------------------------------------------------------------
p_sexo <- df %>%
  group_by(sex) %>%
  summarise(tasa = mean(survived == "Sobrevivio"), n = n()) %>%
  ggplot(aes(x = sex, y = tasa, fill = sex)) +
  geom_col(width = 0.6) +
  geom_text(aes(label = sprintf("%.0f%%\n(n=%d)", tasa * 100, n)), vjust = -0.3, size = 5, color = fg) +
  scale_y_continuous(labels = label_percent(), limits = c(0, 1), expand = expansion(mult = c(0, 0.15))) +
  scale_fill_manual(values = c(col_accent2, col_accent)) +
  labs(title = "¿Quien tuvo mas probabilidad de sobrevivir?",
       subtitle = "Tasa de supervivencia real por sexo, 1309 pasajeros",
       x = NULL, y = "Tasa de supervivencia",
       caption = "Fuente: titanic3 (Vanderbilt Biostat / Encyclopedia Titanica)")
ggsave("graficas/02_supervivencia_por_sexo.png", p_sexo, width = 8, height = 6, dpi = 200, bg = bg)

p_clase <- df %>%
  group_by(pclass) %>%
  summarise(tasa = mean(survived == "Sobrevivio"), n = n()) %>%
  ggplot(aes(x = pclass, y = tasa, fill = pclass)) +
  geom_col(width = 0.6, fill = col_accent) +
  geom_text(aes(label = sprintf("%.0f%%\n(n=%d)", tasa * 100, n)), vjust = -0.3, size = 5, color = fg) +
  scale_y_continuous(labels = label_percent(), limits = c(0, 1), expand = expansion(mult = c(0, 0.15))) +
  labs(title = "¿Importaba la clase en la que viajabas?",
       subtitle = "Tasa de supervivencia real por clase del boleto, 1309 pasajeros",
       x = NULL, y = "Tasa de supervivencia",
       caption = "Fuente: titanic3 (Vanderbilt Biostat / Encyclopedia Titanica)")
ggsave("graficas/03_supervivencia_por_clase.png", p_clase, width = 8, height = 6, dpi = 200, bg = bg)

p_importancia <- importancia_df %>%
  mutate(variable_es = recode(variable,
    sex = "Sexo", pclass = "Clase", fare = "Tarifa pagada",
    age = "Edad", sibsp = "Hermanos/conyuge a bordo", parch = "Padres/hijos a bordo",
    .default = variable
  )) %>%
  ggplot(aes(x = reorder(variable_es, importancia), y = importancia)) +
  geom_col(fill = col_accent, width = 0.65) +
  coord_flip() +
  labs(title = "¿Que variable decide mas en el arbol?",
       subtitle = "Importancia real de cada variable dentro del modelo (rpart)",
       x = NULL, y = "Importancia (reduccion de impureza)",
       caption = "El primer split del arbol usa la variable mas importante: sexo.")
ggsave("graficas/04_importancia_variables.png", p_importancia, width = 8, height = 5.5, dpi = 200, bg = bg)

cat("\n--- LISTO ---\n")
cat("Grafica principal: graficas/01_arbol_decision.png\n")
cat("Graficas de apoyo: graficas/02, 03, 04\n")
cat("Tablas: importancia_variables.csv, matriz_confusion.csv\n")
