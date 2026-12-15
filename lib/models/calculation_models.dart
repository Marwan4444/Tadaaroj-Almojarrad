/// Represents a single step/event in the bare-basic progression timeline
class ProgressionEntry {
  final DateTime date;
  final String eventType; // تعيين, دورية, ترقية, تشجيعية, تسوية
  final String? degreeName; // الدرجة الوظيفية
  final double bareBasic; // الأساسي المجرد
  final double periodicAmount; // العلاوة الدورية
  final double incentiveAmount; // العلاوة التشجيعية
  final double promotionGrade; // فرق الدرجة عند الترقية
  final double settlementAmount; // مبلغ التسوية
  final String note; // ملاحظات / بيان الحركة

  ProgressionEntry({
    required this.date,
    required this.eventType,
    this.degreeName,
    this.bareBasic = 0,
    this.periodicAmount = 0,
    this.incentiveAmount = 0,
    this.promotionGrade = 0,
    this.settlementAmount = 0,
    this.note = '',
  });
}

/// Lightweight summary for the bare basic progression (المجرد فقط)
class BareSummary {
  final double finalBareBasic; // الأساسي المجرد النهائي
  final String finalDegree; // الدرجة الحالية
  final int firstPeriodicYear; // سنة استحقاق أول دورية
  final double totalPeriodic; // إجمالي العلاوات الدورية
  final double totalIncentive; // إجمالي العلاوات التشجيعية
  final double totalPromotionAndSettlement; // إجمالي الترقيات والتسويات
  final int entriesCount; // عدد الحركات/الصفوف

  const BareSummary({
    required this.finalBareBasic,
    required this.finalDegree,
    required this.firstPeriodicYear,
    required this.totalPeriodic,
    required this.totalIncentive,
    required this.totalPromotionAndSettlement,
    required this.entriesCount,
  });
}

/// Full calculation result
class CalculationResult {
  final List<ProgressionEntry> progressionEntries;
  final BareSummary summary;
  final int? lastYear;

  CalculationResult({
    required this.progressionEntries,
    required this.summary,
    this.lastYear,
  });
}
