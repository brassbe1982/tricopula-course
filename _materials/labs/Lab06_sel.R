## -----------------------------------------------------------------------------
#| label: setup
library(TriCopula)
set.seed(6); n <- 600
base <- data.frame(x = rnorm(n), y1 = 0, y2 = 0, y3 = 0)
fmx <- list(y1 ~ x, y2 ~ x, y3 ~ x)
truth <- c("margin1_(Intercept)" = 1, "margin1_x" = 0.5, "margin1_log_scale" = 0,
           "margin2_(Intercept)" = 0, "margin2_x" = -0.3, "margin2_log_scale" = log(0.8),
           "margin3_(Intercept)" = 2, "margin3_x" = 0.2, "margin3_log_scale" = log(1.2),
           "pcc12_clayton_log_theta" = log(2), "pcc13_gumbel_log_theta_minus_1" = log(0.6),
           "pcc23_given_1_frank_theta" = 3)
sp <- tc_spec(fmx, base, margins = rep("gaussian", 3), copula = "pcc", families = c("clayton", "gumbel", "frank"), coefficients = truth)
sim <- simulate(sp, nsim = 1, seed = 61); if (!is.data.frame(sim)) sim <- sim[[1]]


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
#| label: task-B1
# Your code here



## -----------------------------------------------------------------------------
#| label: task-B2
# Your code here



## -----------------------------------------------------------------------------
#| label: task-C1
# Your code here


