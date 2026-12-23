import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/glass_surface.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/features/wali/wali_biodata_screen.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Halaman Profil & Akun Siswa sesuai desain referensi:
/// banner gelombang organik Hijau Zamrud & Kuning AMT di bagian atas,
/// foto profil melingkar terpusat menumpu lengkungan gelombang, dan daftar menu vertikal yang bersih & interaktif.
class WaliProfileScreen extends StatelessWidget {
  const WaliProfileScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final student = state.activeStudent;
    final topPad = MediaQuery.of(context).padding.top;

    return ListView(
      padding: const EdgeInsets.only(bottom: 108),
      children: [
        // Header gelombang organik + Avatar bundar di tengah (sesuai layout referensi)
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            ClipPath(
              clipper: _WaveHeaderClipper(),
              child: Container(
                width: double.infinity,
                height: topPad + 166,
                decoration: const BoxDecoration(
                  gradient: AppColors.headerEmeraldGradient,
                ),
                child: Stack(
                  children: [
                    // Pendar lembut Kuning Emas logo AMT
                    Positioned(
                      top: -36,
                      right: -28,
                      child: Container(
                        width: 180,
                        height: 180,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              AppColors.brandAccentYellow
                                  .withValues(alpha: 0.24),
                              AppColors.brandAccentYellow
                                  .withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Aksen lingkaran transparan halus di kiri gelombang
                    Positioned(
                      top: 32,
                      left: -24,
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.05),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.s16,
                        topPad + AppSpacing.s12,
                        AppSpacing.s16,
                        0,
                      ),
                      child: Row(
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
                          const Expanded(
                            child: Text(
                              'Profil Siswa',
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Tooltip(
                            message: 'Atur Notifikasi',
                            child: Material(
                              color: Colors.transparent,
                              child: InkResponse(
                                onTap: () => _openNotificationSheet(context),
                                radius: 22,
                                splashColor: Colors.white.withValues(alpha: 0.2),
                                child: const SizedBox(
                                  width: 38,
                                  height: 38,
                                  child: Icon(
                                    Icons.tune_rounded,
                                    size: 21,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Avatar pas foto 3x4 menumpu lengkungan gelombang (selaras dengan web)
            Positioned(
              bottom: -44,
              child: Container(
                width: 90,
                height: 120,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: Colors.white.withValues(alpha: 0.94),
                  border: Border.all(
                    color: AppColors.brandAccentYellow.withValues(alpha: 0.72),
                    width: 2,
                  ),
                  boxShadow: AppSpacing.elevation2,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(11),
                  child: StudentPhotoImage(
                    photoAsset: student.photoAsset,
                    photoUrl: student.photoUrl,
                    cacheWidth: 288,
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 48),

        // Identitas ringkas terpusat di bawah foto
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
          child: SmoothEntrance(
            child: Column(
              children: [
                Text(
                  student.name,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.h1.copyWith(fontSize: 19),
                ),
                const SizedBox(height: AppSpacing.s4),
                Text(
                  '${student.rombel} • NISN ${student.nisn} • ${student.academicYear}',
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.neutral700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: AppSpacing.s20),

                // Daftar Menu Profil Vertikal Bergaya Glassmorphism (sesuai referensi)
                GlassContainer(
                  padding: EdgeInsets.zero,
                  borderRadius: 20,
                  fillColor: Colors.white.withValues(alpha: 0.78),
                  child: Column(
                    children: [
                      _ProfileMenuRow(
                        icon: Icons.school_outlined,
                        label: 'Data Akademik Siswa',
                        onTap: () => _openAcademicInfoSheet(context),
                      ),
                      const Divider(color: AppColors.hairline, height: 1),
                      _ProfileMenuRow(
                        icon: Icons.edit_outlined,
                        label: 'Detail & Edit Biodata',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => WaliBiodataScreen(state: state),
                          ),
                        ),
                      ),
                      const Divider(color: AppColors.hairline, height: 1),
                      _ProfileMenuRow(
                        icon: Icons.badge_outlined,
                        label: 'Identitas & Kartu RFID',
                        onTap: () => _openRfidIdentitySheet(context),
                      ),
                      const Divider(color: AppColors.hairline, height: 1),
                      _ProfileMenuRow(
                        icon: Icons.notifications_none_rounded,
                        label: 'Notifikasi Pesan Absensi',
                        onTap: () => _openNotificationSheet(context),
                      ),
                      const Divider(color: AppColors.hairline, height: 1),
                      _ProfileMenuRow(
                        icon: Icons.calendar_month_outlined,
                        label: 'Jadwal & Kalender Sekolah',
                        onTap: () => state.openAcademicSubTab(1),
                      ),
                      const Divider(color: AppColors.hairline, height: 1),
                      _ProfileMenuRow(
                        icon: Icons.assignment_turned_in_outlined,
                        label: 'Riwayat Pengajuan Izin',
                        onTap: () => state.setWaliTabIndex(1),
                      ),
                      const Divider(color: AppColors.hairline, height: 1),
                      _ProfileMenuRow(
                        icon: Icons.sync_rounded,
                        label: 'Sinkronisasi & Info Sekolah',
                        trailingText: state.lastSyncedAt,
                        onTap: () => _openSchoolSyncSheet(context),
                      ),
                      const Divider(color: AppColors.hairline, height: 1),
                      _ProfileMenuRow(
                        icon: Icons.logout_rounded,
                        label: 'Keluar dari Akun Siswa',
                        isDestructive: true,
                        onTap: () => _confirmSignOut(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _openEditBiodataSheet(BuildContext context) {
    final student = state.activeStudent;
    final nameCtrl = TextEditingController(text: student.name);
    final phoneCtrl = TextEditingController();
    final birthCtrl = TextEditingController(text: student.birthPlaceDate);
    final addressCtrl = TextEditingController(text: student.institutionAddress);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.s20,
          AppSpacing.s20,
          AppSpacing.s20,
          MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.s24,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Edit Biodata & Profil', style: AppTypography.h2),
              const SizedBox(height: AppSpacing.s4),
              Text(
                'Perubahan akan disinkronkan ke server SMK Pro.',
                style: AppTypography.caption,
              ),
              const SizedBox(height: AppSpacing.s16),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nama Lengkap'),
              ),
              const SizedBox(height: AppSpacing.s12),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'No. HP / WhatsApp'),
              ),
              const SizedBox(height: AppSpacing.s12),
              TextField(
                controller: birthCtrl,
                decoration: const InputDecoration(labelText: 'Tempat, Tanggal Lahir'),
              ),
              const SizedBox(height: AppSpacing.s12),
              TextField(
                controller: addressCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Alamat'),
              ),
              const SizedBox(height: AppSpacing.s20),
              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Menyimpan perubahan biodata...'),
                    ),
                  );
                },
                child: const Text('Simpan Biodata'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openAcademicInfoSheet(BuildContext context) {
    final student = state.activeStudent;
    _showGlassInfoSheet(
      context: context,
      title: 'Data Akademik Siswa',
      subtitle: '${student.institutionName} • ${student.academicYear}',
      rows: [
        ('Kelas / Rombel', student.rombel),
        ('Program Keahlian', student.jurusan),
        ('Unit Kampus', student.unitLabel),
        ('Wali Kelas', student.homeroomTeacher),
        ('Konselor BK', student.bkCounselor),
      ],
    );
  }

  void _openRfidIdentitySheet(BuildContext context) {
    final student = state.activeStudent;
    _showGlassInfoSheet(
      context: context,
      title: 'Identitas & Kartu RFID',
      subtitle: 'Kartu pelajar terhubung ke gerbang e-SMK',
      rows: [
        ('NISN', student.nisn),
        ('UID Kartu RFID', student.rfidUid),
        ('Gerbang Terdaftar', student.gateName),
        ('Tempat, Tgl Lahir', student.birthPlaceDate),
        ('Berlaku s/d', student.berlakuSd),
      ],
    );
  }

  void _openSchoolSyncSheet(BuildContext context) {
    final student = state.activeStudent;
    final urlController = TextEditingController(text: state.apiBaseUrl);
    _showFrostedSheet(
      context: context,
      child: ListenableBuilder(
        listenable: state,
        builder: (sheetCtx, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sinkronisasi & Info Sekolah', style: AppTypography.h2),
            const SizedBox(height: 2),
            Text(student.institutionName, style: AppTypography.caption),
            const SizedBox(height: AppSpacing.s16),
            _SheetInfoRow(
              label: 'Status Koneksi',
              value: state.isConnectedToBackend && !state.isOffline
                  ? 'Terhubung Langsung'
                  : 'Mode Offline (Cache Lokal)',
            ),
            const Divider(color: AppColors.hairline, height: 16),
            _SheetInfoRow(
              label: 'Sinkronisasi Terakhir',
              value: state.lastSyncedAt,
            ),
            const Divider(color: AppColors.hairline, height: 16),
            _SheetInfoRow(
              label: 'Alamat Sekolah',
              value: student.institutionAddress,
            ),
            const SizedBox(height: AppSpacing.s16),
            Text('URL Backend SMK Pro', style: AppTypography.label),
            const SizedBox(height: AppSpacing.s8),
            TextField(
              controller: urlController,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                hintText: 'http://10.0.2.2:5253',
                prefixIcon: Icon(Icons.dns_outlined, size: 18),
              ),
            ),
            const SizedBox(height: AppSpacing.s12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      state.setApiBaseUrl(urlController.text);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('URL server disimpan: ${state.apiBaseUrl}'),
                        ),
                      );
                    },
                    child: const Text('Simpan URL'),
                  ),
                ),
                const SizedBox(width: AppSpacing.s8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: state.isLoading
                        ? null
                        : () async {
                            state.setApiBaseUrl(urlController.text);
                            final ok = await state.syncFromServer();
                            if (!sheetCtx.mounted) return;
                            Navigator.pop(sheetCtx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  ok
                                      ? 'Data portal berhasil disinkronkan dari SMK Pro.'
                                      : (state.lastSyncError ??
                                          'Server belum terjangkau, menggunakan cache lokal.'),
                                ),
                              ),
                            );
                          },
                    child: Text(
                      state.isLoading ? 'Menyinkronkan...' : 'Sinkronkan',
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

  void _showFrostedSheet({
    required BuildContext context,
    required Widget child,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(minWidth: double.infinity),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.98),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              border: Border(
                top: BorderSide(
                  color: Colors.white.withValues(alpha: 0.95),
                  width: 1,
                ),
              ),
            ),
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s20,
                  AppSpacing.s12,
                  AppSpacing.s20,
                  AppSpacing.s24,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: AppSpacing.s16),
                        decoration: BoxDecoration(
                          color: AppColors.neutral200,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    child,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showGlassInfoSheet({
    required BuildContext context,
    required String title,
    required String subtitle,
    required List<(String, String)> rows,
  }) {
    _showFrostedSheet(
      context: context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.h2),
          const SizedBox(height: 2),
          Text(subtitle, style: AppTypography.caption),
          const SizedBox(height: AppSpacing.s16),
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(color: AppColors.hairline, height: 16),
            _SheetInfoRow(label: rows[i].$1, value: rows[i].$2),
          ],
        ],
      ),
    );
  }

  void _openNotificationSheet(BuildContext context) {
    _showFrostedSheet(
      context: context,
      child: ListenableBuilder(
        listenable: state,
        builder: (_, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Notifikasi Pesan Absensi', style: AppTypography.h2),
            const SizedBox(height: 2),
            Text(
              'Atur pemberitahuan otomatis dari Amt Agent ke wali siswa',
              style: AppTypography.caption,
            ),
            const SizedBox(height: AppSpacing.s12),
            _NotificationToggleRow(
              icon: Icons.verified_outlined,
              title: 'Pesan hadir tepat waktu',
              subtitle: 'Tap gerbang sebelum pukul 07:00 WIB',
              value: state.notifyOnTime,
              onChanged: (v) => state.setNotificationPreference(onTime: v),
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
              onChanged: (v) => state.setNotificationPreference(permission: v),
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

/// Clipper lengkungan gelombang organik asimetris di bagian bawah header profil.
class _WaveHeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()
      ..lineTo(0, size.height - 16)
      ..cubicTo(
        size.width * 0.25,
        size.height + 10,
        size.width * 0.60,
        size.height - 44,
        size.width,
        size.height - 52,
      )
      ..lineTo(size.width, 0)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _ProfileMenuRow extends StatelessWidget {
  const _ProfileMenuRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailingText,
    this.isDestructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? trailingText;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final iconColor = isDestructive ? AppColors.danger : AppColors.neutral700;
    final textColor = isDestructive ? AppColors.danger : AppColors.neutral900;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: 15,
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: iconColor),
            const SizedBox(width: AppSpacing.s16),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.title.copyWith(
                  color: textColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (trailingText != null) ...[
              const SizedBox(width: AppSpacing.s8),
              Text(
                trailingText!,
                style: AppTypography.caption.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
            const SizedBox(width: AppSpacing.s4),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: isDestructive ? AppColors.danger : AppColors.neutral400,
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetInfoRow extends StatelessWidget {
  const _SheetInfoRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: AppTypography.caption.copyWith(fontSize: 13),
          ),
        ),
        const SizedBox(width: AppSpacing.s8),
        Expanded(
          flex: 3,
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppTypography.title.copyWith(
              fontSize: 13,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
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
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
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
              activeTrackColor: AppColors.brandAccentYellow.withValues(
                alpha: 0.65,
              ),
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}
