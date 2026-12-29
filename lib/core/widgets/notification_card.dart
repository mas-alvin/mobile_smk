import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_decorations.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';

enum NotificationTone { info, warning, critical }

/// Kartu notifikasi tanpa border kiri dengan gradasi atas lembut adaptif warna kategori,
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
    this.accentColor,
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
  final Color? accentColor;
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
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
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
    final resolvedAccent = accentColor ?? palette.fg;
    final decoration = tone == NotificationTone.critical
        ? AppDecorations.softTintedCard(
            accent: resolvedAccent,
            isDark: isDark,
            radius: AppSpacing.radiusCard,
          )
        : AppDecorations.cleanCard(
            isDark: isDark,
            radius: AppSpacing.radiusCard,
          );

    return Container(
      decoration: decoration,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        clipBehavior: Clip.antiAlias,
        child: onTap != null
            ? InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
                child: innerContent,
              )
            : innerContent,
      ),
    );
  }
}
