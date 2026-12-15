import 'package:flutter/material.dart';
import 'package:tadaaroj_almojarrad/core/constants/app_colors.dart';
import 'contact_helpers.dart';

// =============================================================================
// STYLE 1: 3D Holographic ID Card (Interactive Mouse Tilt + Hologram Shimmer)
// =============================================================================
class Holographic3DCard extends StatefulWidget {
  final bool isSmallScreen;

  const Holographic3DCard({
    super.key,
    required this.isSmallScreen,
  });

  @override
  State<Holographic3DCard> createState() => _Holographic3DCardState();
}

class _Holographic3DCardState extends State<Holographic3DCard> {
  double _tiltX = 0.0;
  double _tiltY = 0.0;
  double _localX = 0.5;
  double _localY = 0.5;

  void _onHover(PointerEvent details, Size size) {
    final x = details.localPosition.dx / size.width;
    final y = details.localPosition.dy / size.height;

    setState(() {
      _localX = x;
      _localY = y;
      _tiltY = (x - 0.5) * 0.20;
      _tiltX = -(y - 0.5) * 0.20;
    });
  }

  void _onExit(PointerEvent details) {
    setState(() {
      _tiltX = 0.0;
      _tiltY = 0.0;
      _localX = 0.5;
      _localY = 0.5;
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardSize = Size(constraints.maxWidth, 280);

        return MouseRegion(
          onHover: (e) => _onHover(e, cardSize),
          onExit: _onExit,
          child: Transform(
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateX(_tiltX)
              ..rotateY(_tiltY),
            alignment: Alignment.center,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  colors: [
                    AppColors.deepText,
                    AppColors.textSlate,
                    AppColors.textSlateDark,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(
                  color: AppColors.info.withValues(alpha: 0.5),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.info.withValues(alpha: 0.2),
                    blurRadius: 20,
                    offset: Offset(_tiltY * 20, -_tiltX * 20 + 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  children: [
                    // Hologram Dynamic Shine
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: Alignment(
                              (_localX * 2) - 1,
                              (_localY * 2) - 1,
                            ),
                            radius: 1.2,
                            colors: [
                              AppColors.surface.withValues(alpha: 0.18),
                              AppColors.info.withValues(alpha: 0.1),
                              AppColors.surface.withValues(alpha: 0.0),
                            ],
                            stops: const [0.0, 0.45, 1.0],
                          ),
                        ),
                      ),
                    ),

                    // Card Content
                    Padding(
                      padding: EdgeInsets.all(widget.isSmallScreen ? 14 : 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Top ID Bar
                          Row(
                            children: [
                              // Gold Cyber Chip
                              Container(
                                width: 28,
                                height: 20,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(4),
                                  gradient: const LinearGradient(
                                    colors: [
                                      AppColors.warning,
                                      AppColors.warning,
                                    ],
                                  ),
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.memory_rounded,
                                    size: 13,
                                    color: AppColors.warningDark,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: Text(
                                  'DEVELOPER PASS',
                                  style: TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.0,
                                    color: AppColors.textMuted,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.info.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: AppColors.info.withValues(alpha: 0.35),
                                  ),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.verified_rounded,
                                      color: AppColors.info,
                                      size: 11,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'VERIFIED',
                                      style: TextStyle(
                                        fontFamily: 'Cairo',
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 0.5,
                                        color: AppColors.info,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 14),

                          // Profile Info Row
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(2),
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    colors: [
                                      AppColors.info,
                                      AppColors.pillAzurBorder,
                                    ],
                                  ),
                                ),
                                child: Container(
                                  width: widget.isSmallScreen ? 46 : 52,
                                  height: widget.isSmallScreen ? 46 : 52,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.deepText,
                                  ),
                                  child: Icon(
                                    Icons.engineering_rounded,
                                    color: AppColors.surface,
                                    size: widget.isSmallScreen ? 24 : 28,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Eng. Marwan Elhebishy',
                                      style: TextStyle(
                                        fontFamily: 'Cairo',
                                        fontSize:
                                            widget.isSmallScreen ? 15 : 17,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.surface,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    const Text(
                                      'Software Engineer & System Architect',
                                      style: TextStyle(
                                        fontFamily: 'Cairo',
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.info,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 1),
                                    const Text(
                                      'ENR Tanta Sector • Clean Architecture',
                                      style: TextStyle(
                                        fontFamily: 'Cairo',
                                        fontSize: 10,
                                        color: AppColors.textMuted,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 14),

                          // Quick Action Pills
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              _buildActionChip(
                                icon: Icons.email_outlined,
                                label: DeveloperConstants.email,
                                onTap: () => launchExternalUrl(
                                  context,
                                  DeveloperConstants.mailtoUrl,
                                  DeveloperConstants.email,
                                  'البريد الإلكتروني',
                                ),
                              ),
                              _buildActionChip(
                                icon: Icons.phone_android_rounded,
                                label: DeveloperConstants.phone,
                                onTap: () => launchExternalUrl(
                                  context,
                                  DeveloperConstants.phoneTelUrl,
                                  DeveloperConstants.phone,
                                  'رقم الهاتف',
                                ),
                              ),
                              _buildActionChip(
                                icon: Icons.terminal_rounded,
                                label: 'Tech Stack',
                                onTap: () => copyToClipboard(
                                  context,
                                  'Flutter Responsive • SQLite FFI • BLoC',
                                  'التقنيات المستخدمة',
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
          ),
        );
      },
    );
  }

  Widget _buildActionChip({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: AppColors.surface.withValues(alpha: 0.12),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: AppColors.info),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.border,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


