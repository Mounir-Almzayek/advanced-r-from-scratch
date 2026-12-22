# ---- 2.5 WLS, GLS, GLM (logistic) and Linear Mixed-Effects Models ----

# (a) WLS: Var(e_i) = sigma^2 / w_i   ->   beta = (X'WX)^{-1} X'W y
set.seed(7)
x_w <- runif(n, 1, 10)
y_w <- 1 + 2 * x_w + rnorm(n, sd = 0.5 * x_w) # noise grows with x (heteroscedastic)
Xw <- cbind(1, x_w)
# Give high-variance observations less weight so they do not dominate the fit.
w <- 1 / x_w^2 # weights = 1 / variance
sw <- sqrt(w)
wls <- ols_fit(Xw * sw, y_w * sw) # WLS = OLS on rescaled rows

print("WLS estimates:")
print(wls$beta)
print("OLS estimates on the same data (less efficient):")
print(ols_fit(Xw, y_w)$beta)

# (b) GLS with AR(1) errors: Sigma[i,j] = rho^|i-j|
#     Whitening: if Sigma = R'R (Cholesky), then R'^{-1} y = R'^{-1} X beta + white noise
rho <- 0.7
Sigma_ar <- outer(1:n, 1:n, function(i, j) {
  rho^abs(i - j)
})
e_ar <- numeric(n)
e_ar[1] <- rnorm(1)

for (t in 2:n) {
  e_ar[t] <- rho * e_ar[t - 1] + sqrt(1 - rho^2) * rnorm(1)
}

y_g <- as.vector(X_design %*% beta_true) + e_ar
# Cholesky factorization removes error correlation before applying regression.
Rg <- cholesky(Sigma_ar)
L_inv <- mat_inverse(mat_transpose(Rg))
gls <- ols_fit(L_inv %*% X_design, as.vector(L_inv %*% y_g))

print("GLS estimates (AR(1), rho = 0.7):")
print(gls$beta)

# (c) GLM: logistic regression by Iteratively Reweighted Least Squares (Newton-Raphson)
logistic_irls <- function(X, yb, tol = 1e-10, max_iter = 50) {
  beta <- rep(0, ncol(X))

  for (it in 1:max_iter) {
    eta <- as.vector(X %*% beta)
    # The logistic function maps the linear predictor to a probability between zero and one.
    mu <- 1 / (1 + exp(-eta))
    W <- mu * (1 - mu)
    # The working response turns each IRLS iteration into weighted least squares.
    z <- eta + (yb - mu) / W # working response

    if (any(W < 1e-10)) {
      stop("Fitted probabilities hit 0/1: the data are (quasi-)separated")
    }

    beta_new <- ols_fit(X * sqrt(W), z * sqrt(W))$beta

    # Stable coefficient updates indicate numerical convergence.
    if (max(abs(beta_new - beta)) < tol) {
      beta <- beta_new
      break
    }

    beta <- beta_new
  }

  eta <- as.vector(X %*% beta)
  mu <- 1 / (1 + exp(-eta))
  W <- mu * (1 - mu)
  # The inverse Fisher information approximates the covariance of the estimates.
  se <- sqrt(diag(mat_inverse(t(X) %*% (X * W)))) # Fisher information^{-1}
  dev <- -2 * sum(yb * log(mu) + (1 - yb) * log(1 - mu))
  list(
    beta = beta, se = se, z = beta / se, p = 2 * pnorm_s(-abs(beta / se)),
    deviance = dev, AIC = dev + 2 * ncol(X), iterations = it
  )
}

# The original binary_y <- ifelse(y > mean(y), 1, 0) is perfectly separable (y is almost
# a deterministic function of X), so the MLE does not exist. We first show the check, then
# use a binary outcome generated with real randomness.
sep <- try(logistic_irls(X_design, ifelse(y > mean(y), 1, 0)), silent = TRUE)

print(paste(
  "Original binary_y:",
  ifelse(inherits(sep, "try-error"), "separation detected", "fitted")
))

set.seed(5)
eta_true <- 0.5 + 1 * X[, 1] - 1 * X[, 2] + 0.8 * X[, 3]
binary_y <- as.numeric(runif(n) < 1 / (1 + exp(-eta_true)))
glm_fit <- logistic_irls(X_design, binary_y)

