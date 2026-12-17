import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';

/// Skala tipografi Unslop: bobot 400–600 (tanpa 700–900), sentence case,
/// zero negative tracking pada teks kecil, dan tabular figures untuk angka.
abstract final class AppTypography {
  static const String sansFamily = 'Plus Jakarta Sans';
  static const String monoFamily = 'JetBrains Mono';

  static const TextStyle h1 = TextStyle(
    fontFamily: sansFamily,
    fontFamilyFallback: ['Inter', 'sans-serif'],
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.neutral900,
    letterSpacing: 0,
    height: 1.25,
  );

  static const TextStyle h2 = TextStyle(
    fontFamily: sansFamily,
    fontFamilyFallback: ['Inter', 'sans-serif'],
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.neutral900,
    letterSpacing: 0,
    height: 1.35,
  );

  static const TextStyle title = TextStyle(
    fontFamily: sansFamily,
    fontFamilyFallback: ['Inter', 'sans-serif'],
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.neutral900,
    letterSpacing: 0,
    height: 1.4,
  );

  static const TextStyle body = TextStyle(
    fontFamily: sansFamily,
    fontFamilyFallback: ['Inter', 'sans-serif'],
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.neutral700,
    letterSpacing: 0,
    height: 1.45,
  );

  static const TextStyle label = TextStyle(
    fontFamily: sansFamily,
    fontFamilyFallback: ['Inter', 'sans-serif'],
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppColors.neutral700,
    letterSpacing: 0,
    height: 1.35,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: sansFamily,
    fontFamilyFallback: ['Inter', 'sans-serif'],
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.neutral500,
    letterSpacing: 0.1,
    height: 1.35,
  );

  /// Minimum 11sp dengan tracking netral untuk keterbacaan label kecil.
  static const TextStyle minLabel = TextStyle(
    fontFamily: sansFamily,
    fontFamilyFallback: ['Inter', 'sans-serif'],
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AppColors.neutral500,
    letterSpacing: 0.1,
    height: 1.3,
  );

  static const TextStyle metricValue = TextStyle(
    fontFamily: sansFamily,
    fontFamilyFallback: ['Inter', 'sans-serif'],
    fontSize: 24,
    fontWeight: FontWeight.w500,
    color: AppColors.neutral900,
    fontFeatures: [FontFeature.tabularFigures()],
    letterSpacing: 0,
    height: 1.2,
  );

  static const TextStyle mono = TextStyle(
    fontFamily: monoFamily,
    fontFamilyFallback: ['monospace'],
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.neutral700,
    fontFeatures: [FontFeature.tabularFigures()],
    letterSpacing: 0,
    height: 1.35,
  );
}
