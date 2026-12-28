import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';

/// Kumpulan dekorasi kartu berstandar Smart SMK untuk Light & Dark Mode.
abstract final class AppDecorations {
  /// Kartu dengan gradasi lembut warna aksen di bagian atas yang memudar ke putih (atau gelap di Dark Mode).
  static BoxDecoration softTintedCard({
    required Color accent,
    required bool isDark,
    double radius = 18,
  }) {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: isDark
            ? [
                Color.lerp(AppColors.surfaceElevatedDark, accent, 0.20) ??
                    AppColors.surfaceElevatedDark,
                AppColors.surfaceDark,
              ]
            : [
                Color.lerp(Colors.white, accent, 0.14) ?? Colors.white,
                Color.lerp(Colors.white, accent, 0.04) ?? Colors.white,
                Colors.white,
              ],
        stops: isDark ? const [0.0, 1.0] : const [0.0, 0.52, 1.0],
      ),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: isDark
            ? (Color.lerp(AppColors.hairlineDark, accent, 0.28) ??
                AppColors.hairlineDark)
            : (Color.lerp(AppColors.neutral200, accent, 0.24) ??
                AppColors.neutral200),
      ),
      boxShadow: isDark ? const [] : AppSpacing.elevation1,
    );
  }
}
