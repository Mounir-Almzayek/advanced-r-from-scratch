# الدرس 08 | الجداء الداخلي والإسقاط المتعامد | Inner Products & Projections

## الفكرة قبل الكود

الجداء الداخلي يقيس توافق اتجاهين مع أخذ طوليهما في الحسبان؛ ولحساب الزاوية نطبّعه بقسمة الجداء على حاصل ضرب الطولين. الإسقاط المتعامد يجيب: ما أقرب نقطة إلى متجه معيّن داخل فضاء الأعمدة؟ الفرق بين المتجه وإسقاطه عمودي على ذلك الفضاء.

## المثال خطوة بخطوة

### الخطوة 1 — احسب الجداء والطول

في السطور 2–7 نضرب كل عنصر بنظيره: 4+10+18=32. طول x هو جذر جمع مربعاته: √(1+4+9)=√14≈3.741657.

![Dot product and norm](figures/worked-steps/step-01.png)

**موضع التنفيذ:** [lesson.R](lesson.R)، الأسطر 2–7.

~~~r
x <- c(1, 2, 3)
y <- c(4, 5, 6)
inner_prod <- dot(x, y)

print(paste("Inner product <x, y>:", inner_prod))
print(paste("Norm ||x||:", sqrt(dot(x, x))))
~~~

### الخطوة 2 — استخرج الزاوية

طول المتجه الثاني هو الجذر التربيعي لـ77. الجداء الداخلي والطولان ثلاثة **أعداد مستقلة**، وليسوا متجهاً جديداً. نحسب جيب تمام الزاوية أولاً:

$$
\cos\theta=\frac{32}{\sqrt{14}\,\sqrt{77}}\approx0.9746318462
$$

ثم تعيد الدالة `acos()` الزاوية بالراديان (حوالي 0.2257). لتحويلها إلى درجات نضربها في `180 / pi`:

$$
\theta=\arccos(0.9746318462)\times\frac{180}{\pi}\approx12.9332^\circ
$$

يمثّل الرسم الزاوية الحقيقية بين الاتجاهين داخل المستوى الذي يولّدانه في الفضاء ثلاثي الأبعاد، وليس إسقاطاً اختيارياً على محوري الإحداثيات.

![Angle from dot product](figures/worked-steps/step-02.png)

**موضع التنفيذ:** [lesson.R](lesson.R)، الأسطر 8–11.

~~~r
print(paste(
  "Angle between x and y (degrees):",
  round(acos(inner_prod / (sqrt(dot(x, x)) * sqrt(dot(y, y)))) * 180 / pi, 4)
))
~~~

### الخطوة 3 — فضاء كامل

لأن محدد A يساوي 1، عموداها يمتدان لكل R². أي متجه b=(2,3) موجود أصلاً في الفضاء فلا يتغير بالإسقاط. السطور 22–26 تطبق الدالة.

![Full-space projection](figures/worked-steps/step-03.png)

**موضع التنفيذ:** [lesson.R](lesson.R)، الأسطر 21–26.

~~~r
# Original example: A is 2x2 and invertible, so Col(A) = R^2 and proj(b) = b
A <- matrix(c(1, 0, 1, 1), nrow = 2)
b <- c(2, 3)

print("Projection of b onto Col(A) [2x2 case, equals b]:")
print(proj_onto_colspace(A, b)$proj)
~~~

### الخطوة 4 — كوّن النظام العمودي

في المثال الثاني A3 عموداها (1,0,1) و(0,1,1). نحصل على AᵀA=[[2,1],[1,2]] وAᵀb=(5,6). نحل 2c1+c2=5 وc1+2c2=6، فتكون c=(4/3,7/3). الدالة تبني مصفوفة الإسقاط P، ثم تضربها في b؛ وهذه طريقة مكافئة للحل عندما تكون الأعمدة مستقلة خطياً (كما في المثالين).

$$
P=A(A^TA)^{-1}A^T
$$

![Normal equations for the plane](figures/worked-steps/step-04.png)

**موضع التنفيذ:** [lesson.R](lesson.R)، الأسطر 14–18، 29–35.

~~~r
proj_onto_colspace <- function(A, b) {
  At <- mat_transpose(A)
  # The projection gives the closest vector in the column space when the columns are independent.
  P <- mat_mult(mat_mult(A, mat_inverse(mat_mult(At, A))), At)
  list(P = P, proj = mat_mult(P, b))
~~~

### الخطوة 5 — أعد المتجه إلى المستوى

إسقاط b3 هو A3c؛ الإحداثية الثالثة مجموع أول اثنتين، لأن كل نقطة في هذا المستوى تحقق z=x+y. الناتج 1.333333 و2.333333 و3.666667.

![Recover projected point](figures/worked-steps/step-05.png)

**موضع التنفيذ:** [lesson.R](lesson.R)، الأسطر 35–38.

~~~r
res <- proj_onto_colspace(A3, b3)

print("Projection of b3 onto the plane Col(A3):")
print(res$proj)
~~~

### الخطوة 6 — تحقق من الباقي

الباقي r=(-1/3,-1/3,1/3). جداؤه الداخلي مع العمود الأول −1/3+1/3=0، ومع الثاني كذلك. إذا أعدنا إسقاط متجه موجود في المستوى فلن يتغير، لذا P²=P. السطران 44 و46 يتحققان من الشرطين.

![Residual perpendicular to the plane](figures/worked-steps/step-06.png)

**موضع التنفيذ:** [lesson.R](lesson.R)، الأسطر 41–46.

~~~r
resid <- b3 - res$proj

print("Residual is orthogonal to the columns (A^T r = 0):")
print(round(mat_mult(mat_transpose(A3), resid), 12))
print("P is idempotent (P^2 = P)?")
print(isTRUE(all.equal(mat_mult(res$P, res$P), res$P)))
~~~

## النتائج الفعلية

من جذر المجلد شغّل:

~~~sh
Rscript --vanilla run_lesson.R 08
~~~

~~~text
[1] "Inner product <x, y>: 32"
[1] "Norm ||x||: 3.74165738677394"
[1] "Angle between x and y (degrees): 12.9332"
[1] "Projection of b onto Col(A) [2x2 case, equals b]:"
     [,1]
[1,]    2
[2,]    3
[1] "Projection of b3 onto the plane Col(A3):"
         [,1]
[1,] 1.333333
[2,] 2.333333
[3,] 3.666667
[1] "Residual is orthogonal to the columns (A^T r = 0):"
     [,1]
[1,]    0
[2,]    0
[1] "P is idempotent (P^2 = P)?"
[1] TRUE
~~~

## اختبر فهمك

1. ماذا يعني الجداء الداخلي 32؟
2. لماذا b3 تغير بعكس b؟
3. ما خاصية الباقي؟

<details>
<summary>الإجابات (بعد المحاولة)</summary>

1. يدل على توافق اتجاهين، لكن الزاوية تحتاج كذلك طولي المتجهين.
2. لأن b3 ليس في مستوى z=x+y، بينما b داخل فضاء كامل.
3. عمودي على جميع أعمدة A3.

</details>

## رسوم إضافية من الدرس

![رسم توضيحي إضافي figure-01](figures/figure-01.png)
