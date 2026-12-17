import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/core/widgets/section_header.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Halaman Akun & Profil Wali Siswa bergaya editorial Unslop:
/// bebas header blok hijau/oranye, dibuka dengan kartu profil arsip siswa berjenjang
/// (stepped Ink Light surfaces), kartu pendamping 2 kolom, preferensi pesan presensi, dan sesi keluar.
class WaliProfileScreen extends StatelessWidget {
  const WaliProfileScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final student = state.activeStudent;

    return ColoredBox(
      color: AppColors.canvasMobile,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s16,
            AppSpacing.s16,
            AppSpacing.s16,
            AppSpacing.s32,
          ),
          children: [
            SmoothEntrance(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Bar Tenang (tanpa blok warna hijau besar)
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Akun & Profil',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.h1,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Identitas siswa dan pengaturan notifikasi',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.caption,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCard,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusButton),
                          border: Border.all(color: AppColors.hairline),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: AppColors.brandPrimary,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Aktif • ${student.academicYear}',
                              style: AppTypography.minLabel.copyWith(
                                color: AppColors.neutral700,
                                letterSpacing: 0,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s16),

                  // Moment Utama Halaman Profil: Kartu Dossier Identitas Siswa
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius:
                          BorderRadius.circular(AppSpacing.radiusModal),
                      border: Border.all(color: AppColors.hairline),
                      boxShadow: AppSpacing.elevation2,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Zona atas stepped neutral dengan foto tumpang tindih & emblem SMK
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              height: 56,
                              width: double.infinity,
                              decoration: const BoxDecoration(
                                color: AppColors.surfaceSubtle,
                                border: Border(
                                  bottom: BorderSide(color: AppColors.hairline),
                                ),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.s16,
                              ),
                              alignment: Alignment.centerRight,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Image.asset(
                                    'assets/images/logo_al_mujtama.png',
                                    width: 18,
                                    height: 18,
                                    fit: BoxFit.contain,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    student.institutionName,
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.neutral700,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Positioned(
                              left: AppSpacing.s16,
                              top: 20,
                              child: Container(
                                width: 68,
                                height: 68,
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceCard,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: AppColors.hairline),
                                  boxShadow: AppSpacing.elevation1,
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(11),
                                  child: Image.asset(
                                    student.photoAsset,
                                    fit: BoxFit.cover,
                                    alignment: Alignment.topCenter,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 40),

                        // Nama, Rombel & Jurusan
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s16,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                student.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.h1.copyWith(fontSize: 19),
                              ),
                              const SizedBox(height: AppSpacing.s4),
                              Text(
                                '${student.rombel} • ${student.jurusan}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.body.copyWith(
                                  fontSize: 13,
                                  color: AppColors.neutral700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s16),

                        // Strip Tabular 3 Kolom (NISN | Unit | RFID)
                        Container(
                          width: double.infinity,
                          decoration: const BoxDecoration(
                            color: AppColors.surfaceSubtle,
                            border: Border(
                              top: BorderSide(color: AppColors.hairline),
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s16,
                            vertical: AppSpacing.s12,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: _DossierMetric(
                                  label: 'NISN',
                                  value: student.nisn,
                                ),
                              ),
                              Container(
                                width: 1,
                                height: 28,
                                color: AppColors.hairline,
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                    left: AppSpacing.s12,
                                  ),
                                  child: _DossierMetric(
                                    label: 'Unit',
                                    value: student.unitLabel,
                                  ),
                                ),
                              ),
                              Container(
                                width: 1,
                                height: 28,
                                color: AppColors.hairline,
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                    left: AppSpacing.s12,
                                  ),
                                  child: _DossierMetric(
                                    label: 'Kartu RFID',
                                    value: student.rfidUid,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s24),

                  // Pembimbing Sekolah (2 kartu bersebelahan variasi ritme grid)
                  const SectionHeader(title: 'Data Akademik Siswa'),
                  const SizedBox(height: AppSpacing.s8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _MentorCard(
                          icon: Icons.person_outline_rounded,
                          role: 'Wali Kelas',
                          name: student.homeroomTeacher,
                          meta: student.rombel,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s12),
                      Expanded(
                        child: _MentorCard(
                          icon: Icons.support_agent_outlined,
                          role: 'Guru BK',
                          name: student.bkCounselor,
                          meta: 'Pendamping',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s12),

                  // Detail Lokasi Gerbang & Tanggal Lahir
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
                      border: Border.all(color: AppColors.hairline),
                    ),
                    child: Column(
                      children: [
                        _DetailLine(
                          icon: Icons.qr_code_scanner_rounded,
                          label: 'Gerbang Terdaftar',
                          value: student.gateName,
                        ),
                        const Divider(color: AppColors.hairline, height: 1),
                        _DetailLine(
                          icon: Icons.cake_outlined,
                          label: 'Tempat, Tgl Lahir',
                          value: student.birthPlaceDate,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s24),

                  // Pengaturan Notifikasi Pesan Absensi (tanpa warna mencolok)
                  const SectionHeader(title: 'Notifikasi Pesan Absensi'),
                  const SizedBox(height: AppSpacing.s8),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
                      border: Border.all(color: AppColors.hairline),
                    ),
                    child: Column(
                      children: [
                        _NotificationToggleRow(
                          icon: Icons.verified_outlined,
                          title: 'Pesan hadir tepat waktu',
                          subtitle: 'Tap gerbang sebelum pukul 07:00 WIB',
                          value: state.notifyOnTime,
                          onChanged: (v) =>
                              state.setNotificationPreference(onTime: v),
                        ),
                        const Divider(color: AppColors.hairline, height: 1),
                        _NotificationToggleRow(
                          icon: Icons.schedule_rounded,
                          title: 'Pesan terlambat & tidak hadir',
                          subtitle: 'Peringatan otomatis saat melewati batas',
                          value: state.notifyLate && state.notifyAbsent,
                          onChanged: (v) => state.setNotificationPreference(
                            late: v,
                            absent: v,
                          ),
                        ),
                        const Divider(color: AppColors.hairline, height: 1),
                        _NotificationToggleRow(
                          icon: Icons.assignment_turned_in_outlined,
                          title: 'Status verifikasi izin & sakit',
                          subtitle: 'Pembaruan persetujuan Wali Kelas & BK',
                          value: state.notifyPermission,
                          onChanged: (v) =>
                              state.setNotificationPreference(permission: v),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s24),

                  // Sesi & Keluar Akun (bersih tanpa blok oranye/merah penuh)
                  const SectionHeader(title: 'Sesi Akun'),
                  const SizedBox(height: AppSpacing.s8),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
                      border: Border.all(color: AppColors.hairline),
                    ),
                    child: Column(
                      children: [
                        _DetailLine(
                          icon: Icons.sync_rounded,
                          label: 'Sinkronisasi Terakhir',
                          value: state.lastSyncedAt,
                        ),
                        const Divider(color: AppColors.hairline, height: 1),
                        InkWell(
                          onTap: () => _confirmSignOut(context),
                          borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(AppSpacing.radiusCard),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s16,
                              vertical: AppSpacing.s16,
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.logout_rounded,
                                  size: 18,
                                  color: AppColors.danger,
                                ),
                                const SizedBox(width: AppSpacing.s12),
                                Expanded(
                                  child: Text(
                                    'Keluar dari Akun Siswa',
                                    style: AppTypography.title.copyWith(
                                      color: AppColors.danger,
                                    ),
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
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmSignOut(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusModal),
        ),
        title: Text('Keluar dari Aplikasi', style: AppTypography.h2),
        content: Text(
          'Anda dapat masuk kembali kapan saja menggunakan NISN dan kata sandi akun siswa.',
          style: AppTypography.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              state.signOut();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }
}

class _DossierMetric extends StatelessWidget {
  const _DossierMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.minLabel.copyWith(letterSpacing: 0),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.mono.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.neutral900,
          ),
        ),
      ],
    );
  }
}

class _MentorCard extends StatelessWidget {
  const _MentorCard({
    required this.icon,
    required this.role,
    required this.name,
    required this.meta,
  });

  final IconData icon;
  final String role;
  final String name;
  final String meta;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppColors.brandPrimary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  role,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.neutral500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.title.copyWith(fontSize: 13),
          ),
          const SizedBox(height: 2),
          Text(
            meta,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption,
          ),
        ],
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s16,
        vertical: AppSpacing.s12,
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.neutral500),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            flex: 2,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption.copyWith(fontSize: 13),
            ),
          ),
          const SizedBox(width: AppSpacing.s8),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.title.copyWith(
                fontSize: 13,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationToggleRow extends StatelessWidget {
  const _NotificationToggleRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s12,
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.neutral500),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.title,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            Switch(
              value: value,
              activeThumbColor: AppColors.brandPrimary,
              activeTrackColor: AppColors.brandSoftBorder,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}
