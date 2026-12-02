# ==============================================================================
# Fundamentos de Programación para Análisis Económico · UdeC-EAN
# Equipo: Luis Omar Aburto · Damian Ignacio Correa
# ==============================================================================

library(haven)
library(dplyr)
library(ggplot2)
library(scales)
library(patchwork)

azul  <- "#223c6a"
oro   <- "#e69b0a"
gris  <- "grey75"
miles <- label_number(big.mark = ".", decimal.mark = ",")

# Tema propio como función + theme_set() 

tema_fppe <- function(base = 13) {
  theme_minimal(base_size = base) +
    theme(
      panel.grid.minor   = element_blank(),
      panel.grid.major.y = element_blank(),
      plot.title         = element_text(face = "bold", color = azul),
      plot.subtitle      = element_text(color = "grey40"),
      plot.caption       = element_text(color = "grey50", hjust = 0),
      legend.position    = "top"
    )
}
theme_set(tema_fppe())

# 1. Cargar base limpia desde Stata
datos <- read_dta("data/processed/casen_nuble_limpia.dta") |>
  mutate(
    nivel_educ = as_factor(nivel_educ),
    sexo_txt   = ifelse(mujer == 1, "Mujer", "Hombre")
  )

# 2. Calcular ingresos ponderados por nivel educativo
resumen_educ <- datos |>
  group_by(nivel_educ) |>
  summarise(
    n             = n(),
    ingreso_medio = weighted.mean(yoprcor, expr),
    mediana       = median(yoprcor),
    .groups       = "drop"
  )

resumen_educ

# Guardar tabla resumen en CSV
dir.create("output/tablas", recursive = TRUE, showWarnings = FALSE)
write.csv(resumen_educ, "output/tablas/resumen_descriptivo.csv", row.names = FALSE)

# ------------------------------------------------------------------------------
# FIGURA 1: Ingreso mensual promedio por nivel educativo (destacando Media)
# ------------------------------------------------------------------------------
ing_media <- resumen_educ$ingreso_medio[resumen_educ$nivel_educ == "Media"]

fig1 <- resumen_educ |>
  mutate(destacar = nivel_educ == "Media") |>
  ggplot(aes(nivel_educ, ingreso_medio, fill = destacar)) +
  geom_col(show.legend = FALSE) +
  geom_text(aes(label = miles(round(ingreso_medio, 0))), vjust = -0.4, size = 3.5) +
  geom_hline(yintercept = ing_media, linetype = "dashed") +
  scale_fill_manual(values = c(`TRUE` = oro, `FALSE` = azul)) +
  scale_y_continuous(labels = miles, limits = c(0, 1300000)) +
  labs(
    title    = "En Ñuble, un título profesional más que duplica el ingreso de enseñanza media",
    subtitle = "Ingreso mensual promedio ponderado · CASEN 2024 (ocupados 25 a 64 años)",
    x        = NULL,
    y        = "Ingreso mensual promedio ($)",
    caption  = "Fuente: CASEN 2024 (N = 3.119; ponderado con expr). Línea: referencia Enseñanza Media."
  )

fig1

# ------------------------------------------------------------------------------
# FIGURA 2: Ingreso mensual promedio por nivel educativo y sexo
# ------------------------------------------------------------------------------
resumen_sexo <- datos |>
  group_by(nivel_educ, sexo_txt) |>
  summarise(
    ingreso_medio = weighted.mean(yoprcor, expr),
    .groups       = "drop"
  )

fig2 <- ggplot(resumen_sexo, aes(nivel_educ, ingreso_medio, fill = sexo_txt)) +
  geom_col(position = "dodge") +
  geom_text(
    aes(label = miles(round(ingreso_medio / 1000, 0))),
    position = position_dodge(width = 0.9),
    vjust    = -0.4,
    size     = 3
  ) +
  scale_fill_manual(values = c(Hombre = azul, Mujer = oro)) +
  scale_y_continuous(labels = miles, limits = c(0, 1450000)) +
  labs(
    title    = "La brecha salarial entre hombres y mujeres persiste en todos los niveles educativos",
    subtitle = "Ingreso mensual promedio ponderado (etiquetas sobre barras en miles de $)",
    x        = NULL,
    y        = "Ingreso mensual promedio ($)",
    fill     = NULL,
    caption  = "Fuente: CASEN 2024 (N = 3.119; ponderado con expr). Elaboración propia."
  )

fig2

# ------------------------------------------------------------------------------
# EXPORTAR FIGURAS
# ------------------------------------------------------------------------------
dir.create("output/figuras", recursive = TRUE, showWarnings = FALSE)

ggsave("output/figuras/fig1_ingreso_educacion.png", fig1, width = 9, height = 5, dpi = 300)
ggsave("output/figuras/fig1_ingreso_educacion.pdf", fig1, width = 9, height = 5)

ggsave("output/figuras/fig2_brecha_sexo_educacion.png", fig2, width = 9, height = 5, dpi = 300)
ggsave("output/figuras/fig2_brecha_sexo_educacion.pdf", fig2, width = 9, height = 5)
