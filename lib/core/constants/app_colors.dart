import 'package:flutter/material.dart';

abstract class AppColors {
  // ============================================================================
  // Primary Palette — أزرق ملكي/كحلي هادئ (ليس فيروزي)
  // تدرج من كحلي عميق إلى أزرق ملكي متوسط، ألوان muted هادئة لا تبهر العين
  // ============================================================================
  static const Color primary = Color(0xFF2563EB); // أزرق ملكي هادئ (الرئيسي)
  static const Color primaryDark = Color(0xFF1E40AF); // كحلي أغمق
  static const Color primaryLight = Color(
    0xFFDBEAFE,
  ); // أزرق فاتح جداً هادئ للخلفيات
  static const Color primaryGradientStart = Color(
    0xFF1E3A8A,
  ); // كحلي عميق بداية التدرج
  static const Color primaryGradientEnd = Color(
    0xFF3B82F6,
  ); // أزرق ملكي متوسط نهاية التدرج

  // Backgrounds & Surfaces — هادئة
  static const Color background = Color(
    0xFFF8FAFC,
  ); // رمادي أزرق فاتح جداً (هادئ)
  static const Color backgroundLight = Color(0xFFEDF2F7); // رمادي أفتح
  static const Color backgroundDarker = Color(0xFFE2E8F0);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color cardBackground = Color(0xFFFFFFFF);

  // Premium glass canvas and translucent surface tokens
  static const Color backgroundGradientStart = Color(0xFFDCE8FF);
  static const Color backgroundGradientMiddle = Color(0xFFECE4FF);
  static const Color backgroundGradientEnd = Color(0xFFDDF3F1);
  static const Color glassSurface = Color(0xB8FFFFFF);
  static const Color glassSurfaceSoft = Color(0x80FFFFFF);
  static const Color glassSurfaceStrong = Color(0xD9FFFFFF);
  static const Color glassBorder = Color(0xF0FFFFFF);
  static const Color glassBorderMuted = Color(0xBFFFFFFF);
  static const Color glassShadow = Color(0x33213B68);
  static const Color glassPrimary = Color(0xD92663EB);
  static const Color glassDark = Color(0xD90F172A);
  static const Color glowBlue = Color(0xFF6E9EFF);
  static const Color glowViolet = Color(0xFFA78BFA);
  static const Color glowMint = Color(0xFF5FCEC2);

  // Text Colors — هادئة، ليست سوداء قاسية
  static const Color textPrimary = Color(
    0xFF0F172A,
  ); // أزرق كحلي muy داكن (بدلاً من الأسود النقي)
  static const Color textSecondary = Color(0xFF475569); // رمادي أزرق هادئ
  static const Color textMuted = Color(0xFF94A3B8); // رمادي فاتح هادئ

  // Status & Accents — ألوان muted هادئة (ليست نيون/ساطعة)
  static const Color success = Color(0xFF10B981); // أخضر هادئ (لينة)
  static const Color warning = Color(0xFFF59E0B); // أصفر/amber هادئ
  static const Color warningLight = Color(
    0xFFFBF3D7,
  ); // تحذير فاتح للعناصر الثانوية
  static const Color warningBorder = Color(0xFFFCD34D); // حدود تحذير
  static const Color warningDark = Color(0xFF92400E); // نص تحذير غامق
  static const Color error = Color(0xFFEF4444); // أحمر هادئ (لينة)
  static const Color info = Color(0xFF3B82F6); // أزرق هادئ

  // Borders & Dividers — هادئة
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderLight = Color(0xFFF1F5F9);
  static const Color borderDark = Color(0xFFCBD5E1);

  // Accents & Pills — لألوان الشارات والعناصر الثانوية (هادئة)
  static const Color azur = Color(0xFF1D4ED8); // أزرق للشارات
  static const Color emerald = Color(0xFF0F766E); // أخضر للشارات
  static const Color deepText = Color(0xFF0F172A); // نص غامق للعناوين
  static const Color deepGreen = Color(0xFF14532D); // أخضر غامق
  static const Color greenDark = Color(0xFF15803D); // أخضر غامق للتأكيد
  static const Color redDark = Color(0xFFB91C1C); // أحمر غامق للأخطاء
  static const Color purple = Color(0xFF7C3AED); // أرجواني للتسويات
  static const Color deepPurple = Color(0xFF5B21B6); // أرجواني غامق

  // خلفيات وحواف الشارات (Pills) — هادئة
  static const Color pillAzurBg = Color(0xFFEFF6FF);
  static const Color pillAzurBorder = Color(0xFF93C5FD);
  static const Color pillEmeraldBg = Color(0xFFF0FDFA);
  static const Color pillEmeraldBorder = Color(0xFF99F6E4);
  static const Color pillSlateBg = Color(0xFFF8FAFC);
  static const Color pillSlateBorder = Color(0xFFCBD5E1);
  static const Color pillSuccessBg = Color(0xFFECFDF5);
  static const Color pillSuccessBorder = Color(0xFFA7F3D0);
  static const Color pillWarningBg = Color(0xFFFFFBEB);
  static const Color pillWarningBorder = Color(0xFFFDE68A);
  static const Color pillErrorBg = Color(0xFFFEF3C7);
  static const Color pillErrorBorder = Color(0xFFFDE68A);

  // خلفيات وحواف التسوية (Settlement) — هادئة
  static const Color pillPurpleBg = Color(0xFFFAF5FF);
  static const Color pillPurpleBorder = Color(0xFFE9D5FF);
  static const Color borderSettlement = Color(0xFFF1F5F9);

  // خلفيات وحواف النجاح الفاتح (للبطاقات الخضراء) — هادئة
  static const Color pillSuccessLightBg = Color(0xFFDCFCE7);
  static const Color pillSuccessLightBorder = Color(0xFF86EFAC);

  // تدرج عميق (للشعار والبطاقات الغامقة) — كحلي هادئ
  static const Color gradientDeepStart = Color(0xFF0F172A);
  static const Color gradientDeepEnd = Color(0xFF1E3A8A);

  // أيقونات ونصوص هامة — هادئة
  static const Color iconGreen = Color(0xFF059669);
  static const Color textGreenDark = Color(0xFF065F46);
  static const Color textGreenDarker = Color(0xFF047857);
  static const Color textWarningDark = Color(0xFFB45309);

  // ظلال عميقة — هادئة (ليس سوداء قاسية)
  static const Color shadowDeep = Color(0x1F0F172A);
  static const Color shadowSubtleDeep = Color(0x0A000000);
  static const Color shadowLightDeep = Color(0x2A0F172A);
  static const Color shadowHeader = Color(0x141565C0);
  static const Color shadowSkeleton = Color(0x0E0F172A);
  static const Color textSlate = Color(0xFF1E293B);
  static const Color textSlateDark = Color(0xFF334155);
}
