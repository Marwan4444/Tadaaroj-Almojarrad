# Supabase: تسجيل التثبيت

التطبيق يرسل سجل التثبيت إلى `public.app_installations` عبر REST API مباشرةً،
بدون شاشة تسجيل دخول وبدون إنشاء Supabase Auth session. فشل الشبكة يترك آخر
قرار حظر محفوظًا محليًا ويعاد فحص السيرفر عند فتح التطبيق أو عودته للمقدمة.

## إعداد قاعدة Supabase

شغّل [supabase_installations_schema.sql](supabase_installations_schema.sql) في
SQL Editor. يفعّل الملف RLS ويمنح دور `anon` صلاحية `INSERT` على بيانات التثبيت
المسموح بها فقط. لا يستطيع التطبيق قراءة السجلات أو تغيير `status` أو
`block_reason`. يضيف الملف RPC باسم `get_installation_access` يعيد حالة الحظر
فقط، وRPC باسم `update_installation_display_name` لتصحيح اسم التثبيت، من دون منح
التطبيق صلاحية `SELECT` أو `UPDATE` على الجدول.

إذا كنت قد شغّلت ملف `supabase_usage_schema.sql` فقط، فهذا لا ينشئ الجدول الذي
يرسله التطبيق الحالي؛ شغّل ملف التثبيت المذكور أعلاه. الملف الخاص بأحداث الاستخدام
قديم وغير مستخدم حاليًا.

## إعداد البناء

في PowerShell، عرّف رابط المشروع ومفتاحًا عامًا واحدًا قبل بناء التطبيق:

```powershell
$env:TADAAROJ_SUPABASE_URL = 'https://YOUR_PROJECT.supabase.co'
$env:TADAAROJ_SUPABASE_PUBLISHABLE_KEY = 'sb_publishable_...'
./scripts/build_install_android.ps1
```

يمكن استخدام مفتاح `anon` القديم بدلًا منه:

```powershell
$env:TADAAROJ_SUPABASE_URL = 'https://YOUR_PROJECT.supabase.co'
$env:TADAAROJ_SUPABASE_ANON_KEY = 'eyJ...'
./scripts/build_install_android.ps1
```

وللتشغيل اليدوي:

```powershell
flutter run `
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co `
  --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_...
```

مفاتيح `publishable` و`anon` العامة مخصصة للعميل وتخضع لسياسات RLS. لا تضع
`service_role` أو `secret` key في Flutter. المفاتيح الجديدة من نوع `sb_publishable`
ترسل في `apikey` فقط؛ مفتاح `anon` القديم يُرسل أيضًا كـ Bearer JWT.

## ما يرسله التطبيق

ينتظر التطبيق حتى يحفظ المستخدم الاسم المطلوب قبل إنشاء سجل التثبيت، لذلك لا
يرسل اسمًا فارغًا. عند أول إرسال ناجح، يرفع `install_id` والاسم والمنصة والشركة
والموديل وإصدار النظام والتطبيق. حالة الحظر لا يرسلها العميل؛ ينشئها الجدول
افتراضيًا كـ `allowed`. الإرسال يجري في الخلفية، ولا يرسل سجل أحداث البحث والطباعة
في النسخة الحالية. الطلب `INSERT` فقط ولا يطلب صلاحية `SELECT`؛ إذا كان معرّف
التثبيت موجودًا مسبقًا، يعتبر التطبيق خطأ التكرار نجاحًا حتى لا يحتاج إلى قراءة
الجدول. السجلات القديمة التي وصل اسمها فارغًا تُحدّث عبر RPC الاسم.

يُسجل النجاح محليًا بعد استجابة HTTP ناجحة فقط. أخطاء الشبكة أو RLS تترك الإرسال
معلقًا لإعادة المحاولة عند فتح التطبيق لاحقًا. بعد التسجيل، يفحص التطبيق حالة
`status` عند فتح التطبيق وعند العودة إليه من الخلفية، من دون فحص دوري أثناء
بقائه مفتوحًا. إذا وصلت
حالة `blocked` تُعرض شاشة الحظر فورًا وتُحفظ الحالة محليًا لتظل نافذة أوفلاين.
إذا فشل الاتصال، يحتفظ التطبيق بآخر حالة استلمها؛ لذلك لا يمكنه معرفة تغيير جديد
على السيرفر والجهاز أوفلاين إلا بعد عودة الاتصال. يُعاد ضبط علامات الإرسال القديمة
مرة واحدة لمعالجة نسخ سابقة كانت تعتبر الإرسال الفاشل ناجحًا.

## تشخيص الخطأ

راجع خرج تشغيل Flutter أو البناء وابحث عن:

- `Supabase not configured`: لم تُمرر URL أو المفتاح وقت البناء.
- `401`: تحقق من نوع المفتاح؛ استخدم publishable key كـ `apikey`، أو مفتاح anon
  القديم كـ `apikey` وBearer.
- `403`: شغّل ملف SQL المحدّث؛ غالبًا ما زالت سياسة الجدول تسمح لـ
  `authenticated` فقط أو لا تمنح `anon` صلاحية الإدخال.
- `404` أو `PGRST205`: تحقق من اسم الجدول `app_installations` ومن إتاحة مخطط
  `public` في إعدادات Data API.

يعرض سجل التطبيق رمز HTTP ونص استجابة Supabase عند الفشل. لا تشارك أي `secret`
أو `service_role` key في السجلات أو المحادثات.
