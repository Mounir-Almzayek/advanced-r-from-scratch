# ---- 2.4 Variable and Model Selection (AIC / BIC, forward stepwise) ----
# Same AIC that step() uses: n*log(RSS/n) + 2k   (BIC: penalty log(n)*k)
info_crit <- function(Xd, y, penalty) {
  r <- ols_fit(Xd, y)
  r$n * log(r$rss / r$n) + penalty * r$k
}

forward_select <- function(X, y, names_x, penalty = 2) {
  n <- length(y)
  selected <- c()
  remaining <- seq_len(ncol(X))
  # Start with an intercept-only model as the baseline for comparison.
  current <- info_crit(matrix(1, n, 1), y, penalty)
  cat("Start: y ~ 1   criterion =", round(current, 3), "\n")

  repeat {
    if (length(remaining) == 0) {
      break
    }

    # Try adding each remaining predictor individually before updating the model.
    scores <- sapply(remaining, function(j) {
      info_crit(cbind(1, X[, c(selected, j), drop = FALSE]), y, penalty)
    })
    best <- which.min(scores)

    # Stop when no candidate improves the selection criterion.
    if (scores[best] >= current) {
      break
    } # no improvement -> stop

    selected <- c(selected, remaining[best])
    current <- scores[best]
    remaining <- remaining[-best]
    cat("Add", names_x[selected[length(selected)]], "-> criterion =", round(current, 3), "\n")
  }

  names_x[selected]
}

cat("--- Forward selection by AIC ---\n")

sel_aic <- forward_select(X, y, c("X1", "X2", "X3"), penalty = 2)

cat("--- Forward selection by BIC ---\n")

# BIC uses a sample-size-dependent penalty, which is larger than AIC's here.
sel_bic <- forward_select(X, y, c("X1", "X2", "X3"), penalty = log(n))

print(paste("Selected (AIC):", paste(sel_aic, collapse = ", ")))
print(paste("Selected (BIC):", paste(sel_bic, collapse = ", ")))
