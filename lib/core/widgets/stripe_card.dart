import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/widgets/glass_surface.dart';

/// Kartu dasar Glassmorphism transparan (frosted backdrop + specular hairline + optional accent stripe).
class StripeCard extends StatelessWidget {
  const StripeCard({
    super.key,
    required this.child,
    this.stripeColor,
    this.padding = const EdgeInsets.all(AppSpacing.s16),
    this.borderRadius = AppSpacing.radiusCard,
    this.elevated = false,
    this.onTap,
  });

  final Widget child;
  final Color? stripeColor;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final bool elevated;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GlassContainer(
      padding: padding,
      borderRadius: borderRadius,
      blurSigma: elevated ? 16 : 12,
      fillColor: isDark
          ? (elevated ? AppColors.surfaceElevatedDark : AppColors.surfaceDark)
          : (elevated ? Colors.white.withValues(alpha: 0.80) : AppColors.glassFillLight),
      borderColor: isDark ? AppColors.glassBorderDarkCard : AppColors.glassBorderLight,
      stripeColor: stripeColor,
      onTap: onTap,
      child: child,
    );
  }
}
