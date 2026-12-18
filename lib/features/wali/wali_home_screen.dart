import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/glass_surface.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/core/widgets/notification_card.dart';
import 'package:mobile_smk/core/widgets/status_badge.dart';
import 'package:mobile_smk/features/wali/adzan_schedule_screen.dart';
import 'package:mobile_smk/features/wali/qibla_compass_screen.dart';
import 'package:mobile_smk/features/wali/wali_attendance_screen.dart';
import 'package:mobile_smk/models/school_models.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Beranda Portal Wali Siswa SMK Al-Mujtama':
/// header gradasi Hijau Zamrud & Kuning AMT, Kartu Pelajar Digital informatif,
/// akses cepat sejajar, ringkasan kehadiran bulanan, dan pesan sistem sekolah.
class WaliHomeScreen extends StatefulWidget {
  const WaliHomeScreen({super.key, required this.state});

  final AppState state;

  @override
  State<WaliHomeScreen> createState() => _WaliHomeScreenState();
}

class _WaliHomeScreenState extends State<WaliHomeScreen> {
  int _monthIndex = 1; // 1: Des 2026

  static const List<({String month, String fullMonth})> _months = [
    (month: 'Nov 2026', fullMonth: 'November 2026'),
    (month: 'Des 2026', fullMonth: 'Desember 2026'),
    (month: 'Jan 2027', fullMonth: 'Januari 2027'),
  ];

  static const List<({String label, double ratio, bool isCurrent})>
      _sixMonthTrend = [
    (label: 'Jul', ratio: 0.90, isCurrent: false),
    (label: 'Agt', ratio: 0.92, isCurrent: false),
    (label: 'Sep', ratio: 0.88, isCurrent: false),
    (label: 'Okt', ratio: 0.94, isCurrent: false),
    (label: 'Nov', ratio: 0.95, isCurrent: false),
    (label: 'Des', ratio: 0.968, isCurrent: true),
  ];

