Proyecto Final · Fundamentos de Programación para Análisis Económico

## Equipo
- Luis Omar Aburto
- Damian Ignacio Correa

## Pregunta de investigación
¿Cuánto más ganan al mes los ocupados de 25 a 64 años de la Región de Ñuble con educación media, 
técnica de nivel superior y profesional o posgrado, respecto de quienes cuentan con educación básica o menos?

## Fuente de datos
- **Encuesta:** Encuesta de Caracterización Socioeconómica Nacional (CASEN) 2024, Ministerio de Desarrollo Social y Familia.
- **Enlace:** [https://observatorio.ministeriodesarrollosocial.gob.cl/encuesta-casen-2024](https://observatorio.ministeriodesarrollosocial.gob.cl/encuesta-casen-2024)
- **Fecha de descarga:** 16/11/2026
- **Formato:** `.dta` (Stata)
- **Archivo:** `data/raw/casen_2024.dta` (datos originales sin editar; excluido del repositorio Git por superar los 2,5 GB)

### Muestra
- **Unidad de observación:** personas ocupadas (`activ == 1`) de 25 a 64 años en la Región de Ñuble (`region == 16`).
- **Tamaños muestrales:** 218.367 personas en la base nacional; 9.392 en Ñuble; 3.259 ocupados de 25 a 64 años; **3.119 observaciones con ingreso válido** (`yoprcor > 0`, tras documentar y excluir 140 casos sin ingreso reportado).
- **Factor de expansión regional:** `expr`.

### Variables principales
`yoprcor` (ingreso de la ocupación principal corregido), `ln_yoprcor` (logaritmo natural del ingreso), `e6a` (nivel educacional), `esc` (años de escolaridad), `edad`, `exp` y `exp2` (experiencia laboral potencial y su cuadrado), `sexo` (`mujer`), `area` (`rural`), `region`, `activ`, `expr`.

### Grupos educativos (`nivel_educ`)
| Categoría | Regla en CASEN (`e6a`) | N muestral |
|---|---|---|
| 1. Básica o menos (referencia) | `e6a` entre 1 y 7 | 542 |
| 2. Media | `e6a` entre 8 y 11 | 1.398 |
| 3. Técnico superior | `e6a == 12` | 380 |
| 4. Profesional o posgrado | `e6a` entre 13 y 15 | 799 |

## Estructura del proyecto y scripts (Hito 2)
| Archivo / Carpeta | Herramienta | Qué hace |
|---|---|---|
| `data/raw/casen_2024.dta` | — | Base original CASEN 2024 sin modificaciones. |
| `scripts/01_limpiar.do` | Stata 15 | Filtra Ñuble (`region == 16`), ocupados (`activ == 1`) de 25 a 64 años, excluye los 140 casos sin ingreso válido, crea `ln_yoprcor`, `nivel_educ`, `exp`, `exp2`, `mujer` y `rural`, y guarda `data/processed/casen_nuble_limpia.dta`. |
| `scripts/02_modelar.do` | Stata 15 | Estima dos especificaciones de regresión salarial (Mincer) ponderadas por `expr` con errores estándar robustos y exporta la salida visible en `output/logs/02_modelar.log` y `output/tablas/01_resultados_modelo.csv`. |
| `data/processed/casen_nuble_limpia.dta` | Stata 15 | Base limpia lista para el análisis econométrico (3.119 observaciones). |
| `output/logs/` | Stata 15 | Registros completos de ejecución (`01_limpiar.log` y `02_modelar.log`). |
| `output/tablas/` | Stata 15 | Tabla exportada con coeficientes y errores estándar del modelo (`01_resultados_modelo.csv`). |

## Especificación del modelo estimado (Hito 2)
$$\ln(\text{yoprcor}) = \beta_0 + \beta_1 \text{Media} + \beta_2 \text{Técnico} + \beta_3 \text{Profesional} + \beta_4 \text{exp} + \beta_5 \text{exp}^2 + \beta_6 \text{mujer} + \beta_7 \text{rural} + \varepsilon$$

* **Salida visible del modelo:** Disponible directamente en [`output/logs/02_modelar.log`](output/logs/02_modelar.log) y [`output/tablas/01_resultados_modelo.csv`](output/tablas/01_resultados_modelo.csv).

## Cómo reproducir de cero
1. Clonar el repositorio en su equipo local.
2. Descargar la base CASEN 2024 desde el enlace del Observatorio Social y ubicarla sin editar en `data/raw/casen_2024.dta`.
3. Abrir Stata, establecer el directorio de trabajo en la carpeta raíz del repositorio y ejecutar `scripts/01_limpiar.do` (genera `data/processed/casen_nuble_limpia.dta`).
4. Ejecutar `scripts/02_modelar.do` (estima el modelo y actualiza `output/logs/02_modelar.log` y `output/tablas/01_resultados_modelo.csv`).

## Declaración de autoría humana y uso de IA
- **Integrantes y responsabilidades:** Luis Omar Aburto y Damian Ignacio Correa
- **Herramientas de IA utilizadas:** Claude (Hito 1) y Gemini (Hito 2).
- **Para qué se usaron:** Revisión de cumplimiento de pauta, depuración de errores de sintaxis en Stata 15 y estructuración reproducible de los scripts y el repositorio.
- **Qué hizo el equipo:** Descargó y verificó la base CASEN 2024, definió los filtros y variables del modelo, ejecutó los scripts en Stata 15 y validó los resultados obtenidos.