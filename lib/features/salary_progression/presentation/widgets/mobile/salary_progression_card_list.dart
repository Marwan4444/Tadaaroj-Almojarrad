import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/widgets/glass_surface.dart';
import '../../../../../models/calculation_models.dart';
import '../../cubit/salary_progression_cubit.dart';
import '../last_year_selector.dart';
import '../special_event_dialog.dart';

class SalaryProgressionMobileList extends StatefulWidget {
  final CalculationResult result;

  const SalaryProgressionMobileList({super.key, required this.result});

  @override
  State<SalaryProgressionMobileList> createState() =>
      _SalaryProgressionMobileListState();
}

class _SalaryProgressionMobileListState
    extends State<SalaryProgressionMobileList> {
  bool _isTableView = false; // Toggle between cards & full table

  @override
  Widget build(BuildContext context) {
    final entries = widget.result.progressionEntries;

    return Column(
      children: [
        // View mode and selectable end year.
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'تدرج الأساسي المجرد (${entries.length} حركة)',
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 6),
                  GlassSurface(
                    padding: const EdgeInsets.all(2),
                    borderRadius: BorderRadius.circular(12),
                    blurSigma: 12,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildToggleButton(
                          label: 'بطاقات',
                          icon: Icons.view_agenda_rounded,
                          isActive: !_isTableView,
                          onTap: () => setState(() => _isTableView = false),
                        ),
                        _buildToggleButton(
                          label: 'جدول',
                          icon: Icons.table_chart_rounded,
                          isActive: _isTableView,
                          onTap: () => setState(() => _isTableView = true),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: LastYearSelector(
                  selectedYear: context
                      .read<SalaryProgressionCubit>()
                      .state
                      .effectiveLastYear,
                  minimumYear:
                      context
                          .read<SalaryProgressionCubit>()
                          .state
                          .employee
                          ?.parsedHireDate
                          ?.year ??
                      2000,
                  onChanged: context
                      .read<SalaryProgressionCubit>()
                      .updateLastYear,
                ),
              ),
              if (context
                      .read<SalaryProgressionCubit>()
                      .state
                      .effectiveLastYear >
                  DateTime.now().year)
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Text(
                      'السنوات بعد ${DateTime.now().year} تقديرية',
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 10,
                        color: AppColors.warning,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),

        const SizedBox(height: 4),

        // Main List or Table
        Expanded(
          child: _isTableView
              ? _buildHorizontalScrollView(entries)
              : _buildCardsListView(entries),
        ),
      ],
    );
  }

  Widget _buildToggleButton({
    required String label,
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.glassSurfaceStrong
              : AppColors.glassSurfaceSoft.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isActive ? AppColors.glassBorder : Colors.transparent,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: AppColors.shadowSubtleDeep,
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 13,
              color: isActive ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 11,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
                color: isActive ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- CARDS VIEW ---
  Widget _buildCardsListView(List<ProgressionEntry> entries) {
    return ListView.separated(
      itemCount: entries.length,
      separatorBuilder: (ctx, idx) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final entry = entries[index];
        final isMilestone = index == entries.length - 1;
        return _buildEntryCard(context, entry, index, isMilestone);
      },
    );
  }

  Widget _buildEntryCard(
    BuildContext context,
    ProgressionEntry entry,
    int index,
    bool isMilestone,
  ) {
    final dateStr =
        '${entry.date.year}/${entry.date.month.toString().padLeft(2, '0')}/${entry.date.day.toString().padLeft(2, '0')}';

    final isHire = entry.eventType.contains('تعيين');
    final isPromo = entry.eventType.contains('ترقية');
    final isIncentive = entry.eventType.contains('تشجيعية');
    final isMedium = entry.eventType.contains('وسط');
    final isPoor = entry.eventType.contains('ضعيف');
    final isSettlement = entry.eventType.contains('تسوية');
    final isSpecial = entry.eventType.isNotEmpty;
    final isForecast = entry.date.year > DateTime.now().year;

    Color badgeBg = AppColors.borderSettlement;
    Color badgeColor = AppColors.textPrimary;
    Color borderColor = AppColors.border;

    if (isMedium) {
      badgeBg = AppColors.warningLight;
      badgeColor = AppColors.warning;
      borderColor = AppColors.warningBorder;
    } else if (isPoor) {
      badgeBg = AppColors.pillErrorBg;
      badgeColor = AppColors.error;
      borderColor = AppColors.pillErrorBg;
    } else if (isPromo) {
      badgeBg = AppColors.primaryLight;
      badgeColor = AppColors.azur;
      borderColor = AppColors.pillAzurBorder;
    } else if (isIncentive || isHire) {
      badgeBg = AppColors.pillSuccessLightBg;
      badgeColor = AppColors.greenDark;
      borderColor = AppColors.pillSuccessLightBorder;
    } else if (isSettlement) {
      badgeBg = AppColors.pillPurpleBg;
      badgeColor = AppColors.deepPurple;
      borderColor = AppColors.pillPurpleBorder;
    } else if (isForecast) {
      badgeBg = AppColors.warningLight;
      badgeColor = AppColors.warning;
      borderColor = AppColors.warningBorder;
    }

    return GlassSurface(
      tintColor: isForecast
          ? AppColors.warningLight.withValues(alpha: 0.38)
          : (isMilestone ? AppColors.glassSurfaceStrong : null),
      blurSigma: 0,
      showShadow: false,
      showDewHighlights: false,
      borderColor: isForecast
          ? AppColors.warningBorder.withValues(alpha: 0.68)
          : isSpecial
          ? borderColor.withValues(alpha: 0.66)
          : AppColors.glassBorder,
      padding: const EdgeInsets.all(10),
      borderRadius: BorderRadius.circular(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Card Top Row: Index + Date + Degree + Event Badge + Action
          Row(
            children: [
              // Index
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),

              // Date
              Text(
                dateStr,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: AppColors.deepText,
                ),
              ),

              const SizedBox(width: 6),

              // Degree (Flexible)
              if (entry.degreeName != null && entry.degreeName!.isNotEmpty)
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1.5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.borderSettlement,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      entry.degreeName!,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),

              const Spacer(),

              // Event Badge
              if (isSpecial || isForecast)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    isForecast
                        ? (isSpecial ? '${entry.eventType} • تقديري' : 'تقديري')
                        : entry.eventType,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                      color: badgeColor,
                    ),
                  ),
                ),

              const SizedBox(width: 4),

              // Add/Edit button
              IconButton(
                icon: Icon(
                  isSpecial
                      ? Icons.edit_note_rounded
                      : Icons.add_circle_outline_rounded,
                  size: 19,
                  color: isSpecial ? badgeColor : AppColors.primary,
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                tooltip: 'إضافة / تعديل حركة',
                onPressed: () async {
                  final cubit = context.read<SalaryProgressionCubit>();
                  final state = cubit.state;
                  final newEvent = await showSpecialEventDialog(
                    context: context,
                    calcResult: state.calculationResult ?? widget.result,
                    initialBasic: state.initialBasic,
                    selectedYear: entry.date.year,
                  );
                  if (newEvent != null && context.mounted) {
                    cubit.addSpecialEvent(newEvent);
                  }
                },
              ),
            ],
          ),

          const SizedBox(height: 8),
          const Divider(height: 1, color: AppColors.borderSettlement),
          const SizedBox(height: 8),

          // Card Financial Breakdown Grid
          Row(
            children: [
              // Ø§Ù„Ù…Ø¬Ø±Ø¯
              Expanded(
                child: _buildMetricCell(
                  label: 'الأساسي المجرد',
                  value: '${entry.bareBasic.toStringAsFixed(1)} ج',
                  valueColor: AppColors.emerald,
                  isBold: true,
                ),
              ),
              // Ø¯ÙˆØ±ÙŠØ©
              Expanded(
                child: _buildMetricCell(
                  label: 'دورية',
                  value: entry.periodicAmount > 0
                      ? '${entry.periodicAmount.toStringAsFixed(1)} ج'
                      : '-',
                  valueColor: AppColors.textSecondary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          Row(
            children: [
              // ØªØ´Ø¬ÙŠØ¹ÙŠØ© / Ø®ØµÙ…
              Expanded(
                child: _buildMetricCell(
                  label: 'تشجيعية / خصم',
                  value: entry.incentiveAmount > 0
                      ? '+${entry.incentiveAmount.toStringAsFixed(1)} ج'
                      : (entry.incentiveAmount < 0
                            ? '${entry.incentiveAmount.toStringAsFixed(1)} ج'
                            : '-'),
                  valueColor: entry.incentiveAmount > 0
                      ? AppColors.success
                      : (entry.incentiveAmount < 0
                            ? AppColors.error
                            : AppColors.textMuted),
                ),
              ),
              // ØªØ±Ù‚ÙŠØ© / ØªØ³ÙˆÙŠØ©
              Expanded(
                child: _buildMetricCell(
                  label: 'ترقية / تسوية',
                  value: entry.settlementAmount > 0
                      ? '+${entry.settlementAmount.toStringAsFixed(1)} ج'
                      : (entry.promotionGrade > 0
                            ? '+${entry.promotionGrade.toStringAsFixed(1)} ج'
                            : (isPromo ? 'ترقية' : '-')),
                  valueColor: AppColors.deepPurple,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCell({
    required String label,
    required String value,
    required Color valueColor,
    bool isBold = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Cairo',
            fontSize: 9.5,
            color: AppColors.textMuted,
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: isBold ? 12 : 11,
            fontWeight: isBold ? FontWeight.w900 : FontWeight.bold,
            color: valueColor,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  // --- HORIZONTAL SCROLL TABLE VIEW ---
  Widget _buildHorizontalScrollView(List<ProgressionEntry> entries) {
    return GlassSurface(
      borderRadius: BorderRadius.circular(14),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: 700, // Fixed width for the bare progression columns
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 10,
                ),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.deepText, AppColors.textSlate],
                  ),
                ),
                child: const Row(
                  children: [
                    _TableHead('م', 1),
                    _TableHead('التاريخ', 2),
                    _TableHead('دورية', 2),
                    _TableHead('الأساسي المجرد', 2),
                    _TableHead('تشجيعية', 2),
                    _TableHead('ترقية/تسوية', 2),
                    _TableHead('الدرجة', 2),
                    _TableHead('البيان', 3),
                    _TableHead('إجراء', 1),
                  ],
                ),
              ),

              // Rows
              Expanded(
                child: ListView.separated(
                  itemCount: entries.length,
                  separatorBuilder: (ctx, idx) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    final dateStr =
                        '${entry.date.year}/${entry.date.month.toString().padLeft(2, '0')}/${entry.date.day.toString().padLeft(2, '0')}';
                    final isSpecial = entry.eventType.isNotEmpty;
                    final isForecast = entry.date.year > DateTime.now().year;

                    return Container(
                      color: isForecast
                          ? AppColors.warningLight.withValues(alpha: 0.36)
                          : (index.isEven
                                ? AppColors.glassSurfaceSoft
                                : AppColors.glassSurfaceSoft.withValues(
                                    alpha: 0.58,
                                  )),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          _TableCell(
                            '${index + 1}',
                            1,
                            color: AppColors.textSecondary,
                          ),
                          _TableCell(
                            dateStr,
                            2,
                            isBold: isSpecial,
                            color: isSpecial
                                ? AppColors.deepText
                                : AppColors.textPrimary,
                          ),
                          _TableCell(
                            entry.periodicAmount > 0
                                ? entry.periodicAmount.toStringAsFixed(1)
                                : '-',
                            2,
                          ),
                          _TableCell(
                            entry.bareBasic.toStringAsFixed(1),
                            2,
                            color: AppColors.emerald,
                            isBold: true,
                          ),
                          _TableCell(
                            entry.incentiveAmount > 0
                                ? '+${entry.incentiveAmount.toStringAsFixed(1)}'
                                : (entry.incentiveAmount < 0
                                      ? entry.incentiveAmount.toStringAsFixed(1)
                                      : '-'),
                            2,
                            color: entry.incentiveAmount > 0
                                ? AppColors.success
                                : AppColors.error,
                          ),
                          _TableCell(
                            entry.settlementAmount > 0
                                ? '+${entry.settlementAmount.toStringAsFixed(1)}'
                                : (entry.promotionGrade > 0
                                      ? '+${entry.promotionGrade.toStringAsFixed(1)}'
                                      : '-'),
                            2,
                            color: AppColors.deepPurple,
                          ),
                          _TableCell(entry.degreeName ?? '-', 2),
                          _TableCell(
                            isForecast
                                ? (entry.eventType.isNotEmpty
                                      ? '${entry.eventType} • تقديري'
                                      : 'تقديري')
                                : (entry.eventType.isNotEmpty
                                      ? entry.eventType
                                      : '-'),
                            3,
                            isBold: true,
                          ),
                          Expanded(
                            flex: 1,
                            child: IconButton(
                              icon: const Icon(
                                Icons.edit_note_rounded,
                                size: 18,
                                color: AppColors.primary,
                              ),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              onPressed: () async {
                                final cubit = context
                                    .read<SalaryProgressionCubit>();
                                final state = cubit.state;
                                final newEvent = await showSpecialEventDialog(
                                  context: context,
                                  calcResult:
                                      state.calculationResult ?? widget.result,
                                  initialBasic: state.initialBasic,
                                  selectedYear: entry.date.year,
                                );
                                if (newEvent != null && context.mounted) {
                                  cubit.addSpecialEvent(newEvent);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TableHead extends StatelessWidget {
  final String text;
  final int flex;
  const _TableHead(this.text, this.flex);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontFamily: 'Cairo',
          color: AppColors.surface,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _TableCell extends StatelessWidget {
  final String text;
  final int flex;
  final Color? color;
  final bool isBold;

  const _TableCell(this.text, this.flex, {this.color, this.isBold = false});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 11,
          fontWeight: isBold ? FontWeight.w900 : FontWeight.w600,
          color: color ?? AppColors.textPrimary,
        ),
      ),
    );
  }
}
