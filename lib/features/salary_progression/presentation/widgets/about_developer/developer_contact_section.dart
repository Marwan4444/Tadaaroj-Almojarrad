import 'package:flutter/material.dart';
import 'package:tadaaroj_almojarrad/core/constants/app_colors.dart';
import 'contact_helpers.dart';

class DeveloperContactSection extends StatelessWidget {
  final bool isSmallScreen;

  const DeveloperContactSection({
    super.key,
    required this.isSmallScreen,
  });

  @override
  Widget build(BuildContext context) {
    final headingIcon = Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(
        Icons.connect_without_contact_rounded,
        size: 16,
        color: AppColors.primary,
      ),
    );
    final heading = const Text(
      'بيانات التواصل المباشر مع المطور',
      style: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 12.5,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      ),
    );
    final supportBadge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.borderSettlement,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: const Text(
        'دعم فني واستفسارات',
        style: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 9.5,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        ),
      ),
    );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isSmallScreen ? 12 : 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color:  AppColors.border,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowSubtleDeep,
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Section Title
          if (isSmallScreen)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    headingIcon,
                    const SizedBox(width: 8),
                    Expanded(
                      child: DefaultTextStyle.merge(
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        child: heading,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: supportBadge,
                ),
              ],
            )
          else
            Row(
              children: [
                headingIcon,
                const SizedBox(width: 8),
                Expanded(child: heading),
                const SizedBox(width: 8),
                supportBadge,
              ],
            ),

          const SizedBox(height: 10),

          // Contact details: Phone and Email
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                // Phone Row
                InkWell(
                  onTap: () => launchExternalUrl(
                    context,
                    DeveloperConstants.phoneTelUrl,
                    DeveloperConstants.phone,
                    'رقم الهاتف',
                  ),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.phone_android_rounded,
                          size: 16,
                          color: AppColors.info,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'الهاتف:',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            DeveloperConstants.phone,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          tooltip: 'نسخ رقم الهاتف',
                          icon: const Icon(
                            Icons.copy_rounded,
                            size: 14,
                            color: AppColors.textSecondary,
                          ),
                          onPressed: () => copyToClipboard(
                            context,
                            DeveloperConstants.phone,
                            'رقم الهاتف',
                          ),
                          constraints: const BoxConstraints(),
                          padding: const EdgeInsets.all(4),
                        ),
                      ],
                    ),
                  ),
                ),
                const Divider(
                  height: 8,
                  thickness: 0.8,
                  color: AppColors.border,
                ),
                // Email Row
                InkWell(
                  onTap: () => launchExternalUrl(
                    context,
                    DeveloperConstants.mailtoUrl,
                    DeveloperConstants.email,
                    'البريد الإلكتروني',
                  ),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.email_outlined,
                          size: 16,
                          color: AppColors.error,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'البريد:',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Expanded(
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              DeveloperConstants.email,
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'نسخ البريد الإلكتروني',
                          icon: const Icon(
                            Icons.copy_rounded,
                            size: 14,
                            color: AppColors.textSecondary,
                          ),
                          onPressed: () => copyToClipboard(
                            context,
                            DeveloperConstants.email,
                            'البريد الإلكتروني',
                          ),
                          constraints: const BoxConstraints(),
                          padding: const EdgeInsets.all(4),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // 3 Action Buttons: WhatsApp, Phone, LinkedIn
          Row(
            children: [
              // WhatsApp Button
              Expanded(
                child: _buildDirectActionButton(
                  context: context,
                  label: 'واتساب',
                  iconWidget: _buildWhatsAppBadge(),
                  backgroundColor: AppColors.success,
                  onTap: () => launchExternalUrl(
                    context,
                    DeveloperConstants.whatsAppUrl,
                    DeveloperConstants.whatsAppUrl,
                    'رابط واتساب',
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Phone Call Button
              Expanded(
                child: _buildDirectActionButton(
                  context: context,
                  label: 'اتصال هاتف',
                  iconWidget: const Icon(
                    Icons.phone_in_talk_rounded,
                    size: 15,
                    color: AppColors.surface,
                  ),
                  backgroundColor: AppColors.info,
                  onTap: () => launchExternalUrl(
                    context,
                    DeveloperConstants.phoneTelUrl,
                    DeveloperConstants.phone,
                    'رقم الهاتف',
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // LinkedIn Button
              Expanded(
                child: _buildDirectActionButton(
                  context: context,
                  label: 'لينكد إن',
                  iconWidget: _buildLinkedInBadge(),
                  backgroundColor: AppColors.info,
                  onTap: () => launchExternalUrl(
                    context,
                    DeveloperConstants.linkedInUrl,
                    DeveloperConstants.linkedInUrl,
                    'رابط لينكد إن',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDirectActionButton({
    required BuildContext context,
    required String label,
    required Widget iconWidget,
    required Color backgroundColor,
    required VoidCallback onTap,
  }) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: AppColors.surface,
        elevation: 1.5,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 9),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            iconWidget,
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
                color: AppColors.surface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLinkedInBadge() {
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(3),
      ),
      alignment: Alignment.center,
      child: const Text(
        'in',
        style: TextStyle(
          color: AppColors.info,
          fontWeight: FontWeight.w900,
          fontSize: 10.5,
          height: 1.0,
          fontFamily: 'Cairo',
        ),
      ),
    );
  }

  Widget _buildWhatsAppBadge() {
    return const SizedBox(
      width: 17,
      height: 17,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.chat_bubble_rounded, size: 17, color: AppColors.surface),
          Icon(Icons.phone_rounded, size: 9, color: AppColors.success),
        ],
      ),
    );
  }
}


