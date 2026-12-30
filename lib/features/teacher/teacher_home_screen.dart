import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_decorations.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/colorful_quick_actions_card.dart';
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
import 'package:mobile_smk/features/wali/widgets/home_header_card.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Beranda Portal Guru Smart SMK terhubung langsung ke backend smk-pro.
class TeacherHomeScreen extends StatelessWidget {
  const TeacherHomeScreen({
    super.key,
    required this.state,
    this.onOpenJournal,
    this.onOpenAttendance,
    this.onOpenProfile,
  });

  final AppState state;
  final VoidCallback? onOpenJournal;
  final VoidCallback? onOpenAttendance;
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
    final hasError =
        state.teacherSchedulesError != null &&
        schedules.isEmpty &&
        teacher.name == '-';
    final isPresentToday =
        teacher.todayTimeWib.trim().isNotEmpty &&
        teacher.todayTimeWib != '--:--:-- WIB' &&
        !teacher.todayStatus.toLowerCase().contains('belum');

    final titleColor = isDark
        ? AppColors.textDarkPrimary
        : AppColors.neutral900;
    final subColor = isDark
        ? AppColors.textDarkSecondary
        : AppColors.neutral500;
    final accentColor = isDark
        ? AppColors.brandAccentYellow
        : AppColors.brandPrimary;

