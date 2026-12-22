# ---- 1.4 Vector Spaces, Subspaces, Linear Independence (rank by row reduction) ----
mat_rank <- function(A, tol = 1e-10) {
  A <- as.matrix(A)
  m <- nrow(A)
  n <- ncol(A)
  r <- 0

  for (j in 1:n) {
    if (r == m) {
      break
    }

    # Find a new pivot among the unused rows.
    p <- which.max(abs(A[(r + 1):m, j])) + r

    # Skip a column that cannot contribute an independent pivot.
    if (abs(A[p, j]) < tol) {
      next
    } # no pivot in this column

    # Each independent pivot increases the rank by one.
    r <- r + 1
    tmp <- A[r, ]
    A[r, ] <- A[p, ]
    A[p, ] <- tmp

    if (r < m) {
      for (i in (r + 1):m) {
        # Eliminate entries below the pivot to avoid counting the same direction twice.
        A[i, ] <- A[i, ] - (A[i, j] / A[r, j]) * A[r, ]
      }
    }
  }

  r
}

V <- matrix(c(
  1, 2, 1,
  2, 4, 2,
  3, 1, 4
), nrow = 3, byrow = TRUE)
rank_V <- mat_rank(V)

print(paste("Rank of matrix V:", rank_V))
print(paste("Is full rank?", rank_V == ncol(V)))
print(paste("Rows linearly independent?", rank_V == nrow(V))) # row 2 = 2 * row 1
