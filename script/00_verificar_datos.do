* ==============================================================================
* PROYECTO FINAL · Fundamentos de Programación para Análisis Económico
* UdeC-EAN · 2026
*
* Archivo:     scripts/00_verificar_datos.do
* Equipo:      Luis Omar Aburto · Damian Ignacio Correa
* Propósito:   Verificar la descarga de CASEN 2024, confirmar variables clave
*              y explorar la distribución del ingreso antes de limpiar.
* Entrada:     data/raw/casen_2024.dta (original, no se edita)
* Salida:      output/verificacion_datos.log
* ==============================================================================

version 14
clear all
set more off

capture mkdir "output"
capture log close
log using "output/verificacion_datos.log", replace text

* ------------------------------------------------------------------------------
* 1. Apertura de la base y tamaño muestral
* ------------------------------------------------------------------------------
confirm file "data/raw/casen_2024.dta"
use "data/raw/casen_2024.dta", clear

describe, short
count                                                              // total nacional
count if region == 16                                              // Ñuble

* Macro local como única fuente de verdad para la población objetivo (S13S1)
local nuble_ocup "region == 16 & activ == 1 & inrange(edad, 25, 64)"
count if `nuble_ocup'                                              // ocupados 25-64 en Ñuble

* ------------------------------------------------------------------------------
* 2. Confirmación de variables clave
* ------------------------------------------------------------------------------
describe yoprcor e6a e6c_completo esc edad sexo area expr

foreach v of varlist e6a e6c_completo {
    display _newline "===== Frecuencia: `v' ====="
    tabulate `v' if `nuble_ocup', missing
}

tabulate sexo area if `nuble_ocup'

* ------------------------------------------------------------------------------
* 3. Ingreso de la ocupación principal: Ñuble vs. país (ponderado por expr)
* ------------------------------------------------------------------------------
summarize yoprcor [aw=expr] if activ == 1 & inrange(edad, 25, 64)  // país
summarize yoprcor [aw=expr] if `nuble_ocup'                        // Ñuble

* ------------------------------------------------------------------------------
* 4. Definición de los grupos educativos
* ------------------------------------------------------------------------------
tabulate e6a e6c_completo if `nuble_ocup', missing

foreach nivel in 9 11 {
    display _newline "===== Escolaridad (esc) para e6a == `nivel' ====="
    tabulate esc if e6a == `nivel' & `nuble_ocup', missing
}

* ------------------------------------------------------------------------------
* 5. Distribución detallada del ingreso (insumo para regla de outliers en 01)
* ------------------------------------------------------------------------------
summarize yoprcor [aw=expr] if `nuble_ocup', detail

log close
