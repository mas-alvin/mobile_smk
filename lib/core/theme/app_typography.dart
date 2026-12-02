import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';

/// Skala tipografi presisi sesuai design.md (Instrument Sans / Plus Jakarta Sans + JetBrains Mono).
abstract final class AppTypography {
  static const String sansFamily = 'Plus Jakarta Sans';
  static const String monoFamily = 'JetBrains Mono';

  static const TextStyle h1 = TextStyle(
    fontFamily: sansFamily,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: -0.3,
    height: 1.25,
  );

  static const TextStyle h2 = TextStyle(
    fontFamily: sansFamily,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: -0.2,
    height: 1.3,
  );

  static const TextStyle title = TextStyle(
    fontFamily: sansFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.35,
  );

  static const TextStyle body = TextStyle(
    fontFamily: sansFamily,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.textBody,
    height: 1.45,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: sansFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
    height: 1.35,
  );

  static const TextStyle sectionLabel = TextStyle(
    fontFamily: sansFamily,
    fontSize: 11,
    fontWeight: FontWeight.w700,
    color: AppColors.textSecondary,
    letterSpacing: 0.7,
    height: 1.2,
  );

  static const TextStyle metricValue = TextStyle(
    fontFamily: sansFamily,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    fontFeatures: [FontFeature.tabularFigures()],
    height: 1.15,
  );

  static const TextStyle mono = TextStyle(
    fontFamily: monoFamily,
    fontFamilyFallback: ['monospace'],
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textBody,
    fontFeatures: [FontFeature.tabularFigures()],
    height: 1.3,
  );
}
