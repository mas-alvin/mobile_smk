import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';

/// Kumpulan dekorasi kartu berstandar Senior UI Smart SMK untuk Light & Dark Mode:
/// mengutamakan permukaan bersih di atas kanvas (`#FFFFFF` di atas `#F5F7F5`) daripada
/// gradasi pastel di seluruh kartu.
abstract final class AppDecorations {
  /// Kartu permukaan bersih tanpa gradasi pastel agar hierarki konten tetap tenang.
  static BoxDecoration cleanCard({
    required bool isDark,
    double radius = AppSpacing.radiusCard,
    Color? borderColor,
  }) {
    return BoxDecoration(
      color: isDark ? AppColors.surfaceDark : AppColors.surfaceCard,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: borderColor ?? (isDark ? AppColors.hairlineDark : AppColors.hairline),
      ),
      boxShadow: isDark ? const [] : AppSpacing.elevation1,
    );
  }

  /// Kartu sorotan tonal sangat halus (maks. 4-6% tint) khusus untuk pengingat status penting.
  static BoxDecoration softTintedCard({
    required Color accent,
    required bool isDark,
    double radius = AppSpacing.radiusCard,
  }) {
    return BoxDecoration(
      color: isDark
          ? (Color.lerp(AppColors.surfaceDark, accent, 0.09) ??
              AppColors.surfaceDark)
          : (Color.lerp(AppColors.surfaceCard, accent, 0.045) ??
              AppColors.surfaceCard),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: isDark
            ? (Color.lerp(AppColors.hairlineDark, accent, 0.22) ??
                AppColors.hairlineDark)
            : (Color.lerp(AppColors.hairline, accent, 0.20) ??
                AppColors.hairline),
      ),
      boxShadow: isDark ? const [] : AppSpacing.elevation1,
    );
  }
}
