# 01 — الهوية العربية ونظام التصميم

## الهدف

تأسيس واجهة عربية RTL متماسكة بطابع مؤسسي راقٍ يناسب منظومة تدرج موظفي السكك الحديدية. المقصود بالفخامة هنا الهدوء وجودة المحاذاة والطباعة والتسلسل البصري الواضح، وليس كثرة التدرجات والظلال والزخارف.

## اتجاه بصري مقترح

- كحلي عميق للعناوين والشريط الرئيسي، وأزرق ملكي للأزرار والإجراءات المهمة.
- خلفية رمادي دافئ مائل للأبيض، وبطاقات بيضاء بحد خفيف.
- لمسة نحاسية/ذهبية رفيعة للشعار أو عناصر الهوية فقط؛ لا تستخدم للنجاح أو التحذير حتى تظل دلالات الحالة واضحة.
- الأخضر للزيادة أو الحالة الإيجابية، والأحمر للخصم أو الخطأ، والعنبر للتحذير.
- استخدام شعار السكة الحديد الموجود بدل استبداله بأيقونات قطار عامة في كل موضع.

## الملفات والتغييرات

### أ. إصلاح العربية والترميز

إصلاح كل النصوص الظاهرة التي تحتوي على أحرف مشوهة مثل Ø وÙ، ثم توحيد حفظ الملفات على UTF-8. مراجعة النصوص البرمجية التي تقارن أنواع الحركات؛ إصلاح النص الظاهر وحده غير كافٍ إذا كانت المقارنة مع اسم حركة مشوه.

الملفات التي ظهرت فيها هذه المشكلة أثناء المراجعة:

- lib/features/salary_progression/presentation/widgets/employee_info_card.dart
- lib/features/salary_progression/presentation/widgets/search_and_header_bar.dart
- lib/features/salary_progression/presentation/widgets/salary_progression_table.dart
- lib/features/salary_progression/presentation/widgets/salary_bottom_action_bar.dart
- lib/features/salary_progression/presentation/widgets/salary_progression_skeleton.dart
- lib/features/salary_progression/presentation/views/mobile_progression_detail_view.dart
- lib/features/salary_progression/presentation/widgets/mobile/employee_drawer.dart
- lib/features/salary_progression/presentation/widgets/about_developer/developer_contact_section.dart
- lib/features/salary_progression/presentation/widgets/mobile/employee_search_result_card.dart
- lib/features/salary_progression/presentation/widgets/about_developer/holographic_3d_card.dart
- lib/features/salary_progression/presentation/widgets/mobile/special_events_manager_sheet.dart
- lib/features/salary_progression/presentation/widgets/mobile/salary_progression_card_list.dart
- lib/features/salary_progression/presentation/widgets/mobile/salary_mobile_bottom_bar.dart

### ب. إنشاء مرجع تصميم واحد

- ضبط lib/core/theme/app_theme.dart ليكون المصدر الرئيسي للخطوط وأنماط النصوص والحقول والأزرار والبطاقات.
- توحيد الخط العربي على Cairo، واستخدام Tahoma كخط احتياطي عند الحاجة. إزالة تعيين Segoe UI المتكرر من الشاشات حتى لا تختلف الكتابة بين جزء وآخر.
- تنظيم الألوان في lib/core/constants/app_colors.dart إلى ألوان هوية وخلفيات ونصوص وحدود وألوان حالات دلالية.
- إضافة مراجع مركزية لأنماط النص والمسافات وأنصاف الأقطار بدل تكرار القيم داخل كل ويدجت.
- اعتماد سلم مسافات ثابت: 4، 8، 12، 16، 24، 32 بكسل. البطاقات الأساسية نصف قطرها 16، والحقول والأزرار 12.
- تقليل الظلال إلى ظل خفيف للطبقات المرتفعة فقط؛ تستخدم الحدود والمساحات للفصل بين الأقسام.
- توحيد عرض المبالغ والتواريخ في lib/core/utils/formatters.dart. يبقى رقم SAP واضحًا وقابلًا للنسخ، ويظهر رمز/اسم العملة بصيغة واحدة، مع كسر عشري عند وجوده فقط.

## معايير القبول

- لا يظهر في أي شاشة نص عربي مشوه، بما في ذلك التلميحات ورسائل الخطأ وتسميات الحركات.
- مقارنات أنواع الحركات تعمل مع النصوص العربية الصحيحة، فتظهر ألوانها وتسمياتها المناسبة.
- الخط والحجم والوزن متناسقة بين شاشة البحث والتفاصيل والجدول والحوار.
- الواجهة RTL بالكامل؛ اتجاه رقم SAP والتاريخ والقيمة المالية مقروء ولا يقلب ترتيب الأرقام.
- اللون الذهبي زخرفي محدود، ولا يحل محل ألوان الحالة.

