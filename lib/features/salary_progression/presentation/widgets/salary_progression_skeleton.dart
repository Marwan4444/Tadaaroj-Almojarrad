import 'package:flutter/material.dart';
import 'package:tadaaroj_almojarrad/core/constants/app_colors.dart';

// =============================================================================
// SALARY PROGRESSION â€” Skeleton Loading UI
// Ø£Ø¯Ø§Ø¡ Ù…ÙØ­Ø³ÙŽÙ‘Ù†: AnimationController ÙˆØ§Ø­Ø¯ Ù…Ø´ØªØ±Ùƒ Ù„ÙƒÙ„ Ø§Ù„Ø¹Ù†Ø§ØµØ±
// =============================================================================

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
// MOBILE: Cards Skeleton
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class SalaryProgressionCardsSkeleton extends StatefulWidget {
  const SalaryProgressionCardsSkeleton({super.key});

  @override
  State<SalaryProgressionCardsSkeleton> createState() =>
      _SalaryProgressionCardsSkeletonState();
}

class _SalaryProgressionCardsSkeletonState
    extends State<SalaryProgressionCardsSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      duration: const Duration(milliseconds: 950),
      vsync: this,
    )..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.30, end: 0.70).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // RepaintBoundary: ÙŠØ¹Ø²Ù„ Ø¥Ø¹Ø§Ø¯Ø© Ø§Ù„Ø±Ø³Ù… Ø¹Ù† Ø¨Ø§Ù‚ÙŠ Ø§Ù„Ø´Ø§Ø´Ø©
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _anim,
        builder: (_, _) {
          final c = _skelColor(_anim.value);
          return ListView.separated(
            itemCount: 6,
            padding: const EdgeInsets.only(bottom: 16),
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (_, i) => _SkeletonCard(color: c, isFirst: i == 0),
          );
        },
      ),
    );
  }
}

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
// DESKTOP: Table Rows Skeleton
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class SalaryTableSkeleton extends StatefulWidget {
  const SalaryTableSkeleton({super.key});

  @override
  State<SalaryTableSkeleton> createState() => _SalaryTableSkeletonState();
}

class _SalaryTableSkeletonState extends State<SalaryTableSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      duration: const Duration(milliseconds: 950),
      vsync: this,
    )..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.30, end: 0.70).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _anim,
        builder: (_, _) {
          final c = _skelColor(_anim.value);
          return Column(
            children: List.generate(
              8,
              (i) => _SkeletonTableRow(color: c, isEven: i.isEven),
            ),
          );
        },
      ),
    );
  }
}

// =============================================================================
// PRIVATE WIDGETS
// =============================================================================

/// ÙƒØ±Øª Skeleton â€” ÙŠØ­Ø§ÙƒÙŠ Ù‡ÙŠÙƒÙ„ _buildEntryCard Ø¨Ø¯Ù‚Ø©
class _SkeletonCard extends StatelessWidget {
  final Color color;
  final bool isFirst;
  const _SkeletonCard({required this.color, this.isFirst = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isFirst ?  AppColors.background : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color:  AppColors.border),
        boxShadow: const [
          BoxShadow(color: AppColors.shadowSkeleton, blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // â”€â”€ Ø§Ù„ØµÙ Ø§Ù„Ø¹Ù„ÙˆÙŠ: Ø±Ù‚Ù… + ØªØ§Ø±ÙŠØ® + Ø¯Ø±Ø¬Ø© + Ø²Ø± â”€â”€
          Row(
            children: [
              _SBox(w: 22, h: 22, r: 6, color: color),   // Ø§Ù„Ø±Ù‚Ù…
              const SizedBox(width: 6),
              _SBox(w: 82, h: 12, color: color),           // Ø§Ù„ØªØ§Ø±ÙŠØ®
              const SizedBox(width: 6),
              _SBox(w: 54, h: 16, r: 6, color: color),   // Ø§Ù„Ø¯Ø±Ø¬Ø©
              const Spacer(),
              // Ø²Ø± Ø§Ù„Ø¥Ø¶Ø§ÙØ©
              _SBox(w: 22, h: 22, r: 11, color: color),
            ],
          ),

          const SizedBox(height: 8),
          Divider(height: 1, color: color.withValues(alpha: 0.4)),
          const SizedBox(height: 8),

          // â”€â”€ ØµÙ Ø§Ù„Ù…Ù‚Ø§ÙŠÙŠØ³ Ø§Ù„Ø£ÙˆÙ„ â”€â”€
          Row(
            children: [
              _SkelMetric(label: 55, value: 50, color: color),  // Ø§Ù„Ù…Ø¬Ø±Ø¯
              _SkelMetric(label: 35, value: 30, color: color),  // Ø¯ÙˆØ±ÙŠØ©
              _SkelMetric(label: 50, value: 35, color: color),  // ØªØ´Ø¬ÙŠØ¹ÙŠØ©
            ],
          ),

          const SizedBox(height: 6),

          // â”€â”€ ØµÙ Ø§Ù„Ù…Ù‚Ø§ÙŠÙŠØ³ Ø§Ù„Ø«Ø§Ù†ÙŠ â”€â”€
          Row(
            children: [
              _SkelMetric(label: 45, value: 30, color: color),  // ØªØ±Ù‚ÙŠØ©
              _SkelMetric(label: 55, value: 40, color: color),  // ØªØ³ÙˆÙŠØ©
            ],
          ),
        ],
      ),
    );
  }
}

/// ØµÙ Skeleton Ù„Ù„Ø¬Ø¯ÙˆÙ„ (Desktop)
class _SkeletonTableRow extends StatelessWidget {
  final Color color;
  final bool isEven;
  const _SkeletonTableRow({required this.color, required this.isEven});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: isEven ? AppColors.surface : AppColors.background,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      child: Row(
        children: [
          // 12 Ø£Ø¹Ù…Ø¯Ø© ØªØ­Ø§ÙƒÙŠ Ù‡ÙŠÙƒÙ„ Ø§Ù„Ø¬Ø¯ÙˆÙ„ Ø§Ù„ÙØ¹Ù„ÙŠ
          Expanded(flex: 1, child: _center(_SBox(w: 18, h: 12, color: color))),
          Expanded(flex: 2, child: _center(_SBox(w: 75, h: 12, color: color))),
          Expanded(flex: 2, child: _center(_SBox(w: 35, h: 12, color: color))),
          Expanded(flex: 2, child: _center(_SBox(w: 50, h: 13, color: color))),
          Expanded(flex: 2, child: _center(_SBox(w: 55, h: 13, color: color))),
          Expanded(flex: 2, child: _center(_SBox(w: 28, h: 12, color: color))),
          Expanded(flex: 2, child: _center(_SBox(w: 32, h: 12, color: color))),
          Expanded(flex: 2, child: _center(_SBox(w: 35, h: 12, color: color))),
          Expanded(flex: 2, child: _center(_SBox(w: 45, h: 12, color: color))),
          Expanded(flex: 2, child: _center(_SBox(w: 40, h: 12, color: color))),
          Expanded(flex: 3, child: _center(_SBox(w: 60, h: 20, r: 6, color: color))),
          Expanded(flex: 1, child: _center(_SBox(w: 20, h: 20, r: 10, color: color))),
        ],
      ),
    );
  }

  Widget _center(Widget child) => Center(child: child);
}

/// Ø®Ù„ÙŠØ© Ù…Ù‚ÙŠØ§Ø³ (label + value) â€” ØªØ­Ø§ÙƒÙŠ _buildMetricCell
class _SkelMetric extends StatelessWidget {
  final double label;
  final double value;
  final Color color;
  const _SkelMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _SBox(w: label, h: 9, color: color),   // Label placeholder
          const SizedBox(height: 4),
          _SBox(w: value, h: 12, color: color),  // Value placeholder
        ],
      ),
    );
  }
}

/// Ø§Ù„ØµÙ†Ø¯ÙˆÙ‚ Ø§Ù„Ø£Ø³Ø§Ø³ÙŠ Ù„Ù„Ù€ Skeleton
class _SBox extends StatelessWidget {
  final double? w;
  final double h;
  final double r;
  final Color color;
  const _SBox({this.w, required this.h, this.r = 6, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(r),
      ),
    );
  }
}

// =============================================================================
// HELPERS
// =============================================================================

Color _skelColor(double opacity) =>
    Color.fromARGB((opacity * 255).round(), 0xCB, 0xD5, 0xE1);
