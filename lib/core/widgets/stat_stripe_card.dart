import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/stripe_card.dart';

/// Kartu KPI ringkasan E-Al-Mujtama' Pro (radius 12px, warna semantik terkontrol).
class StatStripeCard extends StatelessWidget {
  const StatStripeCard({
    super.key,
    required this.label,
    required this.value,
    required this.subtitle,
    required this.stripeColor,
    required this.icon,
    this.iconBackgroundColor,
    this.iconColor,
    this.onTap,
    this.compact = false,
  });

  final String label;
  final String value;
  final String subtitle;
  final Color stripeColor;
  final IconData icon;
  final Color? iconBackgroundColor;
  final Color? iconColor;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return StripeCard(
      padding: EdgeInsets.all(compact ? AppSpacing.s12 : AppSpacing.s16),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.label.copyWith(
                    fontSize: compact ? 11.5 : 13,
                    color: AppColors.neutral500,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s4),
              Container(
                width: compact ? 28 : 32,
                height: compact ? 28 : 32,
                decoration: BoxDecoration(
                  color: iconBackgroundColor ?? AppColors.brandSoft,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
                ),
                child: Icon(
                  icon,
                  size: compact ? 16 : 18,
                  color: iconColor ?? AppColors.brandPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? AppSpacing.s4 : AppSpacing.s8),
          Text(
            value,
            style: compact
                ? AppTypography.metricValue.copyWith(fontSize: 20)
                : AppTypography.metricValue,
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption.copyWith(
              fontSize: compact ? 11 : 12,
              color: AppColors.neutral500,
            ),
          ),
        ],
      ),
    );
  }
}
