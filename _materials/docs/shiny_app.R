# Joint-risk explorer: a small teaching app for Week 13.
# Simulate three outcomes with a known truth (margins of tc_regions, a Gaussian or Student-t copula chosen here),
# fit them with tricopula(), and compare the dependence, the tail dependence and the joint risks with the truth,
# with the diagnostics shown next to the result.
# Run: shiny::runApp("08_Shiny-example")  (needs TriCopula >= 3.0.0, shiny, bslib, ggplot2)
# Joint Outcomes with Copula Regression in R | Prof. Ibrahim Niankara, Al Ain University | BRASS Digital Lab

library(shiny); library(bslib); library(ggplot2); library(TriCopula)

FM <- list(income ~ urban + density, educ ~ urban + coastal, env ~ urban + density + coastal)
MG <- c("lognormal", "beta", "gaussian")
TRUTH_MARGINS <- local({ tr <- attr(tc_regions, "truth")$coefficients; tr[grep("^margin", names(tr))] })

# Correlation matrix from the three pairwise correlations; NULL if it is not positive definite.
make_R <- function(r12, r13, r23) {
  R <- matrix(c(1, r12, r13, r12, 1, r23, r13, r23, 1), 3)
  if (min(eigen(R, symmetric = TRUE, only.values = TRUE)$values) <= 1e-6) NULL else R
}

# One simulated data set from the chosen truth. Covariates are resampled from tc_regions.
simulate_truth <- function(n, copula, R, df, seed) {
  set.seed(seed)
  base <- tc_regions[sample(nrow(tc_regions), n, replace = TRUE), ]
  sp <- tc_spec(FM, base, margins = MG, copula = copula, coefficients = TRUTH_MARGINS, R = R,
                df = if (copula == "student") df else NULL)
  d <- simulate(sp, nsim = 1, seed = seed); if (!is.data.frame(d)) d <- d[[1]]
  list(data = d, spec = sp)
}

# Fit and the quantities shown in the app.
fit_and_summarise <- function(sim, fit_copula, q, true_copula, R, df) {
  d <- sim$data
  fit <- tricopula(FM, d, margins = MG, copula = fit_copula)
  thr <- tc_threshold(sapply(d[, c("income", "educ", "env")], quantile, probs = q, names = FALSE),
                      label = sprintf("%g quantiles of the simulated data", q), version = "app")
  risk <- as.data.frame(tc_joint_risk(fit, thr, average = TRUE, se = "none"))
  y <- as.matrix(d[, c("income", "educ", "env")]); t3 <- thr$values
  emp <- c(deprivation = mean(y[, 1] <= t3[1] & y[, 2] <= t3[2] & y[, 3] <= t3[3]),
           attainment = mean(y[, 1] > t3[1] & y[, 2] > t3[2] & y[, 3] > t3[3]))
  dep <- tc_dependence(fit)
  truth_dep <- c(rho12 = R[1, 2], rho13 = R[1, 3], rho23 = R[2, 3], df = if (true_copula == "student") df else Inf)
  rows <- intersect(c("rho12", "rho13", "rho23", "df"), rownames(dep))
  cmp <- data.frame(parameter = rows, truth = truth_dep[rows], estimate = dep[rows, "estimate"], se = dep[rows, "std.error"],
                    z = (dep[rows, "estimate"] - truth_dep[rows]) / dep[rows, "std.error"], row.names = NULL)
  lam_true <- if (true_copula == "student") 2 * pt(-sqrt((df + 1) * (1 - R[1, 2]) / (1 + R[1, 2])), df + 1) else 0
  td <- tc_taildep(fit)
  list(fit = fit, cmp = cmp,
       risk = data.frame(quantity = c("deprivation", "attainment"),
                         fitted = risk$estimate[match(c("deprivation", "attainment"), risk$quantity)],
                         empirical = unname(emp)),
       tail = c(truth = lam_true, fitted = td[1, 2]),
       diag = paste(utils::capture.output(print(tc_diagnostics(fit))), collapse = "\n"))
}

ui <- page_sidebar(
  title = "Joint-risk explorer (TriCopula)",
  theme = bs_theme(version = 5, primary = "#14453D"),
  sidebar = sidebar(width = 310,
    numericInput("n", "Regions n", 600, min = 200, max = 3000, step = 100),
    selectInput("cop", "Copula of the truth", c("student", "gaussian"), "student"),
    sliderInput("r12", "rho12 (income, educ)", -0.9, 0.9, 0.55, step = 0.05),
    sliderInput("r13", "rho13 (income, env)", -0.9, 0.9, -0.25, step = 0.05),
    sliderInput("r23", "rho23 (educ, env)", -0.9, 0.9, 0.15, step = 0.05),
    numericInput("df", "Degrees of freedom (Student-t truth)", 6, min = 3, max = 50),
    selectInput("fitcop", "Copula fitted", c("same as truth", "gaussian", "student")),
    sliderInput("q", "Thresholds: quantile of each outcome", 0.1, 0.5, 0.25, step = 0.05),
    numericInput("seed", "Seed", 1, min = 1),
    actionButton("go", "Simulate and fit", class = "btn-primary"),
    helpText("Margins: those of tc_regions (log-normal, Beta, Gaussian). Labels: everything in this app is sim (simulated data) or truth.")),
  layout_columns(col_widths = c(6, 6),
    card(card_header("Simulated outcomes on the rank scale (income, educ)"), plotOutput("u", height = 320)),
    card(card_header("Diagnostics of the fit (read these first)"), verbatimTextOutput("diag"))),
  layout_columns(col_widths = c(6, 6),
    card(card_header("Dependence: estimate against truth (sim / truth)"), tableOutput("cmp")),
    card(card_header("Joint risks at the thresholds (sim)"), tableOutput("risk"), textOutput("tail")))
)

server <- function(input, output, session) {
  R <- reactive(make_R(input$r12, input$r13, input$r23))
  sim <- eventReactive(input$go, {
    validate(need(!is.null(R()), "These three correlations do not form a valid correlation matrix: change one of them."))
    simulate_truth(input$n, input$cop, R(), input$df, input$seed)
  })
  res <- reactive({
    fc <- if (input$fitcop == "same as truth") input$cop else input$fitcop
    withProgress(message = "Fitting", value = 0.5, fit_and_summarise(sim(), fc, input$q, input$cop, R(), input$df))
  })
  output$u <- renderPlot({
    d <- sim()$data; n <- nrow(d)
    ggplot(data.frame(u1 = rank(d$income) / (n + 1), u2 = rank(d$educ) / (n + 1)), aes(u1, u2)) +
      geom_point(size = 0.8, alpha = 0.5, colour = "#14453D") + coord_equal() + labs(x = "rank of income / (n + 1)", y = "rank of educ / (n + 1)") +
      theme_minimal(base_size = 13)
  })
  output$diag <- renderText(res()$diag)
  output$cmp <- renderTable(res()$cmp, digits = 3)
  output$risk <- renderTable(res()$risk, digits = 4)
  output$tail <- renderText(sprintf("Tail dependence of (income, educ): truth %.3f, fitted %.3f. Joint risks are averaged over the simulated regions; 'empirical' is the share in the simulated data.",
                                    res()$tail[1], res()$tail[2]))
}

shinyApp(ui, server)
