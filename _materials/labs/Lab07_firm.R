## -----------------------------------------------------------------------------
#| label: setup
library(TriCopula)
data("Snmesp", package = "plm")
prep <- function(yr) {
  f <- subset(Snmesp, year == yr)
  f$output <- exp(f$y); f$employment <- exp(f$n); f$wage <- exp(f$w); f$capital <- f$k - mean(f$k)
  f
}
firms <- prep(1990)
forms <- list(output ~ capital, employment ~ capital, wage ~ capital)
mar <- c("lognormal", "lognormal", "lognormal")
nrow(firms)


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
#| label: task-C1
# Your code here


