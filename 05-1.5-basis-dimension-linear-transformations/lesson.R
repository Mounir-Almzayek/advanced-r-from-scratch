# ---- 1.5 Basis, Dimension, Linear Transformations ----
A <- matrix(c(2, 1, 1, 3), nrow = 2) # column-major: [2 1; 1 3]
x <- c(1, 1)

# Apply the linear transformation by multiplying the vector by its matrix.
Tx <- mat_mult(A, x) # T(x) = A x

print("Transformed vector T(x):")
print(Tx)

# Linearity check: T(a u + b v) = a T(u) + b T(v)
u <- c(1, 0)
v <- c(0, 1)
a <- 2
bb <- -3
# Compare both sides of linearity with a numerical tolerance rather than exact equality.

print(paste("Linear?", isTRUE(all.equal(
  mat_mult(A, a * u + bb * v),
  a * mat_mult(A, u) + bb * mat_mult(A, v)
))))

# Coordinates of x in a new basis {b1, b2}: solve [b1 b2] c = x
# The columns are the vectors of the new basis.
Bmat <- cbind(c(1, 1), c(1, -1))
# Solve for the coordinates relative to the new basis, not the standard basis.
coords <- gauss_solve(Bmat, x)

print("Coordinates of x in basis {(1,1), (1,-1)}:")
print(coords)
print(paste("Dimension of R^2 = number of basis vectors =", mat_rank(Bmat)))
