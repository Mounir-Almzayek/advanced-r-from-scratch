# ---- 1.3 Systems of Linear Equations: Gaussian elimination ----
# 2x +  y = 5
#  x + 3y = 5
gauss_solve <- function(A, b, tol = 1e-12) {
  A <- as.matrix(A)
  b <- as.matrix(b)
  n <- nrow(A)
  # Augment the matrix so row operations also act on the right-hand side.
  Ab <- cbind(A, b) # augmented matrix [A | b]

  for (k in 1:n) {
    # partial pivoting: bring the largest |entry| of column k to row k
    # Choose the largest pivot to reduce numerical division error.
    p <- which.max(abs(Ab[k:n, k])) + k - 1

    # A near-zero pivot indicates no unique solution at this tolerance.
    if (abs(Ab[p, k]) < tol) {
      stop("Matrix is singular")
    }

    if (p != k) {
      tmp <- Ab[k, ]
      Ab[k, ] <- Ab[p, ]
      Ab[p, ] <- tmp
    }

    if (k < n) {
      for (i in (k + 1):n) { # eliminate below the pivot
        # Subtract a multiple of the pivot row to eliminate the entry below it.
        f <- Ab[i, k] / Ab[k, k]
        Ab[i, ] <- Ab[i, ] - f * Ab[k, ]
      }
    }
  }

  m <- ncol(b)
  x <- matrix(0, n, m) # back substitution

  # After triangularization, solve from the last unknown back to the first.
  for (i in n:1) {
    s <- Ab[i, (n + 1):(n + m)]

    if (i < n) {
      s <- s - Ab[i, (i + 1):n, drop = FALSE] %*% x[(i + 1):n, , drop = FALSE]
    }

    x[i, ] <- s / Ab[i, i]
  }

  if (m == 1) {
    as.vector(x)
  } else {
    x
  }
}

A <- matrix(c(
  2, 1,
  1, 3
), nrow = 2, byrow = TRUE)
b <- c(5, 5)
x <- gauss_solve(A, b)

print("Solution vector x:")
print(x)
print("Check A x - b (should be 0):")
print(A %*% x - b)
