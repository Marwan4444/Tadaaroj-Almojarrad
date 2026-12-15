import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../../../core/constants/app_assets.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../models/employee.dart';
import '../../../../models/calculation_models.dart';

class PdfGeneratorService {
  // Static in-memory cache to prevent decoding TTF fonts on every render
  static pw.Font? _cachedFont;
  static pw.Font? _cachedBoldFont;
  static pw.MemoryImage? _cachedLogo;

  /// Preload & cache font and logo assets in memory
  static Future<void> preloadAssets() async {
    try {
      if (_cachedFont != null &&
          _cachedBoldFont != null &&
          _cachedLogo != null) {
        return;
      }
      final fontData = await rootBundle.load(AppAssets.fontTahoma);
      final boldFontData = await rootBundle.load(AppAssets.fontTahomaBold);
      final logoData = await rootBundle.load(AppAssets.railwayLogo);

      _cachedFont ??= pw.Font.ttf(fontData);
      _cachedBoldFont ??= pw.Font.ttf(boldFontData);
      _cachedLogo ??= pw.MemoryImage(logoData.buffer.asUint8List());
    } catch (_) {}
  }

  static Future<Uint8List> generateBarePrintPdf({
    required Employee employee,
    required CalculationResult result,
    PdfPageFormat format = PdfPageFormat.a4,
  }) async {
    // Ensure assets are loaded into memory cache
    await preloadAssets();

    final font = _cachedFont!;
    final boldFont = _cachedBoldFont!;
    final logoImage = _cachedLogo!;

    final pdf = pw.Document();
    final summary = result.summary;
    final entries = result.progressionEntries;
    final currentYear = DateTime.now().year;
    final endYear =
        result.lastYear ??
        (entries.isNotEmpty ? entries.last.date.year : currentYear);
    final includesForecast = endYear > currentYear;

    final int entryCount = entries.length;

    // Start with readable table text and scale the content to the page height
    // only when all rows and the surrounding sections cannot fit together.
    final pageHeightScale = (format.height / PdfPageFormat.a4.height)
        .clamp(0.55, 1.3)
        .toDouble();
    final baseCellFontSize = switch (entryCount) {
      <= 32 => 10.5,
      <= 42 => 10.0,
      <= 50 => 9.5,
      <= 60 => 9.0,
      _ => 8.5,
    };
    final progCellFontSize = (baseCellFontSize * pageHeightScale)
        .clamp(3.0, 10.5)
        .toDouble();
    final progHeaderFontSize = (progCellFontSize + 0.7)
        .clamp(3.8, 11.2)
        .toDouble();
    final progVerticalPadding =
        switch (entryCount) {
          <= 32 => 0.8,
          <= 42 => 0.6,
          <= 50 => 0.4,
          <= 60 => 0.3,
          _ => 0.2,
        } *
        pageHeightScale;

    final double summaryRowPadding;
    final double summaryFontSize;
    final double signatureTopMargin;
    final double signatureBottomSpace;
    final double logoHeight;
    final double headerSpacing;

    if (entryCount <= 32) {
      summaryRowPadding = 2.0;
      summaryFontSize = 9.0;
      signatureTopMargin = 10.0;
      signatureBottomSpace = 18.0;
      logoHeight = 48.0;
      headerSpacing = 3.0;
    } else if (entryCount <= 42) {
      summaryRowPadding = 1.6;
      summaryFontSize = 8.5;
      signatureTopMargin = 8.0;
      signatureBottomSpace = 14.0;
      logoHeight = 44.0;
      headerSpacing = 2.5;
    } else if (entryCount <= 50) {
      summaryRowPadding = 1.2;
      summaryFontSize = 8.0;
      signatureTopMargin = 6.0;
      signatureBottomSpace = 10.0;
      logoHeight = 40.0;
      headerSpacing = 2.0;
    } else if (entryCount <= 60) {
      summaryRowPadding = 0.9;
      summaryFontSize = 7.5;
      signatureTopMargin = 4.0;
      signatureBottomSpace = 6.0;
      logoHeight = 36.0;
      headerSpacing = 1.5;
    } else {
      summaryRowPadding = 0.3;
      summaryFontSize = 6.5;
      signatureTopMargin = 1.0;
      signatureBottomSpace = 2.0;
      logoHeight = 28.0;
      headerSpacing = 0.8;
    }

    pdf.addPage(
      pw.Page(
        pageFormat: format,
        margin: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        textDirection: pw.TextDirection.rtl,
        build: (pw.Context ctx) {
          final now = DateTime.now();
          final printDateStr =
              '${now.year}/${now.month.toString().padLeft(2, '0')}/${now.day.toString().padLeft(2, '0')}';

          return pw.Stack(
            children: [
              pw.Positioned(
                left: 0,
                right: 0,
                top: 0,
                bottom: 16,
                child: pw.FittedBox(
                  fit: pw.BoxFit.scaleDown,
                  alignment: pw.Alignment.topLeft,
                  child: pw.Container(
                    width: format.width - 24,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                      children: [
                        // الشريط العلوي للتوثيق والتدقيق الإلكتروني (Top Audit Bar)
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          margin: const pw.EdgeInsets.only(bottom: 3),
                          decoration: const pw.BoxDecoration(
                            border: pw.Border(
                              bottom: pw.BorderSide(
                                color: PdfColors.grey400,
                                width: 0.5,
                              ),
                            ),
                          ),
                          child: pw.Row(
                            mainAxisAlignment:
                                pw.MainAxisAlignment.spaceBetween,
                            children: [
                              pw.Text(
                                'تم استخراج هذا البيان إلكترونياً عبر منظومة تدرج الأساسي المجرد | إعداد وتطوير: Eng. Marwan Elhebishy',
                                style: pw.TextStyle(
                                  font: font,
                                  fontSize: 7,
                                  color: PdfColors.grey800,
                                ),
                                textDirection: pw.TextDirection.rtl,
                              ),
                              pw.Text(
                                'طُبع بتاريخ: ${AppFormatters.toArabicDigits(printDateStr)}',
                                style: pw.TextStyle(
                                  font: font,
                                  fontSize: 7,
                                  color: PdfColors.grey800,
                                ),
                                textDirection: pw.TextDirection.rtl,
                              ),
                            ],
                          ),
                        ),

                        // 1. ترويسة البيان الرسمية
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: pw.CrossAxisAlignment.center,
                          children: [
                            pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                pw.Text(
                                  'الهيئة القومية لسكك حديد مصر',
                                  style: pw.TextStyle(
                                    font: boldFont,
                                    fontSize: 10.5,
                                  ),
                                  textDirection: pw.TextDirection.rtl,
                                ),
                                pw.SizedBox(height: 1),
                                pw.Text(
                                  'قطاع الموارد البشرية بطنطا',
                                  style: pw.TextStyle(
                                    font: boldFont,
                                    fontSize: 12.5,
                                  ),
                                  textDirection: pw.TextDirection.rtl,
                                ),
                              ],
                            ),
                            pw.Column(
                              children: [
                                pw.Text(
                                  'بيان تدرج الأساسي المجرد',
                                  style: pw.TextStyle(
                                    font: boldFont,
                                    fontSize: 14,
                                  ),
                                  textDirection: pw.TextDirection.rtl,
                                ),
                                pw.Text(
                                  'بيان تدرج المرتب الأساسي المجرد لحساب المعاش',
                                  style: pw.TextStyle(
                                    font: boldFont,
                                    fontSize: 9,
                                  ),
                                  textDirection: pw.TextDirection.rtl,
                                ),
                                pw.SizedBox(height: 2),
                                pw.Text(
                                  'التدرج حتى سنة ${AppFormatters.toArabicDigits(endYear.toString())}',
                                  style: pw.TextStyle(
                                    font: boldFont,
                                    fontSize: 7,
                                    color: PdfColors.grey800,
                                  ),
                                  textDirection: pw.TextDirection.rtl,
                                ),
                                if (includesForecast)
                                  pw.Text(
                                    'السنوات بعد ${AppFormatters.toArabicDigits(currentYear.toString())} تقديرية',
                                    style: pw.TextStyle(
                                      font: boldFont,
                                      fontSize: 6.5,
                                      color: const PdfColor(0.62, 0.34, 0.03),
                                    ),
                                    textDirection: pw.TextDirection.rtl,
                                  ),
                              ],
                            ),
                            pw.Row(
                              crossAxisAlignment: pw.CrossAxisAlignment.center,
                              children: [
                                // ختم التوثيق الإلكتروني الرقمي (Digital System Verification Stamp)
                                pw.Container(
                                  padding: const pw.EdgeInsets.symmetric(
                                    horizontal: 5,
                                    vertical: 3,
                                  ),
                                  decoration: pw.BoxDecoration(
                                    border: pw.Border.all(
                                      color: PdfColors.grey600,
                                      width: 0.6,
                                    ),
                                    borderRadius: const pw.BorderRadius.all(
                                      pw.Radius.circular(4),
                                    ),
                                    color: PdfColors.grey100,
                                  ),
                                  child: pw.Column(
                                    crossAxisAlignment:
                                        pw.CrossAxisAlignment.start,
                                    children: [
                                      pw.Text(
                                        'SYSTEM VERIFIED • BARE BASIC',
                                        style: pw.TextStyle(
                                          font: boldFont,
                                          fontSize: 5.5,
                                          color: PdfColors.grey800,
                                        ),
                                      ),
                                      pw.SizedBox(height: 1),
                                      pw.Text(
                                        'Eng. Marwan Elhebishy',
                                        style: pw.TextStyle(
                                          font: boldFont,
                                          fontSize: 6.0,
                                          color: PdfColors.black,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                pw.SizedBox(width: 8),
                                pw.Container(
                                  width: 105,
                                  height: logoHeight,
                                  margin: const pw.EdgeInsets.only(
                                    right: 4,
                                    left: 4,
                                  ),
                                  child: pw.Image(
                                    logoImage,
                                    fit: pw.BoxFit.contain,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        pw.SizedBox(height: headerSpacing),

                        // 2. بطاقة بيانات الموظف
                        pw.Container(
                          decoration: pw.BoxDecoration(
                            border: pw.Border.all(
                              color: PdfColors.black,
                              width: 0.8,
                            ),
                          ),
                          padding: const pw.EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          child: pw.Column(
                            children: [
                              pw.Row(
                                mainAxisAlignment:
                                    pw.MainAxisAlignment.spaceBetween,
                                children: [
                                  pw.Expanded(
                                    flex: 32,
                                    child: _buildInfoItem(
                                      'الاسم',
                                      employee.name,
                                      boldFont,
                                      font,
                                      isBoldVal: true,
                                    ),
                                  ),
                                  pw.Expanded(
                                    flex: 20,
                                    child: _buildInfoItem(
                                      'القطاع',
                                      employee.sector ?? '-',
                                      boldFont,
                                      font,
                                    ),
                                  ),
                                  pw.Expanded(
                                    flex: 18,
                                    child: _buildInfoItem(
                                      'المنطقة',
                                      employee.region ?? '-',
                                      boldFont,
                                      font,
                                    ),
                                  ),
                                  pw.Expanded(
                                    flex: 20,
                                    child: _buildInfoItem(
                                      'رقم ساب',
                                      AppFormatters.toArabicDigits(
                                        employee.sapId.toString(),
                                      ),
                                      boldFont,
                                      font,
                                      isBoldVal: true,
                                    ),
                                  ),
                                ],
                              ),
                              pw.SizedBox(height: 2.5),
                              pw.Row(
                                mainAxisAlignment:
                                    pw.MainAxisAlignment.spaceBetween,
                                children: [
                                  pw.Expanded(
                                    flex: 32,
                                    child: _buildInfoItem(
                                      'الوظيفة',
                                      employee.jobTitle ?? '-',
                                      boldFont,
                                      font,
                                    ),
                                  ),
                                  pw.Expanded(
                                    flex: 20,
                                    child: _buildInfoItem(
                                      'تاريخ التعيين',
                                      AppFormatters.toArabicDigits(
                                        AppFormatters.formatDate(
                                          employee.hireDate,
                                        ),
                                      ),
                                      boldFont,
                                      font,
                                      isBoldVal: true,
                                    ),
                                  ),
                                  pw.Expanded(
                                    flex: 20,
                                    child: _buildInfoItem(
                                      'تاريخ الميلاد',
                                      AppFormatters.toArabicDigits(
                                        AppFormatters.formatDate(
                                          employee.birthDate,
                                        ),
                                      ),
                                      boldFont,
                                      font,
                                      isBoldVal: true,
                                    ),
                                  ),
                                  pw.Expanded(flex: 18, child: pw.Container()),
                                ],
                              ),
                            ],
                          ),
                        ),
                        pw.SizedBox(height: headerSpacing),

                        // 3. جدول التدرج (بعرض الصفحة الكامل)
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(vertical: 2),
                          decoration: pw.BoxDecoration(
                            border: pw.Border.all(
                              color: PdfColors.black,
                              width: 0.8,
                            ),
                            color: PdfColors.grey200,
                          ),
                          child: pw.Center(
                            child: pw.Text(
                              'شريط تدرج الأساسي المجرد',
                              style: pw.TextStyle(
                                font: boldFont,
                                fontSize: 9.5,
                              ),
                              textDirection: pw.TextDirection.rtl,
                            ),
                          ),
                        ),
                        pw.TableHelper.fromTextArray(
                          border: pw.TableBorder.all(
                            color: PdfColors.black,
                            width: 0.5,
                          ),
                          columnWidths: const {
                            0: pw.FlexColumnWidth(1.9), // البيان
                            1: pw.FlexColumnWidth(1.15), // الدرجة
                            2: pw.FlexColumnWidth(1.15), // المجرد
                            3: pw.FlexColumnWidth(1.35), // التاريخ
                          },
                          headerStyle: pw.TextStyle(
                            font: boldFont,
                            fontSize: progHeaderFontSize,
                          ),
                          cellStyle: pw.TextStyle(
                            font: boldFont,
                            fontSize: progCellFontSize,
                          ),
                          headerDecoration: const pw.BoxDecoration(
                            color: PdfColors.grey200,
                          ),
                          cellAlignment: pw.Alignment.center,
                          headerAlignment: pw.Alignment.center,
                          cellPadding: pw.EdgeInsets.symmetric(
                            horizontal: 1.0,
                            vertical: progVerticalPadding,
                          ),
                          headers: ['البيان', 'الدرجة', 'المجرد', 'التاريخ'],
                          data: entries.map((e) {
                            final isForecast = e.date.year > currentYear;
                            final eventLabel = e.eventType.trim().isEmpty
                                ? (isForecast ? 'تقديري' : '-')
                                : (isForecast
                                      ? '${e.eventType} • تقديري'
                                      : e.eventType);
                            return [
                              AppFormatters.toArabicDigits(eventLabel),
                              e.degreeName ?? '-',
                              AppFormatters.toArabicDigits(
                                e.bareBasic.toStringAsFixed(1),
                              ),
                              AppFormatters.toArabicDigits(
                                '${e.date.year}/${e.date.month.toString().padLeft(2, '0')}/${e.date.day.toString().padLeft(2, '0')}',
                              ),
                            ];
                          }).toList(),
                          cellDecoration: (colIndex, cellData, rowNum) {
                            final dataIndex = rowNum - 1;
                            if (dataIndex < 0 || dataIndex >= entries.length) {
                              return const pw.BoxDecoration();
                            }
                            final entry = entries[dataIndex];
                            if (entry.date.year > currentYear) {
                              return const pw.BoxDecoration(
                                color: PdfColor(1, 0.96, 0.82),
                              );
                            }
                            final hasEvent = entry.eventType.trim().isNotEmpty;
                            if (hasEvent) {
                              return const pw.BoxDecoration(
                                color: PdfColors.grey300,
                              );
                            } else if (dataIndex % 2 == 1) {
                              return const pw.BoxDecoration(
                                color: PdfColors.grey100,
                              );
                            } else {
                              return const pw.BoxDecoration();
                            }
                          },
                        ),

                        pw.SizedBox(height: headerSpacing + 2),

                        // 4. ملخص التدرج
                        pw.Container(
                          decoration: pw.BoxDecoration(
                            border: pw.Border.all(
                              color: PdfColors.black,
                              width: 0.8,
                            ),
                          ),
                          child: pw.Column(
                            children: [
                              pw.Container(
                                width: double.infinity,
                                padding: const pw.EdgeInsets.symmetric(
                                  vertical: 2,
                                ),
                                color: PdfColors.grey200,
                                child: pw.Center(
                                  child: pw.Text(
                                    'ملخص تدرج الأساسي المجرد',
                                    style: pw.TextStyle(
                                      font: boldFont,
                                      fontSize: 9.5,
                                    ),
                                    textDirection: pw.TextDirection.rtl,
                                  ),
                                ),
                              ),
                              pw.Row(
                                crossAxisAlignment: pw.CrossAxisAlignment.start,
                                children: [
                                  pw.Expanded(
                                    child: pw.Column(
                                      children: [
                                        _summaryRow(
                                          'الأساسي المجرد النهائي',
                                          AppFormatters.toArabicDigits(
                                            summary.finalBareBasic
                                                .toStringAsFixed(2),
                                          ),
                                          boldFont,
                                          fontSize: summaryFontSize,
                                          paddingVertical: summaryRowPadding,
                                          isHeader: true,
                                        ),
                                        _summaryRow(
                                          'الدرجة الحالية',
                                          summary.finalDegree,
                                          boldFont,
                                          fontSize: summaryFontSize,
                                          paddingVertical: summaryRowPadding,
                                        ),
                                        _summaryRow(
                                          'سنة استحقاق أول دورية',
                                          AppFormatters.toArabicDigits(
                                            summary.firstPeriodicYear
                                                .toString(),
                                          ),
                                          boldFont,
                                          fontSize: summaryFontSize,
                                          paddingVertical: summaryRowPadding,
                                        ),
                                      ],
                                    ),
                                  ),
                                  pw.Container(
                                    width: 0.6,
                                    color: PdfColors.black,
                                  ),
                                  pw.Expanded(
                                    child: pw.Column(
                                      children: [
                                        _summaryRow(
                                          'إجمالي العلاوات الدورية',
                                          AppFormatters.toArabicDigits(
                                            summary.totalPeriodic
                                                .toStringAsFixed(2),
                                          ),
                                          boldFont,
                                          fontSize: summaryFontSize,
                                          paddingVertical: summaryRowPadding,
                                        ),
                                        _summaryRow(
                                          'إجمالي العلاوات التشجيعية',
                                          AppFormatters.toArabicDigits(
                                            summary.totalIncentive
                                                .toStringAsFixed(2),
                                          ),
                                          boldFont,
                                          fontSize: summaryFontSize,
                                          paddingVertical: summaryRowPadding,
                                        ),
                                        _summaryRow(
                                          'إجمالي الترقيات والتسويات',
                                          AppFormatters.toArabicDigits(
                                            summary.totalPromotionAndSettlement
                                                .toStringAsFixed(2),
                                          ),
                                          boldFont,
                                          fontSize: summaryFontSize,
                                          paddingVertical: summaryRowPadding,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        pw.SizedBox(height: signatureTopMargin),

                        // 5. خانة التوقيعات والاعتماد الرسمي
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(horizontal: 2),
                          child: pw.Row(
                            mainAxisAlignment:
                                pw.MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Column(
                                crossAxisAlignment:
                                    pw.CrossAxisAlignment.center,
                                children: [
                                  pw.Text(
                                    'إعداد واستخراج إلكتروني:',
                                    style: pw.TextStyle(
                                      font: font,
                                      fontSize: 6.5,
                                      color: PdfColors.grey700,
                                    ),
                                    textDirection: pw.TextDirection.rtl,
                                  ),
                                  pw.SizedBox(height: 1),
                                  pw.Text(
                                    'Eng. Marwan Elhebishy',
                                    style: pw.TextStyle(
                                      font: boldFont,
                                      fontSize: 7.2,
                                    ),
                                  ),
                                ],
                              ),
                              pw.Column(
                                crossAxisAlignment:
                                    pw.CrossAxisAlignment.center,
                                children: [
                                  pw.Text(
                                    'مـراجـعـة:',
                                    style: pw.TextStyle(
                                      font: boldFont,
                                      fontSize: 7.5,
                                    ),
                                    textDirection: pw.TextDirection.rtl,
                                  ),
                                  pw.SizedBox(height: 1),
                                  pw.Text(
                                    '....................',
                                    style: pw.TextStyle(
                                      font: font,
                                      fontSize: 7.0,
                                    ),
                                  ),
                                ],
                              ),
                              pw.Column(
                                crossAxisAlignment:
                                    pw.CrossAxisAlignment.center,
                                children: [
                                  pw.Text(
                                    'يعتمد،،،',
                                    style: pw.TextStyle(
                                      font: font,
                                      fontSize: 7.0,
                                    ),
                                    textDirection: pw.TextDirection.rtl,
                                  ),
                                  pw.SizedBox(height: 1),
                                  pw.Text(
                                    'مدير إدارة شئون العاملين بطنطا',
                                    style: pw.TextStyle(
                                      font: boldFont,
                                      fontSize: 8.0,
                                    ),
                                    textDirection: pw.TextDirection.rtl,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        pw.SizedBox(height: signatureBottomSpace),
                      ],
                    ),
                  ),
                ),
              ),
              // 6. شريط التدقيق والتوثيق الإلكتروني أسفل الصفحة (Audit Footer)
              pw.Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 2,
                  ),
                  decoration: const pw.BoxDecoration(
                    border: pw.Border(
                      top: pw.BorderSide(color: PdfColors.grey400, width: 0.5),
                    ),
                  ),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        'تم استخراج هذا البيان إلكترونياً عبر منظومة تدرج الأساسي المجرد | إعداد وتطوير: Eng. Marwan Elhebishy',
                        style: pw.TextStyle(
                          font: font,
                          fontSize: 7,
                          color: PdfColors.grey800,
                        ),
                        textDirection: pw.TextDirection.rtl,
                      ),
                      pw.Text(
                        'طُبع بتاريخ: ${AppFormatters.toArabicDigits(printDateStr)}',
                        style: pw.TextStyle(
                          font: font,
                          fontSize: 7,
                          color: PdfColors.grey800,
                        ),
                        textDirection: pw.TextDirection.rtl,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  static pw.Widget _summaryRow(
    String label,
    String value,
    pw.Font fontStyle, {
    bool isHeader = false,
    double fontSize = 9.5,
    double paddingVertical = 2.0,
  }) {
    return pw.Container(
      color: isHeader ? PdfColors.grey200 : null,
      padding: pw.EdgeInsets.symmetric(
        horizontal: 6,
        vertical: paddingVertical,
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            AppFormatters.toArabicDigits(label),
            style: pw.TextStyle(font: fontStyle, fontSize: fontSize),
            textDirection: pw.TextDirection.rtl,
          ),
          pw.Text(
            value,
            style: pw.TextStyle(font: fontStyle, fontSize: fontSize),
            textDirection: pw.TextDirection.rtl,
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildInfoItem(
    String label,
    String value,
    pw.Font boldFont,
    pw.Font font, {
    bool isBoldVal = true,
  }) {
    return pw.RichText(
      textDirection: pw.TextDirection.rtl,
      text: pw.TextSpan(
        children: [
          pw.TextSpan(
            text: '$label: ',
            style: pw.TextStyle(font: boldFont, fontSize: 9.5),
          ),
          pw.TextSpan(
            text: value,
            style: pw.TextStyle(
              font: isBoldVal ? boldFont : font,
              fontSize: 9.5,
            ),
          ),
        ],
      ),
    );
  }
}
