import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/glass_surface.dart';
import '../../../../models/employee.dart';
import '../cubit/salary_progression_cubit.dart';
import '../../../../core/constants/app_colors.dart';
import '../cubit/salary_progression_state.dart';
import 'edit_hire_date_dialog.dart';

class InitialBasicOption {
  final String degreeName;
  final double initialBasic;
  final double defaultPeriodic;

  const InitialBasicOption({
    required this.degreeName,
    required this.initialBasic,
    required this.defaultPeriodic,
  });

  String get label =>
      '$degreeName - مربوط ${initialBasic.toStringAsFixed(initialBasic.truncateToDouble() == initialBasic ? 0 : 1)} ج (دورية ${defaultPeriodic.toStringAsFixed(1)} ج)';
}

const List<InitialBasicOption> kInitialBasicOptions = [
  InitialBasicOption(
    degreeName: 'السادسة',
    initialBasic: 37.5,
    defaultPeriodic: 1.5,
  ),
  InitialBasicOption(
    degreeName: 'الخامسة',
    initialBasic: 40.0,
    defaultPeriodic: 2.0,
  ),
  InitialBasicOption(
    degreeName: 'الرابعة',
    initialBasic: 45.0,
    defaultPeriodic: 3.0,
  ),
  InitialBasicOption(
    degreeName: 'الثالثة',
    initialBasic: 58.0,
    defaultPeriodic: 4.0,
  ),
  InitialBasicOption(
    degreeName: 'الثانية',
    initialBasic: 80.0,
    defaultPeriodic: 5.0,
  ),
  InitialBasicOption(
    degreeName: 'الأولى',
    initialBasic: 95.0,
    defaultPeriodic: 5.0,
  ),
  InitialBasicOption(
    degreeName: 'مدير عام / عالية',
    initialBasic: 120.0,
    defaultPeriodic: 6.0,
  ),
  InitialBasicOption(
    degreeName: 'ممتازة',
    initialBasic: 150.0,
    defaultPeriodic: 6.25,
  ),
];

class EmployeeInfoCard extends StatelessWidget {
  final Employee employee;
  final TextEditingController initialBasicController;

