# الدرس 23 | 4.1 — السابقة المترافقة Beta–Binomial

نريد تقدير احتمال النجاح θ. قبل التجربة نفترض Beta(2,2)، ثم نرى 7 نجاحات من 10. تحديث Bayes هنا جمع بسيط.

> اقرأ الخطوات بالتتابع، ثم افتح [الكود الأصلي للدرس](lesson.R). أرقام الأسطر بجانب كل مرحلة؛ الصور الجديدة مرسومة لهذا الدرس. الأرقام الافتراضية داخل بعض الرسومات للتوضيح، وليست سحوبات عشوائية فعلية.

## 1. السابقة قبل المشاهدة

Beta(2,2) متناظرة حول 0.5. ثم نحصل على سبعة نجاحات وثلاثة إخفاقات. لا نبدأ من الصفر؛ السابقة تعبر عن تصور أولي لاحتمال النجاح.

![السابقة قبل المشاهدة](figures/step-01.png)

**مقابلها في الكود:** الأسطر [3-6](lesson.R#L3-L6).

```r
alpha_prior <- 2
beta_prior <- 2
successes <- 7
n_trials <- 10
```

## 2. جمع النجاحات والإخفاقات

نجمع النجاح إلى alpha والفشل إلى beta، فنحصل على Beta(9,5). وهذه هي خاصية الترافق: نبدأ Beta وننتهي Beta.

![جمع النجاحات والإخفاقات](figures/step-02.png)

**مقابلها في الكود:** الأسطر [8-9](lesson.R#L8-L9).

```r
alpha_post <- alpha_prior + successes
beta_post <- beta_prior + (n_trials - successes)
```

## 3. شبكة الرسم: كيف تغير التوزيع

نقيّم الكثافتين والـ likelihood عند 200 نقطة من 0 إلى 1. الكود يطبّع likelihood تقريبياً لمقارنتها بصرياً. القمة البعدية تنتقل نحو 0.667 مقارنة بمتوسط السابقة 0.5.

![شبكة الرسم: كيف تغير التوزيع](figures/step-03.png)

**مقابلها في الكود:** الأسطر [11-16](lesson.R#L11-L16).

```r
theta_grid <- seq(0, 1, length.out = 200)
prior_density <- dbeta_s(theta_grid, alpha_prior, beta_prior)
posterior_density <- dbeta_s(theta_grid, alpha_post, beta_post)
likelihood_scaled <- theta_grid^successes * (1 - theta_grid)^(n_trials - successes)
```

## 4. تفسير الأرقام النهائية

متوسط posterior =9/14=0.6429. النمط أو MAP=8/12=0.6667. MLE=7/10=0.7 يعتمد على البيانات وحدها. الفاصل البعدي 0.3857–0.8614 يعرض عدم اليقين الكبير نسبياً.

![تفسير الأرقام النهائية](figures/step-04.png)

**مقابلها في الكود:** الأسطر [18-28](lesson.R#L18-L28).

```r
post_mean <- alpha_post / (alpha_post + beta_post)
post_mode <- (alpha_post - 1) / (alpha_post + beta_post - 2)
ci95 <- c(qbeta_s(0.025, alpha_post, beta_post), qbeta_s(0.975, alpha_post, beta_post))
```

## النتيجة الفعلية عند تشغيل الدرس

```text
[1] "Posterior: Beta( 9 , 5 )"
[1] "Posterior mean: 0.6429 | MAP: 0.6667 | MLE: 0.7"
[1] "95% credible interval: 0.3857 - 0.8614"
```

## الرسومات الإضافية

![رسم توضيحي إضافي 1](figures/figure-01.png)

![رسم توضيحي إضافي 2](figures/figure-02.png)

## تأكد من الفهم

لو رأينا نجاحاً جديداً واحداً، يصبح Beta(10,5)، وليس Beta(9,6). لماذا المتوسط البعدي أصغر من 0.7؟ لأن السابقة متناظرة حول 0.5.

## تشغيل التجربة

من المجلد الرئيسي للمشروع:

```sh
Rscript --vanilla run_lesson.R 23
```
