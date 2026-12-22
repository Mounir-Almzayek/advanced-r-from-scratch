# ---- 1.6 Determinant and Inverse ----
mat_det <- function(A, tol = 1e-14) {
  A <- as.matrix(A)
  n <- nrow(A)
  d <- 1

  for (k in 1:n) {
    # Choose the largest available pivot to reduce numerical error.
    p <- which.max(abs(A[k:n, k])) + k - 1

    if (abs(A[p, k]) < tol) {
      return(0)
    }

    if (p != k) {
      tmp <- A[k, ]
      A[k, ] <- A[p, ]
      A[p, ] <- tmp
      # A row swap reverses the sign of the determinant.
      d <- -d
    } # row swap flips sign

    # The determinant is the product of pivots, adjusted for row swaps.
    d <- d * A[k, k]

    if (k < n) {
      for (i in (k + 1):n) {
        A[i, ] <- A[i, ] - (A[i, k] / A[k, k]) * A[k, ]
      }
    }
  }

  d
}

mat_inverse <- function(A, tol = 1e-12) { # Gauss-Jordan on [A | I]
  A <- as.matrix(A)
  n <- nrow(A)
  # Apply row operations to A and the identity together to recover the inverse.
  M <- cbind(A, diag(n))

  for (k in 1:n) {
    p <- which.max(abs(M[k:n, k])) + k - 1

    if (abs(M[p, k]) < tol) {
      stop("Matrix is singular")
    }

    if (p != k) {
      tmp <- M[k, ]
      M[k, ] <- M[p, ]
      M[p, ] <- tmp
    }

    # Normalize the pivot to one, then eliminate the rest of its column.
    M[k, ] <- M[k, ] / M[k, k] # scale pivot row to 1

    for (i in 1:n) {
      if (i != k) {
        M[i, ] <- M[i, ] - M[i, k] * M[k, ]
      }
    }
  }

  M[, (n + 1):(2 * n), drop = FALSE]
}

A <- matrix(c(4, 7, 2, 6), nrow = 2) # [4 2; 7 6]
det_A <- mat_det(A)
inv_A <- mat_inverse(A)

print(paste("Determinant:", det_A))
print("Inverse Matrix:")
print(inv_A)
print("Check A * A^-1 (Identity):")
print(round(mat_mult(A, inv_A), 10))
