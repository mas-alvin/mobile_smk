import 'package:material_ui/material_ui.dart';

/// Design tokens warna Unslop dengan aksen dominan Hijau SMK Al-Mujtama' + Ink Light.
abstract final class AppColors {
  // Brand Accent Dominan: Hijau Zamrud SMK Al-Mujtama'
  static const Color brandPrimary = Color(0xFF155E4B);
  static const Color brandPrimaryHover = Color(0xFF10493A);
  static const Color brandSoft = Color(0xFFECF5F2);
  static const Color brandSoftAccent = Color(0xFFE4F2ED);
  static const Color brandSoftBorder = Color(0xFFB7DDD0);
  static const Color sidebarWeb = Color(0xFF0E3328);

  // Material Kartu Pelajar SMK
  static const Color cardNavyDark = Color(0xFF0F352B);
  static const Color cardNavyLight = Color(0xFF184B3D);
  static const Color cardGold = Color(0xFFD99B1E);

  // Ink Light Neutral Ramp (sesuai unslop/references/tokens.md)
  static const Color canvasMobile = Color(0xFFF5F7FA);
  static const Color canvasWeb = Color(0xFFF5F7FA);
  static const Color surfaceCard = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFECEFF4);
  static const Color hairline = Color(0x14111827); // primary ink at 8%

  // Semantic Status (ditenangkan agar menyatu dengan ramp)
  static const Color success = Color(0xFF15803D);
  static const Color successBg = Color(0xFFECFDF5);

  static const Color warning = Color(0xFFB45309);
  static const Color warningBg = Color(0xFFFEF6E0);

  static const Color danger = Color(0xFFB91C1C);
  static const Color dangerBg = Color(0xFFFEF2F2);

  static const Color info = Color(0xFF1D4ED8);
  static const Color infoBg = Color(0xFFEAF1FD);

  // Neutral Scale (Ink Light)
  static const Color neutral900 = Color(0xFF111827); // Primary text
  static const Color neutral700 = Color(0xFF4B5565); // Secondary text
  static const Color neutral500 = Color(0xFF6B7487); // Muted text & icons
  static const Color neutral400 = Color(0xFF94A3B8);
  static const Color neutral200 = Color(0xFFE2E6EE);
  static const Color neutral50 = Color(0xFFF5F7FA);

  // Backward-compatible semantic aliases
  static const Color surfaceCanvas = canvasMobile;
  static const Color borderSubtle = hairline;
  static const Color textPrimary = neutral900;
  static const Color textBody = neutral700;
  static const Color textSecondary = neutral500;
  static const Color ctaPrimary = brandPrimary;
  static const Color brandAccentLime = brandSoft;
  static const Color onlineIndicator = success;
}
