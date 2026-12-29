import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/account_security_screen.dart';
import 'package:mobile_smk/core/widgets/glass_surface.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/core/widgets/profile_ui_kit.dart';
import 'package:mobile_smk/core/widgets/standard_form_fields.dart';
import 'package:mobile_smk/core/widgets/theme_and_sync_sheets.dart';
import 'package:mobile_smk/features/wali/wali_biodata_screen.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Tab Akun Saya untuk Siswa / Wali dengan tata letak Settings modern
/// (kartu profil atas, banner sorotan, daftar pengaturan terkelompok, & switch Mode Gelap langsung).
class WaliProfileScreen extends StatelessWidget {
  const WaliProfileScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final student = state.activeStudent;
    final cardBg = isDark ? AppColors.surfaceDark : AppColors.surfaceCard;
    final borderColor =
        isDark ? AppColors.hairlineDark : AppColors.hairline;
    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;
    final accountSub = student.ssoAccount.trim().isNotEmpty
        ? student.ssoAccount
        : 'NISN ${student.nisn} • ${student.rombel}';

    void openOverview() {
      Navigator.of(context).push(
        SmoothPageRoute<void>(
          builder: (_) => WaliProfileOverviewScreen(state: state),
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.brandPrimary,
      onRefresh: state.syncFromServer,
      child: Column(
        children: [
          const ProfileMinimalAppBar(
            title: 'Akun Saya',
            showBackButton: false,
          ),
          Expanded(
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s16,
                AppSpacing.s8,
                AppSpacing.s16,
                116,
              ),
              children: [
                // Kartu identitas pengguna (klik untuk membuka Detail Profil)
                TactilePress(
                  onTap: openOverview,
                  borderRadius: AppSpacing.radiusCard,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
                      border: Border.all(color: borderColor),
                      boxShadow: isDark ? const [] : AppSpacing.elevation1,
                    ),
                    child: Row(
                      children: [
                        Hero(
                          tag: 'profile-photo-avatar',
                          child: Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.brandAccentYellow,
                                width: 1.6,
                              ),
                            ),
                            child: ClipOval(
                              child: StudentPhotoImage(
                                photoAsset: student.photoAsset,
                                photoUrl: student.photoUrl,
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
                                student.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.title.copyWith(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: titleColor,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                accountSub,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.caption.copyWith(
                                  color: subColor,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 20,
                          color: subColor,
                        ),
                      ],
                    ),
                  ),
                ).animateStaggered(0),
                const SizedBox(height: AppSpacing.s12),
                SettingsHighlightBanner(
                  title: 'Biodata & Kartu Pelajar Resmi',
                  subtitle:
                      '${student.rombel} • Ketuk untuk lihat ringkasan profil & perbarui identitas siswa.',
                  onTap: openOverview,
                ).animateStaggered(1),
                const SizedBox(height: AppSpacing.s20),
                SettingsSectionGroup(
                  title: 'Pengaturan Umum',
                  rows: [
                    SettingsMenuRow(
                      icon: Icons.person_outline_rounded,
                      label: 'Detail Profil Siswa',
                      onTap: openOverview,
                    ),
                    SettingsMenuRow(
                      icon: Icons.edit_note_rounded,
                      label: 'Edit Biodata',
                      onTap: () => Navigator.of(context).push(
                        SmoothPageRoute<void>(
                          builder: (_) => WaliBiodataScreen(
                            state: state,
                            heroTag: 'profile-photo-avatar',
                          ),
                        ),
                      ),
                    ),
                    SettingsMenuRow(
                      icon: Icons.lock_outline_rounded,
                      label: 'Keamanan Akun & Kata Sandi',
                      onTap: () => Navigator.of(context).push(
                        SmoothPageRoute<void>(
                          builder: (_) => AccountSecurityScreen(state: state),
                        ),
                      ),
                    ),
                    SettingsMenuRow(
                      icon: Icons.notifications_none_rounded,
                      label: 'Preferensi Notifikasi',
                      trailingText: state.notifyOnTime ? 'Aktif' : 'Sebagian',
                      onTap: () => _openNotificationSheet(context),
                    ),
                    SettingsMenuRow(
                      icon: Icons.qr_code_2_rounded,
                      label: 'Identitas & Kartu RFID',
                      trailingText: student.rfidUid,
                      onTap: () => _openRfidIdentitySheet(context),
                    ),
                    SettingsMenuRow(
                      icon: Icons.school_outlined,
                      label: 'Data Akademik & Wali Kelas',
                      trailingText: student.rombel,
                      onTap: () => _openAcademicInfoSheet(context),
                    ),
                    SettingsMenuRow(
                      icon: Icons.dark_mode_outlined,
                      label: 'Mode Gelap',
                      switchValue: isDark,
                      onSwitchChanged: (enabled) => state.setThemeMode(
                        enabled ? ThemeMode.dark : ThemeMode.light,
                      ),
                    ),
                    SettingsMenuRow(
                      icon: Icons.brightness_auto_outlined,
                      label: 'Tema Sistem & Server SMK Pro',
                      trailingText: state.lastSyncedAt.isEmpty
                          ? themeModeLabel(state.themeMode)
                          : state.lastSyncedAt,
                      onTap: () => _openSystemAndSyncMenu(context),
                    ),
                  ],
                ).animateStaggered(2),
                const SizedBox(height: AppSpacing.s20),
                SettingsSectionGroup(
                  title: 'Dukungan & Lainnya',
                  rows: [
                    SettingsMenuRow(
                      icon: Icons.support_agent_rounded,
                      label: 'Tanya Amt Agent',
                      onTap: () => state.openAmtAgent(subTab: 1),
                    ),
                    SettingsMenuRow(
                      icon: Icons.help_outline_rounded,
                      label: 'Pusat Bantuan',
                      onTap: () => _openHelpSheet(context),
                    ),
                    SettingsMenuRow(
                      icon: Icons.info_outline_rounded,
                      label: 'Info Aplikasi Smart SMK',
                      trailingText: 'v1.0.0',
                      onTap: () => _openAboutSheet(context),
                    ),
                    SettingsMenuRow(
                      icon: Icons.logout_rounded,
                      label: 'Keluar dari Akun',
                      isDestructive: true,
                      onTap: () => _confirmSignOut(context),
                    ),
                  ],
                ).animateStaggered(3),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openSystemAndSyncMenu(BuildContext context) {
    final student = state.activeStudent;
    showAdaptiveFrostedSheet(
      context: context,
      child: Builder(
        builder: (ctx) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Tema & Server SMK Pro',
              style: AppTypography.h2.copyWith(
                color: Theme.of(ctx).brightness == Brightness.dark
                    ? AppColors.textDarkPrimary
                    : AppColors.neutral900,
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.palette_outlined),
              title: const Text('Pilih Mode Tema (Terang/Gelap/Sistem)'),
              trailing: Text(themeModeLabel(state.themeMode)),
              onTap: () {
                Navigator.pop(ctx);
                showThemePickerSheet(context, state);
              },
            ),
            const Divider(height: 1),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.sync_rounded),
              title: const Text('Sinkronisasi & Pengaturan Server'),
              trailing: Text(
                state.lastSyncedAt.isEmpty ? '-' : state.lastSyncedAt,
              ),
              onTap: () {
                Navigator.pop(ctx);
                showServerSyncSheet(
                  context: context,
                  state: state,
                  subtitle: student.institutionName,
                  addressLabel: student.institutionAddress,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _openAcademicInfoSheet(BuildContext context) {
    final student = state.activeStudent;
    _showInfoSheet(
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
    _showInfoSheet(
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

  void _openHelpSheet(BuildContext context) {
    _showInfoSheet(
      context: context,
      title: 'Pusat Bantuan Smart SMK',
      subtitle: 'Informasi layanan portal siswa & wali',
      rows: [
        ('Sinkron Data', 'Tarik layar ke bawah pada tab mana saja'),
        ('Ubah Biodata', 'Ketuk Kartu Pelajar di Beranda atau Edit Profil'),
        ('Pengajuan Izin', 'Gunakan menu Ajukan Izin di Beranda / Presensi'),
        ('Bantuan Cepat', 'Gunakan tab Amt Agent untuk konsultasi otomatis'),
      ],
    );
  }

  void _openAboutSheet(BuildContext context) {
    final student = state.activeStudent;
    _showInfoSheet(
      context: context,
      title: 'Tentang Smart SMK',
      subtitle: student.institutionName,
      rows: [
        ('Aplikasi', 'Smart SMK Mobile Portal'),
        ('Versi', '1.0.0'),
        ('Backend', state.apiBaseUrl),
        ('Lokasi', student.institutionAddress),
      ],
    );
  }

  void _showInfoSheet({
    required BuildContext context,
    required String title,
    required String subtitle,
    required List<(String, String)> rows,
  }) {
    showAdaptiveFrostedSheet(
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
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        rows[i].$1,
                        style: AppTypography.caption.copyWith(
                          fontSize: 13,
                          color: subColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s8),
                    Expanded(
                      flex: 3,
                      child: Text(
                        rows[i].$2.trim().isEmpty ? '-' : rows[i].$2,
                        textAlign: TextAlign.end,
                        style: AppTypography.title.copyWith(
                          fontSize: 13,
                          color: titleColor,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  void _openNotificationSheet(BuildContext context) {
    showAdaptiveFrostedSheet(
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
                'Preferensi Notifikasi',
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

/// Halaman Detail Profil Siswa bergaya sampul kampus + avatar bulat + 3 statistik + tombol Edit Profil.
class WaliProfileOverviewScreen extends StatefulWidget {
  const WaliProfileOverviewScreen({super.key, required this.state});

  final AppState state;

  @override
  State<WaliProfileOverviewScreen> createState() =>
      _WaliProfileOverviewScreenState();
}

class _WaliProfileOverviewScreenState extends State<WaliProfileOverviewScreen> {
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    widget.state.fetchDetailedProfile();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final s = widget.state.activeStudent;
    final cardBg = isDark ? AppColors.surfaceDark : Colors.white;
    final borderColor = isDark ? AppColors.hairlineDark : AppColors.hairline;
    final activeTabColor =
        isDark ? AppColors.brandAccentYellow : AppColors.brandPrimary;
    final mutedColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;

    return Scaffold(
      backgroundColor: isDark ? AppColors.canvasDark : AppColors.canvasMobile,
      body: ListenableBuilder(
        listenable: widget.state,
        builder: (context, _) {
          final student = widget.state.activeStudent;
          final genderLabel =
              student.gender.toUpperCase() == 'P' ? 'Perempuan' : 'Laki-laki';

          return RefreshIndicator(
            color: AppColors.brandPrimary,
            onRefresh: () async {
              await widget.state.syncFromServer();
              await widget.state.fetchDetailedProfile();
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: AppSpacing.s32),
              children: [
                ProfileCoverAvatarHeader(
                  heroTag: 'profile-photo-avatar',
                  displayName: student.name,
                  photoAsset: student.photoAsset,
                  photoUrl: student.photoUrl,
                  isFullBleed: true,
                  showBackOnCover: true,
                  statusBadgeText: student.todayStatus,
                ),
                const SizedBox(height: AppSpacing.s12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: AppSpacing.s8,
                    runSpacing: AppSpacing.s8,
                    children: [
                      ProfileTagChip(
                        icon: Icons.school_outlined,
                        label: student.rombel,
                      ),
                      ProfileTagChip(
                        icon: Icons.workspace_premium_outlined,
                        label: student.jurusanCode,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
                  child: ProfileThreeStatStrip(
                    stats: [
                      (value: student.attendancePercent, label: 'Kehadiran'),
                      (value: '${student.presentDaysCount}', label: 'Hari Hadir'),
                      (
                        value: '+${student.achievementPoints}',
                        label: 'Prestasi',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
                  child: Row(
                    children: [
                      Expanded(
                        child: TactilePress(
                          onTap: () => Navigator.of(context).push(
                            SmoothPageRoute<void>(
                              builder: (_) => WaliBiodataScreen(
                                state: widget.state,
                                heroTag: 'profile-photo-avatar',
                              ),
                            ),
                          ),
                          borderRadius: 999,
                          child: Container(
                            height: 46,
                            decoration: BoxDecoration(
                              color: AppColors.brandPrimary,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.edit_outlined,
                                  size: 18,
                                  color: Colors.white,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Edit Profil',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s12),
                      TactilePress(
                        onTap: () => Navigator.pop(context),
                        borderRadius: 14,
                        child: Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: cardBg,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: borderColor),
                          ),
                          child: Icon(
                            Icons.settings_outlined,
                            size: 21,
                            color: activeTabColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s20),
                // Sub-tabs garis bawah mirip referensi Post | My Club | Sport Mates
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
                  child: Row(
                    children: [
                      for (var i = 0; i < 3; i++)
                        Expanded(
                          child: InkWell(
                            onTap: () => setState(() => _tabIndex = i),
                            child: Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                  child: Text(
                                    const ['Biodata', 'Wali & Kontak', 'Akademik'][i],
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: _tabIndex == i
                                          ? activeTabColor
                                          : mutedColor,
                                      fontSize: 13,
                                      fontWeight: _tabIndex == i
                                          ? FontWeight.w600
                                          : FontWeight.w500,
                                    ),
                                  ),
                                ),
                                Container(
                                  height: 2.5,
                                  decoration: BoxDecoration(
                                    color: _tabIndex == i
                                        ? activeTabColor
                                        : borderColor,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.s20),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius:
                          BorderRadius.circular(AppSpacing.radiusCard),
                      border: Border.all(color: borderColor),
                      boxShadow: isDark ? const [] : AppSpacing.elevation1,
                    ),
                    child: StandardReadOnlyInfoList(
                      rows: switch (_tabIndex) {
                        0 => [
                            (label: 'Nama Lengkap', value: s.name, mono: false),
                            (label: 'NISN', value: s.nisn, mono: true),
                            (
                              label: 'Jenis Kelamin',
                              value: genderLabel,
                              mono: false,
                            ),
                            (
                              label: 'Tempat Lahir',
                              value: s.birthPlace,
                              mono: false,
                            ),
                            (
                              label: 'Tanggal Lahir',
                              value: s.birthDate,
                              mono: true,
                            ),
                            (label: 'Agama', value: s.religion, mono: false),
                            (label: 'Alamat', value: s.address, mono: false),
                          ],
                        1 => [
                            (label: 'No. HP Siswa', value: s.phone, mono: true),
                            (
                              label: 'Nama Wali',
                              value: s.guardianName,
                              mono: false,
                            ),
                            (
                              label: 'Hubungan Wali',
                              value: s.guardianRelation,
                              mono: false,
                            ),
                            (
                              label: 'Pekerjaan Wali',
                              value: s.guardianJob,
                              mono: false,
                            ),
                            (
                              label: 'No. HP Wali',
                              value: s.guardianPhone,
                              mono: true,
                            ),
                            (
                              label: 'Akun SSO',
                              value: s.ssoAccount,
                              mono: false,
                            ),
                          ],
                        _ => [
                            (label: 'Rombel', value: s.rombel, mono: false),
                            (
                              label: 'Kompetensi Keahlian',
                              value: s.jurusan,
                              mono: false,
                            ),
                            (
                              label: 'Unit Penempatan',
                              value: s.unitLabel,
                              mono: false,
                            ),
                            (
                              label: 'Wali Kelas',
                              value: s.homeroomTeacher,
                              mono: false,
                            ),
                            (
                              label: 'Konselor BK',
                              value: s.bkCounselor,
                              mono: false,
                            ),
                            (label: 'UID RFID', value: s.rfidUid, mono: true),
                          ],
                      },
                    ),
                  ),
                ),
              ],
            ),
          );
        },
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
              color:
                  isDark ? AppColors.textDarkSecondary : AppColors.neutral500,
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
