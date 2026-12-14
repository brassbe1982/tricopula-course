# Pre-render: copy released materials from _materials/ (staging) into materials/.
# Public build: syllabus and briefs, plus slides and labs of weeks 1..release_through.
# Instructor build (QUARTO_PROFILE=instructor): also solutions, guide, quiz bank.
course <- yaml::yaml.load(paste(readLines("data/course.yml", encoding = "UTF-8", warn = FALSE), collapse = "\n"))
N <- as.integer(course$release_through)
prof <- Sys.getenv("QUARTO_PROFILE")
unlink("materials", recursive = TRUE)
dir.create("materials/slides", recursive = TRUE); dir.create("materials/labs"); dir.create("materials/docs")
file.copy(list.files("_materials/docs", full.names = TRUE), "materials/docs")
for (n in seq_len(min(N, length(course$weeks)))) {
  w <- course$weeks[[n]]
  file.copy(file.path("_materials/slides", paste0(w$deck, c(".pdf", ".pptx"))), "materials/slides")
  if (!is.null(w$lab)) file.copy(file.path("_materials/labs", paste0(w$lab, c(".qmd", ".R"))), "materials/labs")
}
if (grepl("instructor", prof)) {
  dir.create("materials/instructor")
  file.copy("_materials/instructor", "materials", recursive = TRUE)
}
cat(sprintf("release.R: profile '%s', weeks 1-%d released, %d files staged\n", prof, N,
            length(list.files("materials", recursive = TRUE))))
