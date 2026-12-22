# الدرس 07 | الرتبة والتعامد | Rank & Orthogonality

## الفكرة قبل الكود

الرتبة تخبرنا كم اتجاهاً مستقلاً تستطيع أعمدة المصفوفة إنتاجه. أما التعامد فيعني أن اتجاهين غير صفريين يصنعان زاوية 90 درجة؛ ومصفوفة الدوران تحفظ الأطوال والزوايا.

## المثال خطوة بخطوة

### الخطوة 1 — الرتبة: اختزال الصفوف

في السطر 2 تُملأ المصفوفة عمودياً، فتحصل على الصفين [1,3,5] و[2,4,6]. تستخدم mat_rank من الدرس 04: المحور الأول 2 بعد تبديل الصفين، ثم نطرح نصف الصف الأول من الثاني. الصف الثاني يصبح [0,1,2]؛ بقي محور ثانٍ يساوي 1، لذلك الرتبة 2. السطر 4 يطبعها.

![Rank: eliminate the first column](figures/worked-steps/step-01.png)

**موضع التنفيذ:** [lesson.R](lesson.R)، الأسطر 2–4.

~~~r
A <- matrix(c(1, 2, 3, 4, 5, 6), nrow = 2)

print(paste("Matrix Rank:", mat_rank(A)))
~~~

### الخطوة 2 — الجداء الداخلي

السطران 17–18 يحددان v1 وv2. يبدأ s=0 في السطر 7، ثم الحلقة 10–12 تضيف حاصل ضرب العنصرين المتناظرين في كل دورة. الضربات الثلاث كلها صفر، ومجموعها صفر؛ المتجهان متعامدان لأن كليهما غير صفري.

![Dot product: sum pairwise products](figures/worked-steps/step-02.png)

**موضع التنفيذ:** [lesson.R](lesson.R)، الأسطر 6–20.

~~~r
dot <- function(u, v) {
  s <- 0

  # The dot product measures directional alignment; zero means orthogonality for nonzero vectors.
  for (i in seq_along(u)) {
    s <- s + u[i] * v[i]
  }

  s
}

v1 <- c(1, 0, -1)
v2 <- c(0, 1, 0)

print(paste("Dot product (0 means orthogonal):", dot(v1, v2)))
~~~

### الخطوة 3 — مصفوفة الدوران

عند السطر 23 زاوية الدوران 30°. السطر 25 يبني Q بحيث العمود الأول طولُه واحد، وكذلك الثاني. الجداء الداخلي للعمودين (√3/2)(−1/2)+(1/2)(√3/2)=0.

![Rotation by 30°](figures/worked-steps/step-03.png)

**موضع التنفيذ:** [lesson.R](lesson.R)، الأسطر 22–25.

~~~r
# Orthogonal matrix check: Q^T Q = I
theta <- pi / 6
# The columns of the rotation matrix are orthogonal unit vectors.
Q <- matrix(c(cos(theta), sin(theta), -sin(theta), cos(theta)), nrow = 2) # rotation
~~~

### الخطوة 4 — اختبار التعامد

نقل Q يجعل الأعمدة صفوفاً (المدخل في الرسم هو Qᵀ، ونضربه في Q من الخطوة السابقة). ضرب Qᵀ في Q يعطي على القطر مربعي طول العمودين (3/4+1/4=1)، وخارج القطر جداءهما الداخلي (0). السطر 28 يقرب الناتج إلى 12 منزلة لتفادي بقايا الأعداد العشرية.

![Check orthogonality](figures/worked-steps/step-04.png)

**موضع التنفيذ:** [lesson.R](lesson.R)، الأسطر 27–28.

~~~r
print("Q^T Q (should be identity):")
print(round(mat_mult(mat_transpose(Q), Q), 12))
~~~

## النتائج الفعلية

من جذر المجلد شغّل:

~~~sh
Rscript --vanilla run_lesson.R 07
~~~

~~~text
[1] "Matrix Rank: 2"
[1] "Dot product (0 means orthogonal): 0"
[1] "Q^T Q (should be identity):"
     [,1] [,2]
[1,]    1    0
[2,]    0    1
~~~

## اختبر فهمك

1. لماذا الرتبة ليست 3؟
2. هل يمكن اعتبار المتجه الصفري اتجاهاً عمودياً هندسياً؟
3. كيف نتحقق أن Q يحفظ الأطوال؟

<details>
<summary>الإجابات (بعد المحاولة)</summary>

1. لأن عدد الصفوف 2، ولأن الاختزال أعطى محورين فقط.
2. الجداء يساوي صفراً لكن اتجاهه وزاويته غير معرفين.
3. QᵀQ=I، وبالتالي ||Qx||²=xᵀQᵀQx=||x||².

</details>

## رسوم إضافية من الدرس

![رسم توضيحي إضافي figure-01](figures/figure-01.png)
