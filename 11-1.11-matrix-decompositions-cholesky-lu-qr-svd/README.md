# الدرس 11 | تحليلات المصفوفات | Matrix Decompositions

## الفكرة قبل الكود

نحوّل المصفوفة إلى عوامل أبسط لتسهيل الحلول والاستقرار العددي. Cholesky خاص بالمصفوفات المتناظرة موجبة التعيين؛ LU يوثّق الحذف الغاوسي؛ QR يفصل الاتجاهات المتعامدة عن معاملات المزج؛ SVD يصف التمدد على محاور متعامدة. نستخدم هنا خوارزميات تعليمية وليست بدائل عددية عامة: نفترض أن المدخلات مناسبة لكل تحليل، بما فيها عدم انعدام محاور LU وQR.

## المثال خطوة بخطوة

### الخطوة 1 — Cholesky: بداية التحليل

المصفوفة A في السطر 2. نبدأ R صفراً (7). عند j=1 لا توجد مساهمات سابقة، لذا s=4، والجذر 2 (11–18). باقي عناصر الصف الأول حسب صيغة 22: 6 و−8.

![Cholesky: first row](figures/worked-steps/step-01.png)

**موضع التنفيذ:** [lesson.R](lesson.R)، الأسطر 2–22.

~~~r
A <- matrix(c(4, 12, -16, 12, 37, -43, -16, -43, 98), nrow = 3)

