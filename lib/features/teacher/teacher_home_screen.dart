import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_decorations.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/colorful_quick_actions_card.dart';
import 'package:mobile_smk/core/widgets/glass_surface.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/core/widgets/section_header.dart';
import 'package:mobile_smk/core/widgets/state_views.dart';
import 'package:mobile_smk/core/widgets/status_badge.dart';
import 'package:mobile_smk/features/operations/operations_monitor_screen.dart';
import 'package:mobile_smk/features/teacher/teacher_biodata_screen.dart';
import 'package:mobile_smk/features/teacher/teacher_meeting_detail_screen.dart';
import 'package:mobile_smk/features/wali/adzan_schedule_screen.dart';
import 'package:mobile_smk/features/wali/qibla_compass_screen.dart';
import 'package:mobile_smk/features/wali/widgets/home_banner_carousel.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Beranda Portal Guru Smart SMK terhubung langsung ke backend smk-pro.
class TeacherHomeScreen extends StatelessWidget {
  const TeacherHomeScreen({
    super.key,
    required this.state,
    this.onOpenJournal,
    this.onOpenProfile,
  });

  final AppState state;
  final VoidCallback? onOpenJournal;
  final VoidCallback? onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final teacher = state.activeTeacher;
    final schedules = state.teacherSchedules;
    final isInitialLoading =
        (state.isLoading || state.loadingTeacherSchedules) &&
            schedules.isEmpty &&
            teacher.name == '-';
    final hasError = state.teacherSchedulesError != null && schedules.isEmpty;

    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;
    final accentColor =
        isDark ? AppColors.brandAccentYellow : AppColors.brandPrimary;