    void openTeacherBiodata() {
      Navigator.of(context).push(
        SmoothPageRoute<void>(
          builder: (_) => TeacherBiodataScreen(
            state: state,
            heroTag: 'teacher-home-avatar',
          ),
        ),
      );
    }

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
          PortalHomeHeaderSection(
            fullName: teacher.name,
            subtitle: '${teacher.roleTitle} • ${teacher.unit}',
            roleBadges: state.capabilities.roleBadges,
            onTapSignOut: state.signOut,
            primaryActionLabel: 'Isi Jurnal',
            primaryActionIcon: Icons.fact_check_outlined,
            onTapPrimaryAction:
                onOpenJournal ?? () => state.setTeacherTabIndex(1),
            secondaryActionLabel: onOpenAttendance != null
                ? 'Tap Saya'
                : 'Rekap Label',
            secondaryActionIcon: onOpenAttendance != null
                ? Icons.fingerprint_rounded
                : Icons.label_important_outlined,
            onTapSecondaryAction:
                onOpenAttendance ??
                () => Navigator.of(context).push(
                  SmoothPageRoute<void>(
                    builder: (_) => TeacherLabelRecapScreen(state: state),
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
                      color: isDark
                          ? AppColors.canvasDark
                          : AppColors.canvasMobile,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(AppSpacing.radiusHeaderBottom),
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
                      else if (hasError)
                        ErrorStateCard(
                          message: state.teacherSchedulesError!,
                          onRetry: state.loadTeacherSchedules,
                        )
                      else ...[
                        SmkPersonnelIdCard(
                          heroTag: 'teacher-home-avatar',
                          cardTitle: 'KARTU TANDA PENDIDIK',
                          institutionName: "SMK Al-Mujtama'",
                          institutionSubtitle: teacher.unit,
                          unitBadge: teacher.unit,
                          fullName: teacher.name,
                          photoUrl: teacher.photoUrl,
                          watermarkIcon: Icons.co_present_outlined,
                          fields: [
                            (label: 'NIP / NIY', value: teacher.nip),
                            (label: 'Jabatan', value: teacher.roleTitle),
                            (label: 'Mapel', value: teacher.mainSubject),
                            (label: 'Status', value: teacher.employmentStatus),
                          ],
                          rfidUid: teacher.rfidUid,
                          footerRight:
                              '${state.academicYearLabel} • Sem. ${state.semesterLabel}',
                          onTap: openTeacherBiodata,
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
                                  onOpenJournal ??
                                  () => state.setTeacherTabIndex(1),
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
                                    (state.schoolSummary?.pendingPermits ?? 0) >
                                        0
                                    ? '${state.schoolSummary!.pendingPermits}'
                                    : null,
                                badgeColor: AppColors.accentTerracotta,
                                onTap: () {
                                  state.setOpsMonitorSubTab(
                                    state.capabilities.canViewLiveGateFeed
                                        ? 1
                                        : 0,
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
                                  onOpenProfile ??
                                  () => state.setTeacherTabIndex(3),
                            ),
                            QuickActionItem(
                              icon: Icons.edit_note_rounded,
                              label: 'Edit Biodata',
                              accentColor: AppColors.brandAccentGoldText,
                              style: QuickActionStyle.softTinted,
                              onTap: openTeacherBiodata,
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
                        TodayGateStatusStrip(
                          isPositive: isPresentToday,
                          title: 'Kehadiran Hari Ini • ${teacher.todayStatus}',
                          subtitle: isPresentToday
                              ? 'Tercatat ${teacher.todayTimeWib} • ${teacher.unit}'
                              : '${teacher.todayTimeWib} • Ketuk untuk lihat riwayat tap gerbang',
                          actionLabel: 'Riwayat',
                          isDark: isDark,
                          onTap:
                              onOpenAttendance ??
                              onOpenProfile ??
                              () => state.setTeacherTabIndex(2),
                        ).animateStaggered(2),
                        const SizedBox(height: AppSpacing.s12),
                        TeacherBannerCarousel(
                          state: state,
                          onOpenJournal: onOpenJournal,
                          onOpenProfile: onOpenProfile,
                        ).animateStaggered(3),
                        const SizedBox(height: AppSpacing.s16),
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
                        ).animateStaggered(4),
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
                        ).animateStaggered(4),
                        const SizedBox(height: AppSpacing.s20),
                        SectionHeader(
                          title: 'Jadwal Mengajar Anda',
                          actionLabel: 'Lihat Semua',
                          onActionTap: onOpenJournal,
                          leadingIcon: Icons.menu_book_rounded,
                          iconAccent: AppColors.accentSapphire,
                        ).animateStaggered(5),
                        const SizedBox(height: AppSpacing.s8),
                        if (schedules.isEmpty &&
                            state.teacherSchedulesError != null)
                          ErrorStateCard(
                            message: state.teacherSchedulesError!,
                            onRetry: state.loadTeacherSchedules,
                          )
                        else if (schedules.isEmpty)
                          EmptyStateCard(
                            title: 'Belum Ada Jadwal Terdaftar',
                            description: 'Jadwal mengajar Anda belum ditemukan di SMK Pro. Ketuk muat ulang untuk menyinkronkan ulang.',
                            actionLabel: 'Muat Ulang',
                            onActionTap: state.loadTeacherSchedules,
                          )
                        else
                          for (
                            var i = 0;
                            i < schedules.take(4).length;
                            i++
                          ) ...[
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.s12,
                              ),
                              child: TactilePress(
                                onTap: () => Navigator.of(context).push(
                                  SmoothPageRoute<void>(
                                    builder: (_) =>
                                        TeacherSubjectMeetingsScreen(
                                          state: state,
                                          schedule: schedules[i],
                                        ),
                                  ),
                                ),
                                borderRadius: AppSpacing.radiusCard,
                                child: Container(
                                  padding: const EdgeInsets.all(AppSpacing.s16),
                                  decoration: AppDecorations.cleanCard(
                                    isDark: isDark,
                                    radius: AppSpacing.radiusCard,
                                  ),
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
                                              style: AppTypography.title
                                                  .copyWith(
                                                    color: titleColor,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '${schedules[i].className} • ${schedules[i].dayName} ${schedules[i].timeRange}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTypography.caption
                                                  .copyWith(color: subColor),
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
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: AppDecorations.cleanCard(
        isDark: isDark,
        radius: AppSpacing.radiusCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: AppSpacing.s8),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.h2.copyWith(
              fontSize: 16,
              color: isDark ? AppColors.textDarkPrimary : AppColors.neutral900,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption.copyWith(
              color: isDark
                  ? AppColors.textDarkSecondary
                  : AppColors.neutral500,
            ),
          ),
        ],
      ),
    );
  }
}
