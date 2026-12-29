# Solution: Bayesian inference for two Gaussian models

## Scope and notation

The exercise provides two likelihoods but does not specify prior distributions, observed values or the number of latent factors. Bayesian inference is not uniquely defined by a likelihood alone. We therefore specify proper priors, derive the corresponding posterior distributions, and implement simulation-based inference. Throughout, write $s=\sigma^2$ and use the inverse-gamma convention

$$p(s\mid a,b)=\frac{b^a}{\Gamma(a)}s^{-a-1}\exp(-b/s),\quad s>0.$$

Consequently, if $G\sim\mathrm{Gamma}(a,\mathrm{rate}=b)$ then $1/G\sim\mathrm{IG}(a,b)$.

## Exercise 1 — Gaussian factor model

The supplied model is

$$y=\Lambda f+\varepsilon,\qquad \varepsilon\sim\mathcal N_n(0,sI_n),$$

with $y\in\mathbb R^n$, $\Lambda\in\mathbb R^{n\times k}$, and $f\in\mathbb R^k$. Its likelihood is

$$p(y\mid\Lambda,f,s)\propto s^{-n/2}\exp\!\left[-\frac{\|y-\Lambda f\|^2}{2s}\right].$$

For clarity, we derive the general repeated-observation form with $T$ observations stored as the **columns** of $Y\in\mathbb R^{n\times T}$, so $Y=\Lambda F+E$, $F\in\mathbb R^{k\times T}$. The errors are independent over columns and indicators. Taking $T=1$ gives the exercise exactly. The repeated-observation example is an extension for meaningful parameter-recovery validation, not an assumption about the supplied data.

### 1.1. Prior distributions

For each loading row $\lambda_i$ written as a column vector, and each factor column $f_t$, choose independent priors

$$\lambda_i\sim\mathcal N_k(0,\tau^2 I_k),\qquad f_t\sim\mathcal N_k(0,I_k),\qquad s\sim\mathrm{IG}(a_0,b_0).$$

The implementation defaults to $\tau^2=4$, $a_0=2$, $b_0=0.3$. These are choices, not quantities inferred from the question. The factor prior fixes a unit scale in distribution. For a real application, standardization and prior-sensitivity analysis should be chosen based on variable units and substantive evidence.

The joint posterior, up to normalization, is

$$p(\Lambda,F,s\mid Y)\propto s^{-a_0-1-nT/2}\exp\!\left[-\frac{b_0+\|Y-\Lambda F\|_F^2/2}{s}-\frac{\|\Lambda\|_F^2}{2\tau^2}-\frac{\|F\|_F^2}{2}\right].$$

### 1.2. Conditional posterior of the factors

Fix $\Lambda$ and $s$. For column $y_t$, complete the square in $f_t$:

$$\log p(f_t\mid\Lambda,s,y_t)=\mathrm{const}-\frac12 f_t^\top Q_f f_t+f_t^\top h_t,$$

$$Q_f=I_k+\frac{\Lambda^\top\Lambda}{s},\qquad h_t=\frac{\Lambda^\top y_t}{s}.$$

Thus independently for each $t$,

$$f_t\mid\Lambda,s,y_t\sim\mathcal N_k(Q_f^{-1}h_t,Q_f^{-1}).$$

### 1.3. Conditional posterior of the loadings

Fix $F$ and $s$. With $y_i$ denoting the column representation of the $i$-th row of $Y$,

$$\log p(\lambda_i\mid F,s,y_i)=\mathrm{const}-\frac12\lambda_i^\top Q_\lambda\lambda_i+\lambda_i^\top g_i,$$

$$Q_\lambda=\tau^{-2}I_k+\frac{FF^\top}{s},\qquad g_i=\frac{Fy_i}{s}.$$

Therefore independently for each $i$,

$$\lambda_i\mid F,s,y_i\sim\mathcal N_k(Q_\lambda^{-1}g_i,Q_\lambda^{-1}).$$

### 1.4. Conditional posterior of the noise variance

Let $R=Y-\Lambda F$. Combining likelihood and inverse-gamma prior,

$$p(s\mid\Lambda,F,Y)\propto s^{-a_0-1-nT/2}\exp\!\left[-\frac{b_0+\|R\|_F^2/2}{s}\right],$$

$$s\mid\Lambda,F,Y\sim\mathrm{IG}\left(a_0+\frac{nT}{2},b_0+\frac{\|Y-\Lambda F\|_F^2}{2}\right).$$

**For the literal single-vector question**, substitute $T=1$ and $F=f$. The last shape becomes $a_0+n/2$; the loading precision is $\tau^{-2}I_k+ff^\top/s$. All three requested unknowns are sampled.

