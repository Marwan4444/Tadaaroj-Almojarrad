import 'package:flutter_test/flutter_test.dart';
import 'package:tadaaroj_almojarrad/models/progression_history_item.dart';
import 'package:tadaaroj_almojarrad/models/special_event.dart';

void main() {
  group('ProgressionHistoryItem', () {
    test('round-trip through map preserves bare basic data', () {
      final item = ProgressionHistoryItem(
        sapId: 10245,
        employeeName: 'محمد أحمد',
        jobTitle: 'فني',
        initialBasic: 40,
        specialEvents: [
          SpecialEvent(
            date: DateTime(2020, 3, 15),
            type: EventType.promotion,
            degreeName: 'الرابعة',
            note: 'ترقية',
          ),
        ],
        timestamp: DateTime(2026, 1, 2, 3, 4, 5),
      );

      final restored = ProgressionHistoryItem.fromMap(item.toMap());

      expect(restored.sapId, 10245);
      expect(restored.employeeName, 'محمد أحمد');
      expect(restored.jobTitle, 'فني');
      expect(restored.initialBasic, 40);
      expect(restored.specialEvents.length, 1);
      expect(restored.specialEvents.first.type, EventType.promotion);
      expect(restored.specialEvents.first.degreeName, 'الرابعة');
      expect(restored.timestamp, DateTime(2026, 1, 2, 3, 4, 5));
    });

    test('defaults are used for missing optional fields', () {
      final restored = ProgressionHistoryItem.fromMap({
        'sap_id': 7,
        'employee_name': 'موظف',
        'initial_basic': 45.0,
        'timestamp': '2025-05-01T00:00:00.000',
      });

      expect(restored.jobTitle, isNull);
      expect(restored.initialBasic, 45.0);
      expect(restored.specialEvents, isEmpty);
    });
  });
}
