# Helpers used by the pages. Everything weekly comes from data/course.yml;
# French text comes from data/course_fr.yml (the French site lives in fr/, a separate Quarto project).
if (!isTRUE(l10n_info()$`UTF-8`)) invisible(tryCatch(Sys.setlocale("LC_CTYPE", "C.UTF-8"), warning = function(w) NULL, error = function(e) NULL))
.pd <- Sys.getenv("QUARTO_PROJECT_DIR")
LANG <- if (nzchar(.pd) && basename(normalizePath(.pd, mustWork = FALSE)) == "fr") "fr" else "en"
.find <- function(f) {
  cand <- c(file.path(.pd, "data", f), file.path(.pd, "..", "data", f),
            file.path("data", f), file.path("..", "data", f), file.path("..", "..", "data", f), file.path("..", "..", "..", "data", f))
  cand[file.exists(cand)][1]
}
read_course <- function(p) yaml::yaml.load(paste(readLines(p, encoding = "UTF-8", warn = FALSE), collapse = "\n"))
course <- read_course(.find("course.yml"))
if (LANG == "fr") {
  fr <- read_course(.find("course_fr.yml"))
  for (n in seq_along(course$weeks)) {
    f <- fr$weeks[[n]]
    for (k in c("title", "monograph", "due", "objectives")) course$weeks[[n]][[k]] <- f[[k]]
    course$weeks[[n]]$readings$core <- f$core
  }
  for (i in seq_along(course$assessment))
    for (k in c("component", "timing", "format")) course$assessment[[i]][[k]] <- fr$assessment[[i]][[k]]
}

T <- function(en, fr) if (LANG == "fr") fr else en
# Links to downloadable files: raw HTML, so Quarto does not try to resolve them (the French site sits one level down).
a_dl <- function(href, text, download = FALSE) sprintf("<a href=\"%s\"%s>%s</a>", href, if (download) " download" else "", text)

wk <- function(n) course$weeks[[n]]
released <- function(n) n <= as.integer(course$release_through)
week_date <- function(n) {
  if (is.null(course$start_date)) return(NA_character_)
  d <- as.Date(course$start_date) + 7 * (n - 1)
  if (LANG == "fr") {
    m <- c("janvier","février","mars","avril","mai","juin","juillet","août","septembre","octobre","novembre","décembre")
    paste(as.integer(format(d, "%d")), m[as.integer(format(d, "%m"))], format(d, "%Y"))
  } else format(d, "%d %B %Y")
}
md <- function(...) knitr::asis_output(paste0(..., collapse = ""))
fmt_fun <- function(s) {
  f <- trimws(strsplit(s, ",")[[1]])
  ifelse(grepl("^[a-z][a-z_0-9]*$", f), paste0("`", f, "()`"), f)
}

# root: relative path from the calling page to the folder that holds materials/
downloads <- function(n, root = "../") {
  w <- wk(n)
  if (!released(n)) return(paste0("\n::: {.release-note}\n",
    T(paste0("Materials for this week are released at the start of Week ", n, "."),
      paste0("Les documents de cette semaine sont publiés au début de la semaine ", n, ".")), "\n:::\n"))
  out <- paste0(T("- **Slides:** ", "- **Diapositives :** "),
                a_dl(paste0(root, "materials/slides/", w$deck, ".pdf"), "PDF"), " · ",
                a_dl(paste0(root, "materials/slides/", w$deck, ".pptx"), "PowerPoint"))
  if (!is.null(w$lab)) out <- c(out, paste0(T("- **Lab:** ", "- **TP :** "),
    a_dl(paste0(root, "materials/labs/", w$lab, ".qmd"), "Quarto (.qmd)", TRUE), " · ",
    a_dl(paste0(root, "materials/labs/", w$lab, ".R"), T("R script", "script R"))))
  paste0(paste(out, collapse = "\n"), "\n")
}

