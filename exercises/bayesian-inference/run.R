# Reproducible demonstration: run from this directory with Rscript --vanilla run.R
# All observations are synthetic. Results are replaced on rerun.
source('inference.R')
dir.create('results',showWarnings=FALSE)

# Summaries use quantiles of actual posterior draws, not normal approximations.
summarize <- function(name, draws, truth=NA_real_) {
  q <- quantile(draws,c(.025,.5,.975),names=FALSE)
  data.frame(parameter=name,truth=truth,mean=mean(draws),sd=sd(draws),
             lower95=q[1],median=q[2],upper95=q[3])
}

# Classical split-Rhat; approximate ESS by truncating the sequence of paired
# autocorrelations within each split chain at the first nonpositive pair.
# These are selected-parameter diagnostics, not proofs of convergence.
chain_diagnostic <- function(name, chains) {
  n <- floor(nrow(chains)/2); m <- ncol(chains)
  split <- cbind(chains[seq_len(n),,drop=FALSE],chains[n+seq_len(n),,drop=FALSE])
  W <- mean(apply(split,2,var)); B <- n*var(colMeans(split))
  rhat <- sqrt(((n-1)*W/n+B/n)/W)
  rho <- rowMeans(vapply(seq_len(2*m),function(j)
     as.numeric(acf(split[,j],lag.max=min(n-1L,1000L),plot=FALSE)$acf),
     numeric(min(n,1001L))))
  lag <- rho[-1]; even <- length(lag)-length(lag)%%2
  pairs <- if(even) colSums(matrix(lag[seq_len(even)],nrow=2L)) else numeric()
  keep <- if(any(pairs<=0)) which(pairs<=0)[1]-1L else length(pairs)
  tau <- 1+2*sum(pairs[seq_len(keep)])
  data.frame(parameter=name,split_Rhat=rhat,approx_ESS=min(2*m*n,2*m*n/max(tau,1)))
}

# Exercise 1A: literally the vector in the question. No true factor decomposition
# is claimed for a single observed vector; priors regularize the posterior.
y <- c(1.0,-.8,.4,1.3,1.8)
set.seed(1001)
single <- factor_gibbs(y,iterations=5000,burn=1000)

# Exercise 1B: repeated observations show what can be learned with more data.
set.seed(1402)
Lambda_true <- c(1.25,-.85,.65,1.65,1.0)
f_true <- rnorm(200)
sigma2_factor <- .16
Y <- outer(Lambda_true,f_true)+matrix(rnorm(5*200,sd=sqrt(sigma2_factor)),5)
chains <- lapply(1:4,function(i) {
  set.seed(3100+i)
  factor_gibbs(Y,iterations=8500,burn=1500)
})
L <- do.call(cbind,lapply(chains,function(x)matrix(x$Lambda,5)))
F <- do.call(cbind,lapply(chains,function(x)matrix(x$f,200)))
s2 <- do.call(c,lapply(chains,`[[`,'sigma2'))
signal <- Reduce('+',lapply(chains,`[[`,'signal_mean'))/length(chains)
single_rows <- rbind(do.call(rbind,lapply(1:5,function(i)summarize(paste0('single: Lambda[',i,',1]'),single$Lambda[i,1,]))),
                     summarize('single: f[1,1]',single$f[1,1,]),summarize('single: sigma2',single$sigma2))
factor_rows <- rbind(do.call(rbind,lapply(1:5,function(i)summarize(paste0('repeated: Lambda[',i,',1]'),L[i,],Lambda_true[i]))),
                     do.call(rbind,lapply(seq_len(nrow(F)),function(i)summarize(paste0('repeated: f[1,',i,']'),F[i,],f_true[i]))),
                     summarize('repeated: sigma2',s2,sigma2_factor))
write.csv(rbind(single_rows,factor_rows),'results/factor_summary.csv',row.names=FALSE)
fdiag <- rbind(chain_diagnostic('factor sigma2',sapply(chains,`[[`,'sigma2')),
               chain_diagnostic('factor Lambda[1,1] oriented',sapply(chains,function(x)x$Lambda[1,1,])),
               chain_diagnostic('factor f[1,1] oriented',sapply(chains,function(x)x$f[1,1,])),
               chain_diagnostic('factor Lambda f [1,1]',sapply(chains,function(x)x$Lambda[1,1,]*x$f[1,1,])))

