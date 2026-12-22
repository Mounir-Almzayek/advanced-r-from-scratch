# ---- 1.1 Scalars, Vectors, and Matrices (no packages) ----
scalar_val <- 5
vector_val <- c(1, 2, 3, 4)

# Build a matrix from a vector by hand, row by row (same as byrow = TRUE)
# Allocate the target matrix before filling it in the chosen order.
make_matrix <- function(values, nrow, ncol, byrow = FALSE) {
  M <- matrix(0, nrow, ncol)
  k <- 1

  # Loop order determines whether rows or columns are filled first.
  if (byrow) {
    for (i in 1:nrow) {
      for (j in 1:ncol) {
        # Index k tracks the next element in the source vector.
        M[i, j] <- values[k]
        k <- k + 1
      }
    }
  } else {
    for (j in 1:ncol) {
      for (i in 1:nrow) {
        M[i, j] <- values[k]
        k <- k + 1
      }
    }
  }

  M
}

matrix_val <- make_matrix(1:6, nrow = 2, ncol = 3, byrow = TRUE)

print("Scalar:")
print(scalar_val)
print("Vector:")
print(vector_val)
print("Matrix:")
print(matrix_val)
print(paste("Dimensions:", nrow(matrix_val), "x", ncol(matrix_val)))
