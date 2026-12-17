import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';

/// Kartu dasar putih E-Al-Mujtama' Pro (radius 12px, border #E5E7EB).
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
    final content = Stack(
      children: [
        Padding(
          padding: EdgeInsets.only(left: stripeColor != null ? 3 : 0),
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
            width: 3,
            child: ColoredBox(color: stripeColor!),
          ),
      ],
    );

    return Container(
      decoration: elevated
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(borderRadius),
              boxShadow: AppSpacing.elevation1,
            )
          : null,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Material(
          color: AppColors.surfaceCard,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
            side: const BorderSide(color: AppColors.hairline, width: 1),
          ),
          child: onTap != null
              ? InkWell(onTap: onTap, child: content)
              : content,
        ),
      ),
    );
  }
}
