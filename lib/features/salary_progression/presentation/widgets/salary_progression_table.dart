import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/glass_surface.dart';
import '../../../../models/calculation_models.dart';
import '../cubit/salary_progression_cubit.dart';
import 'last_year_selector.dart';
import 'special_event_dialog.dart';

class SalaryProgressionTable extends StatelessWidget {
  final CalculationResult result;

  const SalaryProgressionTable({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final entries = result.progressionEntries;
    final state = context.read<SalaryProgressionCubit>().state;
    final hireYear = state.employee?.parsedHireDate?.year ?? 2000;

    return GlassSurface(
      borderRadius: BorderRadius.circular(20),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 6),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'تدرج الأساسي المجرد',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                if (state.effectiveLastYear > DateTime.now().year) ...[
                  Text(
                    'بعد ${DateTime.now().year}: تقديري',
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.warning,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                LastYearSelector(
                  selectedYear: state.effectiveLastYear,
                  minimumYear: hireYear,
                  onChanged: context
                      .read<SalaryProgressionCubit>()
                      .updateLastYear,
                ),
              ],
            ),
          ),

          // Table Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.deepText, AppColors.textSlate],
                begin: Alignment.centerRight,
                end: Alignment.centerLeft,
              ),
            ),
            child: const Row(
              children: [
                _HeaderCell(text: 'م', flex: 1),
                _HeaderCell(text: 'التاريخ', flex: 2),
                _HeaderCell(text: 'دورية', flex: 2),
                _HeaderCell(text: 'الأساسي المجرد', flex: 2),
                _HeaderCell(text: 'تشجيعية', flex: 2),
                _HeaderCell(text: 'ترقية/تسوية', flex: 2),
                _HeaderCell(text: 'الدرجة', flex: 2),
                _HeaderCell(text: 'البيان', flex: 3),
                _HeaderCell(text: 'إجراء', flex: 1),
              ],
            ),
          ),

          // Table Rows
          Expanded(
            child: ListView.separated(
              itemCount: entries.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final entry = entries[index];
                final isEven = index.isEven;
                final isMilestone = index == entries.length - 1;

                return _buildRow(context, entry, index, isEven, isMilestone);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(
    BuildContext context,
    ProgressionEntry entry,
    int index,
    bool isEven,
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

    Color rowBg;
    Color? borderColor;
    Color badgeBg;
    Color badgeTextColor;
    Color badgeBorderColor;

    if (isMedium) {
      rowBg = AppColors.pillWarningBg.withValues(alpha: 0.64);
      borderColor = AppColors.warningBorder;
      badgeBg = AppColors.warningLight;
      badgeTextColor = AppColors.warning;
      badgeBorderColor = AppColors.warningBorder;
    } else if (isPoor) {
      rowBg = AppColors.pillErrorBg.withValues(alpha: 0.66);
      borderColor = AppColors.pillErrorBg;
      badgeBg = AppColors.pillErrorBg;
      badgeTextColor = AppColors.error;
      badgeBorderColor = AppColors.error;
    } else if ((isPromo ? 1 : 0) +
            (isIncentive ? 1 : 0) +
            (isSettlement ? 1 : 0) >
        1) {
      rowBg = AppColors.primaryLight.withValues(alpha: 0.66);
      borderColor = AppColors.pillAzurBorder;
      badgeBg = AppColors.primaryLight;
      badgeTextColor = AppColors.deepPurple;
      badgeBorderColor = AppColors.pillAzurBorder;
    } else if (isPromo) {
      rowBg = AppColors.pillAzurBg.withValues(alpha: 0.66);
      borderColor = AppColors.pillAzurBorder;
      badgeBg = AppColors.primaryLight;
      badgeTextColor = AppColors.azur;
      badgeBorderColor = AppColors.pillAzurBorder;
    } else if (isIncentive) {
      rowBg = AppColors.pillSuccessBg.withValues(alpha: 0.64);
      borderColor = AppColors.pillSuccessLightBorder;
      badgeBg = AppColors.pillSuccessLightBg;
      badgeTextColor = AppColors.greenDark;
      badgeBorderColor = AppColors.success;
    } else if (isSettlement) {
      rowBg = AppColors.pillPurpleBg.withValues(alpha: 0.66);
      borderColor = AppColors.pillPurpleBorder;
      badgeBg = AppColors.pillPurpleBg;
      badgeTextColor = AppColors.deepPurple;
      badgeBorderColor = AppColors.pillPurpleBorder;
    } else if (isHire) {
      rowBg = AppColors.pillSuccessBg;
      borderColor = AppColors.pillSuccessBorder;
      badgeBg = AppColors.pillSuccessLightBg;
      badgeTextColor = AppColors.greenDark;
      badgeBorderColor = AppColors.pillSuccessLightBorder;
    } else if (isForecast) {
      rowBg = AppColors.warningLight.withValues(alpha: 0.38);
      borderColor = AppColors.warningBorder.withValues(alpha: 0.65);
      badgeBg = AppColors.warningLight;
      badgeTextColor = AppColors.warning;
      badgeBorderColor = AppColors.warningBorder;
    } else if (isMilestone) {
      rowBg = AppColors.borderSettlement;
      borderColor = null;
      badgeBg = AppColors.surface.withValues(alpha: 0.0);
      badgeTextColor = AppColors.textPrimary;
      badgeBorderColor = AppColors.surface.withValues(alpha: 0.0);
    } else {
      rowBg = isEven
          ? AppColors.glassSurfaceSoft
          : AppColors.glassSurface.withValues(alpha: 0.36);
      borderColor = null;
      badgeBg = AppColors.surface.withValues(alpha: 0.0);
      badgeTextColor = AppColors.textPrimary;
      badgeBorderColor = AppColors.surface.withValues(alpha: 0.0);
    }

    return Container(
      decoration: BoxDecoration(
        color: rowBg,
        border: borderColor != null
            ? Border.all(color: borderColor, width: 1.2)
            : null,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10.5),
      child: Row(
        children: [
          // Index
          Expanded(
            flex: 1,
            child: Text(
              '${index + 1}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // Date
          Expanded(
            flex: 2,
            child: Text(
              dateStr,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isSpecial ? FontWeight.bold : FontWeight.w600,
                color: isSpecial ? AppColors.deepText : AppColors.textPrimary,
              ),
            ),
          ),

          // Periodic (Ø¯ÙˆØ±ÙŠØ©)
          Expanded(
            flex: 2,
            child: Text(
              entry.periodicAmount > 0
                  ? entry.periodicAmount.toStringAsFixed(1)
                  : '-',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),

          // Bare Basic (Ø§Ù„Ø£Ø³Ø§Ø³ÙŠ Ø§Ù„Ù…Ø¬Ø±Ø¯)
          Expanded(
            flex: 2,
            child: Text(
              entry.bareBasic.toStringAsFixed(1),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.emerald,
              ),
            ),
          ),

          // Incentive (ØªØ´Ø¬ÙŠØ¹ÙŠØ© / Ø®ØµÙ… ØªÙ‚Ø±ÙŠØ±)
          Expanded(
            flex: 2,
            child: () {
              String incText = '-';
              Color incColor = AppColors.textMuted;
              if (entry.incentiveAmount > 0) {
                incText = '+${entry.incentiveAmount.toStringAsFixed(1)}';
                incColor = AppColors.success;
              } else if (entry.incentiveAmount < 0) {
                incText = entry.incentiveAmount.toStringAsFixed(1);
                incColor = AppColors.error;
              }
              return Text(
                incText,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: incColor,
                ),
              );
            }(),
          ),

          // Promotion / Settlement (ØªØ±Ù‚ÙŠØ© / ØªØ³ÙˆÙŠØ©)
          Expanded(
            flex: 2,
            child: () {
              String promSettlText = '-';
              Color promSettlColor = AppColors.textMuted;
              if (entry.settlementAmount > 0) {
                promSettlText = '+${entry.settlementAmount.toStringAsFixed(1)}';
                promSettlColor = AppColors.deepPurple;
              } else if (entry.promotionGrade > 0) {
                promSettlText = '+${entry.promotionGrade.toStringAsFixed(1)}';
                promSettlColor = AppColors.azur;
              } else if (isPromo) {
                promSettlText = 'ترقية';
                promSettlColor = AppColors.azur;
              }
              return Text(
                promSettlText,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w900,
                  color: promSettlColor,
                ),
              );
            }(),
          ),

          // Degree (Ø§Ù„Ø¯Ø±Ø¬Ø©)
          Expanded(
            flex: 2,
            child: Text(
              entry.degreeName ?? '-',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ),

          // Event Type / Statement (Ø§Ù„Ø¨ÙŠØ§Ù†)
          Expanded(
            flex: 3,
            child: Center(
              child: isSpecial || isForecast
                  ? Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: badgeBorderColor),
                      ),
                      child: Text(
                        isForecast
                            ? (isSpecial
                                  ? '${entry.eventType} • تقديري'
                                  : 'تقديري')
                            : entry.eventType,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: badgeTextColor,
                        ),
                      ),
                    )
                  : const Text(
                      '-',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),

          // Action Button
          Expanded(
            flex: 1,
            child: Center(
              child: IconButton(
                icon: Icon(
                  isSpecial
                      ? Icons.edit_note_rounded
                      : Icons.add_circle_outline_rounded,
                  size: 20,
                  color: isSpecial ? badgeTextColor : AppColors.primary,
                ),
                tooltip: 'إضافة / تعديل حركة في هذه السنة',
                onPressed: () async {
                  final cubit = context.read<SalaryProgressionCubit>();
                  final state = cubit.state;
                  final newEvent = await showSpecialEventDialog(
                    context: context,
                    calcResult: state.calculationResult ?? result,
                    initialBasic: state.initialBasic,
                    selectedYear: entry.date.year,
                  );
                  if (newEvent != null && context.mounted) {
                    cubit.addSpecialEvent(newEvent);
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final String text;
  final int flex;

  const _HeaderCell({required this.text, required this.flex});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: AppColors.surface,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
