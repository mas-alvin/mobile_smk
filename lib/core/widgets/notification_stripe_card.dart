import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/stripe_card.dart';

/// Kartu notifikasi inbox dengan left-stripe 3px, indikator unread, dan aksi opsional.
class NotificationStripeCard extends StatelessWidget {
  const NotificationStripeCard({
    super.key,
    required this.title,
    required this.body,
    required this.categoryLabel,
    required this.timestampWib,
    required this.stripeColor,
    required this.icon,
    this.isUnread = false,
    this.actionLabel,
    this.onActionTap,
    this.onTap,
  });

  final String title;
  final String body;
  final String categoryLabel;
  final String timestampWib;
  final Color stripeColor;
  final IconData icon;
  final bool isUnread;
  final String? actionLabel;
  final VoidCallback? onActionTap;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return StripeCard(
      stripeColor: stripeColor,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: stripeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
                ),
                child: Icon(icon, size: 17, color: stripeColor),
              ),
              const SizedBox(width: AppSpacing.sm + 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            categoryLabel.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.sectionLabel.copyWith(
                              fontSize: 10,
                              color: stripeColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          timestampWib,
                          style: AppTypography.mono.copyWith(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        if (isUnread) ...[
                          const SizedBox(width: 6),
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: AppColors.stripeRose,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      title,
                      style: AppTypography.title.copyWith(
                        fontWeight:
                            isUnread ? FontWeight.w700 : FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      body,
                      style: AppTypography.body.copyWith(fontSize: 12.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (actionLabel != null && onActionTap != null) ...[
            const SizedBox(height: AppSpacing.sm + 2),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onActionTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: stripeColor == AppColors.stripeRose
                      ? AppColors.ctaPrimary
                      : AppColors.brandPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 9),
                ),
                child: Text(actionLabel!),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
