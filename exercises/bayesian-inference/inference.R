# Bayesian inference for a Gaussian factor model and a VAR(2).
# Base R only; input validation and Cholesky solves avoid explicit inverses.

positive <- function(x) is.numeric(x) && length(x)==1L && is.finite(x) && x>0
whole <- function(x, lower=1L) positive(x) && x==floor(x) && x>=lower
nonnegative_whole <- function(x) is.numeric(x) && length(x)==1L && is.finite(x) && x>=0 && x==floor(x)
finite_matrix <- function(x, name) {
  if (!is.numeric(x) || !length(x) || any(!is.finite(x))) stop(name,' must be finite numeric data')
  if (!is.matrix(x)) x <- matrix(x,ncol=1L)
  if (!nrow(x) || !ncol(x)) stop(name,' must have positive dimensions')
  x
}

# For each column h of H, draw N(Q^{-1} h, Q^{-1}).
# chol(Q) returns upper triangular R with Q = R'R.
gaussian_columns <- function(Q,H) {
  H <- as.matrix(H)
  R <- chol(Q)
  mean <- backsolve(R,forwardsolve(t(R),H))
  mean + backsolve(R,matrix(rnorm(length(H)),nrow(H),ncol(H)))
}

# IG(shape, scale): density proportional to x^(-shape-1) exp(-scale/x).
rinvgamma <- function(shape,scale) 1/rgamma(1,shape=shape,rate=scale)

# Y has n rows (indicators) and T columns (observations).
# For a single vector y, T=1 exactly matches the exercise.
# Independent priors: lambda_i ~ N(0,tau2 I), f_t ~ N(0,I), s ~ IG(a0,b0).
factor_gibbs <- function(Y,k=1L,iterations=4000L,burn=1000L,tau2=4,a0=2,b0=.3) {
  Y <- finite_matrix(Y,'Y')
  n <- nrow(Y); T <- ncol(Y)
  if (!whole(k) || k>n) stop('k must be an integer between 1 and n')
  if (!whole(iterations) || !nonnegative_whole(burn) || burn>=iterations) stop('invalid iterations or burn')
  if (!all(vapply(list(tau2,a0,b0),positive,logical(1)))) stop('priors must be positive')
  k <- as.integer(k); S <- as.integer(iterations-burn)
  Lambda <- matrix(rnorm(n*k,sd=.2),n,k)
  F <- matrix(rnorm(k*T),k,T)
  s <- max(mean(Y^2),1e-4)
  lambda_draws <- array(NA_real_,c(n,k,S)); f_draws <- array(NA_real_,c(k,T,S))
  sigma_draws <- numeric(S); signal_sum <- matrix(0,n,T)
  for (iter in seq_len(iterations)) {
    # 1. Factors, independently over observations.
    Qf <- diag(k) + crossprod(Lambda)/s
    Hf <- crossprod(Lambda,Y)/s
    F <- gaussian_columns(Qf,Hf)
    # 2. Loadings, independently over indicators.
    Ql <- diag(k)/tau2 + tcrossprod(F)/s
    Hl <- F %*% t(Y)/s
    Lambda <- t(gaussian_columns(Ql,Hl))
    # 3. Shared noise variance, conditional on both latent matrices.
    signal <- Lambda %*% F
    s <- rinvgamma(a0+n*T/2,b0+sum((Y-signal)^2)/2)
    if (iter>burn) {
      j <- iter-burn
      # Symmetric posterior: simultaneous sign flip preserves the model.
      # Only orient *stored* draws for k=1; do not constrain the sampler.
      sign_anchor <- if (k==1L && Lambda[1,1]<0) -1 else 1
      lambda_draws[,,j] <- Lambda*sign_anchor
      f_draws[,,j] <- F*sign_anchor
      sigma_draws[j] <- s
      signal_sum <- signal_sum + signal
    }
  }
  list(Lambda=lambda_draws,f=f_draws,sigma2=sigma_draws,
       signal_mean=signal_sum/S,k=k,anchor=if(k==1L) 1L else NA_integer_)
}

