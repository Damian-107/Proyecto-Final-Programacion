* ==============================================================================
* PROYECTO FINAL · Fundamentos de Programación para Análisis Económico
* UdeC-EAN · 2026
*
* Archivo:     scripts/01_limpiar.do
* Equipo:      Luis Omar Aburto · Damian Ignacio Correa
* Propósito:   Filtrar ocupados de 25 a 64 años en Ñuble, limpiar faltantes,
*              documentar y tratar outliers, crear variables Mincer y guardar
*              la base limpia en data/processed/.
* Entrada:     data/raw/casen_2024.dta (original, no se edita)
* Salida:      data/processed/casen_nuble_limpia.dta
*              output/logs/01_limpiar.log
* ==============================================================================

version 14
clear all
set more off

capture mkdir "output"
capture mkdir "output/logs"
capture mkdir "data/processed"

capture log close
log using "output/logs/01_limpiar.log", replace text

* ------------------------------------------------------------------------------
* 1. Cargar base cruda y filtrar población objetivo (Ñuble, ocupados, 25-64)
* ------------------------------------------------------------------------------
confirm file "data/raw/casen_2024.dta"
use "data/raw/casen_2024.dta", clear

keep if region == 16 & activ == 1 & inrange(edad, 25, 64)
count
assert r(N) == 3259                                          // verificación muestral

* ------------------------------------------------------------------------------
* 2. Diagnosticar, documentar y filtrar casos sin ingreso válido (140 casos)
* ------------------------------------------------------------------------------
* Se revisa cuántos ocupados tienen ingreso faltante (.) o no positivo (<= 0),
* lo que ocurre en trabajadores familiares no remunerados o no respuesta de
* ingresos. Sin ingreso positivo no es posible definir ln(yoprcor).
generate sin_ingreso = (missing(yoprcor) | yoprcor <= 0)
tabulate sin_ingreso
tabulate e6a sin_ingreso, row
tabulate sexo sin_ingreso, row

keep if !missing(yoprcor) & yoprcor > 0
drop sin_ingreso

count
assert r(N) == 3119                                          // muestra analítica final

* ------------------------------------------------------------------------------
* 3. Documentar y tratar valores extremos (outliers) en el ingreso (S13S1)
* ------------------------------------------------------------------------------
* Se inspeccionan percentiles extremos; se conservan los datos reales para la
* estimación principal (son reportes válidos de CASEN) y se crea una versión
* winsorizada al 1% y 99% para probar sensibilidad en 02_modelar.do.
summarize yoprcor, detail
local p1  = r(p1)                                            // percentil 1 antes de que se borre r()
local p99 = r(p99)                                           // percentil 99

generate yoprcor_w = yoprcor
replace  yoprcor_w = `p1'  if yoprcor < `p1'  & !missing(yoprcor)
replace  yoprcor_w = `p99' if yoprcor > `p99' & !missing(yoprcor)

label variable yoprcor   "Ingreso mensual ocupación principal ($)"
label variable yoprcor_w "Ingreso ocupación principal winsorizado p1-p99 ($)"
summarize yoprcor yoprcor_w

* ------------------------------------------------------------------------------
* 4. Crear variables del modelo con nombres simples y etiquetas (S12S2)
* ------------------------------------------------------------------------------
generate ln_yoprcor   = ln(yoprcor)
generate ln_yoprcor_w = ln(yoprcor_w)
label variable ln_yoprcor   "Logaritmo natural del ingreso ocupación principal"
label variable ln_yoprcor_w "Logaritmo natural del ingreso winsorizado (p1-p99)"

* Nivel educativo en 4 categorías usando recode + etiquetas (Bloque E, S12S2)
recode e6a (1/7 = 1 "Básica o menos") ///
           (8/11 = 2 "Media") ///
           (12 = 3 "Técnico superior") ///
           (13/15 = 4 "Profesional o posgrado"), generate(nivel_educ)
label variable nivel_educ "Nivel educacional agrupado"
assert !missing(nivel_educ)
tabulate nivel_educ

* Escolaridad y experiencia potencial de Mincer
generate exp  = edad - esc - 6
replace  exp  = 0 if exp < 0 & !missing(exp)
generate exp2 = exp^2
label variable exp  "Experiencia laboral potencial (años)"
label variable exp2 "Experiencia potencial al cuadrado"

* Controles dicotómicos (0/1) con etiquetas de valor
generate mujer = (sexo == 2) if !missing(sexo)
label define mujer_lbl 0 "Hombre" 1 "Mujer"
label values mujer mujer_lbl
label variable mujer "Mujer (1 = sí)"

generate rural = (area == 2) if !missing(area)
label define rural_lbl 0 "Urbano" 1 "Rural"
label values rural rural_lbl
label variable rural "Zona rural (1 = sí)"

* ------------------------------------------------------------------------------
* 5. Guardar base limpia solo con las variables necesarias
* ------------------------------------------------------------------------------
keep region folio expr yoprcor yoprcor_w ln_yoprcor ln_yoprcor_w ///
     nivel_educ esc edad exp exp2 mujer rural

compress
save "data/processed/casen_nuble_limpia.dta", replace

log close
