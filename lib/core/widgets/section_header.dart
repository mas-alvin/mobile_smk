import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';

/// Label bagian dengan ikon opsional dan tombol aksi kanan bertarget sentuh >= 48dp.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onActionTap,
    this.leadingIcon,
    this.iconAccent,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onActionTap;
  final IconData? leadingIcon;
  final Color? iconAccent;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subLabelColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral700;
    final actionColor =
        isDark ? AppColors.brandAccentYellow : AppColors.brandPrimary;
    final resolvedAccent = iconAccent ?? AppColors.brandPrimary;

    return Row(
      children: [
        if (leadingIcon != null) ...[
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: resolvedAccent.withValues(alpha: isDark ? 0.24 : 0.12),
              borderRadius: BorderRadius.circular(AppSpacing.radiusBadge + 2),
            ),
            child: Icon(
              leadingIcon,
              color: isDark ? AppColors.brandAccentYellow : resolvedAccent,
              size: 15,
            ),
          ),
          const SizedBox(width: AppSpacing.s8),
        ],
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.label.copyWith(
                fontSize: leadingIcon != null ? 15 : 13,
                fontWeight: FontWeight.w600,
                color: leadingIcon != null ? labelColor : subLabelColor,
              ),
            ),
          ),
        ),
        if (actionLabel != null && onActionTap != null)
          ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.minTouchTarget,
            ),
            child: TextButton(
              onPressed: onActionTap,
              style: TextButton.styleFrom(
                foregroundColor: actionColor,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
              ),
              child: Text(
                actionLabel!,
                style: AppTypography.label.copyWith(
                  color: actionColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
