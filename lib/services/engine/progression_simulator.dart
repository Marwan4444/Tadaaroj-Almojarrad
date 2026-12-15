import '../../models/calculation_models.dart';
import 'engine_events.dart';
import 'engine_options.dart';
import 'hire_state_calculator.dart';
import 'job_degree_helper.dart';

/// مخرجات محاكاة التدرج المالي للأساسي المجرد
class ProgressionSimulationResult {
  final List<ProgressionEntry> entries;
  final double finalBareBasic;
  final String finalDegree;
  final int firstPeriodicYear;

  const ProgressionSimulationResult({
    required this.entries,
    required this.finalBareBasic,
    required this.finalDegree,
    required this.firstPeriodicYear,
  });
}

class ProgressionSimulator {
  /// محاكاة التدرج الزمني للأساسي المجرد عبر كافة النقاط الزمنية
  static ProgressionSimulationResult simulate({
    required DateTime hireDate,
    required HireState hireState,
    required List<TimelinePoint> timelinePoints,
    // مفاتيح التوافق — افتراضياتها = السلوك المثبت بالخطوط الحمراء.
    EngineComplianceOptions options = const EngineComplianceOptions(),
  }) {
    String currentDegree = hireState.currentDegree;
    double currentPeriodic = hireState.currentPeriodic;
    double runningBareBasic = hireState.startingBare;
    bool isBareBasicFrozen = hireState.isBareBasicFrozen;

    // تتبع سقف الدرجة الأولى: بعد 4 سنوات من الوصول لـ 218 يحصل على +4.5 مرة واحدة
    int?
    firstDegreeCapYear; // أول سنة وصل فيها الموظف لسقف 218 وهو في الدرجة الأولى
    bool firstDegreeCapBonusGiven = false; // هل تم تطبيق علاوة الـ 4.5

    final entries = <ProgressionEntry>[];

    // إضافة أول حركة: التعيين
    entries.add(
      ProgressionEntry(
        date: hireDate,
        eventType: hireState.hireEventType,
        degreeName: currentDegree,
        bareBasic: runningBareBasic,
        periodicAmount: 0,
        incentiveAmount: 0,
        promotionGrade: 0,
        settlementAmount: 0,
        note: hireState.hireNote,
      ),
    );

    for (var pt in timelinePoints) {
      if (!pt.date.isAfter(hireDate)) {
        continue;
      }

      double periodicAmt = 0;
      double incAmt = 0;
      double promGrade = 0;
      double settlAmt = 0;
      String eventType = '';
      String note = '';

      // معالجة الأحداث الخاصة
      final eventLabels = <String>[];
      final noteLabels = <String>[];
      for (var ev in pt.events) {
        if (ev.type == EventType.promotion) {
          eventLabels.add('ترقية');
          isBareBasicFrozen = false;
          currentDegree = ev.degreeName.isNotEmpty
              ? ev.degreeName
              : JobDegreeInfo.getNextDegree(currentDegree).name;
          final degInfo = JobDegreeInfo.findByName(currentDegree);
          double gradeInc = ev.amount > 0
              ? ev.amount
              : (ev.newGradeValue > 0
                    ? ev.newGradeValue
                    : degInfo.defaultPeriodic);

          promGrade += gradeInc;

          currentPeriodic = ev.newPeriodicAmount > 0
              ? ev.newPeriodicAmount
              : degInfo.defaultPeriodic;
          noteLabels.add(ev.note.isNotEmpty ? ev.note : 'ترقية');
        } else if (ev.type == EventType.incentive) {
          eventLabels.add('تشجيعية');
          isBareBasicFrozen = false;
          final degInfo = JobDegreeInfo.findByName(currentDegree);
          final val = ev.amount > 0 ? ev.amount : degInfo.defaultPeriodic;
          incAmt += val;
          noteLabels.add(ev.note.isNotEmpty ? ev.note : 'تشجيعية');
        } else if (ev.type == EventType.mediumReport) {
          eventLabels.add('وسط');
          noteLabels.add(ev.note.isNotEmpty ? ev.note : 'وسط');
        } else if (ev.type == EventType.poorReport) {
          eventLabels.add('ضعيف');
          noteLabels.add(ev.note.isNotEmpty ? ev.note : 'ضعيف');
        } else if (ev.type == EventType.deprivation) {
          eventLabels.add('حرمان');
          noteLabels.add(ev.note.isNotEmpty ? ev.note : 'حرمان');
        } else if (ev.type == EventType.settlement) {
          eventLabels.add('تسوية');
          if (ev.freezeBareBasic) {
            isBareBasicFrozen = true;
          }
          if (ev.degreeName.isNotEmpty) {
            currentDegree = ev.degreeName;
            final degInfo = JobDegreeInfo.findByName(currentDegree);
            currentPeriodic = ev.newPeriodicAmount > 0
                ? ev.newPeriodicAmount
                : degInfo.defaultPeriodic;
          }
          final val = ev.amount > 0 ? ev.amount : currentPeriodic;
          settlAmt += val;
          noteLabels.add(
            ev.note.isNotEmpty
                ? ev.note
                : (ev.degreeName.isNotEmpty
                      ? 'تسوية إلى $currentDegree'
                      : 'تسوية'),
          );
        }
      }

      // تحديد العلاوة الدورية
      if (pt.isPeriodic) {
        bool isDeprived = pt.events.any((e) => e.type == EventType.deprivation);
        bool isPoor = pt.events.any((e) => e.type == EventType.poorReport);
        bool isMedium = pt.events.any((e) => e.type == EventType.mediumReport);

        if (isDeprived || isBareBasicFrozen) {
          periodicAmt = 0.0;
        } else if (isPoor) {
          periodicAmt = currentPeriodic * 0.50;
        } else if (isMedium) {
          periodicAmt = currentPeriodic * 0.75;
        } else {
          periodicAmt = currentPeriodic;
        }
      }

      eventType = eventLabels.join(' + ');
      note = noteLabels.join(' + ');

      // حساب سقف الدرجة الأولى (218.0) ومدير عام (222.5) عبر JobDegreeInfo.
      // السقوف لا مقابل لها في معادلات Excel — بوابة options.enableBareCaps
      // (الافتراضي مفعّل = السلوك المثبت بالخطوط الحمراء).
      if (options.enableBareCaps) {
        final capResult = JobDegreeInfo.adjustPeriodicForCaps(
          degreeName: currentDegree,
          runningBareBasic: runningBareBasic,
          periodicAmt: periodicAmt,
          otherIncrements: promGrade + incAmt + settlAmt,
          isPeriodic: pt.isPeriodic,
        );
        periodicAmt = capResult.periodicAmount;
      }

      // تطبيق التغييرات على المجرد
      runningBareBasic += periodicAmt + promGrade + incAmt + settlAmt;

      // سقف أمان إضافي للدرجة الأولى (218.0 أو 222.5 بعد علاوة 4 سنوات) ومدير عام (272.5).
      // بوابة options.enableBareCaps — الافتراضي مفعّل (الخطوط الحمراء).
      if (options.enableBareCaps) {
        runningBareBasic = JobDegreeInfo.applyBareBasicCap(
          currentDegree,
          runningBareBasic,
          firstDegreeCapBonusApplied: firstDegreeCapBonusGiven,
        );
      }

      // قاعدة الدرجة الأولى: بعد 4 سنوات من الوصول لسقف 218 يحصل على +4.5 مرة واحدة (يصبح 222.5).
      // جزء من حزمة السقوف — بوابة options.enableBareCaps.
      if (options.enableBareCaps) {
        final normDegCap = normalizeArabic(currentDegree);
        if (normDegCap.contains('اول') &&
            runningBareBasic >= 218.0 &&
            !firstDegreeCapBonusGiven) {
          // تسجيل أول سنة وصل فيها للسقف
          firstDegreeCapYear ??= pt.date.year;

          // بعد 4 سنوات من الوصول للسقف، يحصل على +4.5 في أول دورية
          if (pt.isPeriodic && pt.date.year - firstDegreeCapYear >= 4) {
            runningBareBasic = 222.5;
            periodicAmt = 4.5;
            firstDegreeCapBonusGiven = true;
          }
        }
      }

      // تدوير للأقرب قرش بدقة مالية لمنع فروق الفاصلة العائمة
      runningBareBasic =
          ((runningBareBasic * 100.0) + 0.00001).roundToDouble() / 100.0;

      entries.add(
        ProgressionEntry(
          date: pt.date,
          eventType: eventType,
          degreeName: currentDegree,
          bareBasic: runningBareBasic,
          periodicAmount: periodicAmt,
          incentiveAmount: incAmt,
          promotionGrade: promGrade,
          settlementAmount: settlAmt,
          note: note,
        ),
      );
    }

    return ProgressionSimulationResult(
      entries: entries,
      finalBareBasic: runningBareBasic,
      finalDegree: currentDegree,
      firstPeriodicYear: hireState.firstPeriodicYear,
    );
  }
}
