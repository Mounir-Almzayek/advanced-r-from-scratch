# تثبيت بيئة دروس Advanced R

فك ضغط الحزمة كاملة قبل التشغيل. الملفات مستقلة عن المستودع؛ تستنسخ الدروس من GitHub مباشرة. لا يلزم حساب GitHub ولا تثبيت حزم R إضافية للدروس الـ25 (Base R).

## تشغيل الحزمة
- **Windows 11 x64:** افتح Install-Windows.bat. يحتاج Windows Package Manager (App Installer) إن كانت برامج مفقودة. إذا منع PowerShell تشغيل السكربت بناء على سياسة جهازك، لا تعطل سياسة الحماية؛ اطلب من مسؤول الجهاز السماح به أو ثبّت البرامج يدوياً من الروابط الرسمية.
- **macOS 11+ (Intel أو Apple Silicon):** افتح Install-macOS.command. إذا فقد الملف صلاحية التنفيذ عند فك الضغط، افتح Terminal في مجلد الحزمة واكتب `chmod +x Install-macOS.command` ثم `./Install-macOS.command`. إن ظهرت نافذة Apple Command Line Tools لتثبيت Git، أكملها ثم أعد تشغيل الملف. في macOS 11–14، يعرض السكربت تحذيراً قبل استخدام إصدارات أقدم متوافقة. الأفضل تحديث النظام إذا أمكن. لا يحتاج Homebrew. على macOS 15 فأحدث، يراجع بصمات حزم R وRStudio الحديثة قبل التثبيت، ثم يفحص التوقيع عبر أدوات Apple. إذا كانت RStudio مفتوحة، أغلقها بصورة طبيعية وأعد تشغيل المثبّت لضمان وصول متغيرات البيئة للنافذة الجديدة.
- **Linux x86_64:** افتح Terminal داخل مجلد الحزمة وشغّل `bash Install-Linux.sh`. يدعم Ubuntu 22.04/24.04/26.04، Debian 13، Mint 21/22، Fedora، وRHEL 9/10 والتوزيعات المتوافقة معها. يلزم سطح مكتب رسومي وsudo عند تثبيت البرامج. غير مدعوم آلياً: Linux ARM وأي إصدار غير مدرج، أو Windows ARM/Windows 10. يمكن استخدام R وGit بشكل منفصل إذا لم تتوفر RStudio Desktop.

لا تشغّل السكربت كاملاً بصلاحيات root أو sudo. عند الحاجة، سيطلب المثبّت الرسمي الصلاحيات الخاصة به. لا يجري السكربت ترقية شاملة أو حذف برامج موجودة أو تعطيل حماية النظام.

## النتيجة
- يتأكد من Git وR وRStudio ويثبت المفقود فقط.
- يضع المستودع في مجلد سطح المكتب الحقيقي تحت اسم advanced-r-from-scratch.
- لا يكتب فوق تعديلات الطالب: يترك الفروع الأخرى والملفات المعدلة والمجلدات المتعارضة دون مساس. يحدث checkout نظيفاً فقط بطريقة fast-forward.
- ينشئ Advanced-R.Rproj إذا لم يكن موجوداً ويضيفه إلى استثناء Git المحلي؛ لا يعدل المستودع البعيد.
- يشغل اختبار R عددي صغير، ثم يحدد مسار R المطابق ويضبط RSTUDIO_WHICH_R وPATH لجلسة RStudio التي يفتحها. في Windows يضيف مسارات الأدوات اللازمة إلى PATH للمستخدم دون حذف المسارات الأخرى. لا يغير R_HOME العام أو إعدادات RStudio القديمة. إذا كانت لديك جلسة RStudio مفتوحة أو اختيار سابق لنسخة R، أغلقها أولاً؛ إن ظهر اختيار النسخة، اختر المسار المطبوع في السجل. للتحقق داخل Console اكتب `R.home(); R.version.string; stopifnot(abs(det(matrix(c(4,2,7,6),2,byrow=TRUE))-10)<1e-10)`. يمكن في Console كتابة `source("run_all.R")` لتشغيل جميع الدروس؛ هذا يولّد ملفات results وقد يستبدل المخرجات السابقة، لذا لا ينفذه المثبّت تلقائياً.
- إذا فشل التثبيت، اقرأ الرسالة وأعد التشغيل بعد حل المشكلة؛ لا يعيد عادة تثبيت الأدوات المكتشفة.

## التسجيل
Windows: %LOCALAPPDATA%\Advanced-R-Setup\setup.log
macOS: ~/Library/Logs/advanced-r-setup.log و ~/Library/Logs/advanced-r-rstudio.log
Linux: ~/.local/state/advanced-r-setup.log

## المصادر الرسمية
- R: https://cran.r-project.org/
- RStudio: https://docs.posit.co/ide/user/download.html
- إصدارات macOS المتوافقة: https://docs.posit.co/supported-versions/rstudio.html
- Git: https://git-scm.com/
- WinGet: https://learn.microsoft.com/windows/package-manager/winget/
- الدروس: https://github.com/Mounir-Almzayek/advanced-r-from-scratch

تاريخ مراجعة روابط التثبيت: 24 ديسمبر 2026. الإصدارات القديمة لا تتلقى بالضرورة تحديثات حديثة؛ المثبّت لا يتجاوز توقيع Apple أو Gatekeeper. الاختبارات العملية على جهاز جديد تختلف عن اختبار السكربت: لا يوجد ضمان شامل لكل إعدادات الأنظمة.
