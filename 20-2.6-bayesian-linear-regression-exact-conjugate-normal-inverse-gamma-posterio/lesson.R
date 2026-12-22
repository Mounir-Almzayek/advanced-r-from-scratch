# ---- 2.6 Bayesian Linear Regression (exact conjugate Normal-Inverse-Gamma posterior) ----
# Prior:  beta | s^2 ~ N(m0, s^2 V0),   s^2 ~ Inv-Gamma(a0, b0)
# Posterior (closed form):
#   Vn = (V0^{-1} + X'X)^{-1},  mn = Vn (V0^{-1} m0 + X'y)
#   an = a0 + n/2,              bn = b0 + (y'y + m0'V0^{-1}m0 - mn'Vn^{-1}mn) / 2
bayes_nig <- function(X, y, m0, V0, a0, b0) {
  V0_inv <- mat_inverse(V0)
  # Add information from the data to prior precision to obtain posterior precision.
  Vn_inv <- V0_inv + mat_mult(mat_transpose(X), X)
  Vn <- mat_inverse(Vn_inv)
  # The posterior mean balances prior knowledge with observed data.
  mn <- as.vector(Vn %*% (V0_inv %*% m0 + t(X) %*% y))
  an <- a0 + length(y) / 2
  # This update carries prior uncertainty and observed data into the error variance.
  bn <- b0 + 0.5 * (sum(y^2) + sum(m0 * (V0_inv %*% m0)) - sum(mn * (Vn_inv %*% mn)))

  # marginal posterior of beta_j is a Student-t with 2*an df, scale sqrt(bn/an * Vn[j,j])
  # Marginal coefficients follow a Student-t distribution after integrating out the unknown variance.
  sc <- sqrt(bn / an * diag(Vn))
  tq <- qt_s(0.975, 2 * an)
  list(
    post_mean = mn, lower95 = mn - tq * sc, upper95 = mn + tq * sc,
    sigma2_post_mean = bn / (an - 1)
  )
}

k <- ncol(X_design)
post <- bayes_nig(X_design, y, m0 = rep(0, k), V0 = diag(100, k), a0 = 0.01, b0 = 0.01)
res_tab <- cbind(Mean = post$post_mean, `2.5%` = post$lower95, `97.5%` = post$upper95)
rownames(res_tab) <- c("(Intercept)", "X1", "X2", "X3")

print("Posterior summary (weak prior -> very close to OLS):")
print(round(res_tab, 4))
print(paste("Posterior mean of sigma^2:", round(post$sigma2_post_mean, 4)))