# Exercise 2: two interacting, stationary indicators (no intercept, as given).
A_true <- matrix(c(.45,-.08,.14,.35),2,byrow=TRUE)
B_true <- matrix(c(-.18,.06,.02,-.12),2,byrow=TRUE)
sigma2_var <- .16
set.seed(77); series <- simulate_var2(A_true,B_true,sigma2_var,T=600)
post <- var2_posterior(series)
set.seed(2101); exact <- var2_sample(post,n=6000)
set.seed(2102); gibbs <- var2_sample(post,n=6000,method='gibbs',burn=1000)
# Flatten by explicit matrix indices, preserving the exercise's A and B orientation.
var_rows <- do.call(rbind,lapply(c('A','B'),function(key) {
  truth <- if(key=='A') A_true else B_true
  do.call(rbind,lapply(1:2,function(i)do.call(rbind,lapply(1:2,function(j)
    summarize(paste0(key,'[',i,',',j,']'),exact[[key]][i,j,],truth[i,j])))))
}))
var_rows <- rbind(var_rows,summarize('sigma2',exact$sigma2,sigma2_var))
write.csv(var_rows,'results/var_summary.csv',row.names=FALSE)
# Independent exact draws are a mathematically grounded benchmark for the Gibbs sampler.
A_mean <- apply(exact$A,c(1,2),mean); B_mean <- apply(exact$B,c(1,2),mean)
C_gibbs <- apply(gibbs$C,c(1,2),mean)
validation <- data.frame(metric=c('factor_signal_RMSE','factor_sigma2_mean','factor_sigma2_true',
 'VAR_exact_sigma2_mean','VAR_analytic_sigma2_mean','VAR_Gibbs_sigma2_mean','VAR_sigma2_true',
 'VAR_Gibbs_max_abs_C_error_vs_analytic','VAR_exact_max_abs_C_error_vs_analytic'),
 value=c(sqrt(mean((signal-outer(Lambda_true,f_true))^2)),mean(s2),sigma2_factor,
 mean(exact$sigma2),post$scale/(post$shape-1),mean(gibbs$sigma2),sigma2_var,
 max(abs(C_gibbs-post$M)),max(abs(apply(exact$C,c(1,2),mean)-post$M))))
write.csv(fdiag,'results/diagnostics.csv',row.names=FALSE)
write.csv(validation,'results/validation.csv',row.names=FALSE)

# Self-contained vector figures from base R. Three pages, viewable on any device.
pdf('results/plots.pdf',width=10,height=7,onefile=TRUE)
par(mfrow=c(2,2),mar=c(4,4,3,1),col.main='#17365D')
plot(seq_along(y),y,pch=19,col='#245B83',xlab='Indicator',ylab='Observed y',main='Single vector: observed data')
points(seq_along(y),single$signal_mean,pch=17,col='#D97706'); legend('topleft',c('Observed','Posterior signal'),pch=c(19,17),col=c('#245B83','#D97706'),bty='n')
hist(single$f[1,1,],breaks=35,col='#8CB5D9',border='white',main='Single vector: factor posterior',xlab='Oriented f')
hist(log(single$sigma2),breaks=40,col='#8CB5D9',border='white',main='Single vector: noise uncertainty',xlab='log(sigma^2)')
plot(log(single$sigma2),type='l',col='#245B83',main='Single vector: variance trace',xlab='Retained draw',ylab='log(sigma^2)')

plot(Lambda_true,rowMeans(L),pch=19,col='#245B83',xlab='True loading',ylab='Posterior mean',main='Repeated data: loadings');abline(0,1,lty=2,col='#D97706')
plot(f_true,rowMeans(F),pch=16,cex=.65,col='#245B83',xlab='True factor',ylab='Posterior mean',main='Repeated data: factor scores');abline(0,1,lty=2,col='#D97706')
plot(Y[1,1:80],type='l',col='gray55',xlab='Observation',ylab='Indicator 1',main='Signal recovery');lines(signal[1,1:80],col='#245B83',lwd=2);lines((outer(Lambda_true,f_true))[1,1:80],col='#D97706',lty=2);legend('topright',c('Noisy','Inferred','True'),col=c('gray55','#245B83','#D97706'),lty=c(1,1,2),bty='n',cex=.75)
idx <- seq(1,length(chains[[1]]$sigma2),by=7)
matplot(idx,sapply(chains,function(x)x$sigma2[idx]),type='l',lty=1,col=adjustcolor(c('#245B83','#D97706','#8B5CF6','#16A34A'),alpha.f=.55),main='Four factor variance chains',xlab='Retained draw (display subsample)',ylab='sigma^2');abline(h=sigma2_factor,lty=2)

matplot(series[1:120,],type='l',lty=1,col=c('#245B83','#D97706'),main='Synthetic VAR(2) indicators',xlab='Time',ylab='Value');legend('topright',c('Indicator 1','Indicator 2'),lty=1,col=c('#245B83','#D97706'),bty='n')
plot(var_rows$truth[1:8],var_rows$mean[1:8],ylim=range(var_rows$lower95[1:8],var_rows$upper95[1:8]),pch=19,col='#245B83',xlab='True coefficient',ylab='Posterior mean with 95% CrI',main='VAR coefficients');arrows(var_rows$truth[1:8],var_rows$lower95[1:8],var_rows$truth[1:8],var_rows$upper95[1:8],angle=90,code=3,length=.04,col='#245B83');abline(0,1,lty=2,col='#D97706')
hist(exact$sigma2,breaks=40,probability=TRUE,col='#8CB5D9',border='white',main='Exact vs Gibbs noise posterior',xlab='sigma^2');lines(density(gibbs$sigma2),col='#D97706',lwd=2);abline(v=sigma2_var,lty=2);legend('topright',c('Exact','Gibbs','True'),col=c('#245B83','#D97706','black'),lty=c(1,1,2),bty='n')
ii <- seq(1,length(gibbs$sigma2),by=6)
plot(ii,gibbs$sigma2[ii],type='l',col='#245B83',main='VAR Gibbs trace',xlab='Retained draw (display subsample)',ylab='sigma^2')
dev.off()
cat('\nFactor model: selected results\n');print(factor_rows[c(1:5,nrow(factor_rows)),],row.names=FALSE)
cat('\nVAR(2): posterior summary\n');print(var_rows,row.names=FALSE)
cat('\nDiagnostics\n');print(fdiag,row.names=FALSE)
cat('\nValidation\n');print(validation,row.names=FALSE)