    return RefreshIndicator(
      color: AppColors.brandPrimary,
      onRefresh: () async {
        await state.syncFromServer();
        await state.loadTeacherSchedules();
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        children: [
          SmkRoundedHeader(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Hero(
                      tag: 'teacher-home-avatar',
                      child: Container(
                        width: 48,
                        height: 64, // rasio 3x4
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AppColors.brandAccentYellow,
                            width: 1.4,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: StudentPhotoImage(
                            photoUrl: teacher.photoUrl,
                            cacheWidth: 160,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Assalamualaikum,',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.78),
                              fontSize: 11.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            teacher.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${teacher.roleTitle} • ${teacher.unit}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.brandAccentYellow,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (state.capabilities.roleBadges.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: state.capabilities.roleBadges
                                  .take(3)
                                  .map(
                                    (badge) => Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color:
                                            Colors.white.withValues(alpha: 0.14),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                        border: Border.all(
                                          color: Colors.white
                                              .withValues(alpha: 0.24),
                                        ),
                                      ),
                                      child: Text(
                                        badge,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Keluar Akun',
                      onPressed: state.signOut,
                      icon: const Icon(
                        Icons.logout_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s16),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.s12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.22),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.qr_code_scanner_rounded,
                        color: AppColors.brandAccentYellow,
                        size: 20,
                      ),
                      const SizedBox(width: AppSpacing.s12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tap Gerbang: ${teacher.todayStatus}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${state.academicYearLabel} • Semester ${state.semesterLabel}',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.78),
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      StatusBadge(
                        label: teacher.todayTimeWib,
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
                if (isInitialLoading)
                  const SkeletonListView(itemCount: 3)
                else if (hasError)
                  ErrorStateCard(
                    message: state.teacherSchedulesError!,
                    onRetry: state.loadTeacherSchedules,
                  )
                else ...[
                  Row(
                    children: [
                      Expanded(
                        child: _TeacherStatTile(
                          label: 'Jadwal Diampu',
                          value: '${schedules.length} Kelas',
                          icon: Icons.calendar_today_rounded,
                          color: accentColor,
                          isDark: isDark,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s12),
                      Expanded(
                        child: _TeacherStatTile(
                          label: 'Sinkron Terakhir',
                          value: state.lastSyncedAt.isEmpty
                              ? 'Belum'
                              : state.lastSyncedAt,
                          icon: Icons.sync_rounded,
                          color: AppColors.info,
                          isDark: isDark,
                        ),
                      ),
                    ],
                  ).animateStaggered(0),
                  const SizedBox(height: AppSpacing.s12),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.s16),
                      decoration: AppDecorations.cleanCard(
                        isDark: isDark,
                        radius: AppSpacing.radiusCard,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.brandPrimary.withValues(
                                alpha: isDark ? 0.22 : 0.10,
                              ),
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusButton,
                              ),
                            ),
                            child: Icon(
                              Icons.play_lesson_outlined,
                              color: accentColor,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.s12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  schedules.isNotEmpty
                                      ? 'Fokus Hari Ini: ${schedules.first.subjectName}'
                                      : 'Pantau Jurnal Pertemuan',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.title.copyWith(
                                    color: titleColor,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  schedules.isNotEmpty
                                      ? '${schedules.first.className} • ${schedules.first.dayName} ${schedules.first.timeRange}'
                                      : 'Buka tab Jurnal untuk memilih jadwal pengampu',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.caption.copyWith(
                                    color: subColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.s8),
                          TextButton(
                            onPressed: schedules.isNotEmpty
                                ? () => Navigator.of(context).push(
                                      SmoothPageRoute<void>(
                                        builder: (_) =>
                                            TeacherSubjectMeetingsScreen(
                                          state: state,
                                          schedule: schedules.first,
                                        ),
                                      ),
                                    )
                                : onOpenJournal,
                            child: Text(
                              schedules.isNotEmpty ? 'Isi Jurnal' : 'Buka',
                            ),
                          ),
                        ],
                      ),
                    ).animateStaggered(0),
                    const SizedBox(height: AppSpacing.s12),
                    ColorfulQuickActionsCard(
                      items: [
                        QuickActionItem(
                          icon: Icons.fact_check_outlined,
                          label: 'Isi Jurnal',
                          accentColor: AppColors.brandPrimary,
                          style: QuickActionStyle.solidGradient,
                          onTap:
                              onOpenJournal ?? () => state.setTeacherTabIndex(1),
                        ),
                        QuickActionItem(
                          icon: Icons.label_important_outlined,
                          label: 'Rekap Label',
                          accentColor: AppColors.accentSapphire,
                          style: QuickActionStyle.softTinted,
                          onTap: () => Navigator.of(context).push(
                            SmoothPageRoute<void>(
                              builder: (_) =>
                                  TeacherLabelRecapScreen(state: state),
                            ),
                          ),
                        ),
                        if (state.capabilities.canManagePermits)
                          QuickActionItem(
                            icon: Icons.verified_user_outlined,
                            label: 'Setujui Izin',
                            accentColor: AppColors.brandEmerald,
                            style: QuickActionStyle.softTinted,
                            badgeText:
                                (state.schoolSummary?.pendingPermits ?? 0) > 0
                                    ? '${state.schoolSummary!.pendingPermits}'
                                    : null,
                            badgeColor: AppColors.accentTerracotta,
                            onTap: () {
                              state.setOpsMonitorSubTab(
                                state.capabilities.canViewLiveGateFeed ? 1 : 0,
                              );
                              Navigator.of(context).push(
                                SmoothPageRoute<void>(
                                  builder: (_) => OperationsMonitorScreen(
                                    state: state,
                                    showBackButton: true,
                                  ),
                                ),
                              );
                            },
                          )
                        else if (state.capabilities.canViewLiveGateFeed)
                          QuickActionItem(
                            icon: Icons.sensors_outlined,
                            label: 'Feed Gerbang',
                            accentColor: AppColors.accentSapphire,
                            style: QuickActionStyle.softTinted,
                            onTap: () {
                              state.setOpsMonitorSubTab(0);
                              Navigator.of(context).push(
                                SmoothPageRoute<void>(
                                  builder: (_) => OperationsMonitorScreen(
                                    state: state,
                                    showBackButton: true,
                                  ),
                                ),
                              );
                            },
                          ),
                        QuickActionItem(
                          icon: Icons.person_outline_rounded,
                          label: 'Profil Guru',
                          accentColor: AppColors.brandPrimary,
                          style: QuickActionStyle.cleanOutlined,
                          onTap:
                              onOpenProfile ?? () => state.setTeacherTabIndex(3),
                        ),
                        QuickActionItem(
                          icon: Icons.edit_note_rounded,
                          label: 'Edit Biodata',
                          accentColor: AppColors.brandAccentGoldText,
                          style: QuickActionStyle.softTinted,
                          onTap: () => Navigator.of(context).push(
                            SmoothPageRoute<void>(
                              builder: (_) => TeacherBiodataScreen(
                                state: state,
                                heroTag: 'teacher-home-avatar',
                              ),
                            ),
                          ),
                        ),
                        QuickActionItem(
                          icon: Icons.explore_outlined,
                          label: 'Kompas Kiblat',
                          accentColor: AppColors.brandEmerald,
                          style: QuickActionStyle.cleanOutlined,
                          onTap: () => Navigator.of(context).push(
                            SmoothPageRoute<void>(
                              builder: (_) => const QiblaCompassScreen(),
                            ),
                          ),
                        ),
                        QuickActionItem(
                          icon: Icons.mosque_outlined,
                          label: 'Waktu Azan',
                          accentColor: AppColors.brandAccentGoldText,
                          style: QuickActionStyle.cleanOutlined,
                          onTap: () => Navigator.of(context).push(
                            SmoothPageRoute<void>(
                              builder: (_) => const AdzanScheduleScreen(),
                            ),
                          ),
                        ),
                      ],
                    ).animateStaggered(1),
                  const SizedBox(height: AppSpacing.s12),
                  TeacherBannerCarousel(
                    state: state,
                    onOpenJournal: onOpenJournal,
                    onOpenProfile: onOpenProfile,
                  ).animateStaggered(2),
                  const SizedBox(height: AppSpacing.s20),
                  SectionHeader(
                    title: 'Jadwal Mengajar Anda',
                    actionLabel: 'Lihat Semua',
                    onActionTap: onOpenJournal,
                  ).animateStaggered(3),
                  const SizedBox(height: AppSpacing.s8),
                  if (schedules.isEmpty)
                    EmptyStateCard(
                      title: 'Belum Ada Jadwal Terdaftar',
                      description:
                          'Jadwal mengajar Anda belum ditemukan di SMK Pro. Ketuk muat ulang untuk menyinkronkan ulang.',
                      actionLabel: 'Muat Ulang',
                      onActionTap: state.loadTeacherSchedules,
                    )
                  else
                    for (var i = 0; i < schedules.take(4).length; i++) ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                        child: TactilePress(
                          onTap: () => Navigator.of(context).push(
                            SmoothPageRoute<void>(
                              builder: (_) => TeacherSubjectMeetingsScreen(
                                state: state,
                                schedule: schedules[i],
                              ),
                            ),
                          ),
                          borderRadius: AppSpacing.radiusCard,
                          child: GlassContainer(
                            padding: const EdgeInsets.all(AppSpacing.s16),
                            borderRadius: AppSpacing.radiusCard,
                            fillColor: isDark
                                ? AppColors.surfaceDark
                                : AppColors.surfaceCard,
                            child: Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? AppColors.surfaceElevatedDark
                                        : AppColors.brandSoft,
                                    borderRadius: BorderRadius.circular(
                                      AppSpacing.radiusButton,
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.menu_book_rounded,
                                    color: accentColor,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.s12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        schedules[i].subjectName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.title.copyWith(
                                          color: titleColor,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${schedules[i].className} • ${schedules[i].dayName} ${schedules[i].timeRange}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.caption.copyWith(
                                          color: subColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.s8),
                                StatusBadge(
                                  label:
                                      '${schedules[i].meetingsCount} Pertemuan',
                                  textColor: accentColor,
                                  backgroundColor: isDark
                                      ? AppColors.surfaceElevatedDark
                                      : AppColors.brandSoft,
                                  isMono: true,
                                ),
                              ],
                            ),
                          ),
                        ).animateStaggered(4 + i),
                      ),
                    ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TeacherStatTile extends StatelessWidget {
  const _TeacherStatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.isDark,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      padding: const EdgeInsets.all(AppSpacing.s16),
      borderRadius: AppSpacing.radiusCard,
      fillColor: isDark ? AppColors.surfaceDark : AppColors.surfaceCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: AppSpacing.s8),
          Text(
            value,
            style: AppTypography.h2.copyWith(
              fontSize: 16,
              color: isDark ? AppColors.textDarkPrimary : AppColors.neutral900,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color:
                  isDark ? AppColors.textDarkSecondary : AppColors.neutral500,
            ),
          ),
        ],
      ),
    );
  }
}
