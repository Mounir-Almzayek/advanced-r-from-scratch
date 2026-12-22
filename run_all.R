# Verify all lessons in their source order. Base R only.
script_arg <- grep("^--file=", commandArgs(), value = TRUE)
root <- if (length(script_arg)) dirname(normalizePath(sub("^--file=", "", script_arg[1]))) else getwd()
files <- sort(list.files(root, pattern = "^lesson\\.R$", full.names = TRUE, recursive = TRUE))
dir.create(file.path(root, "results"), showWarnings = FALSE)
env <- new.env(parent = globalenv())
empty_pdf <- tempfile(fileext = ".pdf")
grDevices::pdf(empty_pdf); grDevices::dev.off()
empty_size <- file.info(empty_pdf)$size
unlink(empty_pdf)
report <- data.frame(lesson = character(), result = character(), seconds = numeric(), details = character())
for (i in seq_along(files)) {
  started <- proc.time()[3]
  label <- basename(dirname(files[i]))
  plot_path <- file.path(root, "results", paste0(sprintf("%02d", i), "-plots.pdf"))
  log_path <- file.path(root, "results", paste0(sprintf("%02d", i), "-output.txt"))
  warnings <- character(); error <- NULL
  grDevices::pdf(plot_path)
  out <- capture.output(
    tryCatch(withCallingHandlers(sys.source(files[i], envir = env),
      warning = function(w) {warnings <<- c(warnings, conditionMessage(w)); invokeRestart("muffleWarning")}),
      error = function(e) {error <<- conditionMessage(e)}))
  grDevices::dev.off()
  if (file.info(plot_path)$size == empty_size) invisible(unlink(plot_path))
  writeLines(c(out, if(length(warnings)) paste("WARNING:", warnings), if(!is.null(error)) paste("ERROR:", error)), log_path, useBytes = TRUE)
  status <- if (!is.null(error)) "FAIL" else if(length(warnings)) "WARN" else "PASS"
  detail <- paste(c(error, warnings), collapse = "; ")
  report <- rbind(report, data.frame(lesson = label, result = status, seconds = round(proc.time()[3]-started,3), details=detail))
  cat(sprintf("%02d %s %s\n", i, status, label))
}
write.csv(report, file.path(root, "results", "verification.csv"), row.names=FALSE)
cat("R version:", R.version.string, "\n")
cat("Summary:", sum(report$result=="PASS"), "pass,", sum(report$result=="WARN"), "warnings,", sum(report$result=="FAIL"), "failures\n")
if(any(report$result=="FAIL")) quit(status=1)
