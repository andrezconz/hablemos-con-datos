## ------------------------------------------------------------------
## Demo: Series de tiempo con trafico aereo real
## Datos reales: pasajeros diarios reales que pasaron por checkpoints
## de la TSA (Administracion de Seguridad en el Transporte, EE.UU.),
## 1 ene 2019 - presente. Incluye el colapso real por COVID-19.
## ------------------------------------------------------------------

library(tidyverse)
library(scales)
library(forecast)

dir.create("graficas", showWarnings = FALSE)

## El dataset se scrapea de las paginas reales de TSA si no esta
## presente localmente (son tablas HTML publicas, un anio por pagina)
if (!file.exists("tsa_trafico_diario.csv")) {
  cat("Descargando datos reales de trafico aereo desde TSA.gov...\n")
  paginas <- c(sprintf("https://www.tsa.gov/travel/passenger-volumes/%d", 2019:2025),
               "https://www.tsa.gov/travel/passenger-volumes")
  todas <- map_dfr(paginas, function(url) {
    html <- paste(readLines(url, warn = FALSE), collapse = "\n")
    m <- str_match_all(html, '<td class="text-align-center">(\\d+/\\d+/\\d+)</td><td class="text-align-center">([\\d,]+)</td>')[[1]]
    tibble(fecha_raw = m[, 2], pasajeros_raw = m[, 3])
  })
  todas <- todas %>%
    distinct(fecha_raw, .keep_all = TRUE) %>%
    mutate(fecha = mdy(fecha_raw), pasajeros = as.numeric(str_remove_all(pasajeros_raw, ","))) %>%
    arrange(fecha) %>%
    select(fecha, pasajeros)
  write_csv(todas, "tsa_trafico_diario.csv")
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
trafico <- read_csv("tsa_trafico_diario.csv", show_col_types = FALSE) %>%
  mutate(dia_semana = wday(fecha, label = TRUE, abbr = FALSE, week_start = 1, locale = "es_ES.UTF-8"))

cat(sprintf("Dias reales cargados: %d (de %s a %s)\n", nrow(trafico), min(trafico$fecha), max(trafico$fecha)))
write_csv(trafico, "trafico_limpio.csv")

## ------------------------------------------------------------------
## 2) Grafica 1: la serie completa real (con el colapso real de COVID)
## ------------------------------------------------------------------
minimo <- trafico %>% slice_min(pasajeros, n = 1)

p1 <- ggplot(trafico, aes(x = fecha, y = pasajeros)) +
  geom_line(color = col_accent, linewidth = 0.4) +
  geom_point(data = minimo, aes(x = fecha, y = pasajeros), color = col_accent2, size = 2.5) +
  annotate("segment", x = minimo$fecha, xend = minimo$fecha + 220, y = minimo$pasajeros, yend = 1350000,
           color = col_muted, linewidth = 0.4) +
  annotate("text", x = minimo$fecha + 230, y = 1350000,
           label = sprintf("%s: %s pasajeros reales\n(-%.0f%% vs. el promedio de 2019)",
                            format(minimo$fecha, "%d %b %Y"), comma(minimo$pasajeros),
                            100 * (1 - minimo$pasajeros / mean(trafico$pasajeros[trafico$fecha < as.Date("2020-01-01")]))),
           hjust = 0, size = 3.6, color = fg, lineheight = 1.1) +
  scale_y_continuous(labels = comma) +
  scale_x_date(date_breaks = "1 year", date_labels = "%Y") +
  labs(title = "El colapso real del tráfico aéreo por COVID-19",
       subtitle = "Pasajeros reales diarios en checkpoints de TSA, EE.UU., 2019-2026",
       x = NULL, y = "Pasajeros reales por día",
       caption = "Fuente: TSA (Transportation Security Administration), datos públicos diarios")
ggsave("graficas/01_serie_completa.png", p1, width = 11, height = 6, dpi = 200, bg = bg)

## ------------------------------------------------------------------
## 3) Grafica 2: el patron semanal real (excluyendo 2020, año atipico)
## ------------------------------------------------------------------
patron_semanal <- trafico %>%
  filter(fecha >= as.Date("2022-01-01")) %>%
  group_by(dia_semana) %>%
  summarise(promedio = mean(pasajeros), .groups = "drop")

p2 <- ggplot(patron_semanal, aes(x = dia_semana, y = promedio)) +
  geom_col(fill = col_accent, width = 0.65) +
  geom_text(aes(label = comma(promedio, accuracy = 1000)), vjust = -0.4, size = 3.8, color = fg) +
  scale_y_continuous(labels = comma, expand = expansion(mult = c(0, 0.15))) +
  labs(title = "¿Qué día de la semana vuela más gente?",
       subtitle = "Promedio real de pasajeros por día de la semana, 2022-2026 (excluye el año atípico 2020)",
       x = NULL, y = "Pasajeros reales promedio",
       caption = "Fuente: TSA, datos públicos diarios")
ggsave("graficas/02_patron_semanal.png", p2, width = 9, height = 6, dpi = 200, bg = bg)

cat("\n--- LISTO (parte 1: EDA) ---\n")

## ------------------------------------------------------------------
## 4) Pronostico real: ARIMA estacional (semanal) vs. ingenuo
##    estacional (repetir el mismo dia de la semana anterior).
##    Entrenado con un periodo reciente y estable (2023-2025, fuera
##    del shock de COVID) - se pronostica ene-feb 2026 y se compara
##    contra lo que realmente paso.
## ------------------------------------------------------------------
corte <- as.Date("2025-12-31")
horizonte <- 59  # ene-feb 2026 reales

serie_train <- trafico %>% filter(fecha >= as.Date("2023-01-01"), fecha <= corte)
serie_test  <- trafico %>% filter(fecha > corte, fecha <= corte + horizonte)

train_ts <- ts(serie_train$pasajeros, frequency = 7)

cat(sprintf("\nEntrenando ARIMA estacional (semanal) con datos reales de %s a %s...\n",
            min(serie_train$fecha), max(serie_train$fecha)))
modelo_arima <- auto.arima(train_ts, seasonal = TRUE, stepwise = TRUE, approximation = TRUE)
cat("Orden seleccionado automaticamente:\n")
print(modelo_arima)

pronostico_arima <- forecast(modelo_arima, h = horizonte)

## Ingenuo estacional real: repetir el valor real de exactamente 7 dias antes
naive_estacional <- serie_train %>% slice_tail(n = 7) %>% pull(pasajeros)
pronostico_naive <- rep(naive_estacional, length.out = horizonte)

comparacion_pronostico <- tibble(
  fecha = serie_test$fecha,
  real = serie_test$pasajeros,
  arima = as.numeric(pronostico_arima$mean),
  naive = pronostico_naive
)
write_csv(comparacion_pronostico, "comparacion_pronostico.csv")

rmse_arima <- sqrt(mean((comparacion_pronostico$real - comparacion_pronostico$arima)^2))
rmse_naive <- sqrt(mean((comparacion_pronostico$real - comparacion_pronostico$naive)^2))

cat(sprintf("\nRMSE real ARIMA (%d dias): %s pasajeros\n", horizonte, comma(round(rmse_arima))))
cat(sprintf("RMSE real ingenuo estacional (%d dias): %s pasajeros\n", horizonte, comma(round(rmse_naive))))

resumen_pronostico <- tibble(modelo = c("ARIMA estacional (auto)", "Ingenuo estacional (semana anterior)"),
                              rmse = c(rmse_arima, rmse_naive))
write_csv(resumen_pronostico, "resumen_pronostico.csv")

## ------------------------------------------------------------------
## 5) Grafica 3: el pronostico real vs. lo que realmente paso
## ------------------------------------------------------------------
reciente <- trafico %>% filter(fecha >= corte - 60, fecha <= corte)

p3 <- ggplot() +
  geom_line(data = reciente, aes(x = fecha, y = pasajeros), color = fg, linewidth = 0.7) +
  geom_line(data = comparacion_pronostico, aes(x = fecha, y = real, color = "Lo que realmente pasó"), linewidth = 0.9) +
  geom_line(data = comparacion_pronostico, aes(x = fecha, y = arima, color = "Pronóstico ARIMA"), linewidth = 0.9, linetype = "22") +
  geom_line(data = comparacion_pronostico, aes(x = fecha, y = naive, color = "Pronóstico ingenuo\n(repite la semana anterior)"), linewidth = 0.7, linetype = "22") +
  geom_vline(xintercept = corte, linetype = "dashed", color = col_muted, linewidth = 0.4) +
  scale_y_continuous(labels = comma) +
  scale_color_manual(values = c("Lo que realmente pasó" = fg, "Pronóstico ARIMA" = col_accent2,
                                 "Pronóstico ingenuo\n(repite la semana anterior)" = col_gold)) +
  theme(legend.position = "top", legend.title = element_blank(), legend.text = element_text(size = 9)) +
  labs(title = "¿Qué tan bien se puede pronosticar el tráfico aéreo real?",
       subtitle = sprintf("Entrenado hasta el 31-dic-2025, pronóstico real a %d días vs. lo que realmente pasó", horizonte),
       x = NULL, y = "Pasajeros reales por día",
       caption = sprintf("RMSE real: ARIMA %s · ingenuo estacional %s pasajeros/día — %s",
                          comma(round(rmse_arima)), comma(round(rmse_naive)),
                          if_else(rmse_arima < rmse_naive, "el modelo real sí le gana al ingenuo", "el ingenuo estacional real le gana al modelo")))
ggsave("graficas/03_pronostico_vs_real.png", p3, width = 11, height = 6.5, dpi = 200, bg = bg)

cat("\n--- LISTO (parte 2: pronostico) ---\n")
cat("Graficas en graficas/: 01 serie completa, 02 patron semanal, 03 pronostico vs real\n")
cat("Tablas: trafico_limpio.csv, comparacion_pronostico.csv, resumen_pronostico.csv\n")
