/******************************************************************************
1. Load and Initial Setup
*******************************************************************************/
clear all
set more off
cap log close
global path = "/Users/ryleemulhollen/Desktop/Causal Inference/ACS Project"

log using "${path}/Logs/3.ACS_Regression_20261212.txt", replace text
use "${path}/Clean data/ACS_clean20261212.dta"

/******************************************************************************
2. Build outcome. Sample: 8,488,040 adults in the LABOR FORCE
******************************************************************************/

* Global variables for easier coding
global controls "female married eng_at_home ethn_hisp race_black race_other"

/******************************************************************************
3. OLS, first stage, reduced form, and 2SLS
   Fixed effects: survey year, birth state (stfips), year at age 14
   Standard errors clustered by birth state
*******************************************************************************/
eststo clear

*OLS
*OLS: no controls or fixed effects
reg ln_incwage1 educ_years, vce(cluster stfips)
eststo ols_none

*OLS: fixed effects only
reghdfe ln_incwage1 educ_years, absorb(year stfips yearat14) cluster(stfips)
eststo ols_fe

*Naive OLS, controls and fixed effects
reghdfe ln_incwage1 educ_years ${controls}, absorb(year stfips yearat14) cluster(stfips)
eststo ols

*First Stage
reghdfe educ_years csl_16 csl_g17 ${controls} if !missing(ln_incwage1), ///
	absorb(year stfips yearat14) cluster(stfips)
eststo fs
test csl_16 csl_g17
estadd scalar fstat = r(F)

*Reduced Form
reghdfe ln_incwage1 csl_16 csl_g17 ${controls}, absorb(year stfips yearat14) cluster(stfips)
eststo rf

*2SLS
ivreghdfe ln_incwage1 (educ_years = csl_16 csl_g17) ${controls}, ///
	absorb(year stfips yearat14) cluster(stfips)
eststo iv

/******************************************************************************
4. Tables
*******************************************************************************/

*---------- Table 2: First stage and reduced form ----------*
estout fs rf using "${path}/Tables/Table2_FirstStage_ReducedForm.csv", replace ///
    style(tab) delimiter(",") ///
    cells(b(star fmt(3)) se(par(`"="("' `")""') fmt(3))) ///
    keep(csl_16 csl_g17) order(csl_16 csl_g17) ///
    varlabels(csl_16 "CSL: Age 16" csl_g17 "CSL: Age 17+") ///
    starlevels(* 0.10 ** 0.05 *** 0.01) collabels(none) ///
    mlabels("First Stage" "Reduced Form") nonumbers ///
    stats(N fstat, fmt(%12.0f 2) label("N" "First-stage F"))

*---------- Table 3: OLS specifications and 2SLS ----------*
estout ols_none ols_fe ols iv using "${path}/Tables/Table3_OLS_2SLS.csv", replace ///
    style(tab) delimiter(",") ///
    cells(b(star fmt(3)) se(par(`"="("' `")""') fmt(3))) ///
    keep(educ_years) ///
    varlabels(educ_years "Years of Schooling") ///
    starlevels(* 0.10 ** 0.05 *** 0.01) collabels(none) ///
    mlabels("OLS: No controls" "OLS: Fixed effects" "OLS: FE + controls" "2SLS") nonumbers ///
    stats(N, fmt(%12.0f) label("N"))

/******************************************************************************
5. Robustness: separate results by sex
*******************************************************************************/
global controls_nosex "married eng_at_home ethn_hisp race_black race_other"

eststo clear

*---------------------------- WOMEN ----------------------------*
*OLS
reghdfe ln_incwage1 educ_years ${controls_nosex} if female == 1, ///
	absorb(year stfips yearat14) cluster(stfips)
eststo ols_w

*First Stage
reghdfe educ_years csl_16 csl_g17 ${controls_nosex} if female == 1, ///
	absorb(year stfips yearat14) cluster(stfips)
eststo fs_w
test csl_16 csl_g17
estadd scalar fstat = r(F)

*Reduced Form
reghdfe ln_incwage1 csl_16 csl_g17 ${controls_nosex} if female == 1, ///
	absorb(year stfips yearat14) cluster(stfips)
eststo rf_w

*2SLS
ivreghdfe ln_incwage1 (educ_years = csl_16 csl_g17) ${controls_nosex} if female == 1, ///
	absorb(year stfips yearat14) cluster(stfips)
eststo iv_w

*---------------------------- MEN ----------------------------*
*OLS
reghdfe ln_incwage1 educ_years ${controls_nosex} if female == 0, ///
	absorb(year stfips yearat14) cluster(stfips)
eststo ols_m

*First Stage
reghdfe educ_years csl_16 csl_g17 ${controls_nosex} if female == 0, ///
	absorb(year stfips yearat14) cluster(stfips)
eststo fs_m
test csl_16 csl_g17
estadd scalar fstat = r(F)

*Reduced Form
reghdfe ln_incwage1 csl_16 csl_g17 ${controls_nosex} if female == 0, ///
	absorb(year stfips yearat14) cluster(stfips)
eststo rf_m

*2SLS
ivreghdfe ln_incwage1 (educ_years = csl_16 csl_g17) ${controls_nosex} if female == 0, ///
	absorb(year stfips yearat14) cluster(stfips)
eststo iv_m

*---------------------------- TABLE ----------------------------*
estout ols_w fs_w rf_w iv_w ols_m fs_m rf_m iv_m using "${path}/Tables/robustness_sex.csv", replace ///
    style(tab) delimiter(",") ///
    cells(b(star fmt(3)) se(par(`"="("' `")""') fmt(3))) ///
    keep(educ_years csl_16 csl_g17) order(educ_years csl_16 csl_g17) ///
    varlabels(educ_years "Years of Schooling" csl_16 "CSL: Age 16" csl_g17 "CSL: Age 17+") ///
    starlevels(* 0.10 ** 0.05 *** 0.01) collabels(none) ///
    mlabels("Women: OLS" "Women: First Stage" "Women: Reduced Form" "Women: 2SLS" ///
            "Men: OLS" "Men: First Stage" "Men: Reduced Form" "Men: 2SLS") nonumbers ///
    stats(N fstat, fmt(0 2) label("N" "First-stage F"))
	
	
log close
    