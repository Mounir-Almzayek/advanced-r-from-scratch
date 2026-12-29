# Bayesian inference exercise: Factor Model and VAR(2)

حل مستقل للتمرين المطلوب (ليس درساً ضمن المنهاج). يتضمن اشتقاقاً رياضياً، خوارزميات استدلال باستخدام **Base R فقط**، وتجارب قابلة لإعادة التشغيل. لم يُعطَ التمرين بيانات حقيقية أو توزيعات مسبقة أو أبعاداً محددة، لذلك نصرّح بالافتراضات ونستخدم بيانات مصطنعة للتحقق، لا لادعاء نتائج اقتصادية حقيقية.

## Run

From this directory:

```bash
Rscript --vanilla tests.R
Rscript --vanilla run.R
```

- [SOLUTION.md](SOLUTION.md): Complete mathematical solution and derivations in English.
- [inference.R](inference.R): General-purpose inference functions, no external packages.
- [run.R](run.R): Reproducible experiments, posterior tables, diagnostics and figures.
- [tests.R](tests.R): Numerical and statistical verification.
- [results/](results/): Generated summaries and plots (synthetic data only).

The first algorithm supports the literal one-vector observation as well as an extension to repeated observations; it clearly distinguishes identifiable reconstruction from ambiguous factor/loadings. The second implements both a Gibbs sampler and independent exact posterior draws for the **same** Normal–Inverse-Gamma model, making the closed form a verification oracle.
