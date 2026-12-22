# ---- 1.2 Matrix Operations (no packages) ----
A <- matrix(c(1, 2, 3, 4), nrow = 2)
B <- matrix(c(5, 6, 7, 8), nrow = 2)

mat_add <- function(A, B) {
  stopifnot(all(dim(A) == dim(B)))
  # Addition preserves the dimensions of both input matrices.
  C <- matrix(0, nrow(A), ncol(A))

  for (i in 1:nrow(A)) {
    for (j in 1:ncol(A)) {
      C[i, j] <- A[i, j] + B[i, j]
    }
  }

  C
}

mat_hadamard <- function(A, B) { # element-wise product
  stopifnot(all(dim(A) == dim(B)))
  C <- matrix(0, nrow(A), ncol(A))

  for (i in 1:nrow(A)) {
    for (j in 1:ncol(A)) {
      # Hadamard multiplication pairs matching elements, not rows with columns.
      C[i, j] <- A[i, j] * B[i, j]
    }
  }

  C
}

mat_mult <- function(A, B) { # C[i,j] = sum_k A[i,k] * B[k,j]
  # Treat the vector as a column to satisfy multiplication rules.
  if (is.null(dim(B))) {
    B <- matrix(B, ncol = 1)
  }

  stopifnot(ncol(A) == nrow(B))
  # The result has the rows of A and the columns of B.
  C <- matrix(0, nrow(A), ncol(B))

  for (i in 1:nrow(A)) {
    for (j in 1:ncol(B)) {
      s <- 0

      # Each result entry is a dot product of a row of A and a column of B.
      for (k in 1:ncol(A)) {
        s <- s + A[i, k] * B[k, j]
      }

      C[i, j] <- s
    }
  }

  C
}

mat_transpose <- function(A) {
  At <- matrix(0, ncol(A), nrow(A))

  for (i in 1:nrow(A)) {
    for (j in 1:ncol(A)) {
      # Transpose swaps row and column indices.
      At[j, i] <- A[i, j]
    }
  }

  At
}

sum_mat <- mat_add(A, B)
prod_elem <- mat_hadamard(A, B)
mat_prod <- mat_mult(A, B)

print("Sum:")
print(sum_mat)
print("Element-wise product:")
print(prod_elem)
print("Matrix Product:")
print(mat_prod)
print("Transpose of A:")
print(mat_transpose(A))
print(paste("Matches built-in %*% ?", all.equal(mat_prod, A %*% B)))
