# Run one section from any terminal: Rscript --vanilla run_lesson.R 05
args <- commandArgs(trailingOnly = TRUE)
script_arg <- grep("^--file=", commandArgs(), value = TRUE)
root <- if (length(script_arg)) dirname(normalizePath(sub("^--file=", "", script_arg[1]))) else getwd()
files <- sort(list.files(root, pattern = "^lesson\\.R$", full.names = TRUE, recursive = TRUE))
if (length(args) != 1L || !grepl("^[0-9]+$", args[1])) stop("Usage: Rscript --vanilla run_lesson.R 05")
idx <- as.integer(args[1])
if (idx < 1L || idx > length(files)) stop("Lesson must be 1..", length(files))
dir.create(file.path(root, "results"), showWarnings = FALSE)
env <- new.env(parent = globalenv())
empty_pdf <- tempfile(fileext = ".pdf")
grDevices::pdf(empty_pdf); grDevices::dev.off()
empty_size <- file.info(empty_pdf)$size
unlink(empty_pdf)
tmp <- tempfile(fileext = ".pdf")
if (idx > 1L) {
  grDevices::pdf(tmp)
  tryCatch(invisible(capture.output(for (j in seq_len(idx-1L)) sys.source(files[j], envir = env))),
           finally = grDevices::dev.off())
  unlink(tmp)
}
out <- file.path(root, "results", paste0(sprintf("%02d", idx), "-plots.pdf"))
grDevices::pdf(out)
cat("Lesson:", basename(dirname(files[idx])), "\n")
tryCatch(sys.source(files[idx], envir = env), finally = grDevices::dev.off())
if (!file.exists(out) || file.info(out)$size == empty_size) invisible(unlink(out))
cat("PASS:", basename(dirname(files[idx])), "\n")
