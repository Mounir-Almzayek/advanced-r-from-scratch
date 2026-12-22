# ---- 1.9 Eigenvalues, Eigenvectors, Diagonalization (QR algorithm) ----
# QR decomposition by modified Gram-Schmidt: A = Q R
qr_gs <- function(A) {
  A <- as.matrix(A)
  m <- nrow(A)
  n <- ncol(A)
  Q <- matrix(0, m, n)
  R <- matrix(0, n, n)
  V <- A

  for (j in 1:n) {
    # Normalize the current direction to unit length before removing its projections.
    R[j, j] <- sqrt(sum(V[, j]^2))
    Q[, j] <- V[, j] / R[j, j]

    if (j < n) {
      for (k in (j + 1):n) {
        R[j, k] <- sum(Q[, j] * V[, k])
        # Subtracting the projection makes later columns orthogonal to the current direction.
        V[, k] <- V[, k] - R[j, k] * Q[, j]
      }
    }
  }

  list(Q = Q, R = R)
}

# QR algorithm for a SYMMETRIC matrix: A_{k+1} = R_k Q_k, eigenvectors = Q_1 Q_2 ... Q_k
eigen_sym <- function(A, tol = 1e-12, max_iter = 10000) {
  Ak <- as.matrix(A)
  n <- nrow(Ak)
  V <- diag(n)

  for (it in 1:max_iter) {
    d <- qr_gs(Ak)
    # Reversing the factors preserves eigenvalues through a similarity transformation.
    Ak <- d$R %*% d$Q
    # Accumulate the transformations to recover the eigenvectors.
    V <- V %*% d$Q
    off <- sqrt(sum(Ak^2) - sum(diag(Ak)^2)) # size of off-diagonal part

    # Stop when the off-diagonal entries are sufficiently small.
    if (off < tol) {
      break
    }
  }

  ord <- order(diag(Ak), decreasing = TRUE)
  list(values = diag(Ak)[ord], vectors = V[, ord, drop = FALSE], iterations = it)
}

A <- matrix(c(2, 1, 1, 2), nrow = 2)
eig <- eigen_sym(A)

print("Eigenvalues:")
print(eig$values)
print("Eigenvectors:")
print(eig$vectors)
print("Check A v = lambda v for the first pair:")
print(cbind(Av = as.vector(A %*% eig$vectors[, 1]), lambda_v = eig$values[1] * eig$vectors[, 1]))

# Diagonalization A = V D V^{-1}  (symmetric => V^{-1} = V^T)
V <- eig$vectors
D <- diag(eig$values)
A_reconstructed <- mat_mult(mat_mult(V, D), mat_inverse(V))

print("Reconstructed A:")
print(round(A_reconstructed, 10))
