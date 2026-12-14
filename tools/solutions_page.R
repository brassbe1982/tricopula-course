# Write instructor/solutions.qmd from data/course.yml. Run from site/: Rscript tools/solutions_page.R
y <- yaml::read_yaml("data/course.yml")
labs <- unlist(lapply(y$weeks, `[[`, "lab"))
row <- function(l) sprintf('| %s | <a href="../materials/instructor/labs/%s_solutions.qmd" download>.qmd</a> · <a href="../materials/instructor/labs/%s_solutions.R" download>.R</a> · [rendered](../materials/instructor/labs/%s_solutions.html) |', l, l, l, l)
x <- c("---", 'title: "Solutions"', "---", "", "| Lab | Files |", "|---|---|", vapply(labs, row, ""), "",
       "## Midterm", "",
       '- Student paper: <a href="../materials/instructor/midterm/Midterm.qmd" download>Midterm.qmd</a> · <a href="../materials/instructor/midterm/Midterm.R" download>Midterm.R</a>',
       '- Solutions: <a href="../materials/instructor/midterm/Midterm_solutions.qmd" download>Midterm_solutions.qmd</a> · <a href="../materials/instructor/midterm/Midterm_solutions.R" download>Midterm_solutions.R</a> · [rendered](../materials/instructor/midterm/Midterm_solutions.html)',
       "", "Release lab solutions to students only after the lab closes. The rendered solutions run against TriCopula 3.0.0; every answer uses inline R, so its numbers are the code's numbers.")
writeLines(enc2utf8(x), "instructor/solutions.qmd", useBytes = TRUE); cat("solutions page written\n")