### 1.5. Algorithm (Gibbs sampling)

1. Initialize $\Lambda$, $F$, and strictly positive $s$.
2. Draw all $f_t$ from their conditional Gaussians.
3. Draw all loading rows $\lambda_i$ using the updated $F$.
4. Draw $s$ from its inverse-gamma conditional using the updated $F$ and $\Lambda$.
5. Repeat, discard burn-in, and use retained draws for posterior means, standard deviations and 95% equal-tailed credible intervals.

The code `factor_gibbs()` implements precisely this algorithm. It uses `chol()` to write $Q=R^\top R$ and triangular solves rather than computing explicit inverses. If $z\sim\mathcal N(0,I)$, then $Q^{-1}h+R^{-1}z$ has mean $Q^{-1}h$ and covariance $Q^{-1}$.

### 1.6. Identifiability and interpretation

The likelihood depends on the product $\Lambda F$. In particular, $\Lambda H$ and $H^{-1}F$ give exactly the same likelihood for any invertible $H$. Our isotropic priors break arbitrary scale transformations at the prior level, but preserve orthogonal rotations and simultaneous signs. With a single vector, the data cannot reliably separate the factors from the loadings; a proper posterior does not imply identification by the likelihood or recovery of the true decomposition. Uncertainty can be large and prior-dependent.

For the illustrative **one-factor** case only, stored draws are sign-aligned using the first loading: when negative, flip both $\Lambda$ and $F$. This does not change $\Lambda F$, and leaves the posterior sampling steps untouched. The displayed signed parameters are summaries under that orientation convention, not unrestricted posterior means or a new likelihood constraint. For $k>1$ the implementation returns raw rotationally ambiguous draws; interpret reconstructed signals, noise, and other rotation-invariant quantities unless an additional identification scheme is justified. Use an anchor with substantial expected loading for interpretation.

## Exercise 2 — Bayesian vector autoregression, order 2

The supplied second model is

$$y_t=A y_{t-1}+B y_{t-2}+\varepsilon_t,\qquad\varepsilon_t\sim\mathcal N_d(0,sI_d).$$

Here $y_t\in\mathbb R^d$, $A,B\in\mathbb R^{d\times d}$. We condition on the first two observations, use $N=T-2$ rows, assume independent innovations over time, and add no intercept (as in the question).

### 2.1. Matrix form

Define $x_t^\top=[y_{t-1}^\top\;y_{t-2}^\top]$, and form $X\in\mathbb R^{N\times p}$, $p=2d$, with these rows; $Y\in\mathbb R^{N\times d}$ contains $y_t^\top$. Let

$$C=\begin{bmatrix}A^\top\\B^\top\end{bmatrix}\in\mathbb R^{p\times d},\qquad Y=XC+E.$$

The likelihood is

$$p(Y\mid C,s)\propto s^{-Nd/2}\exp\!\left[-\frac{\|Y-XC\|_F^2}{2s}\right].$$

The transposes matter: to recover the original matrices, transpose the first $d$ rows and the next $d$ rows of $C$, respectively. The same variance $s$ applies to all response equations, exactly matching $sI_d$ (not an unrestricted covariance matrix).

### 2.2. Conjugate priors

Choose independent columns of $C$ conditional on $s$:

$$C_{\cdot j}\mid s\sim\mathcal N_p(0,sV_0),\qquad V_0=\tau^2I_p,\qquad s\sim\mathrm{IG}(a_0,b_0).$$

Equivalently $C\mid s\sim\mathrm{MN}_{p,d}(0,sV_0,I_d)$. We use $\tau^2=10$, $a_0=2$, $b_0=0.2$ by default. This is a proper shrinkage prior and is deliberately scaled by $s$ for conjugacy. Unlike the independent priors in Exercise 1, the coefficient prior contributes a factor $s^{-pd/2}$ to **conditional variance inference**.

### 2.3. Joint posterior by completing the square

Let $Q_0=V_0^{-1}$, define

$$Q_n=X^\top X+Q_0,\qquad V_n=Q_n^{-1},\qquad M_n=V_n X^\top Y.$$

Expand the likelihood residual plus the prior penalty:

$$\|Y-XC\|_F^2+\mathrm{tr}(C^\top Q_0 C)=\mathrm{tr}[(C-M_n)^\top Q_n(C-M_n)]+D_n,$$

where

$$D_n=\|Y-XM_n\|_F^2+\mathrm{tr}(M_n^\top Q_0M_n).$$

Thus the full conditional for each column is

