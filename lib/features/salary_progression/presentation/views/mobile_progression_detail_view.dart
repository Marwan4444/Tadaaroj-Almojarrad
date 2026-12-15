import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tadaaroj_almojarrad/core/constants/app_colors.dart';

import '../../../../core/widgets/glass_surface.dart';
import '../../../../core/utils/formatters.dart';
import '../../../history/presentation/cubit/history_cubit.dart';
import '../cubit/salary_progression_cubit.dart';
import '../cubit/salary_progression_state.dart';
import '../widgets/edit_hire_date_dialog.dart';
import '../widgets/employee_info_card.dart';
import '../widgets/mobile/employee_drawer.dart';
import '../widgets/mobile/salary_mobile_bottom_bar.dart';
import '../widgets/mobile/salary_progression_card_list.dart';
import '../widgets/mobile/special_events_manager_sheet.dart';
import '../widgets/salary_progression_skeleton.dart';

class MobileProgressionDetailView extends StatefulWidget {
  const MobileProgressionDetailView({super.key});

  @override
  State<MobileProgressionDetailView> createState() =>
      _MobileProgressionDetailViewState();
}

class _MobileProgressionDetailViewState
    extends State<MobileProgressionDetailView> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return BlocListener<SalaryProgressionCubit, SalaryProgressionState>(
      listenWhen: (prev, current) =>
          prev.calculationResult != current.calculationResult ||
          prev.specialEvents != current.specialEvents ||
          prev.initialBasic != current.initialBasic,
      listener: (context, state) {
        if (state.employee != null && state.calculationResult != null) {
          context.read<HistoryCubit>().recordProgression(
            employee: state.employee!,
            initialBasic: state.initialBasic,
            specialEvents: state.specialEvents,
          );
        }
      },
      child: BlocBuilder<SalaryProgressionCubit, SalaryProgressionState>(
        builder: (context, state) {
          final employee = state.employee;
          final calcResult = state.calculationResult;

          if (employee == null) {
            return const Scaffold(
              body: Center(
                child: Text(
                  'لم يتم تحديد موظف',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            );
          }

          return Scaffold(
            key: _scaffoldKey,
            backgroundColor: Colors.transparent,
            endDrawer: EmployeeDrawer(
              employee: employee,
              calcResult: calcResult,
            ),
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              surfaceTintColor: Colors.transparent,
              flexibleSpace: GlassSurface(
                borderRadius: BorderRadius.zero,
                child: const SizedBox.expand(),
              ),
              leading: IconButton(
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.textPrimary,
                ),
                onPressed: () => Navigator.pop(context),
              ),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    employee.name,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 15.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'ساب: ${employee.sapId} • ${employee.jobTitle ?? ""}',
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
              actions: [
                // Open Employee Info Drawer Button
                IconButton(
                  tooltip: 'بيانات الموظف والخدمة',
                  icon: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.25),
                      ),
                    ),
                    child: const Icon(
                      Icons.badge_rounded,
                      color: AppColors.primary,
                      size: 19,
                    ),
                  ),
                  onPressed: () {
                    _scaffoldKey.currentState?.openEndDrawer();
                  },
                ),
                const SizedBox(width: 6),
              ],
            ),
            body: SafeArea(
              child: Column(
                children: [
                  // 1. Ø§Ù„Ø³Ø·Ø± Ø§Ù„Ø£ÙˆÙ„: Ø§Ù„Ø¯Ø±Ø¬Ø© ÙˆØ§Ù„Ù…Ø±Ø¨ÙˆØ· Ø¨Ø§Ù„ÙƒØ§Ù…Ù„ ÙÙŠ Ø³Ø·Ø± Ù„ÙˆØ­Ø¯Ù‡
                  _buildDegreeSelectorBar(context, state),

                  // 2. Ø§Ù„Ø³Ø·Ø± Ø§Ù„Ø«Ø§Ù†ÙŠ: ØªØ§Ø±ÙŠØ® Ø§Ù„ØªØ¹ÙŠÙŠÙ† + Ø§Ù„Ø­Ø±ÙƒØ§Øª Ø§Ù„Ø®Ø§ØµØ© Ù…Ø¹ Ø¹Ø¯Ø¯Ù‡Ø§ (Ù‚Ø§Ø¨Ù„Ø© Ù„Ù„Ø¶ØºØ·)
                  _buildSecondaryControlsBar(context, state),

                  // 3. ÙƒØ±ÙˆØª Ø§Ù„ØªØ¯Ø±Ø¬ Ø§Ù„Ù…Ø§Ù„ÙŠ
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(10, 4, 10, 0),
                      child: state.status == SalaryProgressionStatus.loading
                          // â”€â”€ Skeleton: ÙŠØ­Ø§ÙƒÙŠ Ø´ÙƒÙ„ Ø§Ù„ÙƒØ±ÙˆØª Ø£Ø«Ù†Ø§Ø¡ Ø§Ù„Ø­Ø³Ø§Ø¨ â”€â”€
                          ? const SalaryProgressionCardsSkeleton()
                          : (calcResult != null
                                ? SalaryProgressionMobileList(
                                    result: calcResult,
                                  )
                                : const SizedBox.shrink()),
                    ),
                  ),

                  // Bottom Sticky Action Bar (Bare Basic, Gross Basic, Metrics, Print)
                  if (calcResult != null &&
                      state.status == SalaryProgressionStatus.loaded)
                    SalaryMobileBottomBar(
                      employee: employee,
                      result: calcResult,
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Ø§Ù„Ø³Ø·Ø± Ø§Ù„Ø£ÙˆÙ„: Ø§Ù„Ø¯Ø±Ø¬Ø© ÙˆØ§Ù„Ù…Ø±Ø¨ÙˆØ· Ø¨Ø§Ù„ÙƒØ§Ù…Ù„
  Widget _buildDegreeSelectorBar(
    BuildContext context,
    SalaryProgressionState state,
  ) {
    final currentBasic = state.initialBasic;

    return GlassSurface(
      margin: const EdgeInsets.fromLTRB(10, 8, 10, 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      borderRadius: BorderRadius.circular(16),
      blurSigma: 8,
      borderColor: AppColors.primary.withValues(alpha: 0.24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Degree Star Icon & Label (bounded so it never squeezes the dropdown)
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: AppColors.pillAzurBorder,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.stars_rounded,
                    color: AppColors.info,
                    size: 17,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'الدرجة / المربوط:',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Interactive Degree Dropdown Selector (Full width)
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: AppColors.borderDark),
              ),
              child: Builder(
                builder: (context) {
                  final currentDegreeName = state.initialDegreeName;
                  InitialBasicOption? matchedOption;
                  if (currentDegreeName != null &&
                      currentDegreeName.isNotEmpty) {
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
                  matchedOption ??= kInitialBasicOptions[1];

                  return DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: matchedOption.degreeName,
                      icon: const Icon(
                        Icons.arrow_drop_down_rounded,
                        color: AppColors.info,
                        size: 22,
                      ),
                      dropdownColor: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      items: kInitialBasicOptions.map((opt) {
                        return DropdownMenuItem<String>(
                          value: opt.degreeName,
                          child: Text(
                            '${opt.degreeName} (${opt.initialBasic.toStringAsFixed(opt.initialBasic.truncateToDouble() == opt.initialBasic ? 0 : 1)} ج)',
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (degree) {
                        if (degree != null) {
                          final opt = kInitialBasicOptions.firstWhere(
                            (o) => o.degreeName == degree,
                            orElse: () => kInitialBasicOptions[1],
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
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Ø§Ù„Ø³Ø·Ø± Ø§Ù„Ø«Ø§Ù†ÙŠ: ØªØ§Ø±ÙŠØ® Ø§Ù„ØªØ¹ÙŠÙŠÙ† + Ø§Ù„Ø­Ø±ÙƒØ§Øª Ø§Ù„Ø®Ø§ØµØ©
  Widget _buildSecondaryControlsBar(
    BuildContext context,
    SalaryProgressionState state,
  ) {
    final eventsCount = state.specialEvents.length;
    final hireDateFormatted = AppFormatters.formatDate(
      state.employee?.hireDate,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: Row(
        children: [
          // 1. ØªØ§Ø±ÙŠØ® Ø§Ù„ØªØ¹ÙŠÙŠÙ† (Ø²Ø± ØªÙØ§Ø¹Ù„ÙŠ ÙŠÙØªØ­ Ù†Ø§ÙØ°Ø© Ø§Ù„ØªØ¹Ø¯ÙŠÙ„)
          Expanded(
            child: InkWell(
              onTap: state.employee != null
                  ? () => showEditHireDateDialog(context, state.employee!)
                  : null,
              borderRadius: BorderRadius.circular(12),
              child: GlassSurface(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                borderRadius: BorderRadius.circular(12),
                blurSigma: 0,
                showShadow: false,
                showDewHighlights: false,
                borderColor: AppColors.pillSuccessBorder.withValues(
                  alpha: 0.75,
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.pillSuccessBg,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: const Icon(
                        Icons.calendar_month_rounded,
                        color: AppColors.iconGreen,
                        size: 15,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'تاريخ التعيين:',
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 10,
                              color: AppColors.textGreenDark,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            hireDateFormatted,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 11.5,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.edit_calendar_rounded,
                      size: 13,
                      color: AppColors.iconGreen,
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(width: 8),

          // 2. Ø§Ù„Ø­Ø±ÙƒØ§Øª Ø§Ù„Ø®Ø§ØµØ© (Ø²Ø± ØªÙØ§Ø¹Ù„ÙŠ ÙŠÙØªØ­ Ù‚Ø§Ø¦Ù…Ø© Ø§Ù„Ø­Ø±ÙƒØ§Øª Ù„Ù„ØªØ¹Ø¯ÙŠÙ„ ÙˆØ§Ù„Ø¥Ø¶Ø§ÙØ©)
          Expanded(
            child: InkWell(
              onTap: () => showSpecialEventsManagerSheet(context),
              borderRadius: BorderRadius.circular(12),
              child: GlassSurface(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                borderRadius: BorderRadius.circular(12),
                blurSigma: 0,
                showShadow: false,
                showDewHighlights: false,
                borderColor: eventsCount > 0
                    ? AppColors.pillAzurBorder.withValues(alpha: 0.75)
                    : AppColors.glassBorder,
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: eventsCount > 0
                            ? AppColors.pillAzurBorder
                            : AppColors.borderSettlement,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Icon(
                        Icons.history_edu_rounded,
                        color: eventsCount > 0
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        size: 15,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'الحركات الخاصة:',
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 10,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: eventsCount > 0
                                      ? AppColors.primary
                                      : AppColors.borderSettlement,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  eventsCount > 0
                                      ? '$eventsCount حركات'
                                      : '0 حركات',
                                  style: TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.bold,
                                    color: eventsCount > 0
                                        ? AppColors.surface
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_left_rounded,
                      size: 16,
                      color: AppColors.textMuted,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
