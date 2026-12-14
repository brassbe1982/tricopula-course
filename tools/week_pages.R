# Write the 14 week pages (English and French) from data/course.yml. Run from site/: Rscript tools/week_pages.R
y <- yaml::read_yaml("data/course.yml"); fr <- yaml::read_yaml("data/course_fr.yml")
q <- function(s) gsub("\"", "\\\\\"", s)
for (w in y$weeks) {
  n <- w$week
  writeLines(enc2utf8(c("---", sprintf("title: \"Week %d. %s\"", n, q(w$title)), "---", "", "```{r}", "source(\"../R/site.R\")", sprintf("week_page(%d)", n), "```")),
             sprintf("weeks/week-%02d.qmd", n), useBytes = TRUE)
  dir.create("fr/weeks", showWarnings = FALSE, recursive = TRUE)
  writeLines(enc2utf8(c("---", sprintf("title: \"Semaine %d. %s\"", n, q(fr$weeks[[n]]$title)), "---", "", "```{r}", "source(\"../../R/site.R\")", sprintf("week_page(%d, root = \"../../\")", n), "```")),
             sprintf("fr/weeks/week-%02d.qmd", n), useBytes = TRUE)
}
cat("week pages written\n")
