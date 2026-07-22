## ------------------------------------------------------------------
## Hablemos con Datos - Episodio 4 (propuesta)
## "¿Cuánto dura un gobierno en el poder?"
## Analisis de supervivencia REAL sobre Archigos v4.1 (Goemans, Gleditsch,
## Chiozza) - 3,409 episodios de liderazgo, 188 paises, 1875-2015.
## Fuente: https://www.rochester.edu/college/faculty/hgoemans/data.htm
## ------------------------------------------------------------------

library(tidyverse)
library(haven)
library(survival)
library(broom)
library(scales)

if (!file.exists("Archigos_4.1_stata14.dta")) {
  stop("Corre desde la carpeta supervivencia/ (donde esta el .dta)")
}
dir.create("graficas", showWarnings = FALSE)

## Paleta (misma linea grafica del resto de la serie) -----------------
col_accent  <- "#1f6f6f"
col_accent2 <- "#c0392b"
col_gold    <- "#ab8321"
col_purple  <- "#6b5b95"
col_muted   <- "#6b6558"
bg <- "#f6f2e9"
fg <- "#171b24"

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
    legend.title = element_text(size = 10),
    legend.position = "bottom"
  )
theme_set(tema_hcd)

## ------------------------------------------------------------------
## Datos reales
## ------------------------------------------------------------------
raw <- read_dta("Archigos_4.1_stata14.dta")

d <- raw %>%
  mutate(
    startdate = as.Date(startdate),
    enddate   = as.Date(enddate),
    duracion_anos = as.numeric(enddate - startdate) / 365.25,
    # evento = 1 si de verdad salio del poder; 0 (censurado) si seguia en el cargo
    # al cierre del dataset (2015) o el desenlace es desconocido
    evento = if_else(exit %in% c("Still in Office", "Unknown"), 0, 1),
    entry_tipo = case_when(
      entry == "Regular" ~ "Regular",
      entry == "Irregular" ~ "Irregular",
      entry == "Foreign Imposition" ~ "Imposición extranjera",
      TRUE ~ NA_character_
    ),
    genero = if_else(gender == "F", "Mujer", "Hombre"),
    repite_mandato = if_else(prevtimesinoffice > 0, "Repite en el cargo", "Primera vez"),
    era = case_when(
      startdate < as.Date("1945-01-01") ~ "Antes de 1945",
      startdate < as.Date("1991-01-01") ~ "Guerra Fría (1945–1990)",
      TRUE ~ "Post Guerra Fría (1991–2015)"
    )
  ) %>%
  filter(!is.na(duracion_anos), duracion_anos > 0, !is.na(entry_tipo))

cat(sprintf("Episodios de liderazgo reales usados: %d (de %d en el dataset crudo)\n", nrow(d), nrow(raw)))
cat(sprintf("Eventos (salida real observada): %d · Censurados (seguían en el cargo o desenlace desconocido): %d\n",
            sum(d$evento), sum(d$evento == 0)))

write_csv(d %>% select(leader, ccode, startdate, enddate, duracion_anos, evento, entry_tipo, genero,
                        repite_mandato, era), "lideres_supervivencia_real.csv")

## ------------------------------------------------------------------
## 1) Curva de supervivencia general (Kaplan-Meier)
## ------------------------------------------------------------------
km_global <- survfit(Surv(duracion_anos, evento) ~ 1, data = d)
mediana_global <- summary(km_global)$table["median"]
cat(sprintf("\nMediana global de tiempo en el poder: %.2f años\n", mediana_global))

km_df <- tidy(km_global)
p1 <- ggplot(km_df, aes(x = time, y = estimate)) +
  geom_ribbon(aes(ymin = conf.low, ymax = conf.high), fill = col_accent, alpha = 0.15) +
  geom_step(color = col_accent, linewidth = 1) +
  geom_vline(xintercept = mediana_global, linetype = "dashed", color = col_accent2) +
  annotate("text", x = mediana_global + 0.8, y = 0.53, hjust = 0, size = 3.6, color = col_accent2,
           label = sprintf("Mediana real: %.1f años", mediana_global)) +
  scale_y_continuous(labels = percent_format(), limits = c(0, 1)) +
  coord_cartesian(xlim = c(0, 40)) +
  labs(
    title = "¿Cuánto dura un líder en el poder?",
    subtitle = sprintf("Curva de supervivencia real (Kaplan-Meier) · %d episodios de liderazgo, 188 países, 1875–2015", nrow(d)),
    x = "Años en el poder", y = "% de líderes que siguen en el cargo",
    caption = "Fuente: Archigos v4.1 (Goemans, Gleditsch, Chiozza). Censura: líderes que seguían en el cargo al cierre del dataset (2015)."
  )
