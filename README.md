This project estimates the return to schooling for U.S.-born workers using American Community Survey (ACS) microdata from IPUMS USA from 2000-2009. Because OLS estimates may be biased by omitted ability, state compulsory schooling laws (CSLs) are used as instruments for years of schooling in a two-stage least squares (2SLS) design. CSLs are assigned by state of birth and the year a person turned 14.
You will need to download the following packages: 

```stata
ssc install estout
ssc install ftools
ssc install require
ssc install reghdfe
ssc install ivreg2
ssc install ranktest
ssc install ivreghdfe
```
