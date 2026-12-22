# الدرس 09 | القيم والمتجهات الذاتية والتحليل القطري | Eigenvalues & QR

## الفكرة قبل الكود

ابحث عن متجه غير صفري يعاد إلى الخط نفسه عندما تضربه المصفوفة. قد يتغير طوله أو ينعكس، أو يصبح صفراً إذا كانت القيمة الذاتية صفرًا. معامل الضرب هو القيمة الذاتية. خوارزمية QR تفصل المصفوفة إلى اتجاهات متعامدة وعامل مثلثي، ثم تعيد ترتيب العوامل حتى تقترب من مصفوفة قطرية في المثال المتناظر هنا. لا يضمن تكرار QR غير المزاح التقارب لكل مصفوفة، ودالة التطبيع التعليمية تفترض أعمدة مستقلة خطيًا.

## المثال خطوة بخطوة

### الخطوة 1 — افهم الاتجاهين الخاصين

المثال في السطر 52 هو A=[[2,1],[1,2]]. نتحقق يدوياً من أن الاتجاه (1,1) يتمدد ثلاث مرات، والاتجاه (−1,1) يبقى كما هو. القيم الذاتية 3 و1، والتطبيع يقسم كل اتجاه على √2.

![Two invariant directions](figures/worked-steps/step-01.png)

**موضع التنفيذ:** [lesson.R](lesson.R)، الأسطر 52–60.

~~~r
A <- matrix(c(2, 1, 1, 2), nrow = 2)
eig <- eigen_sym(A)

print("Eigenvalues:")
print(eig$values)
print("Eigenvectors:")
print(eig$vectors)
print("Check A v = lambda v for the first pair:")
print(cbind(Av = as.vector(A %*% eig$vectors[, 1]), lambda_v = eig$values[1] * eig$vectors[, 1]))
~~~

### الخطوة 2 — العمود الأول في QR

في qr_gs تُنسخ A إلى V (9). أول عمود v=(2,1)، نحسب طوله R11=√5 ثم نحصل على q1=(2,1)/√5. السطور 11–14 تنفذ ذلك.

![Gram–Schmidt: normalize](figures/worked-steps/step-02.png)

**موضع التنفيذ:** [lesson.R](lesson.R)، الأسطر 3–14.

~~~r
qr_gs <- function(A) {
  A <- as.matrix(A)
  m <- nrow(A)
  n <- ncol(A)
  Q <- matrix(0, m, n)
  R <- matrix(0, n, n)
  V <- A

  for (j in 1:n) {
    # Normalize the current direction to unit length before removing its projections.
    R[j, j] <- sqrt(sum(V[, j]^2))
    Q[, j] <- V[, j] / R[j, j]
~~~

### الخطوة 3 — اطرح الإسقاط

نحسب إسقاط العمود الثاني على q1: R12=(2+2)/√5=4/√5. نطرحه من العمود الثاني: (1,2)−(8/5,4/5)=(−3/5,6/5). طول الباقي 3/√5؛ q2=(−1,2)/√5. السطور 16–20 تزيل الإسقاط، و11–14 تطبع العمود الثاني.

![Gram–Schmidt: remove projection](figures/worked-steps/step-03.png)

**موضع التنفيذ:** [lesson.R](lesson.R)، الأسطر 11–20.

~~~r
  for (j in 1:n) {
    # Normalize the current direction to unit length before removing its projections.
    R[j, j] <- sqrt(sum(V[, j]^2))
    Q[, j] <- V[, j] / R[j, j]

    if (j < n) {
      for (k in (j + 1):n) {
        R[j, k] <- sum(Q[, j] * V[, k])
        # Subtracting the projection makes later columns orthogonal to the current direction.
        V[, k] <- V[, k] - R[j, k] * Q[, j]
~~~

### الخطوة 4 — كرر تبديل العوامل

لدينا Q=[(2,1)/√5, (−1,2)/√5] و R=[[√5,4/√5],[0,3/√5]]. الضرب بالترتيب المعكوس RQ يعطي A1=[[14/5,3/5],[3/5,6/5]]. تحويل تشابه يحفظ القيم الذاتية؛ السطر 37 يكرر التحديث، والسطر 39 يجمع مصفوفات Q. بعد التكرار الأول، حجم العناصر خارج القطر يساوي √2 × 3/5 ≈ 0.849. يتوقف عند بلوغ السماحية أو الحد الأقصى للتكرارات (34–46).

![First QR iteration](figures/worked-steps/step-04.png)

**موضع التنفيذ:** [lesson.R](lesson.R)، الأسطر 28–49.

~~~r
# QR algorithm for a SYMMETRIC matrix: A_{k+1} = R_k Q_k, eigenvectors = Q_1 Q_2 ... Q_k
eigen_sym <- function(A, tol = 1e-12, max_iter = 10000) {
  Ak <- as.matrix(A)
  n <- nrow(Ak)
  V <- diag(n)

  for (it in 1:max_iter) {
~~~

بقية التنفيذ في الأسطر 35–49 من الملف المرتبط أعلاه.

### الخطوة 5 — أعد بناء A

بعد التقارب تُرتّب القيم تنازلياً 3 ثم 1 (48–49). المتجهان الوحديان v1=(1,1)/√2 وv2=(−1,1)/√2. D قطرية، وV تحتوي المتجهات كأعمدة. حاصل VDVᵀ يعيد A كما يظهر في السطر 68. يمكن أن تنعكس إشارة أي متجه ذاتي دون تغيير صحة الحل.

![Diagonalization](figures/worked-steps/step-05.png)

**موضع التنفيذ:** [lesson.R](lesson.R)، الأسطر 48–49، 62–68.

~~~r
  ord <- order(diag(Ak), decreasing = TRUE)
  list(values = diag(Ak)[ord], vectors = V[, ord, drop = FALSE], iterations = it)
~~~

## النتائج الفعلية

من جذر المجلد شغّل:

~~~sh
Rscript --vanilla run_lesson.R 09
~~~

~~~text
[1] "Eigenvalues:"
[1] 3 1
[1] "Eigenvectors:"
          [,1]       [,2]
[1,] 0.7071068 -0.7071068
[2,] 0.7071068  0.7071068
[1] "Check A v = lambda v for the first pair:"
          Av lambda_v
[1,] 2.12132  2.12132
[2,] 2.12132  2.12132
[1] "Reconstructed A:"
     [,1] [,2]
[1,]    2    1
[2,]    1    2
~~~

## اختبر فهمك

1. لماذا لا يلزم أن يكون كل متجه ذاتياً؟
2. كيف نتحقق من أن القيمة 3 صحيحة؟
3. لماذا نكرر RQ وليس QR؟

<details>
<summary>الإجابات (بعد المحاولة)</summary>

1. عادةً يغير التحويل الاتجاه؛ المتجه الذاتي يحافظ على خط اتجاهه.
2. A(1,1)=(3,3).
3. QR يعيد A نفسها، أما RQ فيولد مصفوفة مشابهة، ويقترب من القطر في هذا المثال.

</details>

## رسوم إضافية من الدرس

![رسم توضيحي إضافي figure-01](figures/figure-01.png)
