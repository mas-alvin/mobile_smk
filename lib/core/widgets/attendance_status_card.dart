import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';

enum AttendanceDayVariant {
  hadir,
  terlambat,
  belumScan,
  izin,
  tidakHadir,
}

/// Kartu status kehadiran hari ini dengan warna semantik dan ikon per varian.
class AttendanceStatusCard extends StatelessWidget {
  const AttendanceStatusCard({
    super.key,
    required this.variant,
    required this.statusTitle,
    required this.subtitle,
    required this.timeText,
    required this.gateName,
    this.primaryLabel = 'Ajukan Izin',
    this.secondaryLabel = 'Riwayat Scan',
    this.onPrimaryTap,
    this.onSecondaryTap,
  });

  final AttendanceDayVariant variant;
  final String statusTitle;
  final String subtitle;
  final String timeText;
  final String gateName;
  final String primaryLabel;
  final String secondaryLabel;
  final VoidCallback? onPrimaryTap;
  final VoidCallback? onSecondaryTap;

  @override
  Widget build(BuildContext context) {
    final style = switch (variant) {
      AttendanceDayVariant.hadir => (
          fg: AppColors.success,
          bg: AppColors.successBg,
          border: AppColors.success.withValues(alpha: 0.28),
          icon: Icons.check_circle_rounded,
        ),
      AttendanceDayVariant.terlambat => (
          fg: AppColors.warning,
          bg: AppColors.warningBg,
          border: AppColors.warning.withValues(alpha: 0.28),
          icon: Icons.schedule_rounded,
        ),
      AttendanceDayVariant.belumScan => (
          fg: AppColors.neutral700,
          bg: AppColors.neutral50,
          border: AppColors.neutral200,
          icon: Icons.hourglass_empty_rounded,
        ),
      AttendanceDayVariant.izin => (
          fg: AppColors.info,
          bg: AppColors.infoBg,
          border: AppColors.info.withValues(alpha: 0.28),
          icon: Icons.event_note_rounded,
        ),
      AttendanceDayVariant.tidakHadir => (
          fg: AppColors.danger,
          bg: AppColors.dangerBg,
          border: AppColors.danger.withValues(alpha: 0.28),
          icon: Icons.cancel_outlined,
        ),
    };

    return Semantics(
      container: true,
      label: '$statusTitle, $timeText, $gateName',
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s16),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
          border: Border.all(color: style.border),
          boxShadow: AppSpacing.elevation1,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.s12),
              decoration: BoxDecoration(
                color: style.bg,
                borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
              ),
              child: Row(
                children: [
                  Icon(style.icon, size: 36, color: style.fg),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          statusTitle,
                          style: AppTypography.h2.copyWith(color: style.fg),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$timeText • $gateName',
                          style: AppTypography.mono.copyWith(
                            color: AppColors.neutral700,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s12),
            Text(
              subtitle,
              style: AppTypography.caption.copyWith(
                fontSize: 13,
                color: AppColors.neutral700,
              ),
            ),
            if (onPrimaryTap != null || onSecondaryTap != null) ...[
              const SizedBox(height: AppSpacing.s12),
              Row(
                children: [
                  if (onPrimaryTap != null)
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: onPrimaryTap,
                        icon: const Icon(Icons.description_outlined, size: 18),
                        label: Text(primaryLabel),
                      ),
                    ),
                  if (onPrimaryTap != null && onSecondaryTap != null)
                    const SizedBox(width: AppSpacing.s8),
                  if (onSecondaryTap != null)
                    Expanded(
                      flex: 1,
                      child: OutlinedButton(
                        onPressed: onSecondaryTap,
                        child: Text(secondaryLabel),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
