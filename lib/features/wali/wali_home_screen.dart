import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/notification_stripe_card.dart';
import 'package:mobile_smk/core/widgets/stat_stripe_card.dart';
import 'package:mobile_smk/core/widgets/status_badge.dart';
import 'package:mobile_smk/core/widgets/stripe_card.dart';
import 'package:mobile_smk/features/wali/wali_attendance_screen.dart';
import 'package:mobile_smk/state/app_state.dart';

/// WL-HOME-01: Beranda Wali Murid (mengikuti komposisi referensi visual & design.md).
class WaliHomeScreen extends StatelessWidget {
  const WaliHomeScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final student = state.activeStudent;
    final latestNotifications = state.notifications.take(3).toList();

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // Header App Bar #044735 + Child Switcher Pill + Live Chat & Bell Badge
        Container(
          color: AppColors.brandPrimary,
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + AppSpacing.md,
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            bottom: AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => _showChildSwitcher(context),
                      borderRadius:
                          BorderRadius.circular(AppSpacing.radiusCard),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.brandPrimaryHover,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusCard),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.18),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Stack(
                              children: [
                                CircleAvatar(
                                  radius: 15,
                                  backgroundColor: AppColors.ctaPrimary,
                                  child: Text(
                                    student.name.substring(0, 1),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  right: 0,
                                  bottom: 0,
                                  child: Container(
                                    width: 9,
                                    height: 9,
                                    decoration: BoxDecoration(
                                      color: AppColors.onlineIndicator,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: AppColors.brandPrimaryHover,
                                        width: 1.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    student.switcherLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    'NISN ${student.nisn} • E-SMK AMT',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.mono.copyWith(
                                      color: AppColors.brandAccentLime,
                                      fontSize: 10.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: AppColors.brandAccentLime,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _HeaderIconButton(
                    icon: Icons.chat_bubble_outline_rounded,
                    badgeCount: state.unreadChatCount,
                    tooltip: 'Live Chat Guru & BK',
                    onTap: state.openLiveChatTab,
                  ),
                  const SizedBox(width: AppSpacing.xs + 2),
                  _HeaderIconButton(
                    icon: Icons.notifications_none_rounded,
                    badgeCount: state.unreadNotificationsCount,
                    tooltip: 'Kotak Masuk Notifikasi',
                    onTap: () {
                      state.setNotificationsSubTab(0);
                      state.setWaliTabIndex(2);
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              // Hero Card Kehadiran Hari Ini
              Container(
                padding: const EdgeInsets.all(AppSpacing.md + 2),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: StatusBadge(
                            label: student.todayStatus,
                            textColor: student.isPresentToday
                                ? AppColors.semanticPresentText
                                : AppColors.stripeAmber,
                            backgroundColor: student.isPresentToday
                                ? AppColors.semanticPresentBg
                                : AppColors.semanticLateBg,
                            icon: student.isPresentToday
                                ? Icons.check_circle_outline_rounded
                                : Icons.schedule_rounded,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          student.todayTimeWib,
                          style: AppTypography.mono.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.brandPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm + 2),
                    Text(
                      'Status Gerbang Hari Ini — ${student.gateName}',
                      style: AppTypography.title.copyWith(fontSize: 14.5),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Wali Kelas: ${student.homeroomTeacher} • BK: ${student.bkCounselor}',
                      style: AppTypography.caption,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () =>
                                showAjukanIzinSheet(context, state),
                            icon: const Icon(Icons.note_add_outlined, size: 16),
                            label: const Text('Ajukan Izin Online'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        OutlinedButton(
                          onPressed: () => state.setWaliTabIndex(1),
                          child: const Text('Log Tap'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Body Canvas #F8FAFC
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 4 Quick Action Buttons (sesuai pola Quick Access pada gambar referensi)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'AKSES CEPAT WALI MURID',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.sectionLabel,
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => state.setWaliTabIndex(3),
                    child: Text(
                      'Semua menu',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.ctaPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm + 2),
              Row(
                children: [
                  Expanded(
                    child: _QuickActionTile(
                      icon: Icons.assignment_turned_in_outlined,
                      label: 'Ajukan Izin',
                      accentColor: AppColors.stripeBlue,
                      onTap: () => showAjukanIzinSheet(context, state),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _QuickActionTile(
                      icon: Icons.calendar_today_outlined,
                      label: 'Jadwal KBM',
                      accentColor: AppColors.stripeEmerald,
                      onTap: () => state.setWaliTabIndex(3),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _QuickActionTile(
                      icon: Icons.school_outlined,
                      label: 'Lihat Nilai',
                      accentColor: AppColors.stripeAmber,
                      onTap: () => state.setWaliTabIndex(3),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _QuickActionTile(
                      icon: Icons.forum_outlined,
                      label: 'Live Chat',
                      accentColor: AppColors.brandPrimary,
                      badgeCount: state.unreadChatCount,
                      onTap: state.openLiveChatTab,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // Grid 2x2 StatCard dengan 3px left-stripe
              Text(
                'RINGKASAN KEHADIRAN & POIN',
                style: AppTypography.sectionLabel,
              ),
              const SizedBox(height: AppSpacing.sm + 2),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: AppSpacing.sm + 2,
                crossAxisSpacing: AppSpacing.sm + 2,
                childAspectRatio: 1.48,
                children: [
                  StatStripeCard(
                    label: 'Kehadiran',
                    value: student.attendancePercent,
                    subtitle: 'Semester Ganjil 2026',
                    stripeColor: AppColors.stripeEmerald,
                    icon: Icons.verified_user_outlined,
                    onTap: () => state.setWaliTabIndex(1),
                  ),
                  StatStripeCard(
                    label: 'Terlambat',
                    value: '${student.lateCount}x',
                    subtitle: 'Batas masuk 06:45 WIB',
                    stripeColor: AppColors.stripeAmber,
                    icon: Icons.access_time_rounded,
                    onTap: () => state.setWaliTabIndex(1),
                  ),
                  StatStripeCard(
                    label: 'Poin Prestasi',
                    value: '+${student.achievementPoints}',
                    subtitle: 'Keaktifan & Lomba',
                    stripeColor: AppColors.stripeBlue,
                    icon: Icons.emoji_events_outlined,
                    onTap: () => state.setWaliTabIndex(3),
                  ),
                  StatStripeCard(
                    label: 'Pelanggaran',
                    value: '${student.violationPoints}',
                    subtitle: student.violationPoints == 0
                        ? 'Catatan bersih'
                        : 'Pantauan Wali Kelas',
                    stripeColor: AppColors.stripeRose,
                    icon: Icons.gpp_maybe_outlined,
                    onTap: () => state.setWaliTabIndex(2),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // 3 Notifikasi Terbaru
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'NOTIFIKASI TERBARU',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.sectionLabel,
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {
                      state.setNotificationsSubTab(0);
                      state.setWaliTabIndex(2);
                    },
                    child: Text(
                      'Lihat semua',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.ctaPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm + 2),
              for (final item in latestNotifications) ...[
                NotificationStripeCard(
                  title: item.title,
                  body: item.body,
                  categoryLabel: item.categoryLabel,
                  timestampWib: item.timestampWib,
                  stripeColor: item.stripeColor,
                  icon: item.icon,
                  isUnread: item.isUnread,
                  onTap: () {
                    state.markNotificationRead(item.id);
                    state.setNotificationsSubTab(0);
                    state.setWaliTabIndex(2);
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
            ],
          ),
        ),
      ],
    );
  }

  void _showChildSwitcher(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusSheet),
        ),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Pilih Profil Anak (Multi-Unit SMK)', style: AppTypography.h2),
              const SizedBox(height: 4),
              Text(
                'Pantau kehadiran & nilai siswa Putra (PPLG) maupun Putri (TBS) dalam satu akun wali.',
                style: AppTypography.caption,
              ),
              const SizedBox(height: AppSpacing.md),
              for (var i = 0; i < state.students.length; i++) ...[
                StripeCard(
                  stripeColor: i == state.selectedStudentIndex
                      ? AppColors.ctaPrimary
                      : AppColors.borderSubtle,
                  onTap: () {
                    state.selectStudent(i);
                    Navigator.pop(ctx);
                  },
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: AppColors.brandPrimary,
                        child: Text(
                          state.students[i].name.substring(0, 1),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.students[i].switcherLabel,
                              style: AppTypography.title,
                            ),
                            Text(
                              'NISN ${state.students[i].nisn} • ${state.students[i].gateName}',
                              style: AppTypography.mono.copyWith(fontSize: 11.5),
                            ),
                          ],
                        ),
                      ),
                      if (i == state.selectedStudentIndex)
                        const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.ctaPrimary,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.badgeCount,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final int badgeCount;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.brandPrimaryHover,
            borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
            border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 20),
              if (badgeCount > 0)
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                    decoration: BoxDecoration(
                      color: AppColors.stripeRose,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '$badgeCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.accentColor,
    required this.onTap,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String label;
  final Color accentColor;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.1),
                    borderRadius:
                        BorderRadius.circular(AppSpacing.radiusButton),
                  ),
                  child: Icon(icon, size: 18, color: accentColor),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            if (badgeCount > 0)
              Positioned(
                top: 0,
                right: 4,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.stripeRose,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
