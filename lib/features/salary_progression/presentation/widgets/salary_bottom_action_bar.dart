import 'package:flutter/material.dart';
import 'package:tadaaroj_almojarrad/core/constants/app_colors.dart';
import '../../../../core/widgets/glass_surface.dart';
import '../../../../models/employee.dart';
import '../../../../models/calculation_models.dart';
import '../../../bare_print/presentation/views/bare_print_view.dart';

class SalaryBottomActionBar extends StatelessWidget {
  final Employee employee;
  final CalculationResult result;

  const SalaryBottomActionBar({
    super.key,
    required this.employee,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    final summary = result.summary;

    return GlassSurface(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      borderRadius: BorderRadius.circular(22),
      child: Row(
        children: [
          // Ø²Ø± Ø§Ù„Ø·Ø¨Ø§Ø¹Ø© ÙˆÙ…Ø¹Ø§ÙŠÙ†Ø© Ø¨ÙŠØ§Ù† Ø§Ù„Ù…Ø¬Ø±Ø¯
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.glassPrimary,
              foregroundColor: AppColors.surface,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
                side: BorderSide(color: Colors.white.withValues(alpha: 0.48)),
              ),
              shadowColor: AppColors.primary.withValues(alpha: 0.30),
              elevation: 6,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      BarePrintView(employee: employee, result: result),
                ),
              );
            },
            icon: const Icon(Icons.print_rounded, size: 20),
            label: const Text(
              'معاينة وطباعة بيان المجرد (Ctrl+P)',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
          ),

          const SizedBox(width: 16),
          const VerticalDivider(width: 1, color: AppColors.borderDark),
          const SizedBox(width: 16),

          // Ø´Ø±ÙŠØ· Ø§Ù„Ø£Ø±Ù‚Ø§Ù… ÙˆØ§Ù„Ù…Ø¤Ø´Ø±Ø§Øª Ø§Ù„Ù…Ø§Ù„ÙŠØ©
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildMetricItem(
                  title: 'الأساسي المجرد الحالي',
                  value: '${summary.finalBareBasic.toStringAsFixed(1)} ج',
                  color: AppColors.info,
                  isHighlight: true,
                ),
                _buildMetricItem(
                  title: 'الدرجة الحالية',
                  value: summary.finalDegree,
                  color: AppColors.success,
                ),
                _buildMetricItem(
                  title: 'أول دورية',
                  value: '${summary.firstPeriodicYear}',
                  color: AppColors.purple,
                ),
                _buildMetricItem(
                  title: 'إجمالي الدورية',
                  value: '${summary.totalPeriodic.toStringAsFixed(1)} ج',
                  color: AppColors.textSecondary,
                ),
                _buildMetricItem(
                  title: 'إجمالي التشجيعية',
                  value: '${summary.totalIncentive.toStringAsFixed(1)} ج',
                  color: AppColors.success,
                ),
                _buildMetricItem(
                  title: 'الترقيات/التسويات',
                  value:
                      '${summary.totalPromotionAndSettlement.toStringAsFixed(1)} ج',
                  color: AppColors.deepPurple,
                ),
                _buildMetricItem(
                  title: 'عدد الحركات',
                  value: '${summary.entriesCount}',
                  color: AppColors.warning,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricItem({
    required String title,
    required String value,
    required Color color,
    bool isHighlight = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isHighlight
            ? color.withValues(alpha: 0.08)
            : AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isHighlight ? color.withValues(alpha: 0.3) : AppColors.border,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: isHighlight ? 13 : 12,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
