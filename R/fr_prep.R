# Pre-render step of the French site (run from fr/): copy the shared images and theme.
for (d in c("images", "theme")) {
  unlink(d, recursive = TRUE); dir.create(d)
  file.copy(list.files(file.path("..", d), full.names = TRUE), d, recursive = TRUE)
}
cat("fr_prep.R: images and theme copied from the English site\n")
