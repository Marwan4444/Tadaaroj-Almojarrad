import 'package:flutter_test/flutter_test.dart';
import 'package:tadaaroj_almojarrad/models/calculation_models.dart';
import 'package:tadaaroj_almojarrad/services/calculation_engine.dart';

void main() {
  const engine = SalaryCalculationEngine();

  ProgressionEntry entryOn(CalculationResult result, DateTime date) {
    return result.progressionEntries.firstWhere(
      (e) => e.date.year == date.year &&
          e.date.month == date.month &&
          e.date.day == date.day,
      orElse: () => throw StateError('No entry on $date'),
    );
  }

  bool hasEntryOn(CalculationResult result, DateTime date) {
    return result.progressionEntries.any(
      (e) => e.date.year == date.year &&
          e.date.month == date.month &&
          e.date.day == date.day,
    );
  }

  group('سنة استحقاق أول علاوة دورية', () {
    test('التعيين قبل يوليو يستحق العام التالي', () {
      final r = engine.calculate(
        hireDate: DateTime(2021, 1, 4),
        initialBasic: 40,
        lastYear: 2022,
      );
      expect(r.summary.firstPeriodicYear, 2022);
    });

    test('التعيين في 1 يوليو يستحق العام التالي', () {
      final r = engine.calculate(
        hireDate: DateTime(2020, 7, 1),
        initialBasic: 40,
        lastYear: 2022,
      );
      expect(r.summary.firstPeriodicYear, 2021);
    });

    test('التعيين بعد 1 يوليو يستحق بعد عامين', () {
      final r = engine.calculate(
        hireDate: DateTime(2020, 9, 30),
        initialBasic: 40,
        lastYear: 2022,
      );
      expect(r.summary.firstPeriodicYear, 2022);
    });

    test('التعيين في 1 يناير يستحق نفس العام', () {
      final r = engine.calculate(
        hireDate: DateTime(2020, 1, 1),
        initialBasic: 40,
        lastYear: 2021,
      );
      expect(r.summary.firstPeriodicYear, 2020);
    });

    test('حدث تقديم ميعاد أول دورية يعيدها إلى العام التالي', () {
      final r = engine.calculate(
        hireDate: DateTime(2020, 9, 10),
        initialBasic: 40,
        lastYear: 2022,
        specialEvents: [
          SpecialEvent(
            date: DateTime(2021, 1, 1),
            type: EventType.settlement,
            note: 'ضم مدة',
            advanceFirstPeriodic: true,
          ),
        ],
      );
      expect(r.summary.firstPeriodicYear, 2021);
    });
  });

  group('المسار الأساسي للعلاوة الدورية', () {
    test('التعيين + العلاوة الدورية يوليو كل عام', () {
      final r = engine.calculate(
        hireDate: DateTime(2000, 1, 1),
        initialBasic: 40,
        lastYear: 2005,
      );

      expect(r.progressionEntries.first.eventType, 'تعيين');
      expect(r.progressionEntries.first.bareBasic, 40);
      expect(r.progressionEntries.length, 7); // تعيين + 6 صفوف يوليو
      expect(r.summary.finalBareBasic, closeTo(52, 0.001));
      expect(r.summary.finalDegree, 'الخامسة');
      expect(r.summary.totalPeriodic, closeTo(12, 0.001));
      expect(r.summary.entriesCount, 7);
    });

    test('نهاية التدرج الافتراضية هي السنة الحالية', () {
      final r = engine.calculate(
        hireDate: DateTime(2000, 1, 1),
        initialBasic: 40,
      );
      expect(r.progressionEntries.last.date.year, DateTime.now().year);
    });
  });

  group('الحركات الخاصة', () {
    test('الترقية ترفع المجرد والدورية', () {
      final r = engine.calculate(
        hireDate: DateTime(2020, 1, 1),
        initialBasic: 40,
        lastYear: 2020,
        specialEvents: [
          SpecialEvent(
            date: DateTime(2020, 3, 15),
            type: EventType.promotion,
            degreeName: 'الرابعة',
          ),
        ],
      );

      final promotion = entryOn(r, DateTime(2020, 3, 15));
      expect(promotion.eventType, contains('ترقية'));
      expect(promotion.degreeName, 'الرابعة');
      expect(promotion.promotionGrade, closeTo(3, 0.001));
      expect(promotion.bareBasic, closeTo(43, 0.001));

      // يوليو 2020 يضيف دورية الدرجة الجديدة (3.0)
      expect(entryOn(r, DateTime(2020, 7, 1)).periodicAmount, closeTo(3, 0.001));
      expect(r.summary.finalBareBasic, closeTo(46, 0.001));
    });

    test('العلاوة التشجيعية تُضاف للمجرد', () {
      final r = engine.calculate(
        hireDate: DateTime(2020, 1, 1),
        initialBasic: 40,
        lastYear: 2020,
        specialEvents: [
          SpecialEvent(
            date: DateTime(2020, 3, 15),
            type: EventType.incentive,
            amount: 5,
          ),
        ],
      );

      final incentive = entryOn(r, DateTime(2020, 3, 15));
      expect(incentive.eventType, contains('تشجيعية'));
      expect(incentive.incentiveAmount, closeTo(5, 0.001));
      expect(incentive.bareBasic, closeTo(45, 0.001));
      expect(r.summary.totalIncentive, closeTo(5, 0.001));
      expect(r.summary.finalBareBasic, closeTo(47, 0.001));
    });

    test('التسوية تُضاف للمجرد', () {
      final r = engine.calculate(
        hireDate: DateTime(2020, 1, 1),
        initialBasic: 40,
        lastYear: 2020,
        specialEvents: [
          SpecialEvent(
            date: DateTime(2020, 3, 15),
            type: EventType.settlement,
            amount: 4,
          ),
        ],
      );

      final settlement = entryOn(r, DateTime(2020, 3, 15));
      expect(settlement.eventType, contains('تسوية'));
      expect(settlement.settlementAmount, closeTo(4, 0.001));
      expect(settlement.bareBasic, closeTo(44, 0.001));
      expect(r.summary.totalPromotionAndSettlement, closeTo(4, 0.001));
      expect(r.summary.finalBareBasic, closeTo(46, 0.001));
    });

    test('تجميد الأساسي المجرد يوقف الدورية حتى الترقية', () {
      final frozen = engine.calculate(
        hireDate: DateTime(2020, 1, 1),
        initialBasic: 40,
        lastYear: 2020,
        specialEvents: [
          SpecialEvent(
            date: DateTime(2020, 3, 15),
            type: EventType.settlement,
            freezeBareBasic: true,
          ),
        ],
      );
      expect(entryOn(frozen, DateTime(2020, 3, 15)).settlementAmount,
          closeTo(2, 0.001));
      expect(entryOn(frozen, DateTime(2020, 7, 1)).periodicAmount, 0);
      expect(frozen.summary.finalBareBasic, closeTo(42, 0.001));

      final unfrozen = engine.calculate(
        hireDate: DateTime(2020, 1, 1),
        initialBasic: 40,
        lastYear: 2020,
        specialEvents: [
          SpecialEvent(
            date: DateTime(2020, 3, 15),
            type: EventType.settlement,
            freezeBareBasic: true,
          ),
          SpecialEvent(
            date: DateTime(2020, 5, 1),
            type: EventType.promotion,
            degreeName: 'الرابعة',
          ),
        ],
      );
      // الترقية ترفع التجميد ثم يوليو يضيف الدورية الجديدة
      expect(entryOn(unfrozen, DateTime(2020, 7, 1)).periodicAmount,
          closeTo(3, 0.001));
    });

    test('التقرير الوسط يعطي 75% من الدورية', () {
      final r = engine.calculate(
        hireDate: DateTime(2020, 1, 1),
        initialBasic: 40,
        lastYear: 2020,
        specialEvents: [
          SpecialEvent(
            date: DateTime(2020, 7, 1),
            type: EventType.mediumReport,
          ),
        ],
      );
      final july = entryOn(r, DateTime(2020, 7, 1));
      expect(july.eventType, contains('وسط'));
      expect(july.periodicAmount, closeTo(1.5, 0.001));
      expect(r.summary.finalBareBasic, closeTo(41.5, 0.001));
    });

    test('التقرير الضعيف يعطي 50% من الدورية', () {
      final r = engine.calculate(
        hireDate: DateTime(2020, 1, 1),
        initialBasic: 40,
        lastYear: 2020,
        specialEvents: [
          SpecialEvent(
            date: DateTime(2020, 7, 1),
            type: EventType.poorReport,
          ),
        ],
      );
      final july = entryOn(r, DateTime(2020, 7, 1));
      expect(july.eventType, contains('ضعيف'));
      expect(july.periodicAmount, closeTo(1, 0.001));
      expect(r.summary.finalBareBasic, closeTo(41, 0.001));
    });

    test('الحرمان يلغي الدورية', () {
      final r = engine.calculate(
        hireDate: DateTime(2020, 1, 1),
        initialBasic: 40,
        lastYear: 2020,
        specialEvents: [
          SpecialEvent(
            date: DateTime(2020, 7, 1),
            type: EventType.deprivation,
          ),
        ],
      );
      final july = entryOn(r, DateTime(2020, 7, 1));
      expect(july.eventType, contains('حرمان'));
      expect(july.periodicAmount, 0);
      expect(r.summary.finalBareBasic, closeTo(40, 0.001));
    });
  });

  group('سقوف الأساسي المجرد', () {
    test('الدرجة الأولى تتوقف عند 218', () {
      final r = engine.calculate(
        hireDate: DateTime(2000, 1, 1),
        initialBasic: 95,
        lastYear: 2027,
      );
      expect(r.summary.finalDegree, 'الأولى');
      expect(r.summary.finalBareBasic, closeTo(218, 0.001));
    });

    test('الدرجة الأولى تحصل على 222.5 بعد أربع سنوات من السقف', () {
      final r = engine.calculate(
        hireDate: DateTime(2000, 1, 1),
        initialBasic: 95,
        lastYear: 2035,
      );
      expect(r.summary.finalBareBasic, closeTo(222.5, 0.001));
      final fourYearBonus = r.progressionEntries.where(
        (e) => e.periodicAmount == 4.5,
      );
      expect(fourYearBonus.length, 1);
    });

    test('مدير عام يتوقف عند 272.5', () {
      final r = engine.calculate(
        hireDate: DateTime(2000, 1, 1),
        initialBasic: 120,
        lastYear: 2035,
      );
      expect(r.summary.finalDegree, contains('مدير'));
      expect(r.summary.finalBareBasic, closeTo(272.5, 0.001));
    });

    test('تعطيل السقوف يسمح بتجاوز 218', () {
      final r = engine.calculate(
        hireDate: DateTime(2000, 1, 1),
        initialBasic: 95,
        lastYear: 2027,
        options: const EngineComplianceOptions(enableBareCaps: false),
      );
      expect(r.summary.finalBareBasic, greaterThan(218));
    });
  });

  group('صفوف يوليو الثابتة 2022-2024', () {
    test('توجد صفوف يوليو مع ترحيل الدورية إلى أبريل/مارس', () {
      final r = engine.calculate(
        hireDate: DateTime(2000, 1, 1),
        initialBasic: 40,
        lastYear: 2024,
      );

      expect(hasEntryOn(r, DateTime(2022, 7, 1)), isTrue);
      expect(hasEntryOn(r, DateTime(2023, 7, 1)), isTrue);
      expect(hasEntryOn(r, DateTime(2024, 7, 1)), isTrue);

      // الدورية في هذه السنوات تُصرف في نقاط التبكير
      expect(entryOn(r, DateTime(2022, 4, 1)).periodicAmount,
          closeTo(2, 0.001));
      expect(entryOn(r, DateTime(2023, 4, 1)).periodicAmount,
          closeTo(2, 0.001));
      expect(entryOn(r, DateTime(2024, 3, 1)).periodicAmount,
          closeTo(2, 0.001));

      // صفوف يوليو نفسها بلا دورية
      expect(entryOn(r, DateTime(2022, 7, 1)).periodicAmount, 0);
      expect(entryOn(r, DateTime(2023, 7, 1)).periodicAmount, 0);
      expect(entryOn(r, DateTime(2024, 7, 1)).periodicAmount, 0);

      // 22 دورية (2000-2021) + 3 نقاط تبكير = 25 دورية
      expect(r.summary.finalBareBasic, closeTo(90, 0.001));
    });
  });
}
