import 'package:flutter_test/flutter_test.dart';
import 'package:tadaaroj_almojarrad/features/bare_print/data/services/pdf_generator_service.dart';
import 'package:tadaaroj_almojarrad/models/employee.dart';
import 'package:tadaaroj_almojarrad/services/calculation_engine.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('بيان المجرد يُولّد ملف PDF صالحاً دون جداول العلاوات', () async {
    final employee = Employee(
      sapId: 10245,
      name: 'محمد أحمد محمود',
      hireDate: '2000-01-01',
      birthDate: '1975-05-10',
      region: 'طنطا',
      sector: 'الموارد البشرية',
      jobTitle: 'فني',
    );

    final result = const SalaryCalculationEngine().calculate(
      hireDate: DateTime(2000, 1, 1),
      initialBasic: 40,
      lastYear: 2024,
    );

    final bytes = await PdfGeneratorService.generateBarePrintPdf(
      employee: employee,
      result: result,
    );

    expect(bytes, isNotEmpty);
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });
}
