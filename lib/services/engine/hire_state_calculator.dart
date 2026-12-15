import '../engine/engine_events.dart';
import '../engine/job_degree_helper.dart';

/// حالة الموظف ورصيده عند التعيين (الأساسي المجرد فقط)
class HireState {
  final int firstPeriodicYear;
  final String currentDegree;
  final double currentPeriodic;

  /// قيمة الأساس الأصلية عند التعيين، قبل تسويات أو حركات يوم التعيين.
  final double initialAppointmentBasic;
  final double startingBare;
  final String hireEventType;
  final String hireNote;
  final bool isBareBasicFrozen;

  const HireState({
    required this.firstPeriodicYear,
    required this.currentDegree,
    required this.currentPeriodic,
    required this.initialAppointmentBasic,
    required this.startingBare,
    required this.hireEventType,
    required this.hireNote,
    required this.isBareBasicFrozen,
  });
}

class HireStateCalculator {
  /// تحديد سنة استحقاق أول علاوة دورية طبقاً لقواعد ولائحة السكة الحديد
  static int determineFirstPeriodicYear({
    required DateTime hireDate,
    required List<SpecialEvent> events,
    required List<SpecialEvent> hireEvents,
  }) {
    // تقديم ميعاد أول دورية عبر advanceFirstPeriodic → year+1 دائماً
    final shouldAdvancePeriodic =
        hireEvents.any((e) => e.advanceFirstPeriodic) ||
        events.any(
          (e) =>
              e.advanceFirstPeriodic &&
              (e.date == hireDate || e.note.contains('ضم')),
        );

    if (shouldAdvancePeriodic) {
      return hireDate.year + 1;
    }

    // بدون تسوية مدة أو مع تسوية عادية: قبل يوليو → year+1، بعد يوليو → year+2
    if (hireDate.month == 1 && hireDate.day == 1) {
      return hireDate.year;
    } else if (hireDate.month < 7 ||
        (hireDate.month == 7 && hireDate.day == 1)) {
      return hireDate.year + 1;
    } else {
      return hireDate.year + 2;
    }
  }

  /// تهيئة حالة الموظف عند التعيين: الدرجة الأولية والدورية وحركات يوم التعيين.
  static HireState initializeHireState({
    required DateTime hireDate,
    required double initialBasic,
    String? initialDegreeName,
    required List<SpecialEvent> events,
  }) {
    // 1. تحديد الدرجة الأولية والدورية
    final initialDegreeInfo =
        (initialDegreeName != null && initialDegreeName.trim().isNotEmpty)
        ? JobDegreeInfo.findByName(initialDegreeName)
        : JobDegreeInfo.findByInitial(initialBasic);
    String currentDegree = initialDegreeInfo.name;
    double currentPeriodic = initialDegreeInfo.defaultPeriodic;

    // الأحداث المسجلة في نفس تاريخ التعيين
    final hireEvents = events
        .where(
          (e) =>
              e.date.year == hireDate.year &&
              e.date.month == hireDate.month &&
              e.date.day == hireDate.day,
        )
        .toList();

    // 2. سنة أول دورية
    final firstPeriodicYear = determineFirstPeriodicYear(
      hireDate: hireDate,
      events: events,
      hireEvents: hireEvents,
    );

    // 3. معالجة أحداث التعيين (تسوية أو ترقية عند التعيين)
    double startingBare = initialBasic;
    String hireEventType = 'تعيين';
    String hireNote = 'تعيين أول مربوط';

    if (hireEvents.isNotEmpty) {
      final evLabels = <String>['تعيين'];
      final noteLabels = <String>[];

      for (var ev in hireEvents) {
        if (ev.type == EventType.promotion) {
          evLabels.add('ترقية');
          currentDegree = ev.degreeName.isNotEmpty
              ? ev.degreeName
              : JobDegreeInfo.getNextDegree(currentDegree).name;
          final degInfo = JobDegreeInfo.findByName(currentDegree);
          double gradeInc = ev.amount > 0
              ? ev.amount
              : (ev.newGradeValue > 0
                    ? ev.newGradeValue
                    : degInfo.defaultPeriodic);
          startingBare += gradeInc;
          currentPeriodic = ev.newPeriodicAmount > 0
              ? ev.newPeriodicAmount
              : degInfo.defaultPeriodic;
          noteLabels.add(ev.note.isNotEmpty ? ev.note : 'ترقية');
        } else if (ev.type == EventType.incentive) {
          evLabels.add('تشجيعية');
          final degInfo = JobDegreeInfo.findByName(currentDegree);
          final val = ev.amount > 0 ? ev.amount : degInfo.defaultPeriodic;
          startingBare += val;
          noteLabels.add(ev.note.isNotEmpty ? ev.note : 'تشجيعية');
        } else if (ev.type == EventType.settlement) {
          evLabels.add('تسوية');
          if (ev.degreeName.isNotEmpty) {
            currentDegree = ev.degreeName;
            final degInfo = JobDegreeInfo.findByName(currentDegree);
            currentPeriodic = ev.newPeriodicAmount > 0
                ? ev.newPeriodicAmount
                : degInfo.defaultPeriodic;
          }
          final val = ev.amount > 0
              ? ev.amount
              : (ev.degreeName.isNotEmpty && ev.degreeName != initialDegreeName
                    ? currentPeriodic
                    : 0.0);
          startingBare += val;
          noteLabels.add(ev.note.isNotEmpty ? ev.note : 'تسوية');
        }
      }
      hireEventType = evLabels.join(' + ');
      if (noteLabels.isNotEmpty) {
        hireNote = noteLabels.join(' + ');
      }
    }

    startingBare = ((startingBare * 100.0) + 0.00001).roundToDouble() / 100.0;

    // تتبع حالة تجميد الأساسي المجرد إن نصت عليها التسوية
    final hireSettlements = hireEvents
        .where((e) => e.type == EventType.settlement)
        .toList();
    final isBareBasicFrozen = hireSettlements.any((e) => e.freezeBareBasic);

    return HireState(
      firstPeriodicYear: firstPeriodicYear,
      currentDegree: currentDegree,
      currentPeriodic: currentPeriodic,
      initialAppointmentBasic: initialBasic,
      startingBare: startingBare,
      hireEventType: hireEventType,
      hireNote: hireNote,
      isBareBasicFrozen: isBareBasicFrozen,
    );
  }
}
