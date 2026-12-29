import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_decorations.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/core/widgets/state_views.dart';
import 'package:mobile_smk/features/wali/wali_biodata_screen.dart';
import 'package:mobile_smk/features/wali/widgets/home_banner_carousel.dart';
import 'package:mobile_smk/features/wali/widgets/home_header_card.dart';
import 'package:mobile_smk/features/wali/widgets/home_permission_sheet.dart';
import 'package:mobile_smk/features/wali/widgets/home_quick_actions.dart';
import 'package:mobile_smk/models/school_models.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Beranda Portal Wali Siswa Smart SMK:
/// 1) Header salam & status gerbang,
/// 2) Kartu Tanda Pelajar asli (klik langsung ke Detail & Edit Biodata),
/// 3) Akses Cepat multi-warna + Banner Carousel gambar asli,
/// 4) Jadwal Pelajaran Pekan Ini, Pembimbing Kelas, dan Agenda Sekolah.
class WaliHomeScreen extends StatelessWidget {
  const WaliHomeScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final student = state.activeStudent;
    final isInitialLoading = state.isLoading &&
        !state.isConnectedToBackend &&
        student.name == '-';
    final hasSyncError = state.lastSyncError != null &&
        !state.isConnectedToBackend &&
        student.name == '-';

    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final schedules = state.weeklySchedule.take(6).toList();
    final events = state.academicEvents.take(3).toList();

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
            periodLabel: '${student.semester} ${student.academicYear}',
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
                        const SizedBox(height: AppSpacing.s12),
                        HomeQuickActions(state: state).animateStaggered(1),
                        const SizedBox(height: AppSpacing.s12),
                        _TodayAttendanceStrip(
                          student: student,
                          isDark: isDark,
                          onTapHistory: () => state.setWaliTabIndex(1),
                          onTapPermission: () =>
                              showAjukanIzinSheet(context, state),
                        ).animateStaggered(2),
                        const SizedBox(height: AppSpacing.s12),
                        HomeBannerCarousel(state: state).animateStaggered(3),
                        const SizedBox(height: AppSpacing.s20),