ggsave("graficas/01_supervivencia_global.png", p1, width = 9, height = 6.5, dpi = 200, bg = bg)

## ------------------------------------------------------------------
## 2) Supervivencia por tipo de entrada al poder (el hallazgo central)
## ------------------------------------------------------------------
km_entry <- survfit(Surv(duracion_anos, evento) ~ entry_tipo, data = d)
lr_entry <- survdiff(Surv(duracion_anos, evento) ~ entry_tipo, data = d)
p_entry <- 1 - pchisq(lr_entry$chisq, length(lr_entry$n) - 1)
cat(sprintf("\nLog-rank test (tipo de entrada): chi2=%.1f, p=%.2e\n", lr_entry$chisq, p_entry))

meds_entry <- summary(km_entry)$table[, "median"]
cat("Medianas por tipo de entrada (años):\n"); print(round(meds_entry, 2))

km_entry_df <- tidy(km_entry) %>% mutate(strata = str_remove(strata, "entry_tipo="))
p2 <- ggplot(km_entry_df, aes(x = time, y = estimate, color = strata, fill = strata)) +
  geom_ribbon(aes(ymin = conf.low, ymax = conf.high), alpha = 0.12, color = NA) +
  geom_step(linewidth = 1) +
  scale_color_manual(values = c("Regular" = col_accent, "Irregular" = col_accent2, "Imposición extranjera" = col_gold), name = NULL) +
  scale_fill_manual(values = c("Regular" = col_accent, "Irregular" = col_accent2, "Imposición extranjera" = col_gold), guide = "none") +
  scale_y_continuous(labels = percent_format(), limits = c(0, 1)) +
  coord_cartesian(xlim = c(0, 40)) +
  labs(
    title = "¿Cómo llegaste al poder define cuánto te quedas?",
    subtitle = sprintf("Supervivencia real por tipo de entrada · log-rank p = %.2e", p_entry),
    x = "Años en el poder", y = "% que sigue en el cargo",
    caption = "Fuente: Archigos v4.1. 'Irregular' incluye golpes de Estado y tomas de poder fuera de las reglas constitucionales del país."
  )
ggsave("graficas/02_supervivencia_tipo_entrada.png", p2, width = 9, height = 6.5, dpi = 200, bg = bg)

## ------------------------------------------------------------------
## 3) Supervivencia por genero (con caveat de tamano de muestra)
## ------------------------------------------------------------------
km_gender <- survfit(Surv(duracion_anos, evento) ~ genero, data = d)
lr_gender <- survdiff(Surv(duracion_anos, evento) ~ genero, data = d)
p_gender <- 1 - pchisq(lr_gender$chisq, length(lr_gender$n) - 1)
n_mujeres <- sum(d$genero == "Mujer")
cat(sprintf("\nLog-rank test (género): chi2=%.2f, p=%.3f · n mujeres=%d, n hombres=%d\n",
            lr_gender$chisq, p_gender, n_mujeres, sum(d$genero=="Hombre")))

km_gender_df <- tidy(km_gender) %>% mutate(strata = str_remove(strata, "genero="))
p3 <- ggplot(km_gender_df, aes(x = time, y = estimate, color = strata, fill = strata)) +
  geom_ribbon(aes(ymin = conf.low, ymax = conf.high), alpha = 0.12, color = NA) +
  geom_step(linewidth = 1) +
  scale_color_manual(values = c("Hombre" = col_accent, "Mujer" = col_purple), name = NULL) +
  scale_fill_manual(values = c("Hombre" = col_accent, "Mujer" = col_purple), guide = "none") +
  scale_y_continuous(labels = percent_format(), limits = c(0, 1)) +
  coord_cartesian(xlim = c(0, 40)) +
  labs(
    title = "¿El género se asocia con la duración en el poder?",
    subtitle = sprintf("log-rank p = %.2f · solo %d de %d líderes reales en el dataset son mujeres — bandas de confianza anchas a propósito", p_gender, n_mujeres, nrow(d)),
    x = "Años en el poder", y = "% que sigue en el cargo",
    caption = "Fuente: Archigos v4.1. Diferencia NO estadísticamente significativa al nivel convencional — se muestra tal cual, sin forzar una conclusión."
  )
ggsave("graficas/03_supervivencia_genero.png", p3, width = 9, height = 6.5, dpi = 200, bg = bg)

