# Maintenance script (not run at render time): regenerate data/course.yml from 08_Course materials,
# so that week titles, objectives and readings on the site equal those of the decks and the reading list.
# Run from site/: Rscript tools/build_data.R
CM <- normalizePath(file.path("..", "..", "08_Course materials"), winslash = "/")
old <- setwd(file.path(CM, "99_Build-sources", "docs"))
src <- readLines("readings.R", encoding = "UTF-8"); stop_at <- grep("^x <- dnew\\(\\)", src)[1] - 1
eval(parse(text = src[1:stop_at], encoding = "UTF-8"))          # defines E, R, cite(), deck_objectives()
OBJ <- deck_objectives(); setwd(old)
strip_md <- function(s) gsub("\\*", "", s)
# "*(Explain)* Why three outcomes ..." -> "Explain why three outcomes ... (Explain)"
obj <- lapply(OBJ, function(o) vapply(o$obj, function(x) {
  b <- sub("^\\*\\((.+?)\\)\\*\\s*(.*)$", "\\1", x)
  t <- sub("\\.$", "", strip_md(gsub("`", "", sub("^\\*\\((.+?)\\)\\*\\s*", "", x))))
  b1 <- sub("[ ,].*", "", b)
  first <- sub("\\s.*", "", t)
  first <- sub("[,;:]$", "", first)
  if (!first %in% c("Fit", "Test", "Simulate", "Select", "Read", "Install", "Declare"))
    t <- paste(b1, if (first %in% c("Sklar's", "Kendall's", "Clayton")) t else paste0(tolower(substr(t, 1, 1)), substring(t, 2)))
  paste0(t, " (", b, ")") }, ""))
# week, title, block, sources, functions, due, deck, lab
W <- list(
 list(1, "Orientation: joint outcomes, margins and copulas, the model ladder and labels", "Foundations", "JSS article §1-2; vignette TriCopula", "tc_families, tc_spec, tc_simulate, tc_data, tc_outcome, tc_data_report", "Lab 1; quiz 1", "D01_orient_Joint_outcomes_and_the_model_ladder", "Lab01_orient"),
 list(2, "Margins: distributional regression and PIT checks", "Foundations", "JSS article §2; vignette sustainability-core", "tricopula, tc_check_support, tc_pit, tc_pit_tests, tc_margin_sensitivity", "Lab 2; quiz 2", "D02_marg_Margins_and_distributional_regression", "Lab02_marg"),
 list(3, "Copulas I: Gaussian and Student-t, rank and tail dependence", "Foundations", "JSS article §2.2, §5.2", "tc_rcopula, tc_tau, tc_rho_s, tc_taildep, tc_dependence, tc_lrtest", "Lab 3; quiz 3", "D03_cop1_Gaussian_and_Student-t_copulas", "Lab03_cop1"),
 list(4, "Copulas II: vines and dependence that varies with covariates", "Foundations", "JSS article §2.3, §7", "tc_rpcc, tc_spec, tc_simplifying_test, tc_smooth", "Lab 4; quiz 4", "D04_cop2_Vines_and_covariate-dependent_dependence", "Lab04_cop2"),
 list(5, "Estimation and inference: FML, IFM, sandwich, bootstrap", "Inference", "JSS article §3-4; WP1.6 report", "tc_diagnostics, tc_lrtest, tc_bootstrap, tc_spec", "Lab 5; quiz 5", "D05_inf_Estimation_and_inference", "Lab05_inf"),
 list(6, "Model choice and inference after selection", "Inference", "JSS article §4.5, §7 (Table 11)", "tc_select, tc_compare, tc_bootstrap, tc_taildep, tc_diagnostics", "Lab 6; quiz 6", "D06_sel_Model_choice_and_inference_after_selection", "Lab06_sel"),
 list(7, "Application: output, employment and wages of Spanish firms", "Applications", "JSS article §8", "tricopula, tc_dependence, tc_effects, tc_jointprob, tc_taildep", "Lab 7; quiz 7; midterm released (48 h)", "D07_firm_Application_Spanish_firms", "Lab07_firm"),
 list(8, "Extensions: smooth terms, weights, missing data, censoring", "Applications", "JSS article §2.4-2.6, §7", "tc_smooth, tc_cens_check, tricopula", "Lab 8; quiz 8", "D08_ext_Smooths_weights_missing_data_censoring", "Lab08_ext"),
 list(9, "Joint attainment: thresholds, orthants and reports", "Applications", "Article 1; vignette sustainability-core", "tc_threshold, tc_joint_risk, tc_contract, tc_data, tc_report_basic", "Lab 9; quiz 9; capstone proposal", "D09_sus_Joint_attainment_and_reports", "Lab09_sus"),
 list(10, "Panels I: gaps, lags and dynamic margins", "Panels", "Article 2 §2-3; vignette sustainability-panel", "tc_panel_data, tc_gap_report, tc_lag, tc_check_leakage, tricopula_panel, tc_dynamics, tc_panel_select", "Lab 10; quiz 10; methods brief", "D10_pan1_Panel_data_and_dynamic_margins", "Lab10_pan1"),
 list(11, "Panels II: changing dependence, country effects, transitions and resilience", "Panels", "Article 2 §2-5", "tc_trend, tc_step, VarCorr, tc_icc, tc_serial_check, tc_transition, tc_exit, tc_resilience", "Lab 11; quiz 11", "D11_pan2_Random_effects_transitions_resilience", "Lab11_pan2"),
 list(12, "Maps: spatial fields and joint risk surfaces", "Maps", "Article 3; vignette sustainability-spatial", "tc_nb, tc_nb_summary, tricopula_spatial, tc_risk_surface, tc_map, tc_lisa, tc_early_warning", "Lab 12; quiz 12", "D12_spat_Spatial_fields_and_risk_surfaces", "Lab12_spat"),
 list(13, "Integration: Monte Carlo evidence, reporting standard and Shiny tools", "Integration", "WP1.6, WP2.8, WP3.8 reports; ?tc_limitations", "tc_joint_logscore, tc_report_basic", "Quiz 13; capstone clinic", "D13_integ_Monte_Carlo_reporting_and_Shiny", NULL),
 list(14, "Research agenda and capstone presentations", "Agenda", "Limitations of the JSS article and Articles 1-3", "tricopula", "Capstone presentation; final report in Week 15", "D14_agenda_Research_agenda_and_capstone", NULL))
