# ---- 1.13 Kronecker and Hadamard Products ----
A <- matrix(1:4, nrow = 2)
B <- matrix(c(0, 5, 6, 0), nrow = 2)

kron <- function(A, B) { # block (i,j) = A[i,j] * B
  p <- nrow(B)
  q <- ncol(B)
  # Each element of A generates a block with the dimensions of B.
  K <- matrix(0, nrow(A) * p, ncol(A) * q)

  for (i in 1:nrow(A)) {
    for (j in 1:ncol(A)) {
      # The index ranges place each block without overlap.
      K[((i - 1) * p + 1):(i * p), ((j - 1) * q + 1):(j * q)] <- A[i, j] * B
    }
  }

  K
}

kron_prod <- kron(A, B)
# Hadamard multiplication preserves dimensions, unlike the Kronecker product.
hadamard_prod <- mat_hadamard(A, B)

print("Kronecker Product:")
print(kron_prod)
print("Hadamard Product:")
print(hadamard_prod)
