# ---- 2.0 Statistical helper functions (used by sections 2, 3 and 4) ----
# log-Gamma via the Lanczos approximation (g = 7, 9 coefficients)
lgamma_s <- function(z) {
  g <- 7
  # Lanczos uses fixed coefficients to avoid evaluating the gamma integral directly.
  coef <- c(
    0.99999999999980993, 676.5203681218851, -1259.1392167224028,
    771.32342877765313, -176.61502916214059, 12.507343278686905,
    -0.13857109526572012, 9.9843695780195716e-6, 1.5056327351493116e-7
  )
  sapply(z, function(x) {
    if (x < 0.5) {
      return(log(pi / abs(sin(pi * x))) - lgamma_s(1 - x))
    } # reflection

    x <- x - 1
    a <- coef[1]
    t <- x + g + 0.5

    for (i in 1:8) {
      a <- a + coef[i + 1] / (x + i)
    }

    0.5 * log(2 * pi) + (x + 0.5) * log(t) - t + log(a)
  })
}

lbeta_s <- function(a, b) {
  lgamma_s(a) + lgamma_s(b) - lgamma_s(a + b)
}

# Regularized incomplete beta I_x(a, b) via Lentz continued fraction
inc_beta <- function(x, a, b) {
  sapply(x, function(xx) {
    if (xx <= 0) {
      return(0)
    }
    if (xx >= 1) {
      return(1)
    }
    # Use symmetry to shift the calculation to the numerically easier side.
    if (xx > (a + 1) / (a + b + 2)) {
      return(1 - inc_beta(1 - xx, b, a))
    } # symmetry

    front <- exp(a * log(xx) + b * log(1 - xx) - lbeta_s(a, b)) / a
    # This small floor prevents division by zero in the continued fraction.
    tiny <- 1e-300
    f <- 1
    C <- 1
    D <- 0

    for (i in 0:300) {
      m <- i %/% 2

      if (i == 0) {
        num <- 1
      } else if (i %% 2 == 0) {
        num <- (m * (b - m) * xx) / ((a + 2 * m - 1) * (a + 2 * m))
      } else {
        num <- -((a + m) * (a + b + m) * xx) / ((a + 2 * m) * (a + 2 * m + 1))
      }

      D <- 1 + num * D

      if (abs(D) < tiny) {
        D <- tiny
      }

      D <- 1 / D
      C <- 1 + num / C

      if (abs(C) < tiny) {
        C <- tiny
      }

      f <- f * C * D

      # An update factor close to one indicates convergence.
      if (abs(1 - C * D) < 1e-15) {
        break
      }
    }

    front * (f - 1)
  })
}

# CDFs built on the incomplete beta function
pt_s <- function(t, df) { # Student-t CDF
  p_tail <- 0.5 * inc_beta(df / (df + t^2), df / 2, 0.5)
  ifelse(t >= 0, 1 - p_tail, p_tail)
}

pf_s <- function(f, d1, d2) {
  inc_beta(d1 * f / (d1 * f + d2), d1 / 2, d2 / 2)
} # F CDF

pf_upper_s <- function(f, d1, d2) {
  inc_beta(d2 / (d2 + d1 * f), d2 / 2, d1 / 2)
} # P(F > f)

pbeta_s <- function(x, a, b) {
  inc_beta(x, a, b)
} # Beta CDF

# Standard normal CDF via Simpson integration of the density
pnorm_s <- function(z) {
  sapply(z, function(zz) {
    if (zz == 0) {
      return(0.5)
    }

    a <- abs(zz)

    if (a > 40) {
      return(ifelse(zz > 0, 1, 0))
    }

    n <- 2000
    h <- a / n
    x <- seq(0, a, length.out = n + 1)
    # Simpson weights improve the approximation of the density integral.
    w <- c(1, rep(c(4, 2), length.out = n - 1), 1)
    area <- h / 3 * sum(w * exp(-x^2 / 2)) / sqrt(2 * pi)

    if (zz > 0) {
      0.5 + area
    } else {
      0.5 - area
    }
  })
}

# Generic quantile by bisection: find x with cdf(x) = p
quantile_bisect <- function(cdf, p, lo, hi, tol = 1e-10) {
  for (i in 1:200) {
    mid <- (lo + hi) / 2

    # Narrow the search interval according to the target cumulative probability.
    if (cdf(mid) < p) {
      lo <- mid
    } else {
      hi <- mid
    }

    if (hi - lo < tol) {
      break
    }
  }

  (lo + hi) / 2
}

qt_s <- function(p, df) {
  quantile_bisect(function(x) {
    pt_s(x, df)
  }, p, -1e3, 1e3)
}

qnorm_s <- function(p) {
  quantile_bisect(pnorm_s, p, -40, 40)
}

qbeta_s <- function(p, a, b) {
  quantile_bisect(function(x) {
    pbeta_s(x, a, b)
  }, p, 0, 1)
}

# Densities
dnorm_log <- function(x, mean = 0, sd = 1) {
  -0.5 * log(2 * pi * sd^2) - (x - mean)^2 / (2 * sd^2)
}

dbeta_s <- function(x, a, b) {
  ifelse(x <= 0 | x >= 1, 0,
    exp((a - 1) * log(x) + (b - 1) * log(1 - x) - lbeta_s(a, b))
  )
}

# Sample quantile (type 7, same rule as quantile() default)
quantile_s <- function(x, probs) {
  x <- sort(x)
  n <- length(x)
  sapply(probs, function(p) {
    h <- (n - 1) * p + 1
    lo <- floor(h)
    hi <- ceiling(h)
    x[lo] + (h - lo) * (x[hi] - x[lo])
  })
}
