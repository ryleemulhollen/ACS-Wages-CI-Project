/*******************************************************
Compulsory Schooling Laws and Human Capital
Import ACS Data and merge on CSLs
2026-10-5
*******************************************************/

clear all
set more off
cap log close

global path = "/Users/ryleemulhollen/Desktop/Causal Inference/ACS Project"

log using "${path}/Logs/1. ACS Data Clean 20261212.txt", replace text

*1. Import ACS Data
use "${path}/usa_00004.dta", clear
tab year
tab sample

drop sample serial cbserial strata 
drop cluster

tab birthyr
tab bpl

*2. Merge in Postal Codes
*ren = rename*
ren bpl stfips
merge m:1 stfips using "${path}/stlookup.dta"

tab bpl if _merge==1
tab bpl if _merge==1, nol

*tab _merge
*tab stfips if _merge==1

keep if _merge==3
drop _merge
tab postal

*3. Merge in CSLs 
*generate year at 14, to see when the compulsory schooling law was
gen yearat14=birthyr + 14 if birthyr!=.
ren state state_orig
ren postal state
merge m:1 state yearat14 using "${path}/comp schooling laws.dta"

*tab _merge
*tab stfips if _merge==1

keep if _merge==3
drop _merge


*Education
tab educd, nol

*Years of completed education from IPUMS ACS EDUCD
gen educ_years = .

*No schooling, preschool and kindergarten
replace educ_years = 0 if inlist(educd, 2,11,12)

*Elementary School
replace educ_years = 2 if educd == 10
replace educ_years = 2.5 if educd == 013
replace educ_years = 1 if educd == 014
replace educ_years = 2 if educd == 015
replace educ_years = 3 if educd == 016
replace educ_years = 4 if educd == 017

replace educ_years = 6.5 if educd == 020
replace educ_years = 5.5  if educd == 021
replace educ_years = 5 if educd == 022
replace educ_years = 6 if educd == 023
replace educ_years = 7.5   if educd == 024
replace educ_years = 7     if educd == 025
replace educ_years = 8     if educd == 026

*High School

replace educ_years = 9 if educd == 030
replace educ_years = 10 if educd == 040
replace educ_years = 11 if educd == 050
replace educ_years = 12 if inrange(educd, 060, 064)

*College no degree

replace educ_years = 12.5 if educd == 065
replace educ_years = 13 if educd == 70
replace educ_years = 14 if educd == 80
replace educ_years = 14.5 if educd == 71
replace educ_years = 15   if educd == 90

* College degrees
replace educ_years = 14 if inrange(educd, 81, 83)
replace educ_years = 16 if inlist(educd, 100, 101)

* Graduate education
replace educ_years = 17 if educd == 110
replace educ_years = 18 if inlist(educd, 111, 114)
replace educ_years = 19 if educd == 112
replace educ_years = 20 if inlist(educd, 113, 115, 116)

* N/A, unknown, and missing remain missing
replace educ_years = . if inlist(educd, 0, 1, 999)

label variable educ_years "Years of completed education"

*Gender
tab sex
tab sex, nol
gen female = sex-1
*this is because in the 'sex' variable, male=1 and female=2. nol = no labels
tab female sex, nol

*Race
tab race
tab race, nol
gen race_black = (race==2) if race!=.
*indicator variable with parentheses
tab race race_black, nol

gen race_other = (!inlist(race,1,2)) if race!=.

*Ethnicity
tab hispan
tab hispan, nol

*(hispan!=0) means if hispanic does not equal 0, which in this case 0= not hispanic
gen ethn_hisp = (hispan!=0) if hispan!=.
tab hispan ethn_hisp

*CSLs
gen csl_16 = (drop==16) if drop!=.
gen csl_g17 = (drop>=17) if drop !=.

*Speaks English 

*gen no_eng = (speakeng==1) if speakeng!=.
*"does not speak english"
*gen only_eng = (speakeng==3) if speakeng!=.
*"Speaks only english"
*gen eng_well = inlist(speakeng, 4,5) if speakeng!=.
*"Speaks english well or very well"
*gen eng_not_well = (speakeng==6) if speakeng!=.
*"Speaks english but not well"


*Language spoken at home
gen eng_at_home = (language==1) if language!=.
*Indicator variable for english as language spoken at home.I can use this or level of speaking english. Both could show similar or different patterns*

*generate employed variable

keep if empstat == 1

count
*there are a total of 8,448,040 observations.
summ age
*mean age = 
gen ln_incwage1 = ln(incwage + 1)
label var ln_incwage1 "Log(wage income + 1)"

gen married = inlist(marst, 1, 2) if !missing(marst)
label var married "Married"

/******************************************************************************
2. Table 1: Summary statistics
*******************************************************************************/
label var ln_incwage1  "Log wage and salary income + 1"
label var incwage      "Wage and salary income ($)"
label var educ_years   "Years of schooling"
label var age          "Age"
label var female       "Female"
label var marst        "Marital status"
label var eng_at_home  "English spoken at home"
label var ethn_hisp    "Hispanic"
label var race_black   "Black"
label var race_other   "Other race"
label var csl_16       "CSL: Dropout age 16"
label var csl_g17      "CSL: Dropout age 17+"



estpost summarize ln_incwage1 incwage educ_years age female married eng_at_home ///
    ethn_hisp race_black race_other csl_16 csl_g17
eststo sumstats

estout sumstats using "${path}/Tables/Table1_summary_stats.csv", replace ///
    style(tab) delimiter(",") ///
    cells("mean(fmt(3)) sd(fmt(3)) min(fmt(1)) max(fmt(1))") ///
    collabels("Mean" "SD" "Min" "Max") ///
    label mlabels(none) nonumbers ///
    stats(N, fmt(%12.0f) label("N"))

save "${path}/Clean data/ACS_clean20261212.dta", replace 


log close



