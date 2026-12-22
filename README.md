# Advanced R from Scratch | تعلم R من الصفر

مسار تطبيقي لدراسة الجبر الخطي والإحصاء والانحدار والاستدلال البايزي عبر كتابة الخوارزميات الأساسية بلغة R دون حزم إضافية.

## طريقة الدراسة

- 25 درساً مرتبة حسب التسلسل؛ لكل درس ملف شرح عربي وملف `lesson.R` مستقل.
- الشرح يتضمن المعادلات، الأمثلة، الرسوم التوضيحية والإحالات إلى مواضع الكود.
- التعليقات داخل الشيفرة بالإنجليزية لتسهيل قراءة الكود.
- بعض الدروس تعتمد على دوال من الدروس السابقة؛ المشغلات تُحمّل المتطلبات تلقائياً.

## التشغيل

ثبّت [R](https://cran.r-project.org/) ثم افتح الطرفية داخل المجلد.

```sh
Rscript --vanilla run_lesson.R 05
Rscript --vanilla run_all.R
```

على Windows يمكن استخدام `run_lesson.ps1 -Lesson 5` أو `run_all.ps1`. تظهر المخرجات محلياً في مجلد `results/` (غير متعقب).

تم اختبار الدروس الـ25 باستخدام R 4.6.2؛ لا تتطلب أمثلة الدروس حزم R من طرف ثالث.

## English summary

A practical 25-lesson course implementing linear algebra, statistics, regression and Bayesian methods using base R. Arabic lesson guides contain formulas, examples, diagrams and source references; code comments are in English. Run the scripts in lesson order or use the included prerequisite-aware runners.

## فهرس الدروس

- [01 | 1.1 — العددية والمتجهات والمصفوفات](01-1.1-scalars-vectors-and-matrices-no-packages/README.md)
- [02 | 1.2 — عمليات المصفوفات](02-1.2-matrix-operations-no-packages/README.md)
- [03 | 1.3 — جمل المعادلات الخطية](03-1.3-systems-of-linear-equations-gaussian-elimination/README.md)
- [04 | 1.4 — الفضاءات الشعاعية والاستقلال الخطي](04-1.4-vector-spaces-subspaces-linear-independence-rank-by-row-reduction/README.md)
- [05 | 1.5 — الأساس والبعد والتحويلات الخطية](05-1.5-basis-dimension-linear-transformations/README.md)
- [06 | 1.6 — المحدد والمقلوب](06-1.6-determinant-and-inverse/README.md)
- [07 | 1.7 — الرتبة والتعامد](07-1.7-rank-and-orthogonality/README.md)
- [08 | 1.8 — الجداء الداخلي والإسقاط العمودي](08-1.8-inner-products-and-orthogonal-projections/README.md)
- [09 | 1.9 — القيم الذاتية والمتجهات الذاتية والتقطير](09-1.9-eigenvalues-eigenvectors-diagonalization-qr-algorithm/README.md)
- [10 | 1.10 — المصفوفات موجبة التعريف](10-1.10-positive-definite-matrices/README.md)
- [11 | 1.11 — تفكيكات المصفوفات: LU و QR و Cholesky و SVD](11-1.11-matrix-decompositions-cholesky-lu-qr-svd/README.md)
- [12 | 1.12 — معايير المصفوفات وحساب التفاضل المصفوفي](12-1.12-matrix-norms-and-matrix-calculus/README.md)
- [13 | 1.13 — جداء كرونيكر وجداء هادامار](13-1.13-kronecker-and-hadamard-products/README.md)
- [14 | 2.0 — دوال إحصائية مساعدة](14-2.0-statistical-helper-functions-used-by-sections-2-3-and-4/README.md)
- [15 | 2.1 — الانحدار المتعدد بالصيغة المصفوفية (OLS و MLE)](15-2.1-multiple-linear-regression-matrix-form-ols-mle/README.md)
- [16 | 2.2 — الاستدلال الإحصائي وفترات الثقة واختبار الفرضيات](16-2.2-inference-confidence-intervals-and-hypothesis-tests/README.md)
- [17 | 2.3 — تشخيص الانحدار والتعدد الخطي وتحليل البواقي](17-2.3-diagnostics-multicollinearity-vif-and-residual-analysis/README.md)
- [18 | 2.4 — اختيار المتغيرات والنموذج (AIC و BIC)](18-2.4-variable-and-model-selection-aic-bic-forward-stepwise/README.md)
- [19 | 2.5 — WLS و GLS و GLM والنماذج المختلطة](19-2.5-wls-gls-glm-logistic-and-linear-mixed-effects-models/README.md)
- [20 | 2.6 — الانحدار الخطي البايزي](20-2.6-bayesian-linear-regression-exact-conjugate-normal-inverse-gamma-posterio/README.md)
- [21 | 3.1 — المتجهات العشوائية ومصفوفات التغاير ومسافة ماهالانوبيس](21-3.1-random-vectors-covariance-matrices-mahalanobis-distance/README.md)
- [22 | 3.2 — التوزيعات متعددة المتغيرات: Wishart و Multinomial و Dirichlet](22-3.2-multivariate-distributions-wishart-multinomial-dirichlet/README.md)
- [23 | 4.1 — القبليات المترافقة: نموذج Beta-Binomial](23-4.1-conjugate-priors-beta-binomial/README.md)
- [24 | 4.2 — طرق MCMC: ميتروبوليس-هاستينغز وعيّنة غيبس](24-4.2-mcmc-metropolis-hastings-and-gibbs-sampling/README.md)
- [25 | 4.3 — الانحدار البايزي المتقدم واختيار النموذج](25-4.3-advanced-bayesian-regression-gibbs-posterior-predictive-checks-waic/README.md)

## تنسيق معاينة Markdown في VS Code

الملف `markdown-preview.css` يحافظ على اتجاه الشرح العربي إلى اليمين، وكتل R والمخرجات إلى اليسار. لتفعيله، أضف إعدادات المعاينة التالية إلى إعدادات مساحة العمل المحلية (`.vscode/settings.json`):

~~~json
{
  "markdown.styles": ["markdown-preview.css"],
  "workbench.editorAssociations": {"*.md": "vscode.markdown.preview.editor"}
}
~~~

إذا لم يستطع VS Code تحميل المسار النسبي، استخدم المسار المطلق لملف CSS على جهازك. لا يتطلب ذلك تعديل ملفات الدروس، ولا تغيير إعدادات محرر R. وتظل ملفات Markdown قابلة للقراءة على GitHub دون CSS محلي.