week_page <- function(n, root = "../") {
  w <- wk(n)
  d <- week_date(n)
  meta <- paste0("::: {.week-meta}\n", if (!is.na(d)) paste0(T("Week of ", "Semaine du "), d, " · ") else "",
                 T("Block: **", "Bloc : **"), w$model, T("** · Sources: ", "** · Sources : "), w$monograph, "\n:::\n\n")
  obj <- paste0("- ", vapply(w$objectives, function(o) sub("\\(([^()]+)\\)$", "*(\\1)*", o), ""), collapse = "\n")
  rd <- w$readings
  reads <- paste0(T("**Core.** ", "**Essentiel.** "), rd$core, "\n\n", T("**Recommended**", "**Recommandé**"), "\n\n",
                  paste0("- ", unlist(rd$recommended), collapse = "\n"),
                  "\n\n", T("**Extension**", "**Pour aller plus loin**"), "\n\n", paste0("- ", unlist(rd$extension), collapse = "\n"), "\n")
  funs <- paste(fmt_fun(w$functions), collapse = ", ")
  md(meta,
     T("## Learning objectives", "## Objectifs d'apprentissage"), "\n\n", obj, "\n\n",
     T("## This week's materials", "## Documents de la semaine"), "\n\n", downloads(n, root), "\n",
     T("## What is due", "## À rendre"), "\n\n", w$due,
     T(". See [Assessments](../assessments/index.qmd) for weights and rubrics.\n\n",
       ". Voir [Évaluations](../assessments/index.qmd) pour les pondérations et les grilles.\n\n"),
     T("## Readings", "## Lectures"), "\n\n", reads, "\n",
     T("## Package functions used", "## Fonctions du package utilisées"), "\n\n", funs, "\n\n",
     T("Help for any function: `?function_name` in R after `library(TriCopula)`.\n",
       "Aide pour toute fonction : `?nom_de_fonction` dans R après `library(TriCopula)`.\n"),
     "\n\n[", T("Full schedule", "Calendrier complet"), "](../schedule.qmd)\n")
}

schedule_table <- function(root = "") {
  rows <- vapply(seq_along(course$weeks), function(n) {
    w <- wk(n); d <- week_date(n)
    mat <- if (released(n)) paste0(a_dl(paste0(root, "materials/slides/", w$deck, ".pdf"), T("slides", "diapositives")),
                                   if (!is.null(w$lab)) paste0(" · ", a_dl(paste0(root, "materials/labs/", w$lab, ".qmd"), T("lab", "TP"), TRUE)) else "")
           else T("released in week", "publié dans la semaine")
    sprintf("| %d%s | [%s](weeks/week-%02d.qmd) | %s | %s | %s |", n, if (!is.na(d)) paste0("<br><small>", d, "</small>") else "",
            gsub("\\|", "/", w$title), n, w$monograph, w$due, mat)
  }, "")
  md(T("| Week | Topic | Sources | Due | Materials |", "| Semaine | Thème | Sources | À rendre | Documents |"),
     "\n|---|---|---|---|---|\n", paste(rows, collapse = "\n"),
     "\n\n: ", T("Weekly schedule", "Calendrier hebdomadaire"), " {.schedule .striped .hover}\n")
}

assessment_table <- function() {
  a <- course$assessment
  rows <- vapply(a, function(x) sprintf("| %s | %s | %s | %s | %s |", x$component, x$weight, x$timing, x$clos, x$format), "")
  md(T("| Component | Weight | When | CLOs | Format |", "| Élément | Poids | Quand | Acquis visés | Format |"),
     "\n|---|---|---|---|---|\n", paste(rows, collapse = "\n"), "\n")
}

lab_table <- function(root = "../") {
  rows <- unlist(lapply(seq_along(course$weeks), function(n) {
    w <- wk(n); if (is.null(w$lab)) return(NULL)
    lk <- if (released(n)) paste0(a_dl(sprintf("%smaterials/labs/%s.qmd", root, w$lab), ".qmd", TRUE), " · ",
                                  a_dl(sprintf("%smaterials/labs/%s.R", root, w$lab), ".R"))
          else T("not yet released", "pas encore publié")
    lab <- sub("_.*", "", w$lab); if (LANG == "fr") lab <- sub("^Lab", "TP ", lab)
    sprintf("| %s | [%s %d](../weeks/week-%02d.qmd) | %s | %s |", lab, T("Week", "Semaine"), n, n, gsub("\\|", "/", w$title), lk)
  }))
  md(T("| Lab | Week | Topic | Download |", "| TP | Semaine | Thème | Télécharger |"),
     "\n|---|---|---|---|\n", paste(rows, collapse = "\n"), "\n")
}
