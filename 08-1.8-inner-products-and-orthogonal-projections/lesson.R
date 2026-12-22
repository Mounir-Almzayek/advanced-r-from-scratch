# ---- 1.8 Inner Products and Orthogonal Projections ----
x <- c(1, 2, 3)
y <- c(4, 5, 6)
inner_prod <- dot(x, y)

print(paste("Inner product <x, y>:", inner_prod))
print(paste("Norm ||x||:", sqrt(dot(x, x))))
print(paste(
  "Angle between x and y (degrees):",
  round(acos(inner_prod / (sqrt(dot(x, x)) * sqrt(dot(y, y)))) * 180 / pi, 4)
))

# Projection matrix P = A (A^T A)^{-1} A^T
proj_onto_colspace <- function(A, b) {
  At <- mat_transpose(A)
  # The projection gives the closest vector in the column space when the columns are independent.
  P <- mat_mult(mat_mult(A, mat_inverse(mat_mult(At, A))), At)
  list(P = P, proj = mat_mult(P, b))
}

# Original example: A is 2x2 and invertible, so Col(A) = R^2 and proj(b) = b
A <- matrix(c(1, 0, 1, 1), nrow = 2)
b <- c(2, 3)

print("Projection of b onto Col(A) [2x2 case, equals b]:")
print(proj_onto_colspace(A, b)$proj)

# Meaningful example: project b in R^3 onto a plane (2 columns)
A3 <- matrix(c(
  1, 0, 1,
  0, 1, 1
), ncol = 2)
b3 <- c(1, 2, 4)
# Here the column space is a proper subspace of three-dimensional space.
res <- proj_onto_colspace(A3, b3)

print("Projection of b3 onto the plane Col(A3):")
print(res$proj)

# The difference between a vector and its projection is orthogonal to the column space.
resid <- b3 - res$proj

print("Residual is orthogonal to the columns (A^T r = 0):")
print(round(mat_mult(mat_transpose(A3), resid), 12))
print("P is idempotent (P^2 = P)?")
print(isTRUE(all.equal(mat_mult(res$P, res$P), res$P)))
