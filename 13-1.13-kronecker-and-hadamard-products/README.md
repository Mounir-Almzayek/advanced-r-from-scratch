# الدرس 13 | ضرب Kronecker وضرب Hadamard

## الفكرة قبل الكود

Hadamard يضرب كل خانة بنظيرتها ويحافظ على الأبعاد، ويتطلب مصفوفتين لهما الأبعاد نفسها. Kronecker يحوّل كل خانة من A إلى كتلة تساوي تلك الخانة مضروبة بكل B؛ لذلك يكبر حجم المصفوفة.

## المثال خطوة بخطوة

### الخطوة 1 — حدد الشكل

السطران 2–3 يبنيان A وB عمودياً. p=q=2 في السطرين 6–7. السطر 9 يخصص K من 4 صفوف و4 أعمدة، لأن كل خانة من A تتحول إلى 2×2.

![Input matrices](figures/worked-steps/step-01.png)

**موضع التنفيذ:** [lesson.R](lesson.R)، الأسطر 2–9.

~~~r
A <- matrix(1:4, nrow = 2)
B <- matrix(c(0, 5, 6, 0), nrow = 2)

kron <- function(A, B) { # block (i,j) = A[i,j] * B
  p <- nrow(B)
  q <- ncol(B)
  # Each element of A generates a block with the dimensions of B.
  K <- matrix(0, nrow(A) * p, ncol(A) * q)
~~~

### الخطوة 2 — املأ الكتلة الأولى

الحلقتان 11–12 تمران على كل خانة A[i,j]. النقاط في الرسم تعني خلايا لم تُملأ بعد، وقيمتها الفعلية صفر نتيجة تهيئة K. حدود الصفوف (i−1)p+1 إلى ip، وحدود الأعمدة (j−1)q+1 إلى jq. عند i=j=1 نضع B في أعلى اليسار.

![Kronecker: first block](figures/worked-steps/step-02.png)

**موضع التنفيذ:** [lesson.R](lesson.R)، الأسطر 11–14.

~~~r
  for (i in 1:nrow(A)) {
    for (j in 1:ncol(A)) {
      # The index ranges place each block without overlap.
      K[((i - 1) * p + 1):(i * p), ((j - 1) * q + 1):(j * q)] <- A[i, j] * B
~~~

### الخطوة 3 — الكتلتان العلويتان

الخانة A[1,2]=3. نضرب كل B بثلاثة، ونضعه أعلى اليمين في الأعمدة 3–4. الصفوف لا تتغير لأن i بقي 1.

![Kronecker: finish top blocks](figures/worked-steps/step-03.png)

**موضع التنفيذ:** [lesson.R](lesson.R)، الأسطر 11–14.

~~~r
  for (i in 1:nrow(A)) {
    for (j in 1:ncol(A)) {
      # The index ranges place each block without overlap.
      K[((i - 1) * p + 1):(i * p), ((j - 1) * q + 1):(j * q)] <- A[i, j] * B
~~~

### الخطوة 4 — أكمل الصف السفلي

عند i=2 ننتقل إلى الصفوف 3–4، ونملأ يسارها بضعف B ويمينها بأربعة أضعافه. السطر 18 يعيد K.

![Kronecker: bottom blocks](figures/worked-steps/step-04.png)

**موضع التنفيذ:** [lesson.R](lesson.R)، الأسطر 11–18.

~~~r
  for (i in 1:nrow(A)) {
    for (j in 1:ncol(A)) {
      # The index ranges place each block without overlap.
      K[((i - 1) * p + 1):(i * p), ((j - 1) * q + 1):(j * q)] <- A[i, j] * B
    }
  }

  K
~~~

### الخطوة 5 — Hadamard: خانة بخانة

الدالة mat_hadamard من الدرس 02 تضرب كل خانة بنظيرتها. في السطر 23 نحصل على مصفوفة 2×2؛ لا تتكون أي كتل ولا نجمع عناصر، بخلاف ضرب المصفوفات التقليدي.

![Hadamard product](figures/worked-steps/step-05.png)

**موضع التنفيذ:** [lesson.R](lesson.R)، الأسطر 21–28.

~~~r
kron_prod <- kron(A, B)
# Hadamard multiplication preserves dimensions, unlike the Kronecker product.
hadamard_prod <- mat_hadamard(A, B)

print("Kronecker Product:")
print(kron_prod)
print("Hadamard Product:")
print(hadamard_prod)
~~~

## النتائج الفعلية

من جذر المجلد شغّل:

~~~sh
Rscript --vanilla run_lesson.R 13
~~~

~~~text
[1] "Kronecker Product:"
     [,1] [,2] [,3] [,4]
[1,]    0    6    0   18
[2,]    5    0   15    0
[3,]    0   12    0   24
[4,]   10    0   20    0
[1] "Hadamard Product:"
     [,1] [,2]
[1,]    0   18
[2,]   10    0
~~~

## اختبر فهمك

1. ما أبعاد Kronecker لو كانت A 3×2 وB 2×4؟
2. ما الكتلة الناتجة من A[2,1]؟
3. لماذا Hadamard لا يحتاج حلقة ثالثة؟

<details>
<summary>الإجابات (بعد المحاولة)</summary>

1. 6×8.
2. 2B، في الصفوف 3–4 والأعمدة 1–2.
3. لا يوجد جمع على بعد وسيط؛ نضرب عناصر متناظرة فقط.

</details>

## رسوم إضافية من الدرس

![رسم توضيحي إضافي figure-01](figures/figure-01.png)
