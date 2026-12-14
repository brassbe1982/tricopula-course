# Post-render: the public build must not contain instructor files, nor the unreleased TriCopula tarball.
prof <- Sys.getenv("QUARTO_PROFILE")
out <- if (grepl("instructor", prof)) "../_site-instructor" else "../_site"
f <- list.files(out, recursive = TRUE)
bad <- grep("instructor/|solutions|Quiz_bank|Instructor_guide|Midterm_solutions|TriCopula_[0-9.]+\\.tar\\.gz", f, value = TRUE)
if (!grepl("instructor", prof) && length(bad)) stop("Public build contains instructor files: ", paste(bad, collapse = ", "))
cat(sprintf("check_build.R: %s has %d files; instructor files: %d\n", out, length(f), length(bad)))