print("Logistic regression (IRLS):")
print(round(cbind(
  Estimate = glm_fit$beta, Std.Error = glm_fit$se,
  z.value = glm_fit$z, p.value = glm_fit$p
), 5))
print(paste(
  "Residual deviance:", round(glm_fit$deviance, 4), "| AIC:", round(glm_fit$AIC, 4),
  "| iterations:", glm_fit$iterations
))

# (d) Linear mixed model with a random intercept, fitted by REML
#     y = X beta + Z u + e,  u ~ N(0, s_u^2 I),  e ~ N(0, s^2 I)
#     V = s^2 (I + g Z Z'),  g = s_u^2 / s^2.  Each group block is I + g J (J = all ones),
#     whose inverse is I - g/(1 + m g) J and determinant (1 + m g): no big matrix inverse needed.
lmm_reml <- function(X, y, group) {
  groups <- split(seq_along(y), group)
  n <- length(y)
  k <- ncol(X)

  profile <- function(g) { # returns -REML log-lik and estimates
    XtHX <- matrix(0, k, k)
    XtHy <- numeric(k)
    logdetH <- 0

    for (idx in groups) {
      m <- length(idx)
      Xi <- X[idx, , drop = FALSE]
      yi <- y[idx]
      # Exploit the group structure to invert blocks without building a huge matrix.
      c0 <- g / (1 + m * g)
      XtHX <- XtHX + t(Xi) %*% Xi - c0 * outer(colSums(Xi), colSums(Xi))
      XtHy <- XtHy + t(Xi) %*% yi - c0 * colSums(Xi) * sum(yi)
      logdetH <- logdetH + log(1 + m * g)
    }

    beta <- gauss_solve(XtHX, XtHy)
    r <- y - as.vector(X %*% beta)
    rHr <- 0

    for (idx in groups) {
      ri <- r[idx]
      m <- length(idx)
      rHr <- rHr + sum(ri^2) - g / (1 + m * g) * sum(ri)^2
    }

    s2 <- rHr / (n - k)
    logdetXHX <- 2 * sum(log(diag(cholesky(XtHX))))
    nll <- 0.5 * (logdetH + logdetXHX + (n - k) * log(s2))
    list(nll = nll, beta = as.vector(beta), s2 = s2, g = g)
  }

  # golden-section search over theta = sqrt(g) in [0, 20]
  f <- function(th) {
    profile(th^2)$nll
  }

  a <- 0
  b <- 20
  phi <- (sqrt(5) - 1) / 2
  c1 <- b - phi * (b - a)
  c2 <- a + phi * (b - a)

  # Golden-section search narrows the variance-ratio interval with fewer evaluations.
  for (i in 1:200) {
    if (f(c1) < f(c2)) {
      b <- c2
      c2 <- c1
      c1 <- b - phi * (b - a)
    } else {
      a <- c1
      c1 <- c2
      c2 <- a + phi * (b - a)
    }

    if (b - a < 1e-9) {
      break
    }
  }

  th <- (a + b) / 2

  if (f(0) <= f(th)) {
    th <- 0
  } # check the boundary g = 0

  best <- profile(th^2)
  list(beta = best$beta, sd_group = sqrt(best$g * best$s2), sd_resid = sqrt(best$s2))
}

group <- rep(1:10, each = 10)
X_mm <- cbind(1, data_df$X1, data_df$X2) # y ~ X1 + X2 + (1 | group)
lmm1 <- lmm_reml(X_mm, y, group)

print("Mixed model on the original data (no real group effect -> sd_group = 0, a 'singular fit'):")
print(lmm1)

set.seed(99)
u_true <- rnorm(10, sd = 2) # real group effects, sd = 2

# (only 10 groups: these 10 draws have sample sd of about 1.21, so expect an estimate near that)
y_mixed <- y + u_true[group]

# Here we also include X3, so the residual sd is not inflated by an omitted predictor
lmm2 <- lmm_reml(X_design, y_mixed, group) # y ~ X1 + X2 + X3 + (1 | group)

print("Mixed model on data WITH group effects (true sd_group = 2, true sd_resid = 1):")
print(lmm2)
