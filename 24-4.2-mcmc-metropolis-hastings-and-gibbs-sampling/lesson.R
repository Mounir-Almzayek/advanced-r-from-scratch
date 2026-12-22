# ---- 4.2 MCMC: Metropolis-Hastings and Gibbs Sampling ----
set.seed(42)
true_mu <- 5
data_obs <- rnorm(50, mean = true_mu, sd = 1)

# Target: log-likelihood N(mu, 1) + log-prior N(0, 10^2)
log_posterior <- function(mu, data) {
  sum(dnorm_log(data, mean = mu, sd = 1)) + dnorm_log(mu, mean = 0, sd = 10)
}

# (a) Random-walk Metropolis-Hastings
n_iter <- 5000
burn_in <- 1000
samples <- numeric(n_iter)
current_mu <- 0
accepted <- 0

for (i in 1:n_iter) {
  # The symmetric proposal moves around the current state without directional bias.
  proposal_mu <- current_mu + 0.2 * rnorm(1) # symmetric proposal
  # Logarithms preserve numerical precision when comparing small probabilities.
  log_alpha <- log_posterior(proposal_mu, data_obs) - log_posterior(current_mu, data_obs)

  if (log(runif(1)) < log_alpha) {
    current_mu <- proposal_mu
    accepted <- accepted + 1
  }

  # Record the state even after rejection; repeated states belong to the chain.
  samples[i] <- current_mu
}

# Discard the initial phase to reduce dependence on the starting value.
mh_draws <- samples[(burn_in + 1):n_iter]

print(paste(
  "MH posterior mean:", round(mean(mh_draws), 4),
  "| acceptance rate:", round(accepted / n_iter, 3)
))

# Exact answer for this conjugate case: precision adds up
post_var <- 1 / (length(data_obs) / 1^2 + 1 / 10^2)
post_mean <- post_var * (sum(data_obs) / 1^2 + 0 / 10^2)

print(paste(
  "Exact posterior mean:", round(post_mean, 4), "| exact sd:", round(sqrt(post_var), 4),
  "| MH sd:", round(sd(mh_draws), 4)
))

# (b) Gibbs sampler: unknown mean AND variance
#     Priors: mu ~ N(0, 10^2), sigma^2 ~ Inv-Gamma(a0, b0)
#     Full conditionals are standard distributions, so we sample them in turn.
a0 <- 2
b0 <- 1
m0 <- 0
v0 <- 100
nd <- length(data_obs)
g_iter <- 5000
mu_g <- numeric(g_iter)
s2_g <- numeric(g_iter)
s2 <- 1

for (i in 1:g_iter) {
  v_n <- 1 / (nd / s2 + 1 / v0)
  m_n <- v_n * (sum(data_obs) / s2 + m0 / v0)
  # Gibbs samples the mean conditional on variance, then variance conditional on the new mean.
  mu_cur <- m_n + sqrt(v_n) * rnorm(1) # mu | sigma^2, data ~ Normal
  s2 <- 1 / (rgamma_s(1, a0 + nd / 2) / (b0 + 0.5 * sum((data_obs - mu_cur)^2))) # Inv-Gamma
  mu_g[i] <- mu_cur
  s2_g[i] <- s2
}

keep <- (burn_in + 1):g_iter

print(paste(
  "Gibbs posterior mean of mu:", round(mean(mu_g[keep]), 4),
  "| of sigma:", round(mean(sqrt(s2_g[keep])), 4)
))

par(mfrow = c(1, 2))

plot(samples, type = "l", main = "MH trace plot", xlab = "Iteration", ylab = expression(mu))
abline(v = burn_in, col = "red", lty = 2)
hist(mh_draws, breaks = 40, freq = FALSE, main = "MH posterior of mu", xlab = expression(mu))

par(mfrow = c(1, 1))
