*==============================================================================
* Script: 01_limpiar.do
* Objetivo: Filtrar Ñuble (25-64 años, ocupados), crear variables y limpiar ingresos
*==============================================================================

clear all
set more off
capture log close

capture mkdir "output"
capture mkdir "output/logs"
capture mkdir "data/processed"

log using "output/logs/01_limpiar.log", replace text

* 1. Cargar base cruda y filtrar población objetivo
use "data/raw/casen_2024.dta", clear

keep if region == 16
keep if activ == 1
keep if inrange(edad, 25, 64)

count
* Deben quedar 3.259 observaciones

* 2. Documentar y filtrar casos sin ingreso válido (140 missing)
count if missing(yoprcor) | yoprcor <= 0
keep if !missing(yoprcor) & yoprcor > 0

count
* Deben quedar 3.119 observaciones válidas

* 3. Crear variables del modelo con nombres simples
gen ln_yoprcor = ln(yoprcor)
label variable ln_yoprcor "Logaritmo natural del ingreso ocupación principal"

* Nivel educativo (4 categorías: Básica o menos, Media, Técnico Superior, Profesional/Posgrado)
gen nivel_educ = .
replace nivel_educ = 1 if inrange(e6a, 1, 7)
replace nivel_educ = 2 if inrange(e6a, 8, 11)
replace nivel_educ = 3 if e6a == 12
replace nivel_educ = 4 if inrange(e6a, 13, 15)

label define lbl_educ 1 "Básica o menos" 2 "Media" 3 "Técnico superior" 4 "Profesional o posgrado"
label values nivel_educ lbl_educ
label variable nivel_educ "Nivel educacional agrupado"

* Escolaridad y experiencia potencial (Mincer)
gen exp = edad - esc - 6
replace exp = 0 if exp < 0
gen exp2 = exp^2
label variable exp "Experiencia laboral potencial"
label variable exp2 "Experiencia potencial al cuadrado"

* Controles: mujer y zona rural
gen mujer = (sexo == 2) if !missing(sexo)
label variable mujer "Mujer (1 = Mujer, 0 = Hombre)"

gen rural = (area == 2) if !missing(area)
label variable rural "Zona rural (1 = Rural, 0 = Urbano)"

* 4. Guardar base limpia solo con las variables necesarias
keep region folio expr yoprcor ln_yoprcor nivel_educ esc edad exp exp2 mujer rural
compress
save "data/processed/casen_nuble_limpia.dta", replace

log close