  const EmployeeInfoCard({
    super.key,
    required this.employee,
    required this.initialBasicController,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SalaryProgressionCubit, SalaryProgressionState>(
      builder: (context, state) {
        final currentBasic = state.initialBasic;
        final currentDegreeName = state.initialDegreeName;

        // Ø§Ù„Ø¹Ø«ÙˆØ± Ø¹Ù„Ù‰ Ø§Ù„Ø®ÙŠØ§Ø± Ø§Ù„Ù…Ø·Ø§Ø¨Ù‚ Ø¨Ø§Ù„Ø¯Ø±Ø¬Ø© Ø£Ùˆ Ø¨Ø§Ù„Ù…Ø±Ø¨ÙˆØ·
        InitialBasicOption? matchedOption;
        if (currentDegreeName != null && currentDegreeName.isNotEmpty) {
          for (var opt in kInitialBasicOptions) {
            if (opt.degreeName == currentDegreeName) {
              matchedOption = opt;
              break;
            }
          }
        }
        if (matchedOption == null) {
          for (var opt in kInitialBasicOptions) {
            if (opt.initialBasic == currentBasic) {
              matchedOption = opt;
              break;
            }
          }
        }
        matchedOption ??=
            kInitialBasicOptions[1]; // Ø§ÙØªØ±Ø§Ø¶ÙŠ Ø§Ù„Ø®Ø§Ù…Ø³Ø© 40

        return GlassSurface(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          borderRadius: BorderRadius.circular(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ==========================================
              // Ø§Ù„Ø³Ø·Ø± Ø§Ù„Ø£ÙˆÙ„: Ø§Ù„Ø§Ø³Ù… Ø§Ù„Ø±Ø¦ÙŠØ³ÙŠ Ù…Ø¹ Ø´Ø§Ø±Ø© Ø³Ø§Ø¨ ÙˆØ§Ù„ÙˆØ¸ÙŠÙØ©
              // ==========================================
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Ø£ÙŠÙ‚ÙˆÙ†Ø© Ø§Ù„Ù…ÙˆØ¸Ù
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          AppColors.gradientDeepStart,
                          AppColors.gradientDeepEnd,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: const [
                        BoxShadow(
                          color: AppColors.shadowLightDeep,
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      color: AppColors.surface,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 16),

                  // Ø§Ø³Ù… Ø§Ù„Ù…ÙˆØ¸Ù Ø¨Ø®Ø· Ø¨Ø§Ø±Ø² Ø¬Ø¯Ø§Ù‹
                  Text(
                    employee.name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: AppColors.deepText,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(width: 14),

                  // Ø´Ø§Ø±Ø© Ø±Ù‚Ù… Ø³Ø§Ø¨ (SAP ID)
                  _buildPill(
                    icon: Icons.badge_rounded,
                    label: 'رقم ساب',
                    value: employee.sapId.toString(),
                    color: AppColors.azur,
                    bgColor: AppColors.pillAzurBg,
                    borderColor: AppColors.pillAzurBorder,
                  ),
                  const SizedBox(width: 10),

                  // Ø´Ø§Ø±Ø© Ø§Ù„ÙˆØ¸ÙŠÙØ©
                  _buildPill(
                    icon: Icons.work_rounded,
                    label: 'الوظيفة',
                    value: employee.jobTitle ?? 'غير محدد',
                    color: AppColors.emerald,
                    bgColor: AppColors.pillEmeraldBg,
                    borderColor: AppColors.pillEmeraldBorder,
                  ),
                  const SizedBox(width: 10),

                  // Ø´Ø§Ø±Ø© Ø§Ù„Ù‚Ø·Ø§Ø¹ ÙˆØ§Ù„Ù…Ù†Ø·Ù‚Ø©
                  _buildPill(
                    icon: Icons.location_city_rounded,
                    label: 'القطاع / المنطقة',
                    value:
                        '${employee.sector ?? "-"} | ${employee.region ?? "-"}',
                    color: AppColors.textSecondary,
                    bgColor: AppColors.background,
                    borderColor: AppColors.borderDark,
                  ),
                ],
              ),

              const SizedBox(height: 14),
              const Divider(height: 1, color: AppColors.border),
              const SizedBox(height: 14),

              // ==========================================
              // Ø§Ù„Ø³Ø·Ø± Ø§Ù„Ø«Ø§Ù†ÙŠ: Ø§Ù„Ù…Ø±Ø¨ÙˆØ· ÙˆØ§Ù„Ø¯Ø±Ø¬Ø© + ØªØ§Ø±ÙŠØ® Ø§Ù„ØªØ¹ÙŠÙŠÙ† + ØªØ§Ø±ÙŠØ® Ø§Ù„Ù…ÙŠÙ„Ø§Ø¯ ÙˆØ§Ù„Ù…Ø¹Ø§Ø´
              // ==========================================
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // 1. Ù‚Ø§Ø¦Ù…Ø© Ø§Ø®ØªÙŠØ§Ø± Ø§Ù„Ø¯Ø±Ø¬Ø© ÙˆØ§Ù„Ù…Ø±Ø¨ÙˆØ· ÙˆØ§Ù„Ø¯ÙˆØ±ÙŠØ©
                  Expanded(
                    flex: 5,
                    child: Container(
                      height: 52,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: AppColors.glassSurfaceSoft,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.info, width: 1.5),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.stars_rounded,
                            color: AppColors.info,
                            size: 22,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'مربوط التعيين والدرجة:',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppColors.deepText,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                isExpanded: true,
                                value: matchedOption.degreeName,
                                icon: const Icon(
                                  Icons.arrow_drop_down_circle_outlined,
                                  color: AppColors.info,
                                  size: 20,
                                ),
                                dropdownColor: AppColors.surface,
                                borderRadius: BorderRadius.circular(14),
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.deepText,
                                ),
                                items: kInitialBasicOptions.map((opt) {
                                  return DropdownMenuItem<String>(
                                    value: opt.degreeName,
                                    child: Text(
                                      opt.label,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.deepText,
                                      ),
                                    ),
                                  );
                                }).toList(),
                                onChanged: (degree) {
                                  if (degree != null) {
                                    final opt = kInitialBasicOptions.firstWhere(
                                      (o) => o.degreeName == degree,
                                      orElse: () => kInitialBasicOptions[1],
                                    );
                                    initialBasicController.text = opt
                                        .initialBasic
                                        .toStringAsFixed(
                                          opt.initialBasic.truncateToDouble() ==
                                                  opt.initialBasic
                                              ? 0
                                              : 1,
                                        );
                                    context
                                        .read<SalaryProgressionCubit>()
                                        .updateInitialBasicAndDegree(
                                          opt.initialBasic,
                                          opt.degreeName,
                                        );
                                  }
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  // 2. Ø¨Ø·Ø§Ù‚Ø© ØªØ§Ø±ÙŠØ® Ø§Ù„ØªØ¹ÙŠÙŠÙ† ÙˆÙ…Ø¯Ø© Ø§Ù„Ø®Ø¯Ù…Ø© (Ù‚Ø§Ø¨Ù„Ø© Ù„Ù„Ù†Ù‚Ø± ÙˆØ§Ù„ØªØ¹Ø¯ÙŠÙ„)
                  Expanded(
                    flex: 3,
                    child: InkWell(
                      onTap: () => showEditHireDateDialog(context, employee),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.pillSuccessBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.pillSuccessBorder,
                            width: 1.2,
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_month_rounded,
                              size: 24,
                              color: AppColors.iconGreen,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'تاريخ التعيين:',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: AppColors.textGreenDark,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            AppFormatters.formatDate(
                                              employee.hireDate,
                                            ),
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w900,
                                              color: AppColors.deepText,
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          const Icon(
                                            Icons.edit_calendar_rounded,
                                            size: 14,
                                            color: AppColors.iconGreen,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    AppFormatters.calculateServiceYears(
                                      employee.hireDate,
                                    ),
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.textGreenDarker,
                                      fontWeight: FontWeight.w800,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  // 3. Ø¨Ø·Ø§Ù‚Ø© ØªØ§Ø±ÙŠØ® Ø§Ù„Ù…ÙŠÙ„Ø§Ø¯ ÙˆØ§Ù„Ù…Ø¹Ø§Ø´ ÙˆØ§Ù„Ø³Ù†
                  Expanded(
                    flex: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.pillWarningBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.warningBorder,
                          width: 1.2,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.cake_rounded,
                            size: 24,
                            color: AppColors.warning,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'الميلاد: ${AppFormatters.formatDate(employee.birthDate)}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.deepText,
                                      ),
                                    ),
                                    Text(
                                      '(${AppFormatters.calculateAge(employee.birthDate)})',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppColors.textWarningDark,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'المعاش: ${AppFormatters.calculateRetirementDate(employee.birthDate)}',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppColors.warningDark,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      AppFormatters.calculateRemainingToPension(
                                        employee.birthDate,
                                      ),
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.warning,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPill({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required Color bgColor,
    required Color borderColor,
  }) {
    return GlassSurface(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      borderRadius: BorderRadius.circular(12),
      tintColor: bgColor,
      borderColor: borderColor.withValues(alpha: 0.75),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color.withValues(alpha: 0.85),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
