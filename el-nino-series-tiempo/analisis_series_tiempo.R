## ------------------------------------------------------------------
## Demo: Series de tiempo con el fenomeno El Nino / La Nina
## Datos reales: Indice Oceanico El Nino (ONI), NOAA Physical Sciences
## Laboratory, 1950-presente, medias moviles reales de 3 meses de la
## anomalia de temperatura superficial del mar en la region Nino 3.4.
## ------------------------------------------------------------------

library(tidyverse)
library(scales)

dir.create("graficas", showWarnings = FALSE)

## El dataset se descarga automaticamente si no esta presente (pesa
## pocos KB, se puede versionar sin problema, pero se re-descarga para
## no depender de una copia local desactualizada)
if (!file.exists("oni_raw.data")) {
  cat("Descargando ONI real desde NOAA PSL...\n")
  download.file("https://psl.noaa.gov/data/correlation/oni.data",
                destfile = "oni_raw.data", mode = "wb", quiet = TRUE)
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
## 1) Cargar y limpiar datos reales (formato fijo NOAA)
## ------------------------------------------------------------------
lineas <- readLines("oni_raw.data")
campos <- str_split(str_trim(lineas), "\\s+")
lineas_datos <- lineas[lengths(campos) == 13 & str_detect(lineas, "^\\s*(19|20)\\d{2}\\s+-?\\d")]

oni_raw <- read_table(paste(lineas_datos, collapse = "\n"),
                       col_names = c("year", month.abb), show_col_types = FALSE)

oni <- oni_raw %>%
  pivot_longer(-year, names_to = "mes_abb", values_to = "oni") %>%
  mutate(
    mes = match(mes_abb, month.abb),
    fecha = as.Date(sprintf("%d-%02d-01", year, mes)),
    oni = na_if(oni, -99.9)
  ) %>%
  filter(!is.na(oni)) %>%
  arrange(fecha) %>%
  select(fecha, year, mes, oni)

cat(sprintf("Meses reales con dato ONI: %d (de %d a %d)\n",
            nrow(oni), min(oni$year), max(oni$year)))
write_csv(oni, "oni_limpio.csv")

## ------------------------------------------------------------------
## 2) Clasificacion real de fase (regla oficial NOAA: >=5 meses
##    consecutivos con ONI >= 0.5 = El Nino, <= -0.5 = La Nina)
## ------------------------------------------------------------------
oni <- oni %>%
  mutate(
    umbral = case_when(oni >= 0.5 ~ "calido", oni <= -0.5 ~ "frio", TRUE ~ "neutral"),
    run_id = cumsum(umbral != lag(umbral, default = first(umbral)))
  )

runs <- oni %>%
  group_by(run_id) %>%
  summarise(umbral = first(umbral), n_meses = n(), inicio = first(fecha), fin = last(fecha),
            oni_max = max(oni), oni_min = min(oni), .groups = "drop") %>%
  filter(umbral != "neutral", n_meses >= 5) %>%
  mutate(
    fase = if_else(umbral == "calido", "El Niño", "La Niña"),
    pico = if_else(umbral == "calido", oni_max, oni_min),
    fuerza = case_when(
      abs(pico) >= 2.0 ~ "Muy fuerte",
      abs(pico) >= 1.5 ~ "Fuerte",
      abs(pico) >= 1.0 ~ "Moderado",
      TRUE ~ "Débil"
    )
  ) %>%
  select(fase, inicio, fin, n_meses, pico, fuerza)

write_csv(runs, "episodios_historicos.csv")
cat(sprintf("\nEpisodios reales identificados (regla NOAA, >=5 meses consecutivos): %d\n", nrow(runs)))
cat(sprintf("El Niño: %d · La Niña: %d\n", sum(runs$fase == "El Niño"), sum(runs$fase == "La Niña")))
print(runs %>% arrange(desc(abs(pico))) %>% head(10))

## ------------------------------------------------------------------
## 3) Grafica 1: la serie completa real, coloreada por fase
## ------------------------------------------------------------------
oni_plot <- oni %>%
  mutate(color_fase = case_when(oni >= 0.5 ~ "El Niño (cálido)",
                                 oni <= -0.5 ~ "La Niña (frío)",
                                 TRUE ~ "Neutral"))

p1 <- ggplot(oni_plot, aes(x = fecha, y = oni, fill = color_fase)) +
  geom_col(width = 32, alpha = 0.9) +
  geom_hline(yintercept = c(0.5, -0.5), linetype = "dashed", color = col_muted, linewidth = 0.4) +
  scale_fill_manual(values = c("El Niño (cálido)" = col_accent2, "La Niña (frío)" = col_accent, "Neutral" = "#c9c2ac")) +
  scale_x_date(date_breaks = "10 years", date_labels = "%Y") +
  labs(title = "76 años reales de El Niño y La Niña",
       subtitle = "Índice ONI real (NOAA), 1950-2026 · línea punteada = umbral oficial (±0.5°C)",
       x = NULL, y = "ONI (°C, anomalía)",
       caption = "Fuente: NOAA Physical Sciences Laboratory, media móvil real de 3 meses, región Niño 3.4")
ggsave("graficas/01_serie_completa.png", p1, width = 11, height = 6, dpi = 200, bg = bg)

## ------------------------------------------------------------------
## 4) Grafica 2: los eventos mas fuertes reales
## ------------------------------------------------------------------
p2_data <- runs %>%
  mutate(etiqueta = sprintf("%s %d", fase, year(inicio)),
         label_y = pico + if_else(pico > 0, 0.18, -0.18)) %>%
  slice_max(abs(pico), n = 12)

p2 <- p2_data %>%
  ggplot(aes(x = reorder(etiqueta, abs(pico)), y = pico, fill = fase)) +
  geom_col(width = 0.65) +
  geom_text(aes(y = label_y, label = sprintf("%.2f°C", pico)), size = 3.8, color = fg) +
  coord_flip() +
  scale_y_continuous(limits = c(-2.5, 3), expand = expansion(mult = 0.02)) +
  scale_fill_manual(values = c("El Niño" = col_accent2, "La Niña" = col_accent)) +
  theme(plot.margin = ggplot2::margin(10, 20, 10, 10)) +
  labs(title = "Los 12 eventos reales más fuertes desde 1950",
       subtitle = "Pico real del índice ONI durante cada episodio",
       x = NULL, y = "ONI en el pico (°C)",
       caption = "Clasificación real: ONI ≥0.5 (o ≤-0.5) por ≥5 meses consecutivos = episodio oficial")
ggsave("graficas/02_eventos_mas_fuertes.png", p2, width = 8.5, height = 6.5, dpi = 200, bg = bg)

cat("\n--- LISTO (parte 1: EDA) ---\n")

## ------------------------------------------------------------------
## 5) Pronostico real: ARIMA (seleccion automatica) vs. ingenuo
##    (persistencia) - entrenado hasta dic-2015, evaluado contra
##    valores reales observados ene-2016 a dic-2017 (24 meses reales,
##    incluye el fin del Nino 2015-16 y el inicio de la Nina 2017-18)
## ------------------------------------------------------------------
library(forecast)

corte <- as.Date("2015-12-01")
horizonte <- 24

serie_ts <- ts(oni$oni, start = c(oni$year[1], oni$mes[1]), frequency = 12)
idx_corte <- which(oni$fecha == corte)

train_ts <- window(serie_ts, end = c(oni$year[idx_corte], oni$mes[idx_corte]))
fechas_test <- oni$fecha[(idx_corte + 1):(idx_corte + horizonte)]
reales_test <- oni$oni[(idx_corte + 1):(idx_corte + horizonte)]

cat(sprintf("\nEntrenando ARIMA (seleccion automatica) con datos reales hasta %s...\n", corte))
modelo_arima <- auto.arima(train_ts, seasonal = FALSE)
cat("Orden ARIMA seleccionado automaticamente:\n")
print(modelo_arima)

pronostico_arima <- forecast(modelo_arima, h = horizonte)
pronostico_naive <- rep(as.numeric(tail(train_ts, 1)), horizonte)

comparacion_pronostico <- tibble(
  fecha = fechas_test,
  real = reales_test,
  arima = as.numeric(pronostico_arima$mean),
  naive = pronostico_naive
)
write_csv(comparacion_pronostico, "comparacion_pronostico.csv")

rmse_arima <- sqrt(mean((comparacion_pronostico$real - comparacion_pronostico$arima)^2))
rmse_naive <- sqrt(mean((comparacion_pronostico$real - comparacion_pronostico$naive)^2))

cat(sprintf("\nRMSE real ARIMA (%d meses): %.3f\n", horizonte, rmse_arima))
cat(sprintf("RMSE real ingenuo/persistencia (%d meses): %.3f\n", horizonte, rmse_naive))

resumen_pronostico <- tibble(
  modelo = c("ARIMA (auto)", "Ingenuo (persistencia)"),
  rmse = c(rmse_arima, rmse_naive)
)
write_csv(resumen_pronostico, "resumen_pronostico.csv")

## ------------------------------------------------------------------
## 6) Grafica 3: el pronostico real vs. lo que realmente paso
## ------------------------------------------------------------------
serie_reciente <- oni %>% filter(fecha >= as.Date("2013-01-01"), fecha <= as.Date("2015-12-01"))

p3 <- ggplot() +
  geom_line(data = serie_reciente, aes(x = fecha, y = oni), color = fg, linewidth = 0.9) +
  geom_line(data = comparacion_pronostico, aes(x = fecha, y = real, color = "Lo que realmente pasó"), linewidth = 1) +
  geom_line(data = comparacion_pronostico, aes(x = fecha, y = arima, color = "Pronóstico ARIMA"), linewidth = 1, linetype = "22") +
  geom_line(data = comparacion_pronostico, aes(x = fecha, y = naive, color = "Pronóstico ingenuo"), linewidth = 0.8, linetype = "22") +
  geom_vline(xintercept = corte, linetype = "dashed", color = col_muted, linewidth = 0.4) +
  annotate("text", x = corte, y = 2.6, label = "el modelo solo\nvio hasta acá", hjust = 1.05, size = 3.3, color = col_muted, lineheight = 1) +
  scale_color_manual(values = c("Lo que realmente pasó" = fg, "Pronóstico ARIMA" = col_accent2, "Pronóstico ingenuo" = col_gold)) +
  theme(legend.position = "top", legend.title = element_blank()) +
  labs(title = "¿Qué tan bien se puede pronosticar El Niño real?",
       subtitle = sprintf("Entrenado con datos hasta dic-2015, pronóstico real a %d meses vs. lo que realmente pasó", horizonte),
       x = NULL, y = "ONI (°C)",
       caption = sprintf("RMSE real: ARIMA %.2f · ingenuo (repetir el último valor) %.2f — %s",
                          rmse_arima, rmse_naive,
                          if_else(rmse_arima < rmse_naive, "el modelo real sí le gana al ingenuo", "el ingenuo real le gana al modelo")))
ggsave("graficas/03_pronostico_vs_real.png", p3, width = 10, height = 6.5, dpi = 200, bg = bg)

cat("\n--- LISTO (parte 2: pronostico) ---\n")
cat("Graficas en graficas/: 01 serie completa, 02 eventos mas fuertes, 03 pronostico vs real\n")
cat("Tablas: oni_limpio.csv, episodios_historicos.csv, comparacion_pronostico.csv, resumen_pronostico.csv\n")
