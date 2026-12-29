import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_decorations.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/glass_surface.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/core/widgets/section_header.dart';
import 'package:mobile_smk/core/widgets/state_views.dart';
import 'package:mobile_smk/core/widgets/status_badge.dart';
import 'package:mobile_smk/models/school_models.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Tab Presensi Khusus Akun Guru: menampilkan status tap gerbang hari ini & riwayat scan RFID guru.
class TeacherAttendanceScreen extends StatefulWidget {
  const TeacherAttendanceScreen({super.key, required this.state});

  final AppState state;

  @override
  State<TeacherAttendanceScreen> createState() =>
      _TeacherAttendanceScreenState();
}

class _TeacherAttendanceScreenState extends State<TeacherAttendanceScreen> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isOps = widget.state.isOperationsRole;
    final op = widget.state.activeOperationsProfile;
    final teacher = widget.state.activeTeacher;
    final personName = isOps ? op.name : teacher.name;
    final personUnit = isOps ? op.unit : teacher.unit;
    final personRfid = isOps ? op.rfidUid : teacher.rfidUid;
    final todayStatus = isOps ? op.todayStatus : teacher.todayStatus;
    final todayTimeWib = isOps ? op.todayTimeWib : teacher.todayTimeWib;
    final logs = widget.state.teacherGateLogs;
    final isInitialLoading = widget.state.isLoading && logs.isEmpty;
    final hasError = widget.state.lastSyncError != null && logs.isEmpty;
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final textMuted =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;

    return RefreshIndicator(
      color: AppColors.brandPrimary,
      onRefresh: widget.state.syncFromServer,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        children: [
          SmkRoundedHeader(
            bottomRadius: 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.24),
                        ),
                      ),
                      child: const Icon(
                        Icons.fingerprint_rounded,
                        color: AppColors.brandAccentYellow,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isOps
                                ? 'Presensi Gerbang Staf'
                                : 'Presensi Gerbang Guru',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$personName • $personUnit',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s16),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.s16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius:
                        BorderRadius.circular(AppSpacing.radiusCardLarge),
                    border: Border.all(
                      color: AppColors.brandAccentYellow.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Status Kehadiran Hari Ini',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.78),
                                fontSize: 11.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              todayStatus,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'UID RFID: $personRfid',
                              style: TextStyle(
                                color: AppColors.brandAccentYellow
                                    .withValues(alpha: 0.92),
                                fontSize: 11.5,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      StatusBadge(
                        label: todayTimeWib,
                        textColor: AppColors.brandDarkPine,
                        backgroundColor: AppColors.brandAccentYellow,
                        isMono: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s16,
              AppSpacing.s16,
              AppSpacing.s16,
              116,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  title: isOps
                      ? 'Riwayat Tap Gerbang'
                      : 'Riwayat Tap Gerbang Guru',
                  actionLabel: 'Segarkan',
                  onActionTap: widget.state.syncFromServer,
                ),
                const SizedBox(height: AppSpacing.s12),
                if (isInitialLoading)
                  const SkeletonListView(itemCount: 4)
                else if (hasError)
                  ErrorStateCard(
                    message: widget.state.lastSyncError!,
                    onRetry: widget.state.syncFromServer,
                  )
                else if (logs.isEmpty)
                  EmptyStateCard(
                    title: 'Belum Ada Catatan Tap',
                    description:
                        'Riwayat tap kartu RFID di gerbang sekolah akan tampil otomatis di sini.',
                    actionLabel: 'Muat Ulang',
                    onActionTap: widget.state.syncFromServer,
                  )
                else
                  for (var i = 0; i < logs.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.s16),
                        decoration: AppDecorations.cleanCard(
                          isDark: isDark,
                          radius: AppSpacing.radiusCard,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    logs[i].dateLabel,
                                    style: AppTypography.title.copyWith(
                                      color: textPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                StatusBadge(
                                  label: logs[i].status.label,
                                  textColor: logs[i].status.color,
                                  backgroundColor: logs[i].status.background,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.s8),
                            Row(
                              children: [
                                _MiniTimePill(
                                  label: 'Masuk',
                                  value: logs[i].tapInWib,
                                  isDark: isDark,
                                ),
                                const SizedBox(width: AppSpacing.s8),
                                _MiniTimePill(
                                  label: 'Pulang',
                                  value: logs[i].tapOutWib,
                                  isDark: isDark,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.s8),
                            Text(
                              '${logs[i].gateName} • ${logs[i].note}',
                              style: AppTypography.caption.copyWith(
                                color: textMuted,
                              ),
                            ),
                          ],
                        ),
                      ).animateStaggered(i),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniTimePill extends StatelessWidget {
  const _MiniTimePill({
    required this.label,
    required this.value,
    required this.isDark,
  });

  final String label;
  final String value;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s12,
          vertical: AppSpacing.s8,
        ),
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.surfaceElevatedDark
              : AppColors.surfaceSubtle,
          borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
          border: Border.all(
            color: isDark ? AppColors.hairlineDark : AppColors.hairline,
          ),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: AppTypography.caption.copyWith(
                color: isDark
                    ? AppColors.textDarkSecondary
                    : AppColors.neutral500,
              ),
            ),
            const Spacer(),
            Text(
              value,
              style: AppTypography.mono.copyWith(
                color:
                    isDark ? AppColors.textDarkPrimary : AppColors.neutral900,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