$$C_{\cdot j}\mid s,Y\sim\mathcal N_p(M_{n,\cdot j},sV_n).$$

Integrating out $C$ gives a factor $s^{pd/2}$, so the **marginal** posterior of the variance is

$$s\mid Y\sim\mathrm{IG}(a_n,b_n),\qquad a_n=a_0+\frac{Nd}{2},\quad b_n=b_0+\frac{D_n}{2}.$$

This also provides analytic means $E(C\mid Y)=M_n$ and $E(s\mid Y)=b_n/(a_n-1)$ when $a_n>1$.

### 2.4. Gibbs full conditional for the noise variance

Do not confuse the previous marginal posterior with the full conditional given $C$. Here the prior $C\mid s$ contributes $pd/2$ to the shape:

$$s\mid C,Y\sim\mathrm{IG}\left(a_0+\frac{(N+p)d}{2},b_0+\frac{\|Y-XC\|_F^2+\mathrm{tr}(C^\top Q_0C)}{2}\right).$$

### 2.5. Two valid algorithms

**Exact independent posterior simulation** (preferred for this specific conjugate VAR): calculate $Q_n$, $M_n$, $a_n$, $b_n$ once; draw $s\sim\mathrm{IG}(a_n,b_n)$; draw each column of $C$ conditionally; recover $A,B$. The retained draws are independent, so no burn-in is needed.

**Gibbs sampler** (as requested for simulation-based inference): initialize $s>0$; alternate drawing $C\mid s,Y$ and $s\mid C,Y$ from the full conditionals above. Discard burn-in, then recover $A,B$ from each draw. Both sample the same posterior; comparison against the closed form is an independent check of correct implementation. `var2_posterior()` calculates the posterior parameters and `var2_sample()` accepts either `method='exact'` or `method='gibbs'`.

The simulated VAR is stable (its companion matrix has spectral radius below one), but the prior and posterior do not enforce a hard stationarity constraint. This is consistent with the question's likelihood; adding a hard constraint would change the posterior and eliminate the simple conjugate sampler. The model describes conditional statistical relationships, not causal economic effects.

## Reproducibility and validation

See `run.R` and `tests.R`. The examples use synthetic data with fixed seeds. The factor exercise includes one literal vector and a repeated-observation simulation with known parameters. The VAR uses two variables and 600 observations; the first two are conditioning observations. The tests verify Gaussian precision sampling, conditional orientation, array dimensions, invalid-input rejection, signal and variance recovery, and agreement of Gibbs/independent draws with the conjugate analytic posterior. Parameter recovery thresholds are simulation checks, not guarantees of general statistical validity.

The generated CSV tables include actual posterior means, 95% credible intervals, and simulation truth where meaningful. The diagnostic table includes classical split-$\hat R$ and approximate autocorrelation-based effective sample sizes for selected quantities from four factor chains. These diagnostics are useful finite-sample checks, not proofs of convergence, and are not modern rank-normalized R-hat or bulk/tail ESS. No real economic dataset was supplied.

### Observed simulation results

These are the recorded outputs of the fixed-seed example (R 4.6.0 via webR/wasm). The factor demonstration retains 4,000 draws for the literal single vector, and 28,000 draws across four chains for the repeated-observation case; the VAR retains 6,000 exact draws and 6,000 Gibbs draws.

| Diagnostic | Result |
|---|---:|
| Repeated factor signal RMSE against latent truth | 0.17214 |
| Factor noise variance: posterior mean / simulation truth | 0.15594 / 0.16000 |
| Maximum selected factor split-Rhat | 1.00494 |
| VAR variance: analytic posterior mean | 0.14723 |
| VAR variance: exact-draw mean | 0.14713 |
| VAR variance: Gibbs-draw mean | 0.14708 |
| VAR Gibbs maximum absolute coefficient-mean error vs analytic mean | 0.00141 |

The five simulated loadings are within their individual 95% credible intervals. Seven of the eight VAR coefficients are within their individual intervals; $B_{21}=0.02$ falls outside its interval (approximately 0.044–0.205), and the true noise variance 0.16 is just beyond the sampled VAR variance interval's upper end (0.15947). This is an honest finite-sample outcome, not a bug or claim that all coefficients are recovered perfectly. The theoretical and sampled posteriors agree closely, which is the relevant algorithmic verification. One synthetic seed does not estimate repeated-sample interval coverage.

Open [the three-page figures](results/plots.pdf), [the factor parameter summaries](results/factor_summary.csv), [the VAR parameter summaries](results/var_summary.csv), [chain diagnostics](results/diagnostics.csv), and [the numerical checks](results/validation.csv).
