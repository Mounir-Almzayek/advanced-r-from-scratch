# ---- 4.3 Advanced Bayesian Regression: Gibbs, Posterior Predictive Checks, WAIC ----
# Priors (as in the original): beta_j ~ N(0, 2^2), intercept ~ N(0, 10^2)
# plus sigma^2 ~ Inv-Gamma(1, 1)
bayes_reg_gibbs <- function(X, y, prior_sd, a0 = 1, b0 = 1, n_iter = 4000, burn = 1000) {
  k <- ncol(X)
  n <- length(y)
  # Prior precision controls how strongly coefficients shrink toward zero.
  P0 <- diag(1 / prior_sd^2, k) # prior precision
  XtX <- mat_mult(mat_transpose(X), X)
  Xty <- as.vector(t(X) %*% y)
  beta_draws <- matrix(0, n_iter, k)
  s2_draws <- numeric(n_iter)
  s2 <- 1

  for (it in 1:n_iter) {
    # beta | s2, y ~ N(m, V),  V = (X'X/s2 + P0)^{-1},  m = V X'y / s2
    # Posterior coefficient covariance combines data and prior information.
    V <- mat_inverse(XtX / s2 + P0)
    m <- as.vector(V %*% Xty) / s2
    # The Cholesky factor generates joint draws that preserve coefficient correlation.
    beta <- m + as.vector(mat_transpose(cholesky((V + t(V)) / 2)) %*% rnorm(k))

    # s2 | beta, y ~ Inv-Gamma(a0 + n/2, b0 + RSS/2)
    rss <- sum((y - as.vector(X %*% beta))^2)
    # Update error variance from its conditional distribution given the current coefficients.
    s2 <- 1 / (rgamma_s(1, a0 + n / 2) / (b0 + rss / 2))
    beta_draws[it, ] <- beta
    s2_draws[it] <- s2
  }

  # Discard the start of the chain before summarizing posterior draws.
  keep <- (burn + 1):n_iter
  list(beta = beta_draws[keep, , drop = FALSE], s2 = s2_draws[keep])
}

set.seed(10)
prior_sd <- c(10, 2, 2, 2)
bayes_reg <- bayes_reg_gibbs(X_design, y, prior_sd)
summ <- t(apply(bayes_reg$beta, 2, function(d) {
  c(mean = mean(d), sd = sd(d), `2.5%` = quantile_s(d, 0.025), `97.5%` = quantile_s(d, 0.975))
}))
rownames(summ) <- c("(Intercept)", "X1", "X2", "X3")

print("Posterior summary (Gibbs):")
print(round(summ, 4))
print(paste("Posterior mean of sigma:", round(mean(sqrt(bayes_reg$s2)), 4)))

# Posterior predictive check: simulate replicated data sets y_rep from the posterior
n_rep <- 500
idx <- sample(nrow(bayes_reg$beta), n_rep)
# Simulate new data from different posterior draws to assess predictive performance.
y_rep <- sapply(idx, function(s) {
  as.vector(X_design %*% bayes_reg$beta[s, ]) +
    sqrt(bayes_reg$s2[s]) * rnorm(length(y))
})

ppp <- function(stat) {
  mean(apply(y_rep, 2, stat) >= stat(y))
} # posterior predictive p-value

print(paste(
  "PPC p-values  mean:", round(ppp(mean), 3), " sd:", round(ppp(sd), 3),
  " max:", round(ppp(max), 3), " (values near 0 or 1 signal misfit)"
))

par(mfrow = c(2, 3))

hist(y, breaks = 20, main = "Observed y", col = "grey40", xlab = "y")

for (r in 1:5) {
  hist(y_rep[, r],
    breaks = 20, main = paste("Replicate", r),
    col = "lightblue", xlab = "y_rep"
  )
}

par(mfrow = c(1, 1))

# Model selection with WAIC (lower is better)
waic_s <- function(fit, X, y) {
  ll <- sapply(seq_len(nrow(fit$beta)), function(s) {
    dnorm_log(y, as.vector(X %*% fit$beta[s, ]), sqrt(fit$s2[s]))
  }) # n x S matrix
  # Subtract the largest log value before summing to avoid numerical underflow or overflow.
  lppd <- sum(apply(ll, 1, function(r) {
    m <- max(r)
    m + log(mean(exp(r - m)))
  }))
  # This term penalizes model flexibility using likelihood variation across posterior draws.
  p_waic <- sum(apply(ll, 1, var))
  c(WAIC = -2 * (lppd - p_waic), p_waic = p_waic)
}

set.seed(11)
fit_small <- bayes_reg_gibbs(X_design[, 1:3], y, prior_sd[1:3]) # drop X3

print("WAIC: full model (X1+X2+X3) vs reduced model (X1+X2):")
print(round(rbind(
  full = waic_s(bayes_reg, X_design, y),
  reduced = waic_s(fit_small, X_design[, 1:3], y)
), 3))
