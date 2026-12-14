## -----------------------------------------------------------------------------
#| label: setup
library(TriCopula)
fm <- list(income ~ urban + density, educ ~ urban + coastal, env ~ urban + density + coastal)
mg <- c("lognormal", "beta", "gaussian")
fit_t <- tricopula(fm, tc_regions, margins = mg, copula = "student")
fit_g <- tricopula(fm, tc_regions, margins = mg, copula = "gaussian")


## -----------------------------------------------------------------------------
#| label: task-A1
# Your code here



## -----------------------------------------------------------------------------
#| label: task-A2
# Your code here



## -----------------------------------------------------------------------------
#| label: task-A3
# Your code here



## -----------------------------------------------------------------------------
#| label: task-A4
# Your code here



## -----------------------------------------------------------------------------
#| label: task-B1
# Your code here



## -----------------------------------------------------------------------------
#| label: task-B2
# Your code here



## -----------------------------------------------------------------------------
#| label: task-B3
# Your code here



## -----------------------------------------------------------------------------
#| label: task-C1
# Your code here


