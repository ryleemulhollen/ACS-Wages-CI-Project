# README: Compulsory Schooling Laws and the Returns to Schooling

**Author:** Rylee Mulhollen
**Course:** Causal Inference, Wake Forest University
**Created:** 2026-10-05 (last updated 2026-12-12)
**Software:** Stata. Required packages:

```stata
ssc install estout
ssc install ftools
ssc install require
ssc install reghdfe
ssc install ivreg2
ssc install ranktest
ssc install ivreghdfe
```

---

### Project overview

This project estimates the return to schooling for U.S.-born workers using American Community Survey (ACS) microdata from IPUMS USA. Because OLS estimates may be biased by omitted ability, state compulsory schooling laws (CSLs) are used as instruments for years of schooling in a two-stage least squares (2SLS) design. CSLs are assigned by state of birth and the year a person turned 14.

The project has two do-files, run in this order:

| # | Do-file | What it does | Main outputs |
|---|---|---|---|
| 1 | `1. ACS Data Clean.do` | Imports the ACS, merges CSLs, builds variables, restricts the sample, makes Table 1 | `ACS_clean20261212.dta`, Table 1 |
| 2 | `4.ACSReg_and_Tables_UPDATED20261212.do` | Runs OLS, first stage, reduced form, and 2SLS, plus the robustness check by sex | Tables 2, 3, and 4 |

---

### Folder structure

All paths are set relative to a global at the top of each do-file:

```stata
global path = "/Users/ryleemulhollen/Desktop/Causal Inference/ACS Project"
```

To run the code on another computer, change only this line in both files.

```
ACS Project/
├── usa_00004.dta                          Raw IPUMS USA ACS extract (input)
├── stlookup.dta                           State FIPS-to-postal-code crosswalk (input)
├── comp schooling laws.dta                CSL data by state and year (input)
├── Clean data/
│   └── ACS_clean20261212.dta              Cleaned analysis dataset
├── Logs/
│   ├── 1. ACS Data Clean 20261212.txt     Log from do-file 1
│   └── 3.ACS_Regression_20261212.txt      Log from do-file 2
└── Tables/
    ├── Table1_summary_stats.csv           Summary statistics
    ├── Table2_FirstStage_ReducedForm.csv  First stage and reduced form
    ├── Table3_OLS_2SLS.csv                OLS specifications and 2SLS
    └── robustness_sex.csv                 Table 4: results by sex
```

The `Clean data`, `Logs`, and `Tables` folders must exist before running either file.

---

### Inputs

| File | Description |
|---|---|
| `usa_00004.dta` | IPUMS USA extract of the 2000–2009 ACS |
| `stlookup.dta` | Crosswalk linking state FIPS codes (`stfips`) to postal abbreviations |
| `comp schooling laws.dta` | Minimum dropout age (`drop`) by state and year, based on Oreopoulos (2009) |

---

## Do-file 1: `1. ACS Data Clean.do`

**1. Import ACS data**
- Loads the IPUMS extract and drops survey design variables not used in the analysis (`sample`, `serial`, `cbserial`, `strata`, `cluster`).

**2. Merge in postal codes**
- Renames birthplace (`bpl`) to `stfips`, so CSLs are assigned by state of **birth**.
- Merges with `stlookup.dta` and keeps matched observations only. This drops individuals born outside the U.S. or in places without a matching state code.

**3. Merge in CSLs**
- Creates `yearat14 = birthyr + 14`, the year each person turned 14.
- Merges with `comp schooling laws.dta` by state and `yearat14`, keeping matched observations only. Individuals born in states or years without CSL data (including Alaska and Hawaii) are dropped, leaving 49 birth states (48 states + DC).

**4. Construct variables**

| Variable | Definition |
|---|---|
| `educ_years` | Years of completed education (0–20), mapped from IPUMS `educd`; 12 = high school/GED, 14 = associate's, 16 = bachelor's, 18 = master's, 20 = professional/doctoral. Codes 0, 1, and 999 are set to missing. |
| `female` | 1 if female, 0 if male (from `sex`: 1 = male, 2 = female) |
| `race_black` | 1 if Black (`race` = 2) |
| `race_other` | 1 if race other than white or Black; white is the omitted category |
| `ethn_hisp` | 1 if Hispanic (`hispan` ≠ 0) |
| `eng_at_home` | 1 if English is the language spoken at home (`language` = 1) |
| `married` | 1 if married, spouse present or absent (`marst` = 1 or 2) |
| `csl_16` | 1 if the minimum dropout age in the birth state at age 14 was 16 |
| `csl_g17` | 1 if the minimum dropout age was 17 or older |
| `ln_incwage1` | Natural log of (wage and salary income + 1), so zero earners remain in the sample |

The omitted CSL category is a minimum dropout age below 16 (46,008 people, about 0.6% of the final sample).

