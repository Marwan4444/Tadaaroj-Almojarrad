import 'dart:ui';

import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

class GlassSurface extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final BorderRadiusGeometry borderRadius;
  final Color? tintColor;
  final Color? borderColor;
  final double blurSigma;
  final bool showShadow;
  final bool showDewHighlights;

  const GlassSurface({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.margin = EdgeInsets.zero,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.tintColor,
    this.borderColor,
    this.blurSigma = 12,
    this.showShadow = true,
    this.showDewHighlights = true,
  });

  @override
  Widget build(BuildContext context) {
    final tint = tintColor ?? Colors.white;
    final resolvedRadius = borderRadius.resolve(Directionality.of(context));

    final decoration = BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          tint.withValues(alpha: 0.58),
          tint.withValues(alpha: 0.34),
          AppColors.glassSurfaceSoft.withValues(alpha: 0.40),
        ],
        stops: const [0, 0.58, 1],
      ),
      borderRadius: resolvedRadius,
      border: Border.all(
        color: borderColor ?? AppColors.glassBorder,
        width: 1.15,
      ),
    );
    final content = DecoratedBox(
      decoration: decoration,
      child: showDewHighlights
          ? CustomPaint(
              foregroundPainter: _DewHighlightPainter(
                borderRadius: resolvedRadius,
                borderColor: borderColor ?? AppColors.glassBorder,
              ),
              child: Padding(padding: padding, child: child),
            )
          : Padding(padding: padding, child: child),
    );
    final filteredContent = blurSigma > 0
        ? BackdropFilter(
            filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
            child: content,
          )
        : content;

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: resolvedRadius,
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: AppColors.glowBlue.withValues(alpha: 0.12),
                  blurRadius: 18,
                  spreadRadius: -6,
                  offset: const Offset(0, 8),
                ),
                BoxShadow(
                  color: AppColors.glassShadow,
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: ClipRRect(borderRadius: resolvedRadius, child: filteredContent),
    );
  }
}

class _DewHighlightPainter extends CustomPainter {
  final BorderRadius borderRadius;
  final Color borderColor;

  const _DewHighlightPainter({
    required this.borderRadius,
    required this.borderColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final rect = Rect.fromLTWH(0.8, 0.8, size.width - 1.6, size.height - 1.6);
    final rrect = borderRadius.toRRect(rect);
    canvas.save();
    canvas.clipRRect(rrect);

    final edgePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.96),
          borderColor.withValues(alpha: 0.72),
          AppColors.glowViolet.withValues(alpha: 0.50),
          Colors.white.withValues(alpha: 0.82),
        ],
      ).createShader(rect);
    canvas.drawRRect(rrect, edgePaint);

    final topShineRect = Rect.fromLTWH(
      resolvedRadiusTop(borderRadius) * 0.72,
      1.4,
      (size.width - resolvedRadiusTop(borderRadius) * 1.44)
          .clamp(0.0, size.width)
          .toDouble(),
      2.2,
    );
    final topShine = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0x00FFFFFF),
          Color(0xCCFFFFFF),
          Color(0x66FFFFFF),
          Color(0x00FFFFFF),
        ],
        stops: [0, 0.34, 0.72, 1],
      ).createShader(topShineRect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(topShineRect, const Radius.circular(2)),
      topShine,
    );

    final glintWidth = (size.width * 0.22).clamp(28.0, 76.0).toDouble();
    final glintHeight = (size.height * 0.09).clamp(12.0, 26.0).toDouble();
    final glintRect = Rect.fromLTWH(
      resolvedRadiusTop(borderRadius) * 0.7 + 5,
      5,
      glintWidth,
      glintHeight,
    );
    final glintPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: 0.46),
          Colors.white.withValues(alpha: 0.12),
          Colors.white.withValues(alpha: 0),
        ],
      ).createShader(glintRect);
    canvas.drawOval(glintRect, glintPaint);

    final refractedGlowRect = Rect.fromLTWH(
      (size.width - glintWidth - 12).clamp(0.0, size.width).toDouble(),
      (size.height - glintHeight - 5).clamp(0.0, size.height).toDouble(),
      glintWidth,
      glintHeight,
    );
    final refractedGlowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.glowMint.withValues(alpha: 0.24),
          AppColors.glowViolet.withValues(alpha: 0.10),
          Colors.white.withValues(alpha: 0),
        ],
      ).createShader(refractedGlowRect);
    canvas.drawOval(refractedGlowRect, refractedGlowPaint);

    canvas.restore();
  }

  double resolvedRadiusTop(BorderRadius radius) =>
      radius.topLeft.x > radius.topRight.x
      ? radius.topLeft.x
      : radius.topRight.x;

  @override
  bool shouldRepaint(covariant _DewHighlightPainter oldDelegate) =>
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.borderColor != borderColor;
}