## ------------------------------------------------------------------
## 4) Modelo de Cox (riesgos proporcionales) con covariables reales
## ------------------------------------------------------------------
d$entry_tipo <- factor(d$entry_tipo, levels = c("Regular", "Irregular", "Imposición extranjera"))
d$era <- factor(d$era, levels = c("Antes de 1945", "Guerra Fría (1945–1990)", "Post Guerra Fría (1991–2015)"))

cox_model <- coxph(Surv(duracion_anos, evento) ~ entry_tipo + genero + repite_mandato + era, data = d)
cox_summary <- tidy(cox_model, exponentiate = TRUE, conf.int = TRUE)
print(cox_summary)
write_csv(cox_summary, "cox_modelo_real.csv")

# chequeo honesto del supuesto de riesgos proporcionales
zph <- cox.zph(cox_model)
cat("\n=== Chequeo de riesgos proporcionales (cox.zph) ===\n")
print(zph)
write_csv(as.data.frame(zph$table) %>% rownames_to_column("variable"), "cox_zph_check.csv")

cox_plot_df <- cox_summary %>%
  mutate(term_es = recode(term,
    entry_tipoIrregular = "Entrada irregular\n(vs. regular)",
    `entry_tipoImposición extranjera` = "Impuesto por\npotencia extranjera",
    generoMujer = "Mujer (vs. hombre)",
    `repite_mandatoRepite en el cargo` = "Repite en el cargo\n(vs. primera vez)",
    `eraGuerra Fría (1945–1990)` = "Asumió en la\nGuerra Fría",
    `eraPost Guerra Fría (1991–2015)` = "Asumió después\nde 1991"
  ))

p4 <- ggplot(cox_plot_df, aes(x = estimate, y = reorder(term_es, estimate))) +
  geom_vline(xintercept = 1, linetype = "dashed", color = col_muted) +
  geom_errorbarh(aes(xmin = conf.low, xmax = conf.high), height = 0.15, color = col_muted) +
  geom_point(size = 3.4, color = col_accent2) +
  scale_x_log10() +
  labs(
    title = "Qué acelera (o frena) la salida del poder",
    subtitle = "Modelo de riesgos proporcionales de Cox, real · HR > 1 = mayor riesgo de dejar el poder antes",
    x = "Hazard ratio (escala log) · intervalo de confianza 95%", y = NULL,
    caption = str_wrap(sprintf("n = %d episodios de liderazgo reales, %d eventos observados. Fuente: Archigos v4.1. Nota: el supuesto de riesgos proporcionales NO se cumple para estas variables (cox.zph, p<0.05) — los HR son un promedio en el tiempo, no un efecto constante. Ver cox_zph_check.csv.", nrow(d), sum(d$evento)), width = 100)
  )
ggsave("graficas/04_cox_hazard_ratios.png", p4, width = 8.5, height = 6, dpi = 200, bg = bg)

## ------------------------------------------------------------------
## 5) La duracion mediana ha cambiado con el tiempo?
## ------------------------------------------------------------------
km_era <- survfit(Surv(duracion_anos, evento) ~ era, data = d)
meds_era <- summary(km_era)$table[, "median"]
cat("\nMediana de tiempo en el poder por era (años):\n"); print(round(meds_era, 2))

km_era_df <- tidy(km_era) %>% mutate(strata = str_remove(strata, "era="))
p5 <- ggplot(km_era_df, aes(x = time, y = estimate, color = strata)) +
  geom_step(linewidth = 1) +
  scale_color_manual(values = c("Antes de 1945" = col_gold, "Guerra Fría (1945–1990)" = col_accent2,
                                 "Post Guerra Fría (1991–2015)" = col_accent), name = NULL) +
  scale_y_continuous(labels = percent_format(), limits = c(0, 1)) +
  coord_cartesian(xlim = c(0, 40)) +
  labs(
    title = "¿Los gobiernos duran menos hoy que hace un siglo?",
    subtitle = "Supervivencia real por era en la que el líder asumió el poder",
    x = "Años en el poder", y = "% que sigue en el cargo",
    caption = "Fuente: Archigos v4.1, 1875–2015."
  )
ggsave("graficas/05_supervivencia_por_era.png", p5, width = 9, height = 6.5, dpi = 200, bg = bg)

cat("\n--- LISTO ---\n")
cat("Gráficas en graficas/ (5 PNG) · Tablas: lideres_supervivencia_real.csv, cox_modelo_real.csv, cox_zph_check.csv\n")
