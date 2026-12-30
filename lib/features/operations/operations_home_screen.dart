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
import 'package:mobile_smk/features/teacher/teacher_biodata_screen.dart';
import 'package:mobile_smk/features/teacher/teacher_meeting_detail_screen.dart';
import 'package:mobile_smk/features/wali/adzan_schedule_screen.dart';
import 'package:mobile_smk/features/wali/qibla_compass_screen.dart';
import 'package:mobile_smk/features/wali/widgets/home_banner_carousel.dart';
import 'package:mobile_smk/features/wali/widgets/home_header_card.dart';
import 'package:mobile_smk/models/school_models.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Beranda Dinamis untuk Peran Staf / Tendik, Operator, Pimpinan, dan Administrator Pusat.
/// Seluruh statistik KPI, menu Akses Cepat, dan pratinjau aktivitas beradaptasi otomatis dari `capabilities`.
class OperationsHomeScreen extends StatelessWidget {
  const OperationsHomeScreen({
    super.key,
    required this.state,
    this.onOpenJournals,
    this.onOpenMonitor,
    this.onOpenPersonalAttendance,
    this.onOpenProfile,
  });

  final AppState state;
  final VoidCallback? onOpenJournals;
  final void Function(int subTab)? onOpenMonitor;
  final VoidCallback? onOpenPersonalAttendance;
  final VoidCallback? onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final profile = state.activeOperationsProfile;
    final caps = state.capabilities;
    final summary = state.schoolSummary;
    final feed = state.liveGateFeed.take(4).toList();
    final permits = state.staffPermitQueue
        .where((e) => e.status == 'SUBMITTED')
        .take(3)
        .toList();

    final isInitialLoading = state.isLoading &&
        !state.isConnectedToBackend &&
        profile.name == '-';
    final hasError = state.lastSyncError != null &&
        !state.isConnectedToBackend &&
        profile.name == '-';

    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;
    final isAdmin = caps.role == 'admin';
    final isPresentToday = profile.hasPersonRecord &&
        profile.todayTimeWib.trim().isNotEmpty &&
        profile.todayTimeWib != '--:--:-- WIB' &&
        !profile.todayStatus.toLowerCase().contains('belum');

    void openOpsBiodata() {
      Navigator.of(context).push(
        SmoothPageRoute<void>(
          builder: (_) => TeacherBiodataScreen(
            state: state,
            heroTag: 'ops-home-avatar',
          ),
        ),
      );
    }

    final primaryAction = caps.canManagePermits
        ? (
            label: 'Setujui Izin',
            icon: Icons.assignment_turned_in_rounded,
            onTap: () => onOpenMonitor?.call(1),
          )
        : caps.canViewLiveGateFeed
            ? (
                label: 'Feed Gerbang',
                icon: Icons.sensors_rounded,
                onTap: () => onOpenMonitor?.call(0),
              )
            : caps.canViewTeachingJournals
                ? (
                    label: 'Jurnal KBM',
                    icon: Icons.fact_check_outlined,
                    onTap: () => onOpenJournals?.call(),
                  )
                : (
                    label: 'Edit Biodata',
                    icon: Icons.edit_note_rounded,
                    onTap: openOpsBiodata,
                  );

    final secondaryAction = caps.canManagePermits && caps.canViewLiveGateFeed
        ? (
            label: 'Feed Gerbang',
            icon: Icons.sensors_rounded,
            onTap: () => onOpenMonitor?.call(0),
          )
        : (caps.canViewGateAttendance && onOpenPersonalAttendance != null)
            ? (
                label: 'Presensi Saya',
                icon: Icons.fingerprint_rounded,
                onTap: onOpenPersonalAttendance!,
              )
            : caps.canViewTeachingJournals
                ? (
                    label: 'Jurnal KBM',
                    icon: Icons.fact_check_outlined,
                    onTap: () => onOpenJournals?.call(),
                  )
                : (
                    label: 'Profil Akun',
                    icon: Icons.person_outline_rounded,
                    onTap: () => onOpenProfile?.call(),
                  );

    final idFieldValue =
        profile.nip.trim().isNotEmpty && profile.nip != '-'
            ? profile.nip
            : profile.username;

