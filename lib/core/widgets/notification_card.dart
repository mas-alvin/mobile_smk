import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/glass_surface.dart';

enum NotificationTone { info, warning, critical }

/// Kartu notifikasi dengan varian info, peringatan, kritis (border kiri merah 3px),
/// titik belum dibaca di kanan atas, dan tombol aksi terpisah dari area teks.
class NotificationCard extends StatelessWidget {
  const NotificationCard({
    super.key,
    required this.title,
    required this.description,
    required this.categoryLabel,
    required this.timestamp,
    required this.tone,
    this.icon = Icons.notifications_outlined,
    this.isUnread = false,
    this.actionLabel,
    this.actionContextHint,
    this.onActionTap,
    this.onTap,
  });

  final String title;
  final String description;
  final String categoryLabel;
  final String timestamp;
  final NotificationTone tone;
  final IconData icon;
  final bool isUnread;
  final String? actionLabel;
  final String? actionContextHint;
  final VoidCallback? onActionTap;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = switch (tone) {
      NotificationTone.info => (
          fg: AppColors.info,
          bg: AppColors.infoBg,
        ),
      NotificationTone.warning => (
          fg: AppColors.warning,
          bg: AppColors.warningBg,
        ),
      NotificationTone.critical => (
          fg: AppColors.danger,
          bg: AppColors.dangerBg,
        ),
    };

    final innerContent = Stack(
      children: [
        Padding(
          padding: EdgeInsets.only(
            left: tone == NotificationTone.critical ? 3 : 0,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: palette.bg,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusButton),
                      ),
                      child: Icon(icon, size: 20, color: palette.fg),
                    ),
                    const SizedBox(width: AppSpacing.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  categoryLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.minLabel.copyWith(
                                    color: palette.fg,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s8),
                              Flexible(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    right: isUnread ? 14 : 0,
                                  ),
                                  child: Text(
                                    timestamp,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.mono.copyWith(
                                      fontSize: 11,
                                      color: Theme.of(context).brightness ==
                                              Brightness.dark
                                          ? AppColors.textDarkSecondary
                                          : AppColors.neutral500,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          Text(
                            title,
                            style: AppTypography.title.copyWith(
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          Text(
                            description,
                            style: AppTypography.body.copyWith(
                              fontSize: 14,
                              color: Theme.of(context).brightness == Brightness.dark
                                  ? AppColors.textDarkSecondary
                                  : AppColors.neutral700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (actionLabel != null && onActionTap != null) ...[
                  const SizedBox(height: AppSpacing.s12),
                  const Divider(),
                  const SizedBox(height: AppSpacing.s12),
                  if (actionContextHint != null) ...[
                    Text(
                      actionContextHint!,
                      style: AppTypography.caption.copyWith(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? AppColors.textDarkSecondary
                            : AppColors.neutral700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s8),
                  ],
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: onActionTap,
                      child: Text(actionLabel!),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (tone == NotificationTone.critical)
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 3,
            child: ColoredBox(color: AppColors.danger),
          ),
        if (isUnread)
          Positioned(
            top: 12,
            right: 12,
            child: Semantics(
              label: 'Belum dibaca',
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.brandPrimary,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
      ],
    );

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GlassContainer(
      padding: EdgeInsets.zero,
      borderRadius: 18,
      fillColor: isDark ? AppColors.surfaceDark : Colors.white,
      borderColor: isDark
          ? AppColors.hairlineDark
          : AppColors.neutral200.withValues(alpha: 0.72),
      onTap: onTap,
      child: innerContent,
    );
  }
}
