# ---- 1.7 Rank and Orthogonality ----
A <- matrix(c(1, 2, 3, 4, 5, 6), nrow = 2)

print(paste("Matrix Rank:", mat_rank(A)))

dot <- function(u, v) {
  s <- 0

  # The dot product measures directional alignment; zero means orthogonality for nonzero vectors.
  for (i in seq_along(u)) {
    s <- s + u[i] * v[i]
  }

  s
}

v1 <- c(1, 0, -1)
v2 <- c(0, 1, 0)

print(paste("Dot product (0 means orthogonal):", dot(v1, v2)))

# Orthogonal matrix check: Q^T Q = I
theta <- pi / 6
# The columns of the rotation matrix are orthogonal unit vectors.
Q <- matrix(c(cos(theta), sin(theta), -sin(theta), cos(theta)), nrow = 2) # rotation

print("Q^T Q (should be identity):")
print(round(mat_mult(mat_transpose(Q), Q), 12))