    return RefreshIndicator(
      color: AppColors.brandPrimary,
      onRefresh: () async {
        await state.syncFromServer();
        await state.refreshOperationsOverview();
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        children: [
          PortalHomeHeaderSection(
            fullName: profile.name,
            subtitle: '${caps.roleLabel} • ${profile.unit}',
            roleBadges: caps.roleBadges,
            onTapSignOut: state.signOut,
            primaryActionLabel: primaryAction.label,
            primaryActionIcon: primaryAction.icon,
            onTapPrimaryAction: primaryAction.onTap,
            secondaryActionLabel: secondaryAction.label,
            secondaryActionIcon: secondaryAction.icon,
            onTapSecondaryAction: secondaryAction.onTap,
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
                          message: state.lastSyncError!,
                          onRetry: state.syncFromServer,
                        )
                      else ...[
                        SmkPersonnelIdCard(
                          heroTag: 'ops-home-avatar',
                          cardTitle: isAdmin
                              ? 'KARTU IDENTITAS ADMIN'
                              : 'KARTU IDENTITAS PEGAWAI',
                          institutionName:
                              summary?.institutionName ?? "SMK Al-Mujtama'",
                          institutionSubtitle: profile.campusLocation,
                          unitBadge: profile.unit,
                          fullName: profile.name,
                          photoUrl: profile.photoUrl,
                          watermarkIcon: profile.hasPersonRecord
                              ? Icons.badge_outlined
                              : Icons.admin_panel_settings_outlined,
                          fields: [
                            (
                              label: idFieldValue == profile.username
                                  ? 'Akun'
                                  : 'NIP / ID',
                              value: idFieldValue,
                            ),
                            (label: 'Peran', value: caps.roleLabel),
                            (label: 'Jabatan', value: profile.positionTitle),
                            (label: 'Unit', value: profile.workUnit),
                          ],
                          rfidUid: profile.rfidUid,
                          footerRight:
                              '${state.academicYearLabel} • Sem. ${state.semesterLabel}',
                          onTap: openOpsBiodata,
                        ).animateStaggered(0),
                        const SizedBox(height: AppSpacing.s12),
                        ColorfulQuickActionsCard(
                          items: _buildDynamicQuickActions(
                            context,
                            caps,
                            summary,
                          ),
                        ).animateStaggered(1),
                        if (profile.hasPersonRecord &&
                            onOpenPersonalAttendance != null) ...[
                          const SizedBox(height: AppSpacing.s12),
                          TodayGateStatusStrip(
                            isPositive: isPresentToday,
                            title:
                                'Kehadiran Hari Ini • ${profile.todayStatus}',
                            subtitle: isPresentToday
                                ? 'Tercatat ${profile.todayTimeWib} • ${profile.campusLocation}'
                                : '${profile.todayTimeWib} • Ketuk untuk lihat riwayat tap gerbang',
                            actionLabel: 'Riwayat',
                            isDark: isDark,
                            onTap: onOpenPersonalAttendance!,
                          ).animateStaggered(2),
                        ] else if (caps.canViewSchoolAnalytics &&
                            summary != null) ...[
                          const SizedBox(height: AppSpacing.s12),
                          TodayGateStatusStrip(
                            isPositive: true,
                            positiveIcon: Icons.sensors_rounded,
                            positiveColor: AppColors.accentSapphire,
                            title:
                                'Operasional Kampus • ${summary.totalTapsToday} Tap',
                            subtitle:
                                '${summary.activeGates} terminal aktif • Jendela masuk ${summary.checkInWindow}',
                            actionLabel: 'Pantau',
                            isDark: isDark,
                            onTap: () => onOpenMonitor?.call(0),
                          ).animateStaggered(2),
                        ],
                        const SizedBox(height: AppSpacing.s12),
                        OperationsBannerCarousel(
                          state: state,
                          onOpenMonitor: onOpenMonitor,
                          onOpenJournals: onOpenJournals,
                        ).animateStaggered(3),
                        const SizedBox(height: AppSpacing.s16),
                        if (caps.canViewSchoolAnalytics && summary != null) ...[
                          Row(
                            children: [
                              Expanded(
                                child: _OpsKpiCard(
                                  label: 'Siswa Hadir',
                                  value:
                                      '${summary.presentStudentsToday}/${summary.totalStudents}',
                                  subLabel:
                                      '${summary.lateStudentsToday} terlambat • ${summary.activeClasses} rombel',
                                  icon: Icons.groups_rounded,
                                  accent: AppColors.brandPrimary,
                                  isDark: isDark,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s12),
                              Expanded(
                                child: _OpsKpiCard(
                                  label: 'Tap Gerbang',
                                  value: '${summary.totalTapsToday} Tap',
                                  subLabel:
                                      '${summary.activeGates} terminal • ${summary.checkInWindow}',
                                  icon: Icons.sensors_rounded,
                                  accent: AppColors.info,
                                  isDark: isDark,
                                ),
                              ),
                            ],
                          ).animateStaggered(4),
                          const SizedBox(height: AppSpacing.s12),
                          Row(
                            children: [
                              Expanded(
                                child: _OpsKpiCard(
                                  label: 'Kehadiran GTK',
                                  value:
                                      '${summary.presentTeachersToday}/${summary.totalTeachers}',
                                  subLabel:
                                      '${summary.totalStaff} staf kependidikan aktif',
                                  icon: Icons.co_present_outlined,
                                  accent: AppColors.brandEmerald,
                                  isDark: isDark,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s12),
                              Expanded(
                                child: _OpsKpiCard(
                                  label: 'Antrean Izin',
                                  value: '${summary.pendingPermits} Baru',
                                  subLabel:
                                      '${summary.approvedPermits} izin sudah disetujui',
                                  icon: Icons.assignment_turned_in_outlined,
                                  accent: summary.pendingPermits > 0
                                      ? AppColors.warning
                                      : AppColors.success,
                                  emphasizeNotice: summary.pendingPermits > 0,
                                  isDark: isDark,
                                ),
                              ),
                            ],
                          ).animateStaggered(4),
                          const SizedBox(height: AppSpacing.s20),
                        ],

                  if (caps.canManagePermits) ...[
                    SectionHeader(
                      title: 'Pengajuan Izin Menunggu Persetujuan',
                      actionLabel: 'Kelola',
                      onActionTap: () => onOpenMonitor?.call(1),
                      leadingIcon: Icons.assignment_turned_in_outlined,
                      iconAccent: AppColors.warning,
                    ).animateStaggered(5),
                    const SizedBox(height: AppSpacing.s8),
                    if (permits.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpacing.s16),
                        decoration: AppDecorations.softTintedCard(
                          accent: AppColors.success,
                          isDark: isDark,
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.verified_rounded,
                              color: AppColors.success,
                              size: 22,
                            ),
                            const SizedBox(width: AppSpacing.s12),
                            Expanded(
                              child: Text(
                                'Semua pengajuan izin siswa sudah diproses.',
                                style: AppTypography.body.copyWith(
                                  color: titleColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ).animateStaggered(4)
                    else
                      for (var i = 0; i < permits.length; i++) ...[
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.s8),
                          child: TactilePress(
                            onTap: () => onOpenMonitor?.call(1),
                            borderRadius: AppSpacing.radiusCard,
                            child: Container(
                              padding: const EdgeInsets.all(AppSpacing.s16),
                              decoration: AppDecorations.softTintedCard(
                                accent: AppColors.warning,
                                isDark: isDark,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${permits[i].studentName} • ${permits[i].className}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTypography.title.copyWith(
                                            color: titleColor,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${permits[i].typeName} (${permits[i].dateRange})',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTypography.caption.copyWith(
                                            color: subColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const StatusBadge(
                                    label: 'Tinjau',
                                    textColor: AppColors.warning,
                                    backgroundColor: AppColors.warningBg,
                                  ),
                                ],
                              ),
                            ),
                          ).animateStaggered(4 + i),
                        ),
                      ],
                    const SizedBox(height: AppSpacing.s16),
                  ],

                  if (caps.canViewLiveGateFeed) ...[
                    SectionHeader(
                      title: 'Tap Gerbang Terbaru',
                      actionLabel: 'Lihat Semua',
                      onActionTap: () => onOpenMonitor?.call(0),
                      leadingIcon: Icons.sensors_rounded,
                      iconAccent: AppColors.accentSapphire,
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    if (feed.isEmpty)
                      EmptyStateCard(
                        title: 'Belum Ada Tap Gerbang Hari Ini',
                        description:
                            'Aktivitas kartu RFID siswa, guru, dan staf di gerbang akan muncul di sini.',
                        actionLabel: 'Segarkan',
                        onActionTap: state.refreshOperationsOverview,
                      )
                    else
                      for (var i = 0; i < feed.length; i++) ...[
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.s8),
                          child: Container(
                            padding: const EdgeInsets.all(AppSpacing.s12),
                            decoration: AppDecorations.cleanCard(
                              isDark: isDark,
                              radius: AppSpacing.radiusCard,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  feed[i].eventType == 'Masuk'
                                      ? Icons.login_rounded
                                      : Icons.logout_rounded,
                                  color: AppColors.info,
                                  size: 20,
                                ),
                                const SizedBox(width: AppSpacing.s12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        feed[i].personName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.title.copyWith(
                                          color: titleColor,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        '${feed[i].personTypeLabel} • ${feed[i].unitOrClass} • ${feed[i].deviceName}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.caption.copyWith(
                                          color: subColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                StatusBadge(
                                  label: feed[i].timeWib,
                                  textColor: AppColors.success,
                                  backgroundColor: AppColors.successBg,
                                  isMono: true,
                                ),
                              ],
                            ),
                          ).animateStaggered(5 + i),
                        ),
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

  List<QuickActionItem> _buildDynamicQuickActions(
    BuildContext context,
    PortalCapabilities caps,
    SchoolOperationsSummary? summary,
  ) {
    final actions = <QuickActionItem>[];

    if (caps.canManagePermits) {
      final pending = summary?.pendingPermits ?? 0;
      actions.add(
        QuickActionItem(
          icon: Icons.assignment_turned_in_rounded,
          label: 'Setujui Izin',
          accentColor: AppColors.brandPrimary,
          style: QuickActionStyle.solidGradient,
          badgeText: pending > 0 ? '$pending' : null,
          badgeColor: AppColors.accentTerracotta,
          onTap: () => onOpenMonitor?.call(1),
        ),
      );
    }

    if (caps.canViewLiveGateFeed) {
      actions.add(
        QuickActionItem(
          icon: Icons.sensors_outlined,
          label: 'Feed Gerbang',
          accentColor: AppColors.brandEmerald,
          style: QuickActionStyle.softTinted,
          onTap: () => onOpenMonitor?.call(0),
        ),
      );
    }

    if (caps.canViewTeachingJournals) {
      actions.add(
        QuickActionItem(
          icon: Icons.fact_check_outlined,
          label: 'Jurnal KBM',
          accentColor: AppColors.accentSapphire,
          style: QuickActionStyle.softTinted,
          onTap: () => onOpenJournals?.call(),
        ),
      );
    }

    if (caps.canViewLabelRecap) {
      actions.add(
        QuickActionItem(
          icon: Icons.label_important_outlined,
          label: 'Rekap Label',
          accentColor: AppColors.accentSapphire,
          style: QuickActionStyle.cleanOutlined,
          onTap: () => Navigator.of(context).push(
            SmoothPageRoute<void>(
              builder: (_) => TeacherLabelRecapScreen(state: state),
            ),
          ),
        ),
      );
    }

    if (caps.canViewGateAttendance && onOpenPersonalAttendance != null) {
      actions.add(
        QuickActionItem(
          icon: Icons.fingerprint_rounded,
          label: 'Tap Saya',
          accentColor: AppColors.brandPrimary,
          style: QuickActionStyle.cleanOutlined,
          onTap: onOpenPersonalAttendance!,
        ),
      );
    }

    actions.addAll([
      QuickActionItem(
        icon: Icons.edit_note_rounded,
        label: 'Edit Biodata',
        accentColor: AppColors.brandAccentGoldText,
        style: QuickActionStyle.softTinted,
        onTap: () => Navigator.of(context).push(
          SmoothPageRoute<void>(
            builder: (_) => TeacherBiodataScreen(
              state: state,
              heroTag: 'ops-home-avatar',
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
    ]);

    return actions;
  }
}

class _OpsKpiCard extends StatelessWidget {
  const _OpsKpiCard({
    required this.label,
    required this.value,
    required this.subLabel,
    required this.icon,
    required this.accent,
    required this.isDark,
    this.emphasizeNotice = false,
  });

  final String label;
  final String value;
  final String subLabel;
  final IconData icon;
  final Color accent;
  final bool isDark;
  final bool emphasizeNotice;

  @override
  Widget build(BuildContext context) {
    final resolvedAccent = isDark ? AppColors.brandAccentYellow : accent;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: emphasizeNotice
          ? AppDecorations.softTintedCard(
              accent: accent,
              isDark: isDark,
            )
          : AppDecorations.cleanCard(isDark: isDark),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: resolvedAccent, size: 20),
          const SizedBox(height: AppSpacing.s8),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.metricValue.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color:
                  isDark ? AppColors.textDarkPrimary : AppColors.neutral900,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.label.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: isDark
                  ? AppColors.textDarkPrimary
                  : AppColors.neutral700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.minLabel.copyWith(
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
