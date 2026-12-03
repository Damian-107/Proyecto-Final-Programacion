# Proyecto Final · Fundamentos de Programación para Análisis Económico

## Equipo
- Luis Omar Aburto
- Damian Ignacio Correa

## Pregunta de investigación
¿Cuánto más ganan al mes los ocupados de 25 a 64 años de la Región de Ñuble que alcanzaron formación técnica de nivel superior y formación profesional o posgrado, respecto de quienes cuentan con enseñanza media como máximo nivel educacional al que asistieron?

## Fuente de datos
- **Encuesta:** Encuesta de Caracterización Socioeconómica Nacional (CASEN) 2024, Ministerio de Desarrollo Social y Familia.
- **Enlace:** [https://observatorio.ministeriodesarrollosocial.gob.cl/encuesta-casen-2024](https://observatorio.ministeriodesarrollosocial.gob.cl/encuesta-casen-2024)
- **Fecha de descarga:** 16/11/2026
- **Formato:** `.dta` (Stata)
- **Archivo:** `data/raw/casen_2024.dta` (datos originales sin editar; excluido del repositorio Git por superar los 2,5 GB)

### Muestra
- **Unidad de observación:** personas ocupadas (`activ == 1`) de 25 a 64 años en la Región de Ñuble (`region == 16`).
- **Tamaños muestrales:** 218.367 personas en la base nacional; 9.392 en Ñuble; 3.259 ocupados de 25 a 64 años; **3.119 observaciones con ingreso válido** (`yoprcor > 0`, tras diagnosticar y excluir 140 casos sin ingreso reportado o no positivo, correspondientes a trabajadores no remunerados o no respuesta de ingresos). En las especificaciones con controles se emplean **3.107 observaciones** debido a 12 casos sin registro de años de escolaridad (`esc`).
- **Factor de expansión regional:** `expr`.

### Variables principales
`yoprcor` (ingreso de la ocupación principal corregido), `yoprcor_w` (ingreso winsorizado en percentiles 1 y 99), `ln_yoprcor` y `ln_yoprcor_w` (logaritmos naturales del ingreso), `e6a` (nivel educacional más alto al que asiste o asistió), `esc` (años de escolaridad), `edad`, `exp` y `exp2` (experiencia laboral potencial y su cuadrado), `sexo` (`mujer`), `area` (`rural`), `region`, `activ`, `expr`.

### Grupos educativos (`nivel_educ`)
Construidos a partir de `e6a` (máximo nivel educacional al que asistió, sin exigir término o titulación):

| Categoría | Regla en CASEN (`e6a`) | N muestral |
|---|---|---|
| 1. Básica o menos | `e6a` entre 1 y 7 | 542 |
| 2. Media (**referencia**, `ib2.`) | `e6a` entre 8 y 11 | 1.398 |
| 3. Técnico superior | `e6a == 12` | 380 |
| 4. Profesional o posgrado | `e6a` entre 13 y 15 | 799 |

## Estructura del proyecto y scripts
| Archivo / Carpeta | Herramienta | Qué hace |
|---|---|---|
| `data/raw/casen_2024.dta` | — | Base original CASEN 2024 sin modificaciones. |
| `scripts/00_verificar_datos.do` | Stata | Verifica apertura de la base cruda, tamaños muestrales, variables clave y percentiles extremos antes de limpiar. |
| `scripts/01_limpiar.do` | Stata | Filtra Ñuble (`region == 16`), ocupados (`activ == 1`) de 25 a 64 años, diagnostica y excluye los 140 casos sin ingreso válido, trata outliers creando `yoprcor_w` (winsorización p1–p99), genera `ln_yoprcor`, `nivel_educ`, `exp`, `exp2`, `mujer` y `rural`, y guarda `data/processed/casen_nuble_limpia.dta`. |
| `scripts/02_modelar.do` | Stata | Estima tres modelos de regresión salarial (Mincer básico, Mincer ampliado con controles y prueba de robustez winsorizada) ponderados por `expr` con errores estándar robustos y categoría base en Enseñanza Media (`ib2.nivel_educ`), exportando `output/tablas/tabla_modelos.tex`. |
| `scripts/03_figuras.R` | R | Lee `data/processed/casen_nuble_limpia.dta` con `haven`, calcula promedios ponderados en pesos y exporta las figuras del informe y presentación en `output/figuras/` (`PNG` a 300 dpi y `PDF`). |
| `data/processed/casen_nuble_limpia.dta` | Stata | Base limpia lista para el análisis econométrico y gráfico (3.119 observaciones). |
| `output/logs/` | Stata | Registros completos de ejecución (`verificacion_datos.log`, `01_limpiar.log` y `02_modelar.log`). |
| `output/tablas/` | Stata / R | Tabla LaTeX de regresiones (`tabla_modelos.tex`) y resumen descriptivo ponderado (`resumen_descriptivo.csv`). |
| `output/figuras/` | R | Visualizaciones reproducibles (`fig1_ingreso_educacion` y `fig2_brecha_sexo_educacion`). |
| `informe.tex` / `informe.pdf` | LaTeX | Informe final escrito reproducible que integra automáticamente las figuras y la tabla de resultados. |
| `presentacion.qmd` / `presentacion.html` | Quarto | Presentación ejecutiva de 5 diapositivas para la exposición oral. |

## Especificación del modelo estimado
$$\ln(\text{yoprcor}) = \beta_0 + \beta_1 \text{Básica} + \beta_2 \text{Técnico} + \beta_3 \text{Profesional} + \beta_4 \text{exp} + \beta_5 \text{exp}^2 + \beta_6 \text{mujer} + \beta_7 \text{rural} + \varepsilon$$

- **Categoría de referencia:** Enseñanza Media (`ib2.nivel_educ`).
- **Salida visible:** [`output/logs/02_modelar.log`](output/logs/02_modelar.log) y [`output/tablas/tabla_modelos.tex`](output/tablas/tabla_modelos.tex).

## Cómo reproducir de cero
1. Clonar el repositorio en su equipo local.
2. Descargar la base CASEN 2024 desde el enlace del Observatorio Social y ubicarla sin editar en `data/raw/casen_2024.dta`.
3. En Stata, fijar el directorio de trabajo en la raíz del proyecto y ejecutar en orden:
   - `do scripts/00_verificar_datos.do`
   - `do scripts/01_limpiar.do`
   - `do scripts/02_modelar.do`
4. En RStudio, abrir el proyecto en la carpeta raíz y ejecutar `scripts/03_figuras.R` para generar los gráficos en `output/figuras/`.
5. Compilar `informe.tex` (a PDF) y renderizar `presentacion.qmd` (a HTML).

## Declaración de autoría humana y uso de IA
- **Integrantes y responsabilidades:** Luis Omar Aburto y Damian Ignacio Correa.
- **Herramientas de IA utilizadas:** Claude y Gemini.
- **Para qué se usaron:** Revisión de cumplimiento de pauta, depuración de errores de sintaxis en Stata y R, y estructuración reproducible de scripts, informe en LaTeX y presentación en Quarto.
- **Qué hizo el equipo:** Descargó y verificó la base CASEN 2024, definió los filtros y variables del modelo, ejecutó los scripts en Stata y R, validó los resultados obtenidos y redactó el análisis económico.