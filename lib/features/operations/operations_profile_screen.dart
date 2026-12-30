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
import 'package:mobile_smk/features/teacher/teacher_biodata_screen.dart';
import 'package:mobile_smk/features/teacher/teacher_meeting_detail_screen.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Tab Akun & Pengaturan Dinamis untuk peran Staf/Tendik & Admin/Pimpinan.
class OperationsProfileScreen extends StatelessWidget {
  const OperationsProfileScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final p = state.activeOperationsProfile;
    final caps = state.capabilities;
    final cardBg = isDark ? AppColors.surfaceDark : AppColors.surfaceCard;
    final borderColor =
        isDark ? AppColors.hairlineDark : AppColors.hairline;
    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;
    final subAccount = p.email.trim().isNotEmpty
        ? p.email
        : '${caps.roleLabel} • ${p.unit}';

    void openOverview() {
      Navigator.of(context).push(
        SmoothPageRoute<void>(
          builder: (_) => OperationsProfileOverviewScreen(state: state),
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.brandPrimary,
      onRefresh: state.syncFromServer,
      child: Column(
        children: [
          ProfileMinimalAppBar(
            title: state.isAdmin ? 'Akun Admin' : 'Akun Staf',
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
                          tag: 'ops-photo-avatar',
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
                                photoUrl: p.photoUrl,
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
                                p.name,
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
                                subAccount,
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
                  title: caps.roleLabel,
                  subtitle:
                      '${p.workUnit} • ${p.campusLocation} • Kelola biodata & keamanan akun.',
                  onTap: openOverview,
                ).animateStaggered(1),
                const SizedBox(height: AppSpacing.s20),
                SettingsSectionGroup(
                  title: 'Pengaturan Umum',
                  rows: [
                    SettingsMenuRow(
                      icon: Icons.person_outline_rounded,
                      label: 'Detail Profil Akun',
                      onTap: openOverview,
                    ),
                    SettingsMenuRow(
                      icon: Icons.edit_note_rounded,
                      label: 'Edit Biodata',
                      onTap: () => Navigator.of(context).push(
                        SmoothPageRoute<void>(
                          builder: (_) => TeacherBiodataScreen(
                            state: state,
                            heroTag: 'ops-photo-avatar',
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
                    if (p.hasPersonRecord)
                      SettingsMenuRow(
                        icon: Icons.qr_code_2_rounded,
                        label: 'Kartu RFID Akun',
                        trailingText: p.rfidUid,
                        onTap: () => _openJobInfoSheet(context),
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
                  title: 'Akses & Lainnya',
                  rows: [
                    if (caps.canViewLabelRecap)
                      SettingsMenuRow(
                        icon: Icons.label_important_outline_rounded,
                        label: 'Rekap Monitoring Label Siswa',
                        onTap: () => Navigator.of(context).push(
                          SmoothPageRoute<void>(
                            builder: (_) =>
                                TeacherLabelRecapScreen(state: state),
                          ),
                        ),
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
    final p = state.activeOperationsProfile;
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
                  subtitle: state.capabilities.roleLabel,
                  addressLabel: p.address.isEmpty
                      ? 'SMK Al-Mujtama\' Pamekasan'
                      : p.address,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _openJobInfoSheet(BuildContext context) {
    final p = state.activeOperationsProfile;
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
          final rows = [
            ('Identitas', p.nip),
            ('Jabatan / Peran', p.positionTitle),
            ('Unit Kerja', p.workUnit),
            ('Lokasi Tugas', p.campusLocation),
            ('Akun SSO', p.email.isEmpty ? '-' : p.email),
            ('UID RFID', p.rfidUid),
          ];

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Info Jabatan & Tugas',
                style: AppTypography.h2.copyWith(color: titleColor),
              ),
              const SizedBox(height: 2),
              Text(
                p.name,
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
          'Keluar dari Akun',
          style: AppTypography.h2.copyWith(
            color: isDark ? AppColors.textDarkPrimary : AppColors.neutral900,
          ),
        ),
        content: Text(
          'Anda dapat masuk kembali kapan saja menggunakan email, username, NISN, atau NIP Anda.',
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

/// Detail Profil Staf / Admin bergaya sampul kampus + avatar bulat + 3 statistik sekolah.
class OperationsProfileOverviewScreen extends StatefulWidget {
  const OperationsProfileOverviewScreen({super.key, required this.state});

  final AppState state;

  @override
  State<OperationsProfileOverviewScreen> createState() =>
      _OperationsProfileOverviewScreenState();
}

class _OperationsProfileOverviewScreenState
    extends State<OperationsProfileOverviewScreen> {
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    widget.state.fetchDetailedProfile();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.surfaceDark : Colors.white;
    final borderColor = isDark ? AppColors.hairlineDark : AppColors.hairline;
    final activeColor =
        isDark ? AppColors.brandAccentYellow : AppColors.brandPrimary;
    final mutedColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;

    return Scaffold(
      backgroundColor: isDark ? AppColors.canvasDark : AppColors.canvasMobile,
      body: ListenableBuilder(
        listenable: widget.state,
        builder: (context, _) {
          final p = widget.state.activeOperationsProfile;
          final caps = widget.state.capabilities;
          final summary = widget.state.schoolSummary;
          final genderLabel =
              p.gender.toUpperCase() == 'P' ? 'Perempuan' : 'Laki-laki';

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
                  heroTag: 'ops-photo-avatar',
                  displayName: p.name,
                  photoUrl: p.photoUrl,
                  isFullBleed: true,
                  showBackOnCover: true,
                  statusBadgeText: p.todayStatus,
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
                        icon: Icons.badge_outlined,
                        label: caps.roleLabel,
                      ),
                      ProfileTagChip(
                        icon: Icons.apartment_rounded,
                        label: p.unit,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
                  child: ProfileThreeStatStrip(
                    stats: [
                      (
                        value: '${summary?.totalStudents ?? 0}',
                        label: 'Siswa Aktif',
                      ),
                      (
                        value: '${summary?.totalTeachers ?? 0}',
                        label: 'Guru',
                      ),
                      (
                        value: '${summary?.pendingPermits ?? 0}',
                        label: 'Izin Baru',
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
                              builder: (_) => TeacherBiodataScreen(
                                state: widget.state,
                                heroTag: 'ops-photo-avatar',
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
                            color: activeColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
                  child: Row(
                    children: [
                      for (var i = 0; i < 2; i++)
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
                                    const ['Biodata', 'Penugasan & Unit'][i],
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: _tabIndex == i
                                          ? activeColor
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
                                        ? activeColor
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
                            (label: 'Nama Lengkap', value: p.name, mono: false),
                            (
                              label: 'NIP / Identitas',
                              value: p.nip,
                              mono: true,
                            ),
                            (
                              label: 'Jenis Kelamin',
                              value: genderLabel,
                              mono: false,
                            ),
                            (
                              label: 'Tempat Lahir',
                              value: p.birthPlace,
                              mono: false,
                            ),
                            (
                              label: 'Tanggal Lahir',
                              value: p.birthDate,
                              mono: true,
                            ),
                            (
                              label: 'Pendidikan',
                              value: p.education,
                              mono: false,
                            ),
                            (label: 'No. HP / WA', value: p.phone, mono: true),
                            (label: 'Alamat', value: p.address, mono: false),
                          ],
                        _ => [
                            (label: 'Peran', value: caps.roleLabel, mono: false),
                            (
                              label: 'Jabatan',
                              value: p.positionTitle,
                              mono: false,
                            ),
                            (
                              label: 'Unit Kerja',
                              value: p.workUnit,
                              mono: false,
                            ),
                            (label: 'Unit Tugas', value: p.unit, mono: false),
                            (
                              label: 'Lokasi',
                              value: p.campusLocation,
                              mono: false,
                            ),
                            (label: 'Email SSO', value: p.email, mono: false),
                            (label: 'Username', value: p.username, mono: true),
                            (label: 'UID RFID', value: p.rfidUid, mono: true),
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
