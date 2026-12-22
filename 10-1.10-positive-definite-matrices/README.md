# الدرس 10 | المصفوفات موجبة التعيين | Positive Definite Matrices

## الفكرة قبل الكود

لمصفوفة متناظرة A نقول إنها موجبة التعيين إذا كان xᵀAx>0 لكل متجه غير صفري. تخيّل سطح طاقة له قيمة موجبة في كل اتجاه؛ هذه الخاصية مهمة في التحسين والتباين وتحليل Cholesky.

## المثال خطوة بخطوة

### الخطوة 1 — تحقق من التناظر

المثال في السطر 28 متناظر. الدالة is_symmetric (5–7) تختبر جميع عناصر الفرق A−Aᵀ ضمن سماحية 1e−10. إذا لم يكن متناظراً ترجع is_positive_definite القيمة FALSE مباشرةً.

![Symmetry check](figures/worked-steps/step-01.png)

**موضع التنفيذ:** [lesson.R](lesson.R)، الأسطر 5–13، 28.

~~~r
is_symmetric <- function(A, tol = 1e-10) {
  all(abs(A - mat_transpose(A)) < tol)
}

is_positive_definite <- function(A, tol = 1e-10) {
  # Sylvester's criterion here assumes a symmetric matrix.
  if (!is_symmetric(A)) {
    return(FALSE)
  }
~~~

### الخطوة 2 — اختبر المحددات الرئيسية

معيار سيلفستر يطلب المحددات الرئيسية المتقدمة: أولاً A[1:1,1:1] ثم A[1:2,1:2]. كلّها موجبة. في الكود نطلب عملياً أن يتجاوز المحدد السماحية المطلقة tol؛ لذا قد يرفض مصفوفة موجبة التعيين ذات محدد صغير جداً. الحلقة في السطور 17–23 تفحصها واحداً واحداً، وتطبع السطور 31–34 القيم 2 و3.

$$
\Delta_1=2,\qquad\Delta_2=2\cdot2-(-1)^2=3
$$

![Sylvester's criterion](figures/worked-steps/step-02.png)

**موضع التنفيذ:** [lesson.R](lesson.R)، الأسطر 15–25، 31–34.

~~~r
  n <- nrow(A)

  # Check every leading principal minor, not only the full determinant.
  for (k in 1:n) {
    # Every leading principal minor must be positive within the numerical tolerance.
    if (mat_det(A[1:k, 1:k, drop = FALSE]) <= tol) {
      return(FALSE)
    }
  }

  TRUE
~~~

### الخطوة 3 — تحقق من القيم الذاتية

اتجاه (1,−1) يتمدد بمعامل 3، و(1,1) بمعامل 1. القيم الذاتية موجبة؛ يؤكد eigen_sym في السطر 36 الشرط. أيضاً xᵀAx=2x₁²−2x₁x₂+2x₂²=x₁²+x₂²+(x₁−x₂)²، وهو موجب لكل x غير صفري.

![Eigenvalue confirmation](figures/worked-steps/step-03.png)

**موضع التنفيذ:** [lesson.R](lesson.R)، الأسطر 35–36.

~~~r
print("Eigenvalues (all > 0):")
print(eigen_sym(A)$values)
~~~

### الخطوة 4 — مثال مضاد

B متناظرة لكن محددها 1−4=−3. عند x=(1,−1) نحصل على Bx=(−1,1) وبالتالي xᵀBx=−2؛ إذن ليست موجبة التعيين. السطر 40 يعطي FALSE.

![Counterexample: an indefinite matrix](figures/worked-steps/step-04.png)

**موضع التنفيذ:** [lesson.R](lesson.R)، الأسطر 38–40.

~~~r
B <- matrix(c(1, 2, 2, 1), nrow = 2) # eigenvalues 3 and -1

print(paste("Is [1 2; 2 1] Positive Definite?", is_positive_definite(B)))
~~~

## النتائج الفعلية

من جذر المجلد شغّل:

~~~sh
Rscript --vanilla run_lesson.R 10
~~~

~~~text
[1] "Is Matrix Positive Definite? TRUE"
[1] "Leading principal minors:"
[1] 2 3
[1] "Eigenvalues (all > 0):"
[1] 3 1
[1] "Is [1 2; 2 1] Positive Definite? FALSE"
~~~

## اختبر فهمك

1. هل تناظر المصفوفة يكفي؟
2. لماذا لا نتحقق من المحدد الكامل فقط؟
3. إذا كانت إحدى القيم الذاتية صفرًا هل هي موجبة التعيين؟

<details>
<summary>الإجابات (بعد المحاولة)</summary>

1. لا، مثال B مضاد.
2. يجب أن تكون جميع المحددات الرئيسية المتقدمة موجبة.
3. لا؛ يلزم أن تكون جميعها أكبر من صفر.

</details>

## رسوم إضافية من الدرس

![رسم توضيحي إضافي figure-01](figures/figure-01.png)
