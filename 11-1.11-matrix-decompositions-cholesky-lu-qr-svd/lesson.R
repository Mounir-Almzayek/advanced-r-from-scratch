# ---- 1.11 Matrix Decompositions: Cholesky, LU, QR, SVD ----
A <- matrix(c(4, 12, -16, 12, 37, -43, -16, -43, 98), nrow = 3)

# 1. Cholesky: A = R^T R, R upper-triangular (same convention as base chol())
cholesky <- function(A) {
  n <- nrow(A)
  R <- matrix(0, n, n)

  for (j in 1:n) {
    # Subtract earlier column contributions to obtain the new diagonal entry.
    s <- A[j, j] - sum(R[seq_len(j - 1), j]^2)

    # A nonpositive value violates the positive-definiteness requirement.
    if (s <= 0) {
      stop("Matrix is not positive definite")
    }

    R[j, j] <- sqrt(s)

    if (j < n) {
      for (k in (j + 1):n) {
        R[j, k] <- (A[j, k] - sum(R[seq_len(j - 1), j] * R[seq_len(j - 1), k])) / R[j, j]
      }
    }
  }

  R
}

chol_A <- cholesky(A)

print("Cholesky R:")
print(chol_A)
print("Check R^T R = A:")
print(mat_mult(mat_transpose(chol_A), chol_A))

# 2. LU with partial pivoting: P A = L U
lu_decomp <- function(A) {
  n <- nrow(A)
  U <- A
  L <- diag(n)
  P <- diag(n)

  for (k in 1:(n - 1)) {
    # Record pivot row swaps in the permutation matrix P.
    p <- which.max(abs(U[k:n, k])) + k - 1

    if (p != k) {
      U[c(k, p), ] <- U[c(p, k), ]
      P[c(k, p), ] <- P[c(p, k), ]

      if (k > 1) {
        L[c(k, p), 1:(k - 1)] <- L[c(p, k), 1:(k - 1)]
      }
    }

    for (i in (k + 1):n) {
      # The multipliers stored in L describe how elimination transforms A into U.
      L[i, k] <- U[i, k] / U[k, k]
      U[i, ] <- U[i, ] - L[i, k] * U[k, ]
    }
  }

  list(L = L, U = U, P = P)
}

lu_A <- lu_decomp(A)

print("LU - L:")
print(lu_A$L)
print("LU - U:")
print(lu_A$U)
print("Check P A = L U:")
print(isTRUE(all.equal(mat_mult(lu_A$P, A), mat_mult(lu_A$L, lu_A$U))))

# 3. QR (Gram-Schmidt, defined in 1.9)
qr_A <- qr_gs(A)

print("QR Q matrix:")
print(qr_A$Q)
print("QR R matrix:")
print(qr_A$R)
print("Check Q^T Q = I:")
print(round(mat_mult(mat_transpose(qr_A$Q), qr_A$Q), 10))

# 4. SVD via the eigen-decomposition of A^T A: A = U diag(d) V^T
svd_scratch <- function(A) {
  e <- eigen_sym(mat_mult(mat_transpose(A), A))
  # Singular values are the square roots of the eigenvalues of A-transpose times A.
  d <- sqrt(pmax(e$values, 0))
  V <- e$vectors
  U <- mat_mult(A, V) %*% diag(1 / d, length(d)) # u_i = A v_i / d_i
  list(d = d, u = U, v = V)
}

svd_A <- svd_scratch(A)

print("SVD Singular Values:")
print(svd_A$d)
print("Check U D V^T = A:")
print(round(mat_mult(mat_mult(svd_A$u, diag(svd_A$d)), mat_transpose(svd_A$v)), 8))
