import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/widgets/glass_surface.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/core/widgets/status_badge.dart';
import 'package:mobile_smk/models/school_models.dart';

/// Header beranda Siswa/Wali dengan salam personal, status gerbang hari ini,
/// aksi cepat Riwayat Scan & Ajukan Izin, serta Hero avatar + Kartu Pelajar Digital.
class HomeHeaderCardSection extends StatelessWidget {
  const HomeHeaderCardSection({
    super.key,
    required this.student,
    required this.unreadCount,
    required this.periodLabel,
    required this.onTapNotifications,
    required this.onTapSignOut,
    required this.onTapScanHistory,
    required this.onTapRequestPermission,
    required this.onTapStudentCard,
  });

  final StudentProfile student;
  final int unreadCount;
  final String periodLabel;
  final VoidCallback onTapNotifications;
  final VoidCallback onTapSignOut;
  final VoidCallback onTapScanHistory;
  final VoidCallback onTapRequestPermission;
  final VoidCallback onTapStudentCard;

  @override
  Widget build(BuildContext context) {
    final hasUnread = unreadCount > 0;

    return SmkRoundedHeader(
      bottomRadius: 30,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + AppSpacing.s12,
        left: AppSpacing.s16,
        right: AppSpacing.s16,
        bottom: 108,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 34,
                height: 34,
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
                      'Assalamualaikum',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.78),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      student.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  _HeaderActionIcon(
                    icon: Icons.notifications_none_rounded,
                    tooltip: 'Pesan Sistem Sekolah',
                    onTap: onTapNotifications,
                  ),
                  if (hasUnread)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: AppColors.brandAccentYellow,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.brandDarkPine,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              _HeaderActionIcon(
                icon: Icons.logout_rounded,
                tooltip: 'Keluar Akun',
                onTap: onTapSignOut,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Status Gerbang Hari Ini',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.76),
                        fontSize: 11.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Flexible(
                          child: Text(
                            student.todayStatus,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s8),
                        Text(
                          student.todayTimeWib,
                          style: const TextStyle(
                            color: AppColors.brandAccentYellow,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      student.gateName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.72),
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.glassFillDark,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.glassBorderDark),
                ),
                child: Text(
                  periodLabel,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s16),
          Row(
            children: [
              Expanded(
                child: TactilePress(
                  onTap: onTapScanHistory,
                  borderRadius: 999,
                  child: DarkGlassPillButton(
                    label: 'Riwayat Scan',
                    icon: Icons.qr_code_scanner_rounded,
                    onTap: onTapScanHistory,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: TactilePress(
                  onTap: onTapRequestPermission,
                  borderRadius: 999,
                  child: AmtYellowPillButton(
                    label: 'Ajukan Izin',
                    icon: Icons.edit_calendar_outlined,
                    onTap: onTapRequestPermission,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Kartu Tanda Pelajar resmi (nama, NISN, kelas, jurusan, TTL, masa berlaku) —
/// ketuk kartu untuk membuka Detail & Edit Biodata.
class SmkStudentIdCard extends StatelessWidget {
  const SmkStudentIdCard({
    super.key,
    required this.student,
    this.onTap,
  });

  final StudentProfile student;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final rfidText = student.rfidUid.trim().isEmpty ||
            student.rfidUid == '-' ||
            student.rfidUid == 'BELUM-TAUT'
        ? 'Belum Taut'
        : student.rfidUid;

    return TactilePress(
      onTap: onTap,
      borderRadius: 18,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF156D4A),
              Color(0xFF0A4932),
              Color(0xFF062C1E),
            ],
            stops: [0.0, 0.55, 1.0],
          ),
          border: Border.all(
            color: AppColors.brandAccentYellow.withValues(alpha: 0.48),
            width: 1.2,
          ),
          boxShadow: AppSpacing.elevation2,
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // Watermark halus lambang pendidikan di latar kanan
            Positioned(
              right: -18,
              bottom: 18,
              child: Icon(
                Icons.school_outlined,
                size: 110,
                color: Colors.white.withValues(alpha: 0.045),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Kop resmi Kartu Tanda Pelajar
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.22),
                    border: Border(
                      bottom: BorderSide(
                        color: AppColors.brandAccentYellow
                            .withValues(alpha: 0.50),
                        width: 1.2,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Image.asset(
                        'assets/images/logo_al_mujtama.png',
                        width: 28,
                        height: 28,
                        fit: BoxFit.contain,
                        cacheWidth: 96,
                        gaplessPlayback: true,
                      ),
                      const SizedBox(width: AppSpacing.s8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'KARTU TANDA PELAJAR',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppColors.brandAccentYellow,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.0,
                              ),
                            ),
                            Text(
                              '${student.institutionName} • ${student.institutionAddress}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s8),
                      StatusBadge(
                        label: student.jurusanCode,
                        textColor: AppColors.brandDarkPine,
                        backgroundColor: AppColors.brandAccentYellow,
                        isMono: true,
                      ),
                    ],
                  ),
                ),
                // Isi kartu: Pas Foto 3x4 + Daftar Identitas Siswa
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s16,
                    14,
                    AppSpacing.s16,
                    14,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Hero(
                        tag: 'home-student-photo',
                        child: Container(
                          width: 72,
                          height: 96, // Pas foto 3x4 asli kartu pelajar
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.90),
                              width: 1.2,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: StudentPhotoImage(
                              photoAsset: student.photoAsset,
                              photoUrl: student.photoUrl,
                              cacheWidth: 240,
                            ),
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
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _IdFieldLine(label: 'NISN', value: student.nisn),
                            const SizedBox(height: 3.5),
                            _IdFieldLine(
                              label: 'Kelas',
                              value: '${student.rombel} (${student.unitLabel})',
                            ),
                            const SizedBox(height: 3.5),
                            _IdFieldLine(
                              label: 'Jurusan',
                              value: student.jurusan,
                            ),
                            const SizedBox(height: 3.5),
                            _IdFieldLine(
                              label: 'TTL',
                              value: student.birthPlaceDate,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // Kaki kartu resmi: ID RFID & Masa Berlaku
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s16,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.18),
                    border: Border(
                      top: BorderSide(
                        color: Colors.white.withValues(alpha: 0.12),
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'ID Kartu: $rfidText',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.72),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w500,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      Text(
                        'Berlaku s.d. ${student.berlakuSd}',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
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

class _IdFieldLine extends StatelessWidget {
  const _IdFieldLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 52,
          child: Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.70),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Text(
          ': ',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.70),
            fontSize: 11,
          ),
        ),
        Expanded(
          child: Text(
            value.trim().isEmpty ? '-' : value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

class _HeaderActionIcon extends StatelessWidget {
  const _HeaderActionIcon({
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