**5. Sample restriction**
- Keeps employed individuals only (`empstat` = 1).
- Final sample: **7,939,923** employed U.S.-born individuals, ages 16–95.

**6. Table 1: Summary statistics**
- Uses `estpost summarize` and `estout` to export the mean, SD, minimum, and maximum of the outcome, education, age, controls, and CSL indicators to `Tables/Table1_summary_stats.csv`.
- N is formatted without commas (`%12.0f`) so the CSV opens correctly; add thousands separators in Excel if desired.

**7. Save**
- Saves the cleaned dataset to `Clean data/ACS_clean20261212.dta`.

---

## Do-file 2: `4.ACSReg_and_Tables_UPDATED20261212.do`

Loads `Clean data/ACS_clean20261212.dta` and writes a log to `Logs/3.ACS_Regression_20261212.txt`.

### Specification

All models except the first OLS column use:

- **Controls** (global `controls`): `female married eng_at_home ethn_hisp race_black race_other`
- **Fixed effects:** survey year (`year`), birth state (`stfips`), and birth cohort (`yearat14`), absorbed with `reghdfe` / `ivreghdfe`
- **Standard errors:** clustered by birth state (`stfips`, 49 clusters)
- **Instruments:** `csl_16` and `csl_g17`

### Section 3: Main regressions

| Stored as | Model | Command |
|---|---|---|
| `ols_none` | OLS of `ln_incwage1` on `educ_years`, no controls or fixed effects | `reg`, clustered by `stfips` |
| `ols_fe` | OLS with fixed effects only | `reghdfe` |
| `ols` | Naive OLS with controls and fixed effects | `reghdfe` |
| `fs` | First stage: `educ_years` on `csl_16` and `csl_g17` | `reghdfe` |
| `rf` | Reduced form: `ln_incwage1` on `csl_16` and `csl_g17` | `reghdfe` |
| `iv` | 2SLS: `ln_incwage1` on `educ_years`, instrumented by the CSLs | `ivreghdfe` |

After the first stage, `test csl_16 csl_g17` gives the joint F-statistic on the instruments, which is stored with `estadd scalar fstat = r(F)` and reported in Table 2.

### Section 4: Tables

| File | Paper table | Columns | Rows |
|---|---|---|---|
| `Table2_FirstStage_ReducedForm.csv` | Table 2 | First stage, reduced form | `csl_16`, `csl_g17`, N, first-stage F |
| `Table3_OLS_2SLS.csv` | Table 3 | OLS (no controls), OLS (FE), OLS (FE + controls), 2SLS | `educ_years`, N |

### Section 5: Robustness check by sex

- Re-runs OLS, first stage, reduced form, and 2SLS separately for women (`female == 1`) and men (`female == 0`).
- Uses global `controls_nosex`, which drops `female` from the controls.
- Stored as `ols_w fs_w rf_w iv_w` (women) and `ols_m fs_m rf_m iv_m` (men).
- Exported as one table to `Tables/robustness_sex.csv` (Table 4 in the paper), with rows for `educ_years`, `csl_16`, `csl_g17`, N, and the first-stage F.

### Table formatting (all tables)

- Coefficients and standard errors rounded to 3 decimals; standard errors in parentheses.
- Stars: \* p < 0.10, \*\* p < 0.05, \*\*\* p < 0.01.
- Standard errors are wrapped as `="(0.004)"` so Excel shows the parentheses instead of reading them as negative numbers.
- N is formatted without commas so the CSV columns line up.

---

### Notes and fixes to make

**Do-file 1**
- The comment after `count` reports 8,448,040 observations; the final employed sample is 7,939,923. Update the comment.
- The `*mean age =` comment is blank; the mean age is 42.5.
- Lines 31–32 run `tab bpl if _merge==1` after `bpl` was renamed to `stfips`. Change them to `tab stfips if _merge==1`.
- The commented-out `speakeng` indicators are alternative language measures that are not used in the analysis.

**Do-file 2**
- The Section 2 header says "Sample: 8,488,040 adults in the LABOR FORCE." The sample is now 7,939,923 **employed** individuals, and that section no longer builds an outcome. Update the header.
- The log is named `3.ACS_Regression_...` but the do-file is numbered 4. Consider renaming one so they match.
- In Table 4, the first-stage F row is filled only for the first-stage columns; it is blank for OLS, reduced form, and 2SLS by design.

---

### Data citation

Ruggles, Steven, et al. IPUMS USA: Version [X.0] [dataset]. Minneapolis, MN: IPUMS, [year]. https://doi.org/10.18128/D010.V[X].0

Oreopoulos, Philip. 2009. "Would More Compulsory Schooling Help Disadvantaged Youth? Evidence from Recent Changes to School-Leaving Laws." In *The Problems of Disadvantaged Youth: An Economic Perspective*, edited by Jonathan Gruber, 85–112. Chicago: University of Chicago Press.