  @override
  Widget build(BuildContext context) {
    final student = widget.state.activeStudent;
    final activeMonth = _months[_monthIndex];
    final topPad = MediaQuery.of(context).padding.top;
    final latestMessages = widget.state.notifications.take(2).toList();

    return RefreshIndicator(
      color: AppColors.brandPrimary,
      onRefresh: widget.state.syncFromServer,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        children: [
        // Bagian atas gradasi Hijau Zamrud + Kuning AMT dengan kontrol kaca transparan
        DecoratedBox(
          decoration: const BoxDecoration(
            gradient: AppColors.headerEmeraldGradient,
          ),
          child: Stack(
            children: [
              // Pendar kuning emas logo AMT di kanan atas
              Positioned(
                top: -40,
                right: -32,
                child: Container(
                  width: 210,
                  height: 210,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.brandAccentYellow.withValues(alpha: 0.24),
                        AppColors.brandAccentYellow.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top bar tanpa hamburger menu
                  Padding(
                    padding: EdgeInsets.only(
                      top: topPad + AppSpacing.s12,
                      left: AppSpacing.s16,
                      right: AppSpacing.s16,
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 36,
                          height: 36,
                          child: Image.asset(
                            'assets/images/logo_al_mujtama.png',
                            fit: BoxFit.contain,
                            cacheWidth: 120,
                            gaplessPlayback: true,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${student.institutionName} • ${student.rombel}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.caption.copyWith(
                                  color: Colors.white.withValues(alpha: 0.78),
                                ),
                              ),
                              Text(
                                student.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s8),
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            _HeaderIconButton(
                              icon: Icons.notifications_none_rounded,
                              tooltip: 'Amt Agent & Pesan',
                              onTap: () => widget.state.openAmtAgent(subTab: 0),
                            ),
                            if (widget.state.unreadNotificationsCount > 0)
                              Positioned(
                                top: 6,
                                right: 6,
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: AppColors.brandAccentYellow,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.brandDarkPine,
                                      width: 1.4,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.s20),

                  // Angka Utama + Selector Periode (mengikuti layout referensi gambar 2)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s16,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Kehadiran Bulan Ini • ${student.presentDaysCount}/${student.effectiveDaysCount} hari efektif',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption.copyWith(
                            color: Colors.white.withValues(alpha: 0.78),
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s4),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Text(
                                student.attendancePercent,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 34,
                                  fontWeight: FontWeight.w600,
                                  fontFeatures: [
                                    FontFeature.tabularFigures(),
                                  ],
                                  height: 1.1,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () => setState(
                                () => _monthIndex = (_monthIndex + 1) % _months.length,
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.s12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.glassFillDark,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: AppColors.glassBorderDark,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      activeMonth.month,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        fontFeatures: [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.s16),

                  // Dua Pil Aksi (Riwayat Scan & Ajukan Izin)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s16,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: DarkGlassPillButton(
                            label: 'Riwayat Scan',
                            icon: Icons.qr_code_scanner_rounded,
                            onTap: () => widget.state.setWaliTabIndex(1),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s8),
                        Expanded(
                          child: AmtYellowPillButton(
                            label: 'Ajukan Izin',
                            icon: Icons.edit_calendar_outlined,
                            onTap: () =>
                                showAjukanIzinSheet(context, widget.state),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 112),
                ],
              ),
            ],
          ),
        ),

        // Kartu Pelajar naik menumpu transisi mulus di atas lembaran putih (tanpa celah atau garis pemotong sudut)
        Transform.translate(
          offset: const Offset(0, -92),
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
                      colors: [
                        const Color(0xFFF4FAF6),
                        const Color(0xFFF6FAEE).withValues(alpha: 0.78),
                        const Color(0xFFEAF5EF).withValues(alpha: 0.36),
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
                  200, // ruang lega + kompensasi offset -92 di atas floating navbar
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SmoothEntrance(
                      child: _SmkStudentIdCard(student: student),
                    ),
                    const SizedBox(height: AppSpacing.s24),
                    // Akses Cepat (6 menu dalam 2 baris x 3 kolom rapi)
                    const Text(
                      'Akses Cepat',
                      style: TextStyle(
                        color: AppColors.neutral900,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _QuickGlassTile(
                              icon: Icons.assignment_outlined,
                              label: 'Ajukan Izin',
                              accentYellow: true,
                              onTap: () =>
                                  showAjukanIzinSheet(context, widget.state),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.s8),
                          Expanded(
                            child: _QuickGlassTile(
                              icon: Icons.school_outlined,
                              label: 'Nilai Rapor',
                              onTap: () => widget.state.openAcademicSubTab(0),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.s8),
                          Expanded(
                            child: _QuickGlassTile(
                              icon: Icons.schedule_outlined,
                              label: 'Jadwal',
                              onTap: () => widget.state.openAcademicSubTab(1),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _QuickGlassTile(
                              icon: Icons.calendar_month_outlined,
                              label: 'Kalender',
                              onTap: () => widget.state.openAcademicSubTab(2),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.s8),
                          Expanded(
                            child: _QuickGlassTile(
                              icon: Icons.explore_outlined,
                              label: 'Kompas',
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const QiblaCompassScreen(),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.s8),
                          Expanded(
                            child: _QuickGlassTile(
                              icon: Icons.mosque_outlined,
                              label: 'Waktu Azan',
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const AdzanScheduleScreen(),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

              const SizedBox(height: AppSpacing.s24),

              // Kehadiran Bulanan + Tren 6 Bulan
              Row(
                children: [
                  const Icon(
                    Icons.verified_outlined,
                    color: AppColors.neutral700,
                    size: 18,
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  Expanded(
                    child: Text(
                      'Kehadiran ${activeMonth.fullMonth}',
                      style: const TextStyle(
                        color: AppColors.neutral900,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s12),

              _AttendanceMonthlyGlassCard(
                student: student,
                trendItems: _sixMonthTrend,
                onTapGate: () => widget.state.setWaliTabIndex(1),
              ),

              const SizedBox(height: AppSpacing.s24),

              // Pesan Sistem Sekolah
              Row(
                children: [
                  const Icon(
                    Icons.notifications_none_rounded,
                    color: AppColors.neutral700,
                    size: 18,
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  const Expanded(
                    child: Text(
                      'Pesan Sistem Sekolah',
                      style: TextStyle(
                        color: AppColors.neutral900,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => widget.state.openAmtAgent(subTab: 0),
                    child: const Text('Semua Pesan'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s8),

              for (final item in latestMessages) ...[
                NotificationCard(
                  title: item.title,
                  description: item.body,
                  categoryLabel: item.categoryLabel,
                  timestamp: item.timestampWib,
                  tone: item.category == NotificationCategory.tidakHadir
                      ? NotificationTone.critical
                      : (item.category == NotificationCategory.terlambat
                          ? NotificationTone.warning
                          : NotificationTone.info),
                  icon: item.icon,
                  isUnread: item.isUnread,
                  onTap: () {
                    widget.state.markNotificationRead(item.id);
                    widget.state.openAmtAgent(subTab: 0);
                  },
                ),
                const SizedBox(height: AppSpacing.s12),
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

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkResponse(
          onTap: onTap,
          radius: 22,
          splashColor: Colors.white.withValues(alpha: 0.2),
          child: SizedBox(
            width: 38,
            height: 38,
            child: Icon(icon, size: 22, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

class _QuickGlassTile extends StatelessWidget {
  const _QuickGlassTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.accentYellow = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool accentYellow;

  @override
  Widget build(BuildContext context) {
    return TactilePress(
      onTap: onTap,
      borderRadius: AppSpacing.radiusCard,
      child: GlassContainer(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.s12,
          horizontal: AppSpacing.s8,
        ),
        borderRadius: AppSpacing.radiusCard,
        fillColor: Colors.white.withValues(alpha: 0.80),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: accentYellow
                      ? AppColors.amtYellowGradient
                      : const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.brandSoft,
                            AppColors.brandSoftAccent,
                          ],
                        ),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Icon(
                  icon,
                  size: 20,
                  color: accentYellow
                      ? AppColors.brandDarkPine
                      : AppColors.brandPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.neutral900,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SmkStudentIdCard extends StatelessWidget {
  const _SmkStudentIdCard({required this.student});

  final StudentProfile student;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: AppColors.headerEmeraldGradient,
        border: Border.all(
          color: AppColors.brandAccentYellow.withValues(alpha: 0.48),
          width: 1.2,
        ),
        boxShadow: AppSpacing.elevation2,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            top: -36,
            right: -28,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.brandAccentYellow.withValues(alpha: 0.18),
                    AppColors.brandAccentYellow.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.s16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: Image.asset(
                        'assets/images/logo_al_mujtama.png',
                        fit: BoxFit.contain,
                        cacheWidth: 96,
                        gaplessPlayback: true,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s8),
                    Expanded(
                      child: Text(
                        student.institutionName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    StatusBadge(
                      label: student.jurusanCode,
                      textColor: AppColors.brandDarkPine,
                      backgroundColor: AppColors.brandAccentYellow,
                      isMono: true,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 76,
                      height: 92,
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: Colors.white,
                        border: Border.all(
                          color: AppColors.brandAccentYellow
                              .withValues(alpha: 0.80),
                          width: 1.5,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(11),
                        child: StudentPhotoImage(
                          photoAsset: student.photoAsset,
                          photoUrl: student.photoUrl,
                          cacheWidth: 240,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            student.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            student.jurusan,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.brandAccentYellow,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s12),
                          Wrap(
                            spacing: AppSpacing.s8,
                            runSpacing: AppSpacing.s4,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.24),
                                  ),
                                ),
                                child: Text(
                                  'Rapor ${student.gpa}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    fontFeatures: [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.brandAccentYellow
                                      .withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: AppColors.brandAccentYellow
                                        .withValues(alpha: 0.45),
                                  ),
                                ),
                                child: Text(
                                  'Prestasi +${student.achievementPoints}',
                                  style: const TextStyle(
                                    color: AppColors.brandAccentYellow,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    fontFeatures: [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceMonthlyGlassCard extends StatelessWidget {
  const _AttendanceMonthlyGlassCard({
    required this.student,
    required this.trendItems,
    required this.onTapGate,
  });

  final StudentProfile student;
  final List<({String label, double ratio, bool isCurrent})> trendItems;
  final VoidCallback onTapGate;

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      padding: EdgeInsets.zero,
      borderRadius: AppSpacing.radiusModal,
      fillColor: Colors.white.withValues(alpha: 0.74),
      child: Column(
        children: [
          InkWell(
            onTap: onTapGate,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s16),
              child: Row(
                children: [
                  _AttendanceRing(
                    progress: student.presentDaysCount /
                        math.max(1, student.effectiveDaysCount),
                    centerText: student.attendancePercent,
                  ),
                  const SizedBox(width: AppSpacing.s16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.qr_code_scanner_rounded,
                              size: 16,
                              color: AppColors.neutral700,
                            ),
                            SizedBox(width: AppSpacing.s8),
                            Expanded(
                              child: Text(
                                'Gerbang Sekolah RFID',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppColors.neutral900,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.s4),
                        Text(
                          '${student.presentDaysCount} hadir dari ${student.effectiveDaysCount} hari efektif • Terlambat ${student.lateCount}x',
                          style: const TextStyle(
                            color: AppColors.neutral700,
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: AppColors.neutral500,
                  ),
                ],
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.s16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.42),
              border: const Border.symmetric(
                horizontal: BorderSide(color: AppColors.hairline),
              ),
            ),
            child: const Row(
              children: [
                _AttendanceRing(progress: 1.0, centerText: '100%'),
                SizedBox(width: AppSpacing.s16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.assignment_turned_in_outlined,
                            size: 16,
                            color: AppColors.neutral700,
                          ),
                          SizedBox(width: AppSpacing.s8),
                          Expanded(
                            child: Text(
                              'Jurnal Kelas KBM',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppColors.neutral900,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: AppSpacing.s4),
                      Text(
                        '39 hadir dari 39 sesi pelajaran',
                        style: TextStyle(
                          color: AppColors.neutral700,
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.bar_chart_rounded,
                      size: 16,
                      color: AppColors.neutral500,
                    ),
                    SizedBox(width: AppSpacing.s8),
                    Expanded(
                      child: Text(
                        'Tren 6 bulan • Kehadiran',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.neutral700,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: trendItems.map((item) {
                    return Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            height: 16,
                            child: item.isCurrent
                                ? Text(
                                    student.attendancePercent,
                                    style: const TextStyle(
                                      color: AppColors.brandPrimary,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      fontFeatures: [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          Container(
                            width: 28,
                            height: 48,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.55),
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusBadge,
                              ),
                              border: Border.all(color: AppColors.hairline),
                            ),
                            alignment: Alignment.bottomCenter,
                            clipBehavior: Clip.antiAlias,
                            child: FractionallySizedBox(
                              heightFactor: item.ratio,
                              widthFactor: 1.0,
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: item.isCurrent
                                      ? AppColors.greenGoldAccentGradient
                                      : null,
                                  color: item.isCurrent
                                      ? null
                                      : AppColors.neutral400
                                          .withValues(alpha: 0.6),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s8),
                          Text(
                            item.label,
                            style: TextStyle(
                              color: item.isCurrent
                                  ? AppColors.brandPrimary
                                  : AppColors.neutral500,
                              fontSize: 11,
                              fontWeight: item.isCurrent
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceRing extends StatelessWidget {
  const _AttendanceRing({required this.progress, required this.centerText});

  final double progress;
  final String centerText;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 48,
      height: 48,
      child: CustomPaint(
        painter: _RingPainter(
          progress: progress,
          trackColor: AppColors.neutral200,
        ),
        child: Center(
          child: Text(
            centerText,
            style: const TextStyle(
              color: AppColors.neutral900,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.progress, required this.trackColor});

  final double progress;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 4.5;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    final rect = Rect.fromCircle(center: center, radius: radius);
    final activePaint = Paint()
      ..shader = const SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: 1.5 * math.pi,
        colors: [
          AppColors.brandEmerald,
          AppColors.brandAccentYellowDeep,
          AppColors.brandEmerald,
        ],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      activePaint,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.trackColor != trackColor;
}
