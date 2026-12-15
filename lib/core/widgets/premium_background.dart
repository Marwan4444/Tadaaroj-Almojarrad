import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

class PremiumBackground extends StatelessWidget {
  const PremiumBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: IgnorePointer(
        child: Stack(
          fit: StackFit.expand,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [
                    AppColors.backgroundGradientStart,
                    AppColors.backgroundGradientMiddle,
                    AppColors.backgroundGradientEnd,
                  ],
                  stops: [0, 0.54, 1],
                ),
              ),
            ),
            Positioned(
              top: -210,
              right: -170,
              child: _AmbientGlow(color: AppColors.glowBlue, size: 520),
            ),
            Positioned(
              top: 250,
              left: -210,
              child: _AmbientGlow(color: AppColors.glowViolet, size: 500),
            ),
            Positioned(
              bottom: -220,
              right: 20,
              child: _AmbientGlow(color: AppColors.glowMint, size: 540),
            ),
          ],
        ),
      ),
    );
  }
}

class _AmbientGlow extends StatelessWidget {
  final Color color;
  final double size;

  const _AmbientGlow({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withValues(alpha: 0.68),
            color.withValues(alpha: 0.28),
            color.withValues(alpha: 0),
          ],
          stops: const [0, 0.58, 1],
        ),
      ),
    );
  }
}