                        // Bagian Bawah #1: Jadwal Pelajaran Pekan Ini
                        Row(
                          children: [
                            Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: AppColors.accentSapphire
                                    .withValues(alpha: isDark ? 0.24 : 0.12),
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusBadge + 2,
                                ),
                              ),
                              child: Icon(
                                Icons.menu_book_rounded,
                                color: isDark
                                    ? AppColors.brandAccentYellow
                                    : AppColors.accentSapphire,
                                size: 15,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.s8),
                            Expanded(
                              child: Text(
                                'Jadwal Pelajaran Pekan Ini',
                                style: TextStyle(
                                  color: titleColor,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () => state.openAcademicSubTab(1),
                              child: const Text('Lihat Semua'),
                            ),
                          ],
                        ).animateStaggered(3),
                        const SizedBox(height: AppSpacing.s8),
                        if (schedules.isEmpty)
                          const EmptyStateCard(
                            title: 'Belum Ada Jadwal Aktif',
                            description:
                                'Slot mata pelajaran rombel Anda akan muncul otomatis setelah sinkronisasi jadwal.',
                          ).animateStaggered(4)
                        else
                          SizedBox(
                            height: 128,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              physics: const BouncingScrollPhysics(),
                              itemCount: schedules.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: AppSpacing.s12),
                              itemBuilder: (context, index) => _ScheduleHighlightCard(
                                item: schedules[index],
                                index: index,
                                isDark: isDark,
                                onTap: () => state.openAcademicSubTab(1),
                              ),
                            ),
                          ).animateStaggered(4),
                        const SizedBox(height: AppSpacing.s20),

                        // Bagian Bawah Baru #2: Pembimbing & Info Kelas (2-Kolom Bento)
                        Row(
                          children: [
                            Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: AppColors.brandEmerald
                                    .withValues(alpha: isDark ? 0.24 : 0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.supervisor_account_rounded,
                                color: isDark
                                    ? AppColors.brandAccentYellow
                                    : AppColors.brandEmerald,
                                size: 15,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.s8),
                            Expanded(
                              child: Text(
                                'Pembimbing & Info Kelas',
                                style: TextStyle(
                                  color: titleColor,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ).animateStaggered(5),
                        const SizedBox(height: AppSpacing.s12),
                        Row(
                          children: [
                            Expanded(
                              child: _MentorBentoTile(
                                title: 'Wali Kelas',
                                personName: student.homeroomTeacher,
                                subtitle: student.rombel,
                                icon: Icons.co_present_outlined,
                                accentColor: AppColors.brandPrimary,
                                isDark: isDark,
                                onTap: () => state.openAcademicSubTab(0),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.s12),
                            Expanded(
                              child: _MentorBentoTile(
                                title: 'Konselor BK',
                                personName: student.bkCounselor,
                                subtitle: 'Bimbingan Siswa',
                                icon: Icons.volunteer_activism_outlined,
                                accentColor: AppColors.accentSapphire,
                                isDark: isDark,
                                onTap: () => state.openAmtAgent(subTab: 1),
                              ),
                            ),
                          ],
                        ).animateStaggered(6),

                        // Bagian Bawah #3: Agenda Sekolah Terdekat
                        if (events.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.s20),
                          Row(
                            children: [
                              Container(
                                width: 26,
                                height: 26,
                                decoration: BoxDecoration(
                                  color: AppColors.brandAccentYellowDeep
                                      .withValues(alpha: isDark ? 0.24 : 0.12),
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusBadge + 2,
                                  ),
                                ),
                                child: Icon(
                                  Icons.event_available_rounded,
                                  color: isDark
                                      ? AppColors.brandAccentYellow
                                      : AppColors.brandAccentGoldText,
                                  size: 15,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s8),
                              Expanded(
                                child: Text(
                                  'Agenda Sekolah Terdekat',
                                  style: TextStyle(
                                    color: titleColor,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () => state.openAcademicSubTab(2),
                                child: const Text('Kalender'),
                              ),
                            ],
                          ).animateStaggered(7),
                          const SizedBox(height: AppSpacing.s8),
                          for (var i = 0; i < events.length; i++) ...[
                            _AgendaEventStrip(
                              event: events[i],
                              isDark: isDark,
                              onTap: () => state.openAcademicSubTab(2),
                            ).animateStaggered(8 + i),
                            if (i < events.length - 1)
                              const SizedBox(height: AppSpacing.s8),
                          ],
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

class _TodayAttendanceStrip extends StatelessWidget {
  const _TodayAttendanceStrip({
    required this.student,
    required this.isDark,
    required this.onTapHistory,
    required this.onTapPermission,
  });

  final StudentProfile student;
  final bool isDark;
  final VoidCallback onTapHistory;
  final VoidCallback onTapPermission;

  @override
  Widget build(BuildContext context) {
    final present = student.isPresentToday;
    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;
    final tone = present ? AppColors.success : AppColors.warning;
    final toneBg = present ? AppColors.successBg : AppColors.warningBg;

    return TactilePress(
      onTap: present ? onTapHistory : onTapPermission,
      borderRadius: AppSpacing.radiusCard,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: present
            ? AppDecorations.cleanCard(isDark: isDark)
            : AppDecorations.softTintedCard(accent: tone, isDark: isDark),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: isDark ? tone.withValues(alpha: 0.22) : toneBg,
                borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
              ),
              child: Icon(
                present
                    ? Icons.verified_user_outlined
                    : Icons.schedule_outlined,
                size: 19,
                color: isDark ? AppColors.brandAccentYellow : tone,
              ),
            ),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kehadiran Hari Ini • ${student.todayStatus}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.title.copyWith(
                      fontSize: 13.5,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    present
                        ? 'Tercatat ${student.todayTimeWib} • ${student.gateName}'
                        : '${student.todayTimeWib} • Ketuk untuk ajukan izin bila berhalangan',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(
                      color: subColor,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            Text(
              present ? 'Riwayat' : 'Izin',
              style: AppTypography.label.copyWith(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.brandAccentYellow : tone,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScheduleHighlightCard extends StatelessWidget {
  const _ScheduleHighlightCard({
    required this.item,
    required this.index,
    required this.isDark,
    required this.onTap,
  });

  final LessonScheduleItem item;
  final int index;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const accent = AppColors.accentSapphire;
    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;

    return TactilePress(
      onTap: onTap,
      borderRadius: AppSpacing.radiusCard,
      child: Container(
        width: 220,
        padding: const EdgeInsets.all(14),
        decoration: AppDecorations.cleanCard(isDark: isDark),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: isDark ? 0.24 : 0.10),
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusBadge,
                      ),
                    ),
                    child: Text(
                      '${item.day} • ${item.jpSlot}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isDark ? AppColors.brandAccentYellow : accent,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  item.subjectCode,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: subColor,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            Text(
              item.subject,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: titleColor,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                height: 1.2,
              ),
            ),
            Row(
              children: [
                Icon(Icons.schedule_rounded, size: 13, color: subColor),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    '${item.timeRange} • ${item.room}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: subColor,
                      fontSize: 11,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MentorBentoTile extends StatelessWidget {
  const _MentorBentoTile({
    required this.title,
    required this.personName,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.isDark,
    required this.onTap,
  });

  final String title;
  final String personName;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;

    return TactilePress(
      onTap: onTap,
      borderRadius: AppSpacing.radiusCard,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: AppDecorations.cleanCard(isDark: isDark),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: isDark ? 0.22 : 0.10),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
                  ),
                  child: Icon(
                    icon,
                    size: 17,
                    color:
                        isDark ? AppColors.brandAccentYellow : accentColor,
                  ),
                ),
                const SizedBox(width: AppSpacing.s8),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: subColor,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s12),
            Text(
              personName.trim().isEmpty ? '-' : personName,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: titleColor,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: subColor,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AgendaEventStrip extends StatelessWidget {
  const _AgendaEventStrip({
    required this.event,
    required this.isDark,
    required this.onTap,
  });

  final AcademicCalendarEvent event;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;
    final accent = switch (event.category.toLowerCase()) {
      'libur' => AppColors.danger,
      'ujian' => AppColors.brandAccentGoldText,
      'pkl' => AppColors.accentSapphire,
      _ => AppColors.brandPrimary,
    };

    return TactilePress(
      onTap: onTap,
      borderRadius: AppSpacing.radiusCard,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: AppDecorations.cleanCard(isDark: isDark),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: isDark ? 0.22 : 0.10),
                borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
              ),
              child: Icon(
                Icons.calendar_today_rounded,
                size: 18,
                color: isDark ? AppColors.brandAccentYellow : accent,
              ),
            ),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: titleColor,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${event.dateRange} • ${event.location}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: subColor,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: isDark ? 0.22 : 0.10),
                borderRadius: BorderRadius.circular(AppSpacing.radiusBadge),
              ),
              child: Text(
                event.category,
                style: TextStyle(
                  color: isDark ? AppColors.brandAccentYellow : accent,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
