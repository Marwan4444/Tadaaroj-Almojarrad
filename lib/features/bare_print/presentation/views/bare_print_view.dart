import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/glass_surface.dart';
import '../../../../models/employee.dart';
import '../../../../models/calculation_models.dart';
import '../../../../services/supabase_service.dart';
import '../../data/services/pdf_generator_service.dart';

class BarePrintView extends StatelessWidget {
  final Employee employee;
  final CalculationResult result;

  const BarePrintView({
    super.key,
    required this.employee,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyP, control: true): () =>
            _printBare(context),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            flexibleSpace: const GlassSurface(
              borderRadius: BorderRadius.zero,
              child: SizedBox.expand(),
            ),
            elevation: 0,
            title: Text(
              isMobile
                  ? 'بيان المجرد (${employee.sapId})'
                  : AppStrings.barePrintScreenTitle,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                child: ElevatedButton.icon(
                  onPressed: () => _printBare(context),
                  icon: const Icon(Icons.print_rounded, size: 18),
                  label: Text(
                    isMobile ? 'طباعة' : 'طباعة فورية (Ctrl+P)',
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.glassPrimary,
                    foregroundColor: AppColors.surface,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                ),
              ),
            ],
          ),
          body: PdfPreview(
            build: (format) => PdfGeneratorService.generateBarePrintPdf(
              employee: employee,
              result: result,
              format: format,
            ),
            allowPrinting: true,
            allowSharing: true,
            canChangePageFormat: false,
            canChangeOrientation: false,
            canDebug: false,
            dynamicLayout: false,
            scrollViewDecoration: const BoxDecoration(
              color: Colors.transparent,
            ),
            actionBarTheme: const PdfActionBarTheme(
              backgroundColor: Colors.transparent,
              iconColor: AppColors.primaryDark,
              elevation: 0,
              textStyle: TextStyle(
                fontFamily: 'Cairo',
                color: AppColors.textPrimary,
              ),
            ),
            pdfFileName:
                'تدرج_المجرد_${employee.sapId}_حتى_${result.lastYear ?? DateTime.now().year}.pdf',
            loadingWidget: const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: AppColors.primary),
                  SizedBox(height: 14),
                  Text(
                    'جاري تجهيز بيان تدرج الأساسي المجرد...',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            onError: (context, error) => Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: AppColors.error,
                      size: 44,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'حدث خطأ أثناء تجهيز البيان: $error',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.error,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _printBare(BuildContext context) async {
    unawaited(SupabaseService.trackEvent('pdf_print_requested'));
    final pdfData = await PdfGeneratorService.generateBarePrintPdf(
      employee: employee,
      result: result,
      format: PdfPageFormat.a4,
    );
    await Printing.layoutPdf(onLayout: (_) => pdfData);
  }
}
