# الدرس 12 | معايير المصفوفة وحساب التفاضل | Matrix Norms & Calculus

## الفكرة قبل الكود

المعيار يعطي قياسًا لحجم المصفوفة. تختلف دلالته باختلاف الطريقة: جمع المربعات، أقصى مجموع أعمدة، أقصى مجموع صفوف، أو أكبر تمدد لمتجه وحدي. والمشتقة تحدد كيف تتغير الدالة عند تحريك كل مركبة من x.

## المثال خطوة بخطوة

### الخطوة 1 — معيار Frobenius

المصفوفة تملأ بالعمود في السطر 2: الصف الأول (1,3) والثاني (2,4). نربّع كل عنصر ثم نجمع ونأخذ الجذر. الناتج 5.477225575.

![Frobenius norm](figures/worked-steps/step-01.png)

**موضع التنفيذ:** [lesson.R](lesson.R)، الأسطر 2–4.

~~~r
A <- matrix(c(1, 2, 3, 4), nrow = 2)

norm_frobenius <- sqrt(sum(A^2)) # sqrt of sum of squares
~~~

### الخطوة 2 — معيارا الأعمدة والصفوف

apply(abs(A), 2, sum) يجمع المقادير في الأعمدة: 1+2=3 و3+4=7. apply(abs(A), 1, sum) يجمع المقادير في الصفوف: 1+3=4 و2+4=6. استخدام abs يضمن جمع المقادير لا إلغاء الإشارات. السطران 7–8.

![Column sums vs row sums](figures/worked-steps/step-02.png)

**موضع التنفيذ:** [lesson.R](lesson.R)، الأسطر 7–8.

~~~r
norm_1 <- max(apply(abs(A), 2, sum)) # max column sum
norm_inf <- max(apply(abs(A), 1, sum)) # max row sum
~~~

### الخطوة 3 — أكبر تمدد

لحساب معيار 2 نحصل على AᵀA=[[5,11],[11,25]]. أكبر قيمة ذاتية منها 15+√221، والجذر يعطي أكبر قيمة مفردة 5.464985704. السطر 6 يأخذ max من ناتج SVD.

![Spectral norm](figures/worked-steps/step-03.png)

**موضع التنفيذ:** [lesson.R](lesson.R)، الأسطر 5–6.

~~~r
# The largest singular value gives the maximum stretch of a unit vector.
norm_2 <- max(svd_scratch(A)$d) # largest singular value
~~~

### الخطوة 4 — التدرج التحليلي

لدالة f(x)=xᵀAx، التدرج=(A+Aᵀ)x. عند x0=(1,−2)، الصف الأول 2−10=−8 والثاني 5−16=−11. السطر 38 يطبق ذلك.

![Analytical gradient](figures/worked-steps/step-04.png)

**موضع التنفيذ:** [lesson.R](lesson.R)، الأسطر 14–16، 33–38.

~~~r
# Matrix calculus: gradient of f(x) = x^T A x is (A + A^T) x
f <- function(x) {
  as.numeric(t(x) %*% A %*% x)
~~~

### الخطوة 5 — التدرج العددي

اكتب f(x1,x2)=x1²+5x1x2+4x2². عند (1,−2) قيمتها 7. نزيح المركبة الأولى ±h فقط؛ الفرق يصبح −16h ومن ثم نقسم على 2h للحصول على −8. بإزاحة المركبة الثانية تحصل −11. السطور 19–31 تنشئ e صفراً ثم تضبط e[i]=h وتكرر العملية.

![Central finite differences](figures/worked-steps/step-05.png)

**موضع التنفيذ:** [lesson.R](lesson.R)، الأسطر 19–31.

~~~r
num_grad <- function(f, x, h = 1e-6) { # central differences
  g <- numeric(length(x))

  # Perturb one coordinate at a time to isolate its partial derivative.
  for (i in seq_along(x)) {
    e <- numeric(length(x))
    e[i] <- h
    # Central differences compare both directions to approximate the derivative.
    g[i] <- (f(x + e) - f(x - e)) / (2 * h)
  }

  g
}
~~~

## النتائج الفعلية

من جذر المجلد شغّل:

~~~sh
Rscript --vanilla run_lesson.R 12
~~~

~~~text
[1] "2-Norm: 5.46498570421904"
[1] "Frobenius Norm: 5.47722557505166"
[1] "1-Norm: 7 | Infinity-Norm: 6"
[1] "Numerical gradient:"
[1]  -8 -11
[1] "Analytical gradient (A + A^T) x:"
[1]  -8 -11
~~~

## اختبر فهمك

1. أي معيار هو أكبر مجموع أعمدة؟
2. ماذا يحدث إن كان h كبيراً؟
3. لماذا لا يكفي A x للتدرج هنا؟

<details>
<summary>الإجابات (بعد المحاولة)</summary>

1. معيار 1.
2. لدالتنا التربيعية يعطي الفرق المركزي المشتقة الدقيقة جبرياً لأي h غير صفري، لكن في الدوال غير التربيعية قد يقلّ تقريب المشتقة دقةً عند h كبير. وفي الحساب العشري قد يسبّب h الصغير جداً فقدان الدقة.
3. لأن A ليست متناظرة، والصيغة العامة (A+Aᵀ)x.

</details>

## رسوم إضافية من الدرس

![رسم توضيحي إضافي figure-01](figures/figure-01.png)
