import 'package:flutter/material.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/widgets/glass_surface.dart';
import '../../cubit/salary_progression_state.dart';
import '../about_developer_dialog.dart';

class MobileHomeHeader extends StatelessWidget {
  final SalaryProgressionState state;

  const MobileHomeHeader({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      borderRadius: BorderRadius.circular(20),
      child: Row(
        children: [
          // Logo / Train Icon
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primaryGradientStart.withValues(alpha: 0.84),
                  AppColors.primary.withValues(alpha: 0.70),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.glassBorder, width: 1),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(
              Icons.train_rounded,
              color: AppColors.surface,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          // App Titles
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'منظومة تدرج الأساسي المجرد',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 15.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'سكك حديد مصر • منطقة طنطا',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          // About Developer Action
          IconButton(
            tooltip: 'عن المنظومة والمطور',
            icon: const Icon(Icons.info_outline_rounded, size: 21),
            color: AppColors.primary,
            style: IconButton.styleFrom(
              backgroundColor: AppColors.primaryLight,
              padding: const EdgeInsets.all(8),
            ),
            onPressed: () => showAboutDeveloperDialog(context),
          ),
        ],
      ),
    );
  }
}
