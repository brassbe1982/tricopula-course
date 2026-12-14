# Render both languages: Rscript R/render_all.R            (public site  -> ../_site, ../_site/fr)
#                        Rscript R/render_all.R instructor (private site -> ../_site-instructor)
args <- commandArgs(trailingOnly = TRUE)
prof <- if (length(args) && args[1] == "instructor") "instructor" else "public"
qbin <- Sys.getenv("QUARTO_PATH", "quarto")
if (!nzchar(Sys.which(qbin))) {                     # Windows without Quarto on PATH: use the copy bundled with RStudio
  rs <- "C:/Program Files/RStudio/resources/app/bin/quarto/bin/quarto.exe"; if (file.exists(rs)) qbin <- rs
}
Sys.setenv(PATH = paste(R.home("bin"), Sys.getenv("PATH"), sep = .Platform$path.sep))   # so the pre- and post-render Rscript calls find R
run <- function(dir) {
  st <- system2(qbin, c("render", dir, "--profile", prof))
  if (st != 0) stop("quarto render failed in ", dir)
}
run(".")      # English first: it clears the output folder
run("fr")     # then French into its fr/ subfolder
cat("render_all.R: both languages rendered (", prof, ")\n")
