# ---- 2.1 Multiple Linear Regression: Matrix form (OLS = MLE) ----
set.seed(42)
n <- 100
p <- 3
X <- matrix(rnorm(n * p), nrow = n)
# The column of ones lets the model estimate the intercept.
X_design <- cbind(1, X) # add intercept column
beta_true <- c(2, 1.5, -2, 3)
y <- as.vector(X_design %*% beta_true + rnorm(n))

# Solve the normal equations (X'X) beta = X'y  (no explicit inverse needed)
ols_fit <- function(X, y) {
  XtX <- mat_mult(mat_transpose(X), X)
  Xty <- mat_mult(mat_transpose(X), y)
  # Solve the normal equations directly instead of explicitly computing the inverse.
  beta <- gauss_solve(XtX, Xty)
  fitted <- as.vector(mat_mult(X, beta))
  resid <- y - fitted
  n <- nrow(X)
  k <- ncol(X)
  rss <- sum(resid^2)
  # Subtract the number of fitted coefficients to correct the error variance estimate.
  sigma2_unbiased <- rss / (n - k) # used for inference
  sigma2_mle <- rss / n # maximum-likelihood estimate
  XtX_inv <- mat_inverse(XtX)
  # Standard errors combine variance uncertainty and the design matrix structure.
  se <- sqrt(diag(XtX_inv) * sigma2_unbiased)
  list(
    beta = beta, fitted = fitted, resid = resid, rss = rss, n = n, k = k,
    sigma2 = sigma2_unbiased, sigma2_mle = sigma2_mle, se = se, XtX_inv = XtX_inv
  )
}

fit <- ols_fit(X_design, y)
names(fit$beta) <- c("(Intercept)", "X1", "X2", "X3")

print("OLS Estimates:")
print(fit$beta)
print(paste(
  "sigma^2 (unbiased, RSS/(n-k)):", round(fit$sigma2, 4),
  "| sigma^2 (MLE, RSS/n):", round(fit$sigma2_mle, 4)
))

# MLE check: the Gaussian log-likelihood is maximised at the OLS beta
loglik <- function(beta, sigma2) {
  sum(dnorm_log(y, as.vector(X_design %*% beta), sqrt(sigma2)))
}

print(paste("logLik at OLS beta:", round(loglik(fit$beta, fit$sigma2_mle), 4)))
print(paste("logLik at beta + 0.05:", round(loglik(fit$beta + 0.05, fit$sigma2_mle), 4), "(lower)"))

# Our own summary table (replaces summary(lm(...)))
t_val <- fit$beta / fit$se
# The two-sided probability accounts for extreme values in both directions.
p_val <- 2 * pt_s(-abs(t_val), fit$n - fit$k) # two-sided p-value
tss <- sum((y - mean(y))^2)
r2 <- 1 - fit$rss / tss
adj_r2 <- 1 - (1 - r2) * (fit$n - 1) / (fit$n - fit$k)
coef_table <- cbind(Estimate = fit$beta, Std.Error = fit$se, t.value = t_val, p.value = p_val)

print(signif(coef_table, 6))
print(paste("Residual SE:", round(sqrt(fit$sigma2), 4), "on", fit$n - fit$k, "df"))
print(paste("R-squared:", round(r2, 4), "| Adjusted R-squared:", round(adj_r2, 4)))

data_df <- data.frame(y = y, X1 = X[, 1], X2 = X[, 2], X3 = X[, 3]) # kept for later sections
