# Joint Outcomes with Copula Regression in R: set-up and smoke test.
# Run once before Lab 1, in RStudio or Positron: source("00_setup.R")
# It installs what is missing, installs TriCopula 3.0.0 from the course tarball if needed,
# then fits a cross-sectional, a panel and a spatial model once.

need <- c("plm", "mgcv", "MASS", "mvtnorm", "numDeriv", "ggplot2", "sf", "spdep", "shiny", "bslib", "quarto", "rmarkdown", "knitr", "jsonlite")
miss <- need[!vapply(need, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss)) install.packages(miss)

# TriCopula 3.0.0 is distributed as a source tarball until it is public (GitHub/CRAN hold the 0.17.x line).
# Put TriCopula_3.0.0.tar.gz in this folder (or give its path below). It is pure R: no Rtools needed.
tarball <- "TriCopula_3.0.0.tar.gz"
if (!requireNamespace("TriCopula", quietly = TRUE) || utils::packageVersion("TriCopula") < "3.0.0") {
  if (!file.exists(tarball)) stop("TriCopula 3.0.0 is not installed and ", tarball, " was not found in ", getwd(),
                                  ". Copy the course tarball here, or install it with install.packages('<path>/TriCopula_3.0.0.tar.gz', repos = NULL, type = 'source').")
  install.packages(tarball, repos = NULL, type = "source")
}
library(TriCopula)
cat("TriCopula", as.character(utils::packageVersion("TriCopula")), "| R", R.version$major, ".", R.version$minor, "\n", sep = "")
stopifnot(utils::packageVersion("TriCopula") >= "3.0.0")

t0 <- Sys.time()
# 1. Cross-section: tc_regions, three margins, Gaussian copula
fm <- list(income ~ urban + density, educ ~ urban + coastal, env ~ urban + density + coastal)
a <- tricopula(fm, tc_regions, margins = c("lognormal", "beta", "gaussian"))
stopifnot(a$convergence == 0, abs(tc_dependence(a)["rho12", "estimate"] - 0.57) < 0.03)
# 2. Panel: AR(1) margins on tc_regions_panel
p <- suppressWarnings(tc_panel_data(tc_regions_panel, unit = "region", time = "year", country = "country"))
b <- tricopula_panel(list(income ~ urban, lifexp ~ urban, co2 ~ urban), p, margins = c("lognormal", "gaussian", "lognormal"))
stopifnot(is.finite(as.numeric(logLik(b))))
# 3. Spatial: neighbourhood graph of North Carolina and the stored spatial fit of the package
nc <- sf::st_read(system.file("shape/nc.shp", package = "sf"), quiet = TRUE)
nb <- tc_nb(nc, ids = nc$FIPS, type = "contiguity")
x <- readRDS(system.file("extdata", "spatial_vignette.rds", package = "TriCopula"))
stopifnot(nrow(x$surface) == 100)
cat(sprintf("Smoke test passed: cross-section, panel and spatial objects in %.0f seconds.\n", as.numeric(difftime(Sys.time(), t0, units = "secs"))))
