import '../models/calculation_models.dart';
import 'engine/engine_events.dart';
import 'engine/engine_options.dart';
import 'engine/hire_state_calculator.dart';
import 'engine/progression_simulator.dart';
import 'engine/timeline_builder.dart';

// Re-export modular components for seamless backwards compatibility
export 'engine/engine_events.dart';
export 'engine/engine_options.dart';
export 'engine/hire_state_calculator.dart';
export 'engine/job_degree_helper.dart';
export 'engine/progression_simulator.dart';
export 'engine/timeline_builder.dart';

/// المحرك الحسابي الرئيسي لتدرج الأساسي المجرد
/// يعمل كمنسق عام (Orchestrator) بين المكونات المعيارية للمحرك
class SalaryCalculationEngine {
  const SalaryCalculationEngine();

  /// حساب التدرج المالي الكامل للأساسي المجرد للموظف
  /// [lastYear] إن لم يُمرَّر يُحسب تلقائياً حتى السنة الحالية.
  CalculationResult calculate({
    required DateTime hireDate,
    required double initialBasic,
    String? initialDegreeName,
    DateTime? birthDate,
    List<SpecialEvent>? specialEvents,
    int? lastYear,
    // مفاتيح التوافق السلوكي — افتراضياتها = السلوك المثبت بالخطوط الحمراء.
    EngineComplianceOptions options = const EngineComplianceOptions(),
  }) {
    final events = List<SpecialEvent>.from(specialEvents ?? []);
    final effectiveLastYear = lastYear ?? DateTime.now().year;

    // 1. حساب حالة ورصيد التعيين وسنة أول دورية
    final hireState = HireStateCalculator.initializeHireState(
      hireDate: hireDate,
      initialBasic: initialBasic,
      initialDegreeName: initialDegreeName,
      events: events,
    );

    // 2. بناء النقاط الزمنية الأساسية للتدرج
    final timelinePoints = TimelineBuilder.buildTimeline(
      hireDate: hireDate,
      firstPeriodicYear: hireState.firstPeriodicYear,
      lastYear: effectiveLastYear,
      events: events,
    );

    // 3. تشغيل محاكاة التدرج المالي وتطبيق الأحداث
    final simulation = ProgressionSimulator.simulate(
      hireDate: hireDate,
      hireState: hireState,
      timelinePoints: timelinePoints,
      options: options,
    );

    // 4. بناء ملخص خفيف للأساسي المجرد
    double totalPeriodic = 0;
    double totalIncentive = 0;
    double totalPromotionAndSettlement = 0;
    for (final e in simulation.entries) {
      totalPeriodic += e.periodicAmount;
      totalIncentive += e.incentiveAmount;
      totalPromotionAndSettlement += e.promotionGrade + e.settlementAmount;
    }

    final summary = BareSummary(
      finalBareBasic: simulation.finalBareBasic,
      finalDegree: simulation.finalDegree,
      firstPeriodicYear: simulation.firstPeriodicYear,
      totalPeriodic: _roundMoney(totalPeriodic),
      totalIncentive: _roundMoney(totalIncentive),
      totalPromotionAndSettlement: _roundMoney(totalPromotionAndSettlement),
      entriesCount: simulation.entries.length,
    );

    return CalculationResult(
      progressionEntries: simulation.entries,
      summary: summary,
      lastYear: effectiveLastYear,
    );
  }

  static double _roundMoney(double value) =>
      ((value * 100.0) + 0.00001).roundToDouble() / 100.0;
}
