# Base R only. No files, packages, settings or network are changed.
stopifnot(
  identical(as.numeric(c(1, 2) + c(3, 4)), c(4, 6)),
  abs(det(matrix(c(4, 2, 7, 6), 2, byrow = TRUE)) - 10) < 1e-10
)
cat(R.version.string, "\nBase R smoke test: PASS\n")
