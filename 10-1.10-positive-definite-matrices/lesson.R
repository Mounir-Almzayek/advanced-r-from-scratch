# ---- 1.10 Positive Definite Matrices ----
# A symmetric matrix is PD  <=>  all eigenvalues > 0
#                            <=>  all leading principal minors > 0 (Sylvester)
#                            <=>  Cholesky succeeds with positive pivots
is_symmetric <- function(A, tol = 1e-10) {
  all(abs(A - mat_transpose(A)) < tol)
}

is_positive_definite <- function(A, tol = 1e-10) {
  # Sylvester's criterion here assumes a symmetric matrix.
  if (!is_symmetric(A)) {
    return(FALSE)
  }

  n <- nrow(A)

  # Check every leading principal minor, not only the full determinant.
  for (k in 1:n) {
    # Every leading principal minor must be positive within the numerical tolerance.
    if (mat_det(A[1:k, 1:k, drop = FALSE]) <= tol) {
      return(FALSE)
    }
  }

  TRUE
}

A <- matrix(c(2, -1, -1, 2), nrow = 2)

print(paste("Is Matrix Positive Definite?", is_positive_definite(A)))
print("Leading principal minors:")
print(sapply(1:2, function(k) {
  mat_det(A[1:k, 1:k, drop = FALSE])
}))
print("Eigenvalues (all > 0):")
print(eigen_sym(A)$values)

B <- matrix(c(1, 2, 2, 1), nrow = 2) # eigenvalues 3 and -1

print(paste("Is [1 2; 2 1] Positive Definite?", is_positive_definite(B)))