# VAR(2) convention: row t stores y_t'; row of X is [y_(t-1)',y_(t-2)'].
# C is 2d by d, C = rbind(t(A), t(B)); Y = X C + E.
var2_design <- function(Y) {
  Y <- finite_matrix(Y,'Y')
  T <- nrow(Y); if(T<3L) stop('at least 3 time observations required')
  X <- cbind(Y[2:(T-1L),,drop=FALSE], Y[1:(T-2L),,drop=FALSE])
  list(X=X,Y=Y[3:T,,drop=FALSE],d=ncol(Y),N=T-2L)
}

# Priors: C|s ~ MN(0, s*tau2*I_(2d), I_d), s ~ IG(a0,b0).
# This yields a closed-form joint posterior and an exact sampler for validation.
var2_posterior <- function(Y,tau2=10,a0=2,b0=.2) {
  if (!all(vapply(list(tau2,a0,b0),positive,logical(1)))) stop('priors must be positive')
  D <- var2_design(Y); p <- ncol(D$X); d <- D$d
  Q0 <- diag(p)/tau2
  Q <- crossprod(D$X)+Q0
  R <- chol(Q)
  M <- backsolve(R,forwardsolve(t(R),crossprod(D$X,D$Y)))
  # Equivalent to b0 + (||Y||_F^2 - tr(M' Q M))/2,
  # but this residual form avoids subtractive cancellation.
  scale <- b0 + (sum((D$Y-D$X%*%M)^2)+sum(M*(Q0%*%M)))/2
  c(D,list(Q0=Q0,Q=Q,M=M,shape=a0+D$N*d/2,scale=scale,a0=a0,b0=b0))
}

# Exact independent posterior draws or Gibbs updates for the same posterior.
var2_sample <- function(post,n=4000L,method=c('exact','gibbs'),burn=1000L) {
  method <- match.arg(method)
  if (!whole(n) || !nonnegative_whole(burn)) stop('invalid n or burn')
  d <- post$d; p <- 2L*d; n <- as.integer(n)
  A <- B <- array(NA_real_,c(d,d,n)); Cdraw <- array(NA_real_,c(p,d,n)); sdraw <- numeric(n)
  s <- post$scale/(post$shape-1)
  H <- post$Q %*% post$M
  discard <- if (method=='gibbs') burn else 0L
  for (iter in seq_len(n+discard)) {
    if (method=='exact') s <- rinvgamma(post$shape,post$scale)
    C <- gaussian_columns(post$Q/s,H/s)
    if (method=='gibbs') {
      rss <- sum((post$Y-post$X%*%C)^2)
      penalty <- sum(C*(post$Q0%*%C))
      s <- rinvgamma(post$a0+(post$N+p)*d/2,post$b0+(rss+penalty)/2)
    }
    if (iter>discard) {
      j <- iter-discard
      Cdraw[,,j] <- C
      A[,,j] <- t(C[seq_len(d),,drop=FALSE])
      B[,,j] <- t(C[d+seq_len(d),,drop=FALSE])
      sdraw[j] <- s
    }
  }
  list(A=A,B=B,C=Cdraw,sigma2=sdraw,method=method)
}

# Generate stationary zero-intercept data with known coefficients, never real data.
simulate_var2 <- function(A,B,sigma2,T=500L,warmup=200L) {
  A <- finite_matrix(A,'A'); B <- finite_matrix(B,'B'); d <- nrow(A)
  if (ncol(A)!=d || any(dim(A)!=dim(B))) stop('A and B must be conformable square matrices')
  if (!positive(sigma2) || !whole(T,3L) || !nonnegative_whole(warmup)) stop('invalid simulation settings')
  companion <- rbind(cbind(A,B),cbind(diag(d),matrix(0,d,d)))
  if (max(Mod(eigen(companion,only.values=TRUE)$values))>=1) stop('simulation requires a stable VAR(2)')
  Y <- matrix(0,T+warmup+2L,d)
  for(t in 3:nrow(Y)) Y[t,] <- A%*%Y[t-1L,]+B%*%Y[t-2L,]+rnorm(d,sd=sqrt(sigma2))
  tail(Y,T)
}
