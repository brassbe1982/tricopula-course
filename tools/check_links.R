# Link check over a rendered site: every relative href/src must resolve. Rscript site/tools/check_links.R _site
a <- commandArgs(TRUE); root <- normalizePath(if (length(a)) a[1] else "_site", winslash = "/")
html <- list.files(root, "\\.html$", recursive = TRUE, full.names = TRUE)
bad <- character(); n <- 0L
for (f in html) {
  x <- paste(readLines(f, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  l <- regmatches(x, gregexpr('(href|src)="[^"#?]+', x))[[1]]; l <- sub('^(href|src)="', "", l)
  l <- l[!grepl("^(https?:|mailto:|data:|javascript:|//)", l)]
  for (u in unique(l)) { n <- n + 1L
    p <- if (startsWith(u, "/")) file.path(root, sub("^/tricopula-course/", "", u)) else file.path(dirname(f), utils::URLdecode(u))
    if (!file.exists(p) && !dir.exists(p)) bad <- c(bad, paste(sub(paste0(root, "/"), "", f), "->", u)) }
}
cat(sprintf("%d pages, %d distinct links checked, %d broken\n", length(html), n, length(bad))); if (length(bad)) cat(head(unique(bad), 60), sep = "\n")
