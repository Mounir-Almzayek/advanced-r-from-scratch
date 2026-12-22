# ---- 4.1 Conjugate Priors: Beta-Binomial ----
# Prior Beta(2, 2); data 7 successes in 10 trials -> Posterior Beta(2 + 7, 2 + 3)
alpha_prior <- 2
beta_prior <- 2
successes <- 7
n_trials <- 10
# Conjugacy updates the two beta parameters directly with successes and failures.
alpha_post <- alpha_prior + successes
beta_post <- beta_prior + (n_trials - successes)

theta_grid <- seq(0, 1, length.out = 200)
prior_density <- dbeta_s(theta_grid, alpha_prior, beta_prior)
posterior_density <- dbeta_s(theta_grid, alpha_post, beta_post)
likelihood_scaled <- theta_grid^successes * (1 - theta_grid)^(n_trials - successes)
# Normalize the likelihood to make visual comparison with the densities easier.
likelihood_scaled <- likelihood_scaled / (sum(likelihood_scaled) * (theta_grid[2] - theta_grid[1]))

post_mean <- alpha_post / (alpha_post + beta_post)
post_mode <- (alpha_post - 1) / (alpha_post + beta_post - 2)
# These quantiles enclose 95 percent of the posterior probability mass.
ci95 <- c(qbeta_s(0.025, alpha_post, beta_post), qbeta_s(0.975, alpha_post, beta_post))

print(paste("Posterior: Beta(", alpha_post, ",", beta_post, ")"))
print(paste(
  "Posterior mean:", round(post_mean, 4), "| MAP:", round(post_mode, 4),
  "| MLE:", successes / n_trials
))
print(paste("95% credible interval:", round(ci95[1], 4), "-", round(ci95[2], 4)))

plot(theta_grid, posterior_density,
  type = "l", col = "blue", lwd = 2,
  ylim = c(0, max(posterior_density, likelihood_scaled)),
  main = "Beta-Binomial: Prior, Likelihood, Posterior",
  ylab = "Density", xlab = expression(theta)
)
lines(theta_grid, prior_density, col = "red", lty = 2, lwd = 2)
lines(theta_grid, likelihood_scaled, col = "darkgreen", lty = 3, lwd = 2)

legend("topleft",
  legend = c("Posterior", "Prior", "Likelihood (scaled)"),
  col = c("blue", "red", "darkgreen"), lty = c(1, 2, 3), lwd = 2
)
