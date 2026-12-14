# Data helpers used in the decks, labs and assessments of the course.
# source("course_data.R") after library(TriCopula).

# Spanish manufacturing firms (plm::Snmesp, Alonso-Borrego and Arellano 1999), one year:
# output, employment and the average real wage on their natural scale, log capital centred.
snmesp_year <- function(year = 1990) {
  data("Snmesp", package = "plm", envir = environment())
  f <- Snmesp[Snmesp$year == year, ]
  f$output <- exp(f$y); f$employment <- exp(f$n); f$wage <- exp(f$w)
  f$capital <- f$k - mean(f$k)
  f
}

# The panel of tc_regions_panel, declared with its country identifier.
regions_panel <- function() suppressWarnings(tc_panel_data(tc_regions_panel, unit = "region", time = "year", country = "country"))

# North Carolina counties (geometry from sf) and their queen-contiguity graph.
nc_counties <- function() sf::st_read(system.file("shape/nc.shp", package = "sf"), quiet = TRUE)
nc_graph <- function(nc = nc_counties(), queen = TRUE) tc_nb(nc, ids = nc$FIPS, type = "contiguity", queen = queen)

# The stored spatial fit of the package (simulated outcomes on the NC counties; data-raw/spatial_vignette.R).
nc_spatial_fit <- function() readRDS(system.file("extdata", "spatial_vignette.rds", package = "TriCopula"))

# The stored random-effect panel fit of the package (data-raw/panel_vignette.R).
panel_re_fit <- function() readRDS(system.file("extdata", "panel_vignette_re.rds", package = "TriCopula"))

# Lower-tail dependence of the pair (1, 2) of a fit: tc_taildep() returns a matrix for the elliptical
# copulas and a data frame (pair, family, lower, upper) for a PCC.
lambda12 <- function(fit) { td <- tc_taildep(fit); if (is.data.frame(td)) td$lower[1] else td[1, 2] }
