import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/core/widgets/notification_card.dart';
import 'package:mobile_smk/core/widgets/state_views.dart';
import 'package:mobile_smk/features/wali/wali_biodata_screen.dart';
import 'package:mobile_smk/features/wali/widgets/home_attendance_card.dart';
import 'package:mobile_smk/features/wali/widgets/home_header_card.dart';
import 'package:mobile_smk/features/wali/widgets/home_permission_sheet.dart';
import 'package:mobile_smk/features/wali/widgets/home_quick_actions.dart';
import 'package:mobile_smk/models/school_models.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Beranda Portal Wali Siswa Smart SMK:
/// seluruh widget terpecah rapi dengan Shimmer loading, Lottie EmptyState, ErrorState + retry,
/// transisi bertahap `animateStaggered`, serta sinkronisasi 100% dari backend smk-pro.
class WaliHomeScreen extends StatelessWidget {
  const WaliHomeScreen({super.key, required this.state});

  final AppState state;

  String _currentMonthYearLabel() {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    final now = DateTime.now();
    return '${months[now.month - 1]} ${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final student = state.activeStudent;
    final periodLabel = _currentMonthYearLabel();
    final latestMessages = state.notifications.take(3).toList();
    final isInitialLoading = state.isLoading && !state.isConnectedToBackend && student.name == '-';
    final hasSyncError = state.lastSyncError != null &&
        !state.isConnectedToBackend &&
        student.name == '-';

    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final iconColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral700;

    return RefreshIndicator(
      color: AppColors.brandPrimary,
      onRefresh: state.syncFromServer,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        children: [
          HomeHeaderCardSection(
            student: student,
            unreadCount: state.unreadNotificationsCount,
            periodLabel: periodLabel,
            onTapNotifications: () => state.openAmtAgent(subTab: 0),
            onTapSignOut: state.signOut,
            onTapScanHistory: () => state.setWaliTabIndex(1),
            onTapRequestPermission: () => showAjukanIzinSheet(context, state),
            onTapStudentCard: () => Navigator.of(context).push(
              SmoothPageRoute<void>(
                builder: (_) => WaliBiodataScreen(
                  state: state,
                  heroTag: 'home-student-photo',
                ),
              ),
            ),
          ),

          Transform.translate(
            offset: const Offset(0, -88),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  top: 52,
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: isDark
                            ? [
                                AppColors.canvasDark,
                                AppColors.canvasDark.withValues(alpha: 0.85),
                                AppColors.surfaceDark.withValues(alpha: 0.45),
                                Colors.transparent,
                              ]
                            : [
                                const Color(0xFFF4FAF6),
                                const Color(0xFFF6FAEE)
                                    .withValues(alpha: 0.78),
                                const Color(0xFFEAF5EF)
                                    .withValues(alpha: 0.36),
                                Colors.transparent,
                              ],
                        stops: const [0.0, 0.20, 0.52, 1.0],
                      ),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(28),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s16,
                    0,
                    AppSpacing.s16,
                    196,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isInitialLoading)
                        const SkeletonListView(itemCount: 3)
                      else if (hasSyncError)
                        ErrorStateCard(
                          message: state.lastSyncError!,
                          onRetry: state.syncFromServer,
                        )
                      else ...[
                        SmkStudentIdCard(
                          student: student,
                          onTap: () => Navigator.of(context).push(
                            SmoothPageRoute<void>(
                              builder: (_) => WaliBiodataScreen(
                                state: state,
                                heroTag: 'home-student-photo',
                              ),
                            ),
                          ),
                        ).animateStaggered(0),
                        const SizedBox(height: AppSpacing.s24),
                        HomeQuickActions(state: state).animateStaggered(1),
                        const SizedBox(height: AppSpacing.s24),
                        Row(
                          children: [
                            Icon(
                              Icons.verified_outlined,
                              color: iconColor,
                              size: 18,
                            ),
                            const SizedBox(width: AppSpacing.s8),
                            Expanded(
                              child: Text(
                                'Kehadiran $periodLabel',
                                style: TextStyle(
                                  color: titleColor,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ).animateStaggered(2),
                        const SizedBox(height: AppSpacing.s12),
                        HomeAttendanceCard(
                          student: student,
                          subjectLogs: state.subjectLogs,
                          calendarStatuses: state.decemberCalendarStatuses,
                          onTapGate: () => state.setWaliTabIndex(1),
                        ).animateStaggered(3),
                        const SizedBox(height: AppSpacing.s24),
                        Row(
                          children: [
                            Icon(
                              Icons.notifications_none_rounded,
                              color: iconColor,
                              size: 18,
                            ),
                            const SizedBox(width: AppSpacing.s8),
                            Expanded(
                              child: Text(
                                'Pesan Sistem Sekolah',
                                style: TextStyle(
                                  color: titleColor,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () => state.openAmtAgent(subTab: 0),
                              child: const Text('Semua Pesan'),
                            ),
                          ],
                        ).animateStaggered(4),
                        const SizedBox(height: AppSpacing.s8),
                        if (latestMessages.isEmpty)
                          const EmptyStateCard(
                            title: 'Belum Ada Pesan Terbaru',
                            description:
                                'Notifikasi presensi gerbang, keterlambatan, dan informasi dari sekolah akan tampil di sini.',
                          )
                        else
                          for (var i = 0; i < latestMessages.length; i++) ...[
                            NotificationCard(
                              title: latestMessages[i].title,
                              description: latestMessages[i].body,
                              categoryLabel: latestMessages[i].categoryLabel,
                              timestamp: latestMessages[i].timestampWib,
                              tone: latestMessages[i].category ==
                                      NotificationCategory.tidakHadir
                                  ? NotificationTone.critical
                                  : (latestMessages[i].category ==
                                          NotificationCategory.terlambat
                                      ? NotificationTone.warning
                                      : NotificationTone.info),
                              icon: latestMessages[i].icon,
                              isUnread: latestMessages[i].isUnread,
                              onTap: () {
                                state.markNotificationRead(
                                  latestMessages[i].id,
                                );
                                state.openAmtAgent(subTab: 0);
                              },
                            ).animateStaggered(5 + i),
                            const SizedBox(height: AppSpacing.s12),
                          ],
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
