# ---- 3.1 Random Vectors, Covariance Matrices, Mahalanobis Distance ----
mu <- c(1, 2, 3)
Sigma <- matrix(c(
  1, 0.5, 0.2,
  0.5, 1, 0.3,
  0.2, 0.3, 1
), nrow = 3)

# Multivariate normal sampling: x = mu + L z, where Sigma = L L' and z ~ N(0, I)
rmvnorm_s <- function(n, mu, Sigma) {
  # The Cholesky factor transforms independent noise into vectors with the desired covariance.
  L <- mat_transpose(cholesky(Sigma)) # lower-triangular factor
  Z <- matrix(rnorm(n * length(mu)), nrow = n) # base RNG for standard normals
  sweep(Z %*% t(L), 2, mu, "+")
}

set.seed(123)
mv_samples <- rmvnorm_s(500, mu, Sigma)

col_means_s <- function(X) {
  apply(X, 2, function(c) {
    sum(c) / length(c)
  })
}

cov_s <- function(X) { # unbiased: divide by n - 1
  # Center each column before computing covariance to isolate variation about its mean.
  Xc <- sweep(X, 2, col_means_s(X), "-")
  mat_mult(mat_transpose(Xc), Xc) / (nrow(X) - 1)
}

sample_mu <- col_means_s(mv_samples)
sample_sigma <- cov_s(mv_samples)

print("Sample Mean:")
print(sample_mu)
print("Sample Covariance Matrix:")
print(sample_sigma)
print("Sample Correlation Matrix:")
print(sample_sigma / sqrt(outer(diag(sample_sigma), diag(sample_sigma))))

# Mahalanobis distance (squared): d^2 = (x - mu)' S^{-1} (x - mu)
mahalanobis_s <- function(X, center, S) {
  # Inverse covariance accounts for differences in scale and correlation between dimensions.
  S_inv <- mat_inverse(S)
  Xc <- sweep(X, 2, center, "-")
  rowSums((Xc %*% S_inv) * Xc)
}

m_dist <- mahalanobis_s(mv_samples, sample_mu, sample_sigma)

print("First Mahalanobis distances:")
print(head(m_dist))

# Under normality d^2 ~ chi-square(3): its mean should be close to 3
print(paste("Mean of d^2:", round(mean(m_dist), 4), "(theory: about 3)"))
