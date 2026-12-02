import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/stripe_card.dart';

/// Kartu KPI meniru pola StatCard web E-SMK AMT (3px solid left-stripe).
class StatStripeCard extends StatelessWidget {
  const StatStripeCard({
    super.key,
    required this.label,
    required this.value,
    required this.subtitle,
    required this.stripeColor,
    required this.icon,
    this.iconBackgroundColor,
    this.onTap,
    this.compact = false,
  });

  final String label;
  final String value;
  final String subtitle;
  final Color stripeColor;
  final IconData icon;
  final Color? iconBackgroundColor;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return StripeCard(
      stripeColor: stripeColor,
      padding: EdgeInsets.all(compact ? AppSpacing.sm + 2 : AppSpacing.md),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.sectionLabel.copyWith(
                    fontSize: compact ? 10 : 11,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Container(
                width: compact ? 24 : 28,
                height: compact ? 24 : 28,
                decoration: BoxDecoration(
                  color: iconBackgroundColor ??
                      stripeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
                ),
                child: Icon(
                  icon,
                  size: compact ? 14 : 16,
                  color: stripeColor,
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? AppSpacing.xs : AppSpacing.sm),
          Text(
            value,
            style: compact
                ? AppTypography.metricValue.copyWith(fontSize: 18)
                : AppTypography.metricValue,
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption.copyWith(
              fontSize: compact ? 11 : 12,
            ),
          ),
        ],
      ),
    );
  }
}
