*==============================================================================
* Script: 02_modelar.do
* Objetivo: Estimar modelo de ingresos (Mincer ampliado) ponderado por expr
*==============================================================================

clear all
set more off
capture log close

capture mkdir "output"
capture mkdir "output/logs"
capture mkdir "output/tablas"

log using "output/logs/02_modelar.log", replace text

* 1. Cargar la base limpia generada en el script 01
use "data/processed/casen_nuble_limpia.dta", clear

* 2. Modelo 1: Solo nivel educativo (categoría base: 1. Básica o menos)
reg ln_yoprcor i.nivel_educ [aw=expr], robust

* 3. Modelo 2: Nivel educativo + experiencia + sexo + zona rural
reg ln_yoprcor i.nivel_educ exp exp2 mujer rural [aw=expr], robust

* 4. Guardar tabla de coeficientes y errores estándar del Modelo 2 en CSV
matrix b = e(b)'
matrix V = vecdiag(e(V))'
svmat b, name(coef)
svmat V, name(var)
gen se = sqrt(var1)
keep coef1 se
keep if !missing(coef1)
export delimited using "output/tablas/01_resultados_modelo.csv", replace

log close
