import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/glass_surface.dart';

class LastYearSelector extends StatelessWidget {
  final int selectedYear;
  final int minimumYear;
  final ValueChanged<int> onChanged;

  const LastYearSelector({
    super.key,
    required this.selectedYear,
    required this.minimumYear,
    required this.onChanged,
  });

  static int get _maximumYear => DateTime.now().year + 10;

  Future<void> _selectYear(BuildContext context) async {
    final controller = TextEditingController(text: '$selectedYear');
    final selected = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'تحديد نهاية الجدول',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'اكتب آخر سنة تريد ظهورها في الجدول وبيان PDF.',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.center,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
              decoration: InputDecoration(
                labelText: 'آخر سنة',
                helperText: 'من $minimumYear إلى $_maximumYear',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onSubmitted: (_) => _submit(dialogContext, controller.text),
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: [
                _QuickYearButton(
                  label: 'الحالية',
                  onPressed: () => _submit(
                    dialogContext,
                    '${DateTime.now().year.clamp(minimumYear, _maximumYear)}',
                  ),
                ),
                _QuickYearButton(
                  label: '+1 سنة',
                  onPressed: () => _submit(
                    dialogContext,
                    '${(DateTime.now().year + 1).clamp(minimumYear, _maximumYear)}',
                  ),
                ),
                _QuickYearButton(
                  label: '+5 سنوات',
                  onPressed: () => _submit(
                    dialogContext,
                    '${(DateTime.now().year + 5).clamp(minimumYear, _maximumYear)}',
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo')),
          ),
          FilledButton(
            onPressed: () => _submit(dialogContext, controller.text),
            child: const Text('تطبيق', style: TextStyle(fontFamily: 'Cairo')),
          ),
        ],
      ),
    );
    controller.dispose();
    if (selected != null && selected != selectedYear) onChanged(selected);
  }

  void _submit(BuildContext context, String value) {
    final year = int.tryParse(value);
    if (year == null || year < minimumYear || year > _maximumYear) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('اختار سنة من $minimumYear إلى $_maximumYear'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    Navigator.pop(context, year);
  }

  @override
  Widget build(BuildContext context) {
    final currentYear = DateTime.now().year;
    final isForecast = selectedYear > currentYear;

    return GlassSurface(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      borderRadius: BorderRadius.circular(12),
      blurSigma: 8,
      showDewHighlights: false,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.event_note_rounded,
            size: 16,
            color: AppColors.primary,
          ),
          const SizedBox(width: 5),
          const Text(
            'حتى',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: AppColors.textSecondary,
            ),
          ),
          IconButton(
            tooltip: 'السنة السابقة',
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            padding: EdgeInsets.zero,
            onPressed: selectedYear > minimumYear
                ? () => onChanged(selectedYear - 1)
                : null,
            icon: const Icon(Icons.remove_rounded, size: 17),
          ),
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => _selectYear(context),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                color: isForecast
                    ? AppColors.warningLight.withValues(alpha: 0.65)
                    : AppColors.primaryLight.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$selectedYear',
                    textDirection: TextDirection.ltr,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: isForecast ? AppColors.warning : AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(Icons.edit_rounded, size: 12),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: 'السنة التالية',
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            padding: EdgeInsets.zero,
            onPressed: selectedYear < _maximumYear
                ? () => onChanged(selectedYear + 1)
                : null,
            icon: const Icon(Icons.add_rounded, size: 17),
          ),
        ],
      ),
    );
  }
}

class _QuickYearButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _QuickYearButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) => ActionChip(
    label: Text(
      label,
      style: const TextStyle(fontFamily: 'Cairo', fontSize: 11),
    ),
    onPressed: onPressed,
    visualDensity: VisualDensity.compact,
  );
}
