import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';

/// Kartu dasar putih dengan border 1px #E2E8F0, radius 8px, dan left-stripe 3px opsional.
class StripeCard extends StatelessWidget {
  const StripeCard({
    super.key,
    required this.child,
    this.stripeColor,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.onTap,
  });

  final Widget child;
  final Color? stripeColor;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Stack(
      children: [
        Padding(
          padding: EdgeInsets.only(
            left: stripeColor != null ? AppSpacing.stripeWidth : 0,
          ),
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
        if (stripeColor != null)
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: AppSpacing.stripeWidth,
            child: ColoredBox(color: stripeColor!),
          ),
      ],
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
      child: Material(
        color: AppColors.surfaceCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
          side: const BorderSide(color: AppColors.borderSubtle, width: 1),
        ),
        child: onTap != null
            ? InkWell(onTap: onTap, child: content)
            : content,
      ),
    );
  }
}
