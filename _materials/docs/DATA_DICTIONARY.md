# Data dictionary

All course data are public or simulated. No Global Data Lab (GDL) or EDGAR data are used or distributed: their licence forbids sharing, so the results of Articles 1-3 that rest on them are quoted as aggregates only, with label **est** and the article named.

## tc_regions (TriCopula 3.0.0, `?tc_regions`): simulated cross-section

600 regions in 30 fictitious countries and four world regions. **All values are simulated**; labels: estimates **sim**, generating values **truth** (`attr(tc_regions, "truth")`).

| Column | Description |
|---|---|
| region | Region identifier, R001 to R600 |
| country | Country identifier, C01 to C30 |
| world_region | North, South, East or West |
| income | Income per head, thousand international dollars (positive; higher is better) |
| educ | Education index in (0, 1) (higher is better) |
| env | Environmental quality score, standardised real line (higher is better) |
| urban | Share of the population living in urban areas |
| density | Log population density, centred and scaled |
| coastal | 1 if the region has a coastline |

Generating model: log income ~ N(1.5 + 1.2 urban + 0.15 density, 0.55²); educ ~ Beta with logit mean −0.4 + 1.5 urban + 0.2 coastal and precision 12; env ~ N(0.5 − 1.0 urban − 0.25 density + 0.3 coastal, 0.8²); Student-t copula with 6 df and correlations 0.55 (income, educ), −0.25 (income, env), 0.15 (educ, env). Used in Weeks 1-6, 8-9 and 13.

## tc_regions_panel (`?tc_regions_panel`): simulated unbalanced panel

160 regions in 16 fictitious countries, 2005-2020 (2,350 rows). 32 regions enter late, 16 miss one year inside their series, 4 are observed in 2020 only. Columns: region, country, year, income, lifexp (life expectancy), co2 (emissions per person, lower is better), urban.

Generating model: AR(1) margins on the link scale (log income: φ = 0.8; life expectancy: 0.75; log CO₂: 0.6), country random intercepts with SDs 0.08, 0.8, 0.15 and correlations 0.5, 0.4, 0.1, and a Gaussian copula with ρ₁₂ = 0.5, atanh ρ₁₃ = 0.55 − 0.35 z (z from −1 in 2005 to 1 in 2020) and ρ₂₃|₁ = tanh 0.1. Used in Weeks 10-11.

## plm::Snmesp: Spanish manufacturing firms (public)

Balanced panel of 738 firms, 1983-1990 (Alonso-Borrego and Arellano 1999, distributed with **plm**, Croissant and Millo 2008). The course uses the 1990 (and in Lab 7 the 1989) cross-section, built by `snmesp_year()` in `course_data.R`:

| Column | Description |
|---|---|
| output | exp(y): real output |
| employment | exp(n): employment |
| wage | exp(w): average real wage |
| capital | k − mean(k): log capital stock, centred |

Estimates are labelled **est**. Used in Week 7 (the JSS illustration).

## North Carolina counties (sf package)

`system.file("shape/nc.shp", package = "sf")`: the boundaries of the 100 counties, identifier FIPS. Only the geometry is used; all outcomes on it are simulated.

## Stored fits shipped with TriCopula 3.0.0 (`inst/extdata`)

| File | Content | Produced by |
|---|---|---|
| panel_vignette_re.rds | Random-effect panel fit of tc_regions_panel (`random = ~ 1 | country`, Laplace): dynamics, VarCorr, ICC, dependence, convergence, run time (about 6.5 minutes) | `data-raw/panel_vignette.R` |
| spatial_vignette.rds | Simulated spatial panel on the NC counties (100 × 8 years: income, lifexp, co2, urban), BYM2 fit summaries, dynamics, risk surface and aggregate, early-warning clusters, the simulated fields (truth), run time (about 5.5 minutes) | `data-raw/spatial_vignette.R` |

These are read in Weeks 11-12 instead of refitting in class.

## Simulated data in labs and assessments

Every lab and the midterm generate their own data with `tc_spec()` + `simulate()`, `tc_rcopula()`, `tc_rpcc()` or `tc_panel_spec()` + `simulate()`, with a fixed seed stated in the code. The midterm uses a simulated data set of 700 firms (cost: Gamma; quality: Beta; emis: Gaussian; C-vine with a Clayton (cost, quality) pair whose parameter depends on x1).

## Data quoted from the articles (not distributed)

| Source | Used by | In the course |
|---|---|---|
| Global Data Lab, Subnational HDI 10.2 and GDL geospatial indicators 0.2 | Articles 1-3 | quoted aggregates (Weeks 9, 11, 12) |
| EDGAR v8.0 national CO₂ totals | Article 1 (benchmark) | not used |
