# ---- 3.2 Multivariate Distributions: Wishart, Multinomial, Dirichlet ----

# Gamma(shape, 1) sampler: Marsaglia-Tsang method (only rnorm and runif)
rgamma_s <- function(n, shape) {
  sapply(1:n, function(i) {
    # Increasing the shape above one lets us use the gamma sampling algorithm.
    if (shape < 1) {
      return(rgamma_s(1, shape + 1) * runif(1)^(1 / shape))
    } # boost trick

    d <- shape - 1 / 3
    c <- 1 / sqrt(9 * d)

    repeat {
      x <- rnorm(1)
      v <- (1 + c * x)^3

      if (v <= 0) {
        next
      }
      # Acceptance and rejection correct the proposal distribution to match the desired gamma law.
      if (log(runif(1)) < 0.5 * x^2 + d - d * v + d * log(v)) {
        return(d * v)
      }
    }
  })
}

# 1. Wishart W_p(v, S) via the Bartlett decomposition:
#    W = L A A' L',  S = L L',  A lower-triangular with A[i,i]^2 ~ chi^2(v - i + 1), A[i,j] ~ N(0,1)
rwishart_s <- function(v, S) {
  p <- nrow(S)
  L <- mat_transpose(cholesky(S))
  A <- matrix(0, p, p)

  for (i in 1:p) {
    # Bartlett decomposition builds a Wishart matrix from independent random variables.
    A[i, i] <- sqrt(2 * rgamma_s(1, (v - i + 1) / 2)) # chi^2(k) = 2 * Gamma(k/2)

    if (i > 1) {
      A[i, 1:(i - 1)] <- rnorm(i - 1)
    }
  }

  LA <- mat_mult(L, A)
  mat_mult(LA, mat_transpose(LA))
}

set.seed(2024)
wishart_sample <- rwishart_s(v = 5, S = diag(3))

print("Wishart Sample Matrix:")
print(wishart_sample)

W_avg <- Reduce(`+`, lapply(1:2000, function(i) {
  rwishart_s(5, diag(3))
})) / 2000

print("Average of 2000 Wishart draws (theory: v * S = 5 * I):")
print(round(W_avg, 2))

# 2. Multinomial: each trial picks a category by comparing runif with the cumulative probabilities
rmultinom_s <- function(n, size, prob) {
  cp <- cumsum(prob)
  out <- matrix(0, length(prob), n)

  for (s in 1:n) {
    for (t in 1:size) {
      # Cumulative probability thresholds map a uniform draw to a categorical outcome.
      k <- which(runif(1) <= cp)[1]
      out[k, s] <- out[k, s] + 1
    }
  }

  out # columns = samples (same as rmultinom)
}

multinom_sample <- rmultinom_s(n = 5, size = 100, prob = c(0.2, 0.5, 0.3))

print("Multinomial Samples (each column sums to 100):")
print(multinom_sample)

# 3. Dirichlet: normalise independent Gamma(alpha_k) draws
rdirichlet_s <- function(n, alpha) {
  t(sapply(1:n, function(i) {
    # Generate independent gamma draws and normalize them to sum to one.
    g <- sapply(alpha, function(a) {
      rgamma_s(1, a)
    })
    g / sum(g)
  }))
}

alpha <- c(2, 5, 3)
dir_samples <- rdirichlet_s(3000, alpha)

print("Dirichlet sample means (theory: alpha / sum(alpha) = 0.2, 0.5, 0.3):")
print(round(col_means_s(dir_samples), 3))