cit <- function(k) gsub("\\*", "_", cite(k))
weeks <- lapply(W, function(w) { n <- w[[1]]; r <- R[[as.character(n)]]
  x <- list(week = as.integer(n), title = w[[2]], model = w[[3]], monograph = w[[4]], functions = w[[5]], due = w[[6]], deck = w[[7]])
  if (!is.null(w[[8]])) x$lab <- w[[8]]
  x$objectives <- unname(obj[[n]])
  x$readings <- list(core = paste0(w[[4]], if (length(r[[1]])) paste0("; ", paste(sapply(r[[1]], cit), collapse = "; ")) else ""),
                     recommended = unname(sapply(r[[2]], cit)), extension = unname(sapply(r[[3]], cit)))
  x })
course <- list(title = "Joint Outcomes with Copula Regression in R: Trivariate Distributional Models for Cross-sections, Panels and Maps",
  short = "Joint Outcomes with Copula Regression in R", subtitle = "A master's and doctoral course built on the TriCopula R package",
  leader = "Prof. Ibrahim Niankara", lab = "BRASS Digital Lab", package = "TriCopula 3.0.0", start_date = NULL, release_through = 14L, weeks = weeks,
  assessment = list(
    list(component = "Lab portfolio (best 10 of 12 labs)", weight = "25%", timing = "Weekly", clos = "2, 3, 4, 5", format = "Rendered Quarto file; code plus short labelled interpretations"),
    list(component = "Concept quizzes", weight = "5%", timing = "Weekly (13 quizzes)", clos = "1, 3, 4, 6", format = "10 items each, online"),
    list(component = "Midterm examination", weight = "20%", timing = "Week 7 (48-hour take-home)", clos = "1, 2, 3, 4", format = "Six questions with an R component, Weeks 1-6"),
    list(component = "Critical methods brief", weight = "15%", timing = "Week 10", clos = "4, 6", format = "1,500 words appraising one published joint-outcome or copula study"),
    list(component = "Capstone project", weight = "35%", timing = "Proposal wk 9; presentation wk 14; report wk 15", clos = "5, 6, 7", format = "Reproducible Quarto report or Shiny tool with a technical note; 15-minute presentation")))
y <- yaml::as.yaml(course, indent.mapping.sequence = TRUE, line.sep = "\n")
y <- sub("start_date: ~", "start_date: null", y, fixed = TRUE)
con <- file("data/course.yml", open = "wb"); writeLines(enc2utf8(c("# Course data: the only file to edit for weekly content, dates and release.", "# Generated from 08_Course materials by tools/build_data.R; edit here or re-run that script.", "# 'model' is the block of the course ladder; 'monograph' holds the sources of the week.", y)), con, sep = "\n", useBytes = TRUE); close(con)
cat("data/course.yml written:", length(weeks), "weeks\n")
