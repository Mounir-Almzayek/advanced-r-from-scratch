# ---- 2.3 Diagnostics: Multicollinearity (VIF) and Residual Analysis ----
# VIF_j = 1 / (1 - R^2_j), where R^2_j comes from regressing X_j on the other predictors
vif_scratch <- function(X) { # X without the intercept column
  sapply(1:ncol(X), function(j) {
    # Temporarily treat each predictor as the response to detect dependence on other predictors.
    Xo <- cbind(1, X[, -j, drop = FALSE])
    xj <- X[, j]
    r <- ols_fit(Xo, xj)
    # The more predictable a variable is from the others, the greater its variance inflation.
    r2 <- 1 - r$rss / sum((xj - mean(xj))^2)
    1 / (1 - r2)
  })
}

vif_vals <- vif_scratch(X)
names(vif_vals) <- c("X1", "X2", "X3")

print("VIF Values (> 5-10 means a multicollinearity problem):")
print(vif_vals)

# Leverage, standardized residuals and Cook's distance
# The projection matrix diagonal measures each observation's leverage.
H_diag <- diag(mat_mult(mat_mult(X_design, fit$XtX_inv), mat_transpose(X_design)))
std_res <- fit$resid / sqrt(fit$sigma2 * (1 - H_diag))
# Cook's distance combines residual size with leverage to identify influential observations.
cooks_d <- std_res^2 / fit$k * H_diag / (1 - H_diag)

print(paste(
  "Max leverage:", round(max(H_diag), 4),
  "(rule of thumb 2k/n =", 2 * fit$k / fit$n, ")"
))
print(paste("Largest Cook's distance:", round(max(cooks_d), 4), "at obs", which.max(cooks_d)))

# The four classic diagnostic plots, drawn with base graphics only
theo_q <- sapply((1:fit$n - 0.5) / fit$n, qnorm_s) # normal quantiles for the QQ-plot
par(mfrow = c(2, 2))

plot(fit$fitted, fit$resid, main = "Residuals vs Fitted", xlab = "Fitted", ylab = "Residuals")
abline(h = 0, lty = 2)
plot(theo_q, sort(std_res),
  main = "Normal Q-Q", xlab = "Theoretical quantiles",
  ylab = "Standardized residuals"
)
abline(0, 1, lty = 2)
plot(fit$fitted, sqrt(abs(std_res)),
  main = "Scale-Location", xlab = "Fitted",
  ylab = "sqrt(|Std. residuals|)"
)
plot(H_diag, std_res,
  main = "Residuals vs Leverage", xlab = "Leverage",
  ylab = "Standardized residuals"
)
abline(h = 0, lty = 2)

par(mfrow = c(1, 1))
