import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/glass_surface.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/core/widgets/state_views.dart';
import 'package:mobile_smk/features/wali/wali_biodata_screen.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Tab Profil Siswa & Wali:
/// Header gelombang Hijau Zamrud + foto 3x4 dengan transisi Hero menuju Detail & Edit Biodata,
/// pengaturan tema (Terang/Gelap/Sistem), preferensi notifikasi, dan sinkronisasi server.
class WaliProfileScreen extends StatelessWidget {
  const WaliProfileScreen({super.key, required this.state});

  final AppState state;

  String _themeLabel(ThemeMode mode) => switch (mode) {
        ThemeMode.light => 'Mode Terang',
        ThemeMode.dark => 'Mode Gelap',
        ThemeMode.system => 'Ikuti Sistem',
      };

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final student = state.activeStudent;
    final topPad = MediaQuery.of(context).padding.top;
    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;
    final dividerColor = isDark ? AppColors.hairlineDark : AppColors.hairline;

    return RefreshIndicator(
      color: AppColors.brandPrimary,
      onRefresh: state.syncFromServer,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        children: [
          Stack(
            alignment: Alignment.bottomCenter,
            clipBehavior: Clip.none,
            children: [
              ClipPath(
                clipper: _WaveHeaderClipper(),
                child: Container(
                  width: double.infinity,
                  height: topPad + 168,
                  decoration: const BoxDecoration(
                    gradient: AppColors.headerEmeraldGradient,
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        top: -32,
                        right: -24,
                        child: Container(
                          width: 170,
                          height: 170,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                AppColors.brandAccentYellow
                                    .withValues(alpha: 0.22),
                                AppColors.brandAccentYellow
                                    .withValues(alpha: 0.0),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: -52,
                child: TactilePress(
                  onTap: () => Navigator.of(context).push(
                    SmoothPageRoute<void>(
                      builder: (_) => WaliBiodataScreen(
                        state: state,
                        heroTag: 'profile-photo-avatar',
                      ),
                    ),
                  ),
                  borderRadius: 16,
                  child: Hero(
                    tag: 'profile-photo-avatar',
                    child: Container(
                      width: 90,
                      height: 120, // Ukuran pas foto 3x4
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: isDark ? AppColors.surfaceDark : Colors.white,
                        border: Border.all(
                          color: AppColors.brandAccentYellow,
                          width: 2.2,
                        ),
                        boxShadow: AppSpacing.elevation2,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(11),
                        child: StudentPhotoImage(
                          photoAsset: student.photoAsset,
                          photoUrl: student.photoUrl,
                          cacheWidth: 280,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 62),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
            child: Column(
              children: [
                Text(
                  student.name,
                  textAlign: TextAlign.center,
                  style: AppTypography.h1.copyWith(
                    fontSize: 21,
                    fontWeight: FontWeight.w600,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${student.rombel} • NISN ${student.nisn}',
                  textAlign: TextAlign.center,
                  style: AppTypography.caption.copyWith(
                    fontSize: 13,
                    color: subColor,
                  ),
                ),
              ],
            ),
          ).animateStaggered(0),
          const SizedBox(height: AppSpacing.s20),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s16,
              0,
              AppSpacing.s16,
              116,
            ),
            child: Column(
              children: [
                GlassContainer(
                  padding: EdgeInsets.zero,
                  borderRadius: 20,
                  fillColor: Colors.white.withValues(alpha: 0.78),
                  child: Column(
                    children: [
                      _ProfileMenuRow(
                        icon: Icons.badge_outlined,
                        label: 'Detail & Edit Biodata',
                        onTap: () => Navigator.of(context).push(
                          SmoothPageRoute<void>(
                            builder: (_) => WaliBiodataScreen(
                              state: state,
                              heroTag: 'profile-photo-avatar',
                            ),
                          ),
                        ),
                      ),
                      Divider(color: dividerColor, height: 1),
                      _ProfileMenuRow(
                        icon: Icons.school_outlined,
                        label: 'Data Akademik & Wali Kelas',
                        onTap: () => _openAcademicInfoSheet(context),
                      ),
                      Divider(color: dividerColor, height: 1),
                      _ProfileMenuRow(
                        icon: Icons.qr_code_2_rounded,
                        label: 'Identitas & Kartu RFID',
                        trailingText: student.rfidUid,
                        onTap: () => _openRfidIdentitySheet(context),
                      ),
                    ],
                  ),
                ).animateStaggered(1),
                const SizedBox(height: AppSpacing.s12),
                GlassContainer(
                  padding: EdgeInsets.zero,
                  borderRadius: 20,
                  fillColor: Colors.white.withValues(alpha: 0.78),
                  child: Column(
                    children: [
                      _ProfileMenuRow(
                        icon: isDark
                            ? Icons.dark_mode_outlined
                            : Icons.light_mode_outlined,
                        label: 'Tema Tampilan',
                        trailingText: _themeLabel(state.themeMode),
                        onTap: () => _openThemePickerSheet(context),
                      ),
                      Divider(color: dividerColor, height: 1),
                      _ProfileMenuRow(
                        icon: Icons.notifications_none_rounded,
                        label: 'Preferensi Notifikasi',
                        trailingText: state.notifyOnTime ? 'Aktif' : 'Sebagian',
                        onTap: () => _openNotificationSheet(context),
                      ),
                      Divider(color: dividerColor, height: 1),
                      _ProfileMenuRow(
                        icon: Icons.sync_rounded,
                        label: 'Sinkronisasi & Server SMK Pro',
                        trailingText: state.lastSyncedAt.isEmpty
                            ? 'Belum'
                            : state.lastSyncedAt,
                        onTap: () => _openSchoolSyncSheet(context),
                      ),
                    ],
                  ),
                ).animateStaggered(2),
                const SizedBox(height: AppSpacing.s12),
                GlassContainer(
                  padding: EdgeInsets.zero,
                  borderRadius: 20,
                  fillColor: Colors.white.withValues(alpha: 0.78),
                  child: _ProfileMenuRow(
                    icon: Icons.logout_rounded,
                    label: 'Keluar dari Aplikasi',
                    isDestructive: true,
                    onTap: () => _confirmSignOut(context),
                  ),
                ).animateStaggered(3),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openThemePickerSheet(BuildContext context) {
    _showFrostedSheet(
      context: context,
      child: ListenableBuilder(
        listenable: state,
        builder: (sheetCtx, _) {
          final isDark = Theme.of(sheetCtx).brightness == Brightness.dark;
          final titleColor =
              isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
          final subColor =
              isDark ? AppColors.textDarkSecondary : AppColors.neutral500;

          Widget buildOption({
            required ThemeMode mode,
            required String title,
            required String subtitle,
            required IconData icon,
          }) {
            final selected = state.themeMode == mode;
            return TactilePress(
              onTap: () {
                state.setThemeMode(mode);
                Navigator.pop(sheetCtx);
              },
              borderRadius: AppSpacing.radiusButton,
              child: Container(
                margin: const EdgeInsets.only(bottom: AppSpacing.s8),
                padding: const EdgeInsets.all(AppSpacing.s12),
                decoration: BoxDecoration(
                  color: selected
                      ? (isDark
                          ? AppColors.brandPrimary.withValues(alpha: 0.4)
                          : AppColors.brandSoft)
                      : (isDark
                          ? AppColors.surfaceElevatedDark
                          : AppColors.surfaceSubtle),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
                  border: Border.all(
                    color: selected
                        ? (isDark
                            ? AppColors.brandAccentYellow
                            : AppColors.brandPrimary)
                        : (isDark ? AppColors.hairlineDark : AppColors.hairline),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      icon,
                      color: selected
                          ? (isDark
                              ? AppColors.brandAccentYellow
                              : AppColors.brandPrimary)
                          : subColor,
                    ),
                    const SizedBox(width: AppSpacing.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: AppTypography.title.copyWith(
                              color: titleColor,
                            ),
                          ),
                          Text(
                            subtitle,
                            style: AppTypography.caption.copyWith(
                              color: subColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (selected)
                      Icon(
                        Icons.check_circle_rounded,
                        color: isDark
                            ? AppColors.brandAccentYellow
                            : AppColors.brandPrimary,
                      ),
                  ],
                ),
              ),
            );
          }

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tema Tampilan',
                style: AppTypography.h2.copyWith(color: titleColor),
              ),
              const SizedBox(height: 4),
              Text(
                'Pilih tampilan aplikasi yang paling nyaman untuk mata Anda.',
                style: AppTypography.caption.copyWith(color: subColor),
              ),
              const SizedBox(height: AppSpacing.s16),
              buildOption(
                mode: ThemeMode.system,
                title: 'Ikuti Pengaturan Sistem',
                subtitle: 'Otomatis mengikuti mode terang/gelap ponsel',
                icon: Icons.brightness_auto_outlined,
              ),
              buildOption(
                mode: ThemeMode.light,
                title: 'Mode Terang',
                subtitle: 'Glassmorphism zamrud terang klasik',
                icon: Icons.light_mode_outlined,
              ),
              buildOption(
                mode: ThemeMode.dark,
                title: 'Mode Gelap',
                subtitle: 'Nuansa zamrud malam hemat daya',
                icon: Icons.dark_mode_outlined,
              ),
            ],
          );
        },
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
      subtitle: 'Kartu pelajar terhubung ke gerbang Smart SMK',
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
        builder: (sheetCtx, _) {
          final isDark = Theme.of(sheetCtx).brightness == Brightness.dark;
          final titleColor =
              isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
          final subColor =
              isDark ? AppColors.textDarkSecondary : AppColors.neutral500;
          final divColor = isDark ? AppColors.hairlineDark : AppColors.hairline;

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sinkronisasi & Info Sekolah',
                style: AppTypography.h2.copyWith(color: titleColor),
              ),
              const SizedBox(height: 2),
              Text(
                student.institutionName,
                style: AppTypography.caption.copyWith(color: subColor),
              ),
              const SizedBox(height: AppSpacing.s16),
              _SheetInfoRow(
                label: 'Status Koneksi',
                value: state.isConnectedToBackend && !state.isOffline
                    ? 'Terhubung Langsung'
                    : 'Mode Offline (Cache Lokal)',
              ),
              Divider(color: divColor, height: 16),
              _SheetInfoRow(
                label: 'Sinkronisasi Terakhir',
                value:
                    state.lastSyncedAt.isEmpty ? '-' : state.lastSyncedAt,
              ),
              Divider(color: divColor, height: 16),
              _SheetInfoRow(
                label: 'Alamat Sekolah',
                value: student.institutionAddress,
              ),
              const SizedBox(height: AppSpacing.s16),
              Text(
                'URL Backend SMK Pro',
                style: AppTypography.label.copyWith(color: titleColor),
              ),
              const SizedBox(height: AppSpacing.s8),
              TextField(
                controller: urlController,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  hintText: 'https://smk.sobatpermata.my.id',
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
                            content:
                                Text('URL server disimpan: ${state.apiBaseUrl}'),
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
                              if (ok && context.mounted) {
                                await showSuccessLottieDialog(
                                  context,
                                  title: 'Sinkronisasi Berhasil',
                                  subtitle:
                                      'Seluruh data portal siswa sudah diperbarui.',
                                );
                              } else if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      state.lastSyncError ??
                                          'Server belum terjangkau, menggunakan cache lokal.',
                                    ),
                                  ),
                                );
                              }
                            },
                      child: Text(
                        state.isLoading ? 'Menyinkronkan...' : 'Sinkronkan',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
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
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            child: Container(
              width: double.infinity,
              color: isDark
                  ? AppColors.surfaceDark.withValues(alpha: 0.98)
                  : Colors.white.withValues(alpha: 0.98),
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
                            color: isDark
                                ? AppColors.hairlineDark
                                : AppColors.neutral200,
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
        );
      },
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
      child: Builder(
        builder: (ctx) {
          final isDark = Theme.of(ctx).brightness == Brightness.dark;
          final titleColor =
              isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
          final subColor =
              isDark ? AppColors.textDarkSecondary : AppColors.neutral500;
          final divColor = isDark ? AppColors.hairlineDark : AppColors.hairline;

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.h2.copyWith(color: titleColor)),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: AppTypography.caption.copyWith(color: subColor),
              ),
              const SizedBox(height: AppSpacing.s16),
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) Divider(color: divColor, height: 16),
                _SheetInfoRow(label: rows[i].$1, value: rows[i].$2),
              ],
            ],
          );
        },
      ),
    );
  }

  void _openNotificationSheet(BuildContext context) {
    _showFrostedSheet(
      context: context,
      child: ListenableBuilder(
        listenable: state,
        builder: (ctx, _) {
          final isDark = Theme.of(ctx).brightness == Brightness.dark;
          final titleColor =
              isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
          final subColor =
              isDark ? AppColors.textDarkSecondary : AppColors.neutral500;
          final divColor = isDark ? AppColors.hairlineDark : AppColors.hairline;

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Notifikasi Pesan Absensi',
                style: AppTypography.h2.copyWith(color: titleColor),
              ),
              const SizedBox(height: 2),
              Text(
                'Atur pemberitahuan otomatis dari Amt Agent ke wali siswa',
                style: AppTypography.caption.copyWith(color: subColor),
              ),
              const SizedBox(height: AppSpacing.s12),
              _NotificationToggleRow(
                icon: Icons.verified_outlined,
                title: 'Pesan hadir tepat waktu',
                subtitle: 'Tap gerbang sebelum pukul 07:00 WIB',
                value: state.notifyOnTime,
                onChanged: (v) => state.setNotificationPreference(onTime: v),
              ),
              Divider(color: divColor, height: 1),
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
              Divider(color: divColor, height: 1),
              _NotificationToggleRow(
                icon: Icons.assignment_turned_in_outlined,
                title: 'Status verifikasi izin & sakit',
                subtitle: 'Pembaruan persetujuan Wali Kelas & BK',
                value: state.notifyPermission,
                onChanged: (v) => state.setNotificationPreference(permission: v),
              ),
            ],
          );
        },
      ),
    );
  }

  void _confirmSignOut(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusModal),
        ),
        title: Text(
          'Keluar dari Aplikasi',
          style: AppTypography.h2.copyWith(
            color: isDark ? AppColors.textDarkPrimary : AppColors.neutral900,
          ),
        ),
        content: Text(
          'Anda dapat masuk kembali kapan saja menggunakan NISN dan kata sandi akun siswa.',
          style: AppTypography.body.copyWith(
            color: isDark ? AppColors.textDarkSecondary : AppColors.neutral700,
          ),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconColor = isDestructive
        ? AppColors.danger
        : (isDark ? AppColors.brandAccentYellow : AppColors.neutral700);
    final textColor = isDestructive
        ? AppColors.danger
        : (isDark ? AppColors.textDarkPrimary : AppColors.neutral900);
    final trailColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;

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
              Flexible(
                child: Text(
                  trailingText!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: trailColor,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
            const SizedBox(width: AppSpacing.s4),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: isDestructive ? AppColors.danger : trailColor,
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: AppTypography.caption.copyWith(
              fontSize: 13,
              color: isDark ? AppColors.textDarkSecondary : AppColors.neutral500,
            ),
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
              color: isDark ? AppColors.textDarkPrimary : AppColors.neutral900,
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor =
        isDark ? AppColors.brandAccentYellow : AppColors.brandPrimary;

    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: isDark ? AppColors.textDarkSecondary : AppColors.neutral500,
            ),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.title.copyWith(
                      color: isDark
                          ? AppColors.textDarkPrimary
                          : AppColors.neutral900,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(
                      color: isDark
                          ? AppColors.textDarkSecondary
                          : AppColors.neutral500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            Switch(
              value: value,
              activeThumbColor: accentColor,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}
