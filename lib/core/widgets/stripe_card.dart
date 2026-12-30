import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_decorations.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';

/// Kartu permukaan bersih (#FFFFFF / surfaceDark) standar Smart SMK tanpa border kiri.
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
    final box = Container(
      padding: padding,
      decoration: AppDecorations.cleanCard(
        isDark: isDark,
        radius: borderRadius,
      ),
      child: child,
    );
    if (onTap == null) return box;
    return TactilePress(
      onTap: onTap,
      borderRadius: borderRadius,
      child: box,
    );
  }
}
