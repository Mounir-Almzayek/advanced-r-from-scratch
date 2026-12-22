# ---- 1.12 Matrix Norms and Matrix Calculus ----
A <- matrix(c(1, 2, 3, 4), nrow = 2)

norm_frobenius <- sqrt(sum(A^2)) # sqrt of sum of squares
# The largest singular value gives the maximum stretch of a unit vector.
norm_2 <- max(svd_scratch(A)$d) # largest singular value
norm_1 <- max(apply(abs(A), 2, sum)) # max column sum
norm_inf <- max(apply(abs(A), 1, sum)) # max row sum

print(paste("2-Norm:", norm_2))
print(paste("Frobenius Norm:", norm_frobenius))
print(paste("1-Norm:", norm_1, "| Infinity-Norm:", norm_inf))

# Matrix calculus: gradient of f(x) = x^T A x is (A + A^T) x
f <- function(x) {
  as.numeric(t(x) %*% A %*% x)
}

num_grad <- function(f, x, h = 1e-6) { # central differences
  g <- numeric(length(x))

  # Perturb one coordinate at a time to isolate its partial derivative.
  for (i in seq_along(x)) {
    e <- numeric(length(x))
    e[i] <- h
    # Central differences compare both directions to approximate the derivative.
    g[i] <- (f(x + e) - f(x - e)) / (2 * h)
  }

  g
}

x0 <- c(1, -2)

print("Numerical gradient:")
print(num_grad(f, x0))
print("Analytical gradient (A + A^T) x:")
print(as.vector(mat_mult(A + mat_transpose(A), x0)))
