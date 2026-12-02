* ==============================================================================
* Script:    scripts/02_modelar.do
* Equipo:    Luis Omar Aburto · Damian Ignacio Correa
* Propósito: Estimar modelos de ingresos (Mincer) ponderados por expr
*            y exportar tabla de resultados (S13S2, Bloque E).
* ==============================================================================

version 14
clear all
set more off

capture mkdir "output"
capture mkdir "output/logs"
capture mkdir "output/tablas"

capture log close
log using "output/logs/02_modelar.log", replace text

capture which esttab
if _rc != 0 {
    ssc install estout
}

* 1. Cargar base limpia
use "data/processed/casen_nuble_limpia.dta", clear

* 2. Estimar modelos (categoría base: 2. Media con ib2.)
local controles "exp exp2 mujer rural"

quietly regress ln_yoprcor ib2.nivel_educ [aw=expr], robust
estimates store m1

quietly regress ln_yoprcor ib2.nivel_educ `controles' [aw=expr], robust
estimates store m2

quietly regress ln_yoprcor_w ib2.nivel_educ `controles' [aw=expr], robust
estimates store m3

* 3. Agregar filas de resumen con estadd (S13S2, Bloque E2)
estadd local controles "No" : m1
estadd local controles "Sí" : m2 m3

estadd local winsor "No" : m1 m2
estadd local winsor "Sí" : m3

* 4. Mostrar en pantalla y exportar a LaTeX (.tex)
esttab m1 m2 m3, se label b(%9.3f) varwidth(30) drop(2.nivel_educ) ///
    stats(N r2 controles winsor, ///
          labels("Observaciones" "R2" "Controles" "Winsorizado p1-p99"))

esttab m1 m2 m3 using "output/tablas/tabla_modelos.tex", replace ///
    se label b(%9.3f) varwidth(30) drop(2.nivel_educ) ///
    stats(N r2 controles winsor, ///
          labels("Observaciones" "R2" "Controles" "Winsorizado p1-p99"))

log close
