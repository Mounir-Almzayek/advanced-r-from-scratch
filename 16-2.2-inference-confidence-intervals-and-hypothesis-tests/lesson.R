# ---- 2.2 Inference: Confidence Intervals and Hypothesis Tests ----
df_res <- fit$n - fit$k
# Use the 0.975 quantile because the remaining five percent is split between two tails.
t_crit <- qt_s(0.975, df_res)
ci <- cbind(
  `2.5 %` = fit$beta - t_crit * fit$se,
  `97.5 %` = fit$beta + t_crit * fit$se
)

print("95% Confidence Intervals:")
print(round(ci, 6))

# Overall F-test: H0: beta1 = beta2 = beta3 = 0
tss <- sum((y - mean(y))^2)
# The F test compares explained improvement with remaining error variance.
F_stat <- ((tss - fit$rss) / (fit$k - 1)) / (fit$rss / df_res)
F_p <- pf_upper_s(F_stat, fit$k - 1, df_res)

print(paste(
  "Overall F:", round(F_stat, 3), "on", fit$k - 1, "and", df_res,
  "df, p-value:", signif(F_p, 4)
))

# Sequential ANOVA table (what anova(lm) prints): add X1, then X2, then X3
anova_seq <- function(X_design, y, labels) {
  rss_prev <- sum((y - mean(y))^2)
  out <- NULL
  full <- ols_fit(X_design, y)
  df_r <- full$n - full$k
  ms_r <- full$rss / df_r

  for (j in 2:ncol(X_design)) {
    # Sequentially adding columns measures each variable's contribution in entry order.
    rss_j <- ols_fit(X_design[, 1:j, drop = FALSE], y)$rss
    ss <- rss_prev - rss_j
    # Measure the improvement relative to the full model's mean squared error.
    Fj <- ss / ms_r
    out <- rbind(out, c(
      Df = 1, `Sum Sq` = ss, `Mean Sq` = ss, `F value` = Fj,
      `Pr(>F)` = pf_upper_s(Fj, 1, df_r)
    ))
    rss_prev <- rss_j
  }

  out <- rbind(out, c(df_r, full$rss, ms_r, NA, NA))
  rownames(out) <- c(labels, "Residuals")
  out
}

print(anova_seq(X_design, y, c("X1", "X2", "X3")))