# 1. Cholesky: A = R^T R, R upper-triangular (same convention as base chol())
cholesky <- function(A) {
  n <- nrow(A)
  R <- matrix(0, n, n)

~~~

بقية التنفيذ في الأسطر 9–22 من الملف المرتبط أعلاه.

### الخطوة 2 — Cholesky: الصف الثاني

عند j=2 نطرح مساهمة R12² من 37؛ s=1. ثم R23=(−43−6×(−8))/1=5. لا نعيد حساب الصف الأول؛ نستخدم القيم المكتشفة سابقاً.

![Cholesky: second row](figures/worked-steps/step-02.png)

**موضع التنفيذ:** [lesson.R](lesson.R)، الأسطر 9–24.

~~~r
  for (j in 1:n) {
    # Subtract earlier column contributions to obtain the new diagonal entry.
    s <- A[j, j] - sum(R[seq_len(j - 1), j]^2)

    # A nonpositive value violates the positive-definiteness requirement.
    if (s <= 0) {
      stop("Matrix is not positive definite")
    }

    R[j, j] <- sqrt(s)

    if (j < n) {
      for (k in (j + 1):n) {
        R[j, k] <- (A[j, k] - sum(R[seq_len(j - 1), j] * R[seq_len(j - 1), k])) / R[j, j]
      }
    }
~~~

### الخطوة 3 — Cholesky: الصف الثالث

عند j=3 تُطرح المساهمتان 64 و25. جذر 9=3؛ اكتمل R مثلثياً علوياً. السطر 35 يعيد المصفوفة الأصلية باستخدام RᵀR. لو كان s≤0 يتوقف الكود عند 14–16.

![Cholesky: finish and verify](figures/worked-steps/step-03.png)

**موضع التنفيذ:** [lesson.R](lesson.R)، الأسطر 9–35.

~~~r
  for (j in 1:n) {
    # Subtract earlier column contributions to obtain the new diagonal entry.
    s <- A[j, j] - sum(R[seq_len(j - 1), j]^2)

    # A nonpositive value violates the positive-definiteness requirement.
    if (s <= 0) {
      stop("Matrix is not positive definite")
~~~

بقية التنفيذ في الأسطر 16–35 من الملف المرتبط أعلاه.

### الخطوة 4 — LU: اختيار المحور والحذف الأول

تبدأ U=A و L=P=I (40–42). أكبر قيمة مطلقة في العمود الأول هي −16؛ نبدّل الصف الأول والثالث ونوثّق ذلك في P. معاملات الحذف 12/(−16)=−3/4 و4/(−16)=−1/4 تُخزّن في L. ينتج الصف الثاني (0,4.75,30.5) والثالث (0,1.25,8.5).

![LU: first pivot and elimination](figures/worked-steps/step-04.png)

**موضع التنفيذ:** [lesson.R](lesson.R)، الأسطر 38–60.

~~~r
lu_decomp <- function(A) {
  n <- nrow(A)
  U <- A
  L <- diag(n)
  P <- diag(n)

  for (k in 1:(n - 1)) {
~~~

بقية التنفيذ في الأسطر 45–60 من الملف المرتبط أعلاه.

### الخطوة 5 — LU: الحذف الثاني

المحور الثاني 19/4 أكبر من 5/4 فلا نبدّل. معامل الحذف 5/19، والخانة الأخيرة 17/2−(5/19)(61/2)=9/19. L تحت قطرها [−3/4,−1/4,5/19]، وقطرها واحد. السطر 74 يتحقق أن PA=LU.

![LU: second pivot](figures/worked-steps/step-05.png)

**موضع التنفيذ:** [lesson.R](lesson.R)، الأسطر 44–74.

~~~r
  for (k in 1:(n - 1)) {
    # Record pivot row swaps in the permutation matrix P.
    p <- which.max(abs(U[k:n, k])) + k - 1

    if (p != k) {
      U[c(k, p), ] <- U[c(p, k), ]
      P[c(k, p), ] <- P[c(p, k), ]
~~~

بقية التنفيذ في الأسطر 51–74 من الملف المرتبط أعلاه.

### الخطوة 6 — QR: تطبيع الأعمدة

الدالة qr_gs من الدرس 09 تستخدم Gram–Schmidt. العمود الأول طوله √(16+144+256)=√416، نقسمه على طولـه. بعد طرح إسقاطه من الأعمدة اللاحقة وتطبيعها ينتج Q المتعامد وR المثلثية، وقيم R11≈20.39608 وR22≈3.858058 وR33≈0.4574957. السطر 84 يثبت QᵀQ=I.

![QR: normalize first column](figures/worked-steps/step-06.png)

**موضع التنفيذ:** [lesson.R](lesson.R)، الأسطر 76–84.

~~~r
# 3. QR (Gram-Schmidt, defined in 1.9)
qr_A <- qr_gs(A)

print("QR Q matrix:")
print(qr_A$Q)
print("QR R matrix:")
print(qr_A$R)
print("Check Q^T Q = I:")
print(round(mat_mult(mat_transpose(qr_A$Q), qr_A$Q), 10))
~~~

### الخطوة 7 — SVD: الجداء ثم القيم المفردة

السطر 88 يحسب AᵀA ويستخرج قيمه الذاتية. قيم σ هي جذور القيم الذاتية غير السالبة (90). الأعمدة V هي المتجهات الذاتية؛ U_i=A v_i/σ_i (92)، وهي صيغة تفترض القيم المفردة غير الصفرية كما في المثال. القيم المعروضة في الرسم هي σ وليست λ، وطريقة AᵀA قد تضخّم مشكلات الدقة عندما تكون المصفوفة قريبة من التفرد. ثم يعيد U diag(σ) Vᵀ المصفوفة الأصلية (101).

![SVD: singular values from AᵀA](figures/worked-steps/step-07.png)

**موضع التنفيذ:** [lesson.R](lesson.R)، الأسطر 86–101.

~~~r
# 4. SVD via the eigen-decomposition of A^T A: A = U diag(d) V^T
svd_scratch <- function(A) {
  e <- eigen_sym(mat_mult(mat_transpose(A), A))
  # Singular values are the square roots of the eigenvalues of A-transpose times A.
  d <- sqrt(pmax(e$values, 0))
  V <- e$vectors
  U <- mat_mult(A, V) %*% diag(1 / d, length(d)) # u_i = A v_i / d_i
  list(d = d, u = U, v = V)
}

svd_A <- svd_scratch(A)

print("SVD Singular Values:")
print(svd_A$d)
print("Check U D V^T = A:")
print(round(mat_mult(mat_mult(svd_A$u, diag(svd_A$d)), mat_transpose(svd_A$v)), 8))
~~~

## النتائج الفعلية

من جذر المجلد شغّل:

~~~sh
Rscript --vanilla run_lesson.R 11
~~~

~~~text
[1] "Cholesky R:"
     [,1] [,2] [,3]
[1,]    2    6   -8
[2,]    0    1    5
[3,]    0    0    3
[1] "Check R^T R = A:"
     [,1] [,2] [,3]
[1,]    4   12  -16
[2,]   12   37  -43
[3,]  -16  -43   98
[1] "LU - L:"
      [,1]      [,2] [,3]
[1,]  1.00 0.0000000    0
[2,] -0.75 1.0000000    0
[3,] -0.25 0.2631579    1
[1] "LU - U:"
     [,1]   [,2]       [,3]
[1,]  -16 -43.00 98.0000000
[2,]    0   4.75 30.5000000
[3,]    0   0.00  0.4736842
[1] "Check P A = L U:"
[1] TRUE
[1] "QR Q matrix:"
           [,1]      [,2]        [,3]
[1,]  0.1961161 0.1694754  0.96582428
[2,]  0.5883484 0.7676240 -0.25416428
[3,] -0.7844645 0.6180869  0.05083286
[1] "QR R matrix:"
         [,1]      [,2]         [,3]
[1,] 20.39608 57.854260 -105.3143646
[2,]  0.00000  3.858058   24.8530745
[3,]  0.00000  0.000000    0.4574957
[1] "Check Q^T Q = I:"
     [,1] [,2] [,3]
[1,]    1    0    0
[2,]    0    1    0
[3,]    0    0    1
[1] "SVD Singular Values:"
[1] 123.47723179  15.50396323   0.01880498
[1] "Check U D V^T = A:"
     [,1] [,2] [,3]
[1,]    4   12  -16
[2,]   12   37  -43
[3,]  -16  -43   98
~~~

## اختبر فهمك

1. ما الفرق بين R في Cholesky و R في QR؟
2. لماذا نخزّن L؟
3. ما العلاقة بين القيم المفردة وقيم AᵀA الذاتية؟

<details>
<summary>الإجابات (بعد المحاولة)</summary>

1. Cholesky يعطي A=RᵀR؛ QR يعطي A=QR.
2. لتوثيق معاملات الحذف وإعادة بناء PA.
3. القيمة المفردة جذر القيمة الذاتية غير السالبة.

</details>

## رسوم إضافية من الدرس

![رسم توضيحي إضافي figure-01](figures/figure-01.png)

![رسم توضيحي إضافي figure-02](figures/figure-02.png)
