This project estimates the return to schooling for U.S.-born workers (incwage) using American Community Survey (ACS) microdata from IPUMS USA from 2000-2009. Because OLS estimates may be biased by omitted ability, motivation, etc. state compulsory schooling laws (CSLs) are used as instruments for years of schooling in a two-stage least squares (2SLS) design. CSLs are assigned by state of birth and the year a person turned 14. Begin by downloading 2000-2009 from the ACS IPUMS USA dataset. Make sure you download the incwage, marstat, educ and educd, bpl, race, year, and other applicable controls.  In order to successfully run these do files, you will need to update the global path in both do files. My global path is as follows, you will need to update it for your computer: global path = "/Users/ryleemulhollen/Desktop/Causal Inference/ACS Project"

The first do file, 1.import ACS data 2025-10-15.do will import, clean, and merge ACS data after you have downloaded it from IPUMS. You will need to double check your file and folder labels to ensure you import successfully. It will also produce summary statistics tables in a csv file format.

4.ACSReg_and_Tables_UPDATED20261212.do will run a naive OLS regression and instrumental variable regressions on the clean ACS data merged with CSLs produced by the first do file. To run 4.ACSReg_and_Tables_UPDATED20261212.do, you will need to download the following packages. Make sure you use data file you merged and cleaned in the previous do file:

```stata
ssc install estout
ssc install ftools
ssc install require
ssc install reghdfe
ssc install ranktest
ssc install ivreghdfe
```
