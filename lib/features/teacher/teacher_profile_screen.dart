import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/glass_surface.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/core/widgets/theme_and_sync_sheets.dart';
import 'package:mobile_smk/features/teacher/teacher_biodata_screen.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Tab Profil Guru dengan foto 3x4 beranimasi Hero menuju halaman Edit Biodata Guru,
/// pengatur tema terang/gelap, serta sinkronisasi server SMK Pro.
class TeacherProfileScreen extends StatelessWidget {
  const TeacherProfileScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final teacher = state.activeTeacher;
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
                ),
              ),
              Positioned(
                bottom: -52,
                child: TactilePress(
                  onTap: () => Navigator.of(context).push(
                    SmoothPageRoute<void>(
                      builder: (_) => TeacherBiodataScreen(
                        state: state,
                        heroTag: 'teacher-photo-avatar',
                      ),
                    ),
                  ),
                  borderRadius: 16,
                  child: Hero(
                    tag: 'teacher-photo-avatar',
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
                          photoUrl: teacher.photoUrl,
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
                  teacher.name,
                  textAlign: TextAlign.center,
                  style: AppTypography.h1.copyWith(
                    fontSize: 21,
                    fontWeight: FontWeight.w600,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${teacher.roleTitle} • NIP ${teacher.nip}',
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
                      _MenuTile(
                        icon: Icons.badge_outlined,
                        label: 'Detail & Edit Biodata Guru',
                        onTap: () => Navigator.of(context).push(
                          SmoothPageRoute<void>(
                            builder: (_) => TeacherBiodataScreen(
                              state: state,
                              heroTag: 'teacher-photo-avatar',
                            ),
                          ),
                        ),
                      ),
                      Divider(color: dividerColor, height: 1),
                      _MenuTile(
                        icon: Icons.school_outlined,
                        label: 'Info Kepegawaian & Mapel',
                        trailingText: teacher.mainSubject,
                        onTap: () => _openEmploymentSheet(context),
                      ),
                      Divider(color: dividerColor, height: 1),
                      _MenuTile(
                        icon: Icons.qr_code_2_rounded,
                        label: 'Kartu RFID Guru',
                        trailingText: teacher.rfidUid,
                        onTap: () => _openEmploymentSheet(context),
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
                      _MenuTile(
                        icon: isDark
                            ? Icons.dark_mode_outlined
                            : Icons.light_mode_outlined,
                        label: 'Tema Tampilan',
                        trailingText: themeModeLabel(state.themeMode),
                        onTap: () => showThemePickerSheet(context, state),
                      ),
                      Divider(color: dividerColor, height: 1),
                      _MenuTile(
                        icon: Icons.sync_rounded,
                        label: 'Sinkronisasi & Server SMK Pro',
                        trailingText: state.lastSyncedAt.isEmpty
                            ? 'Belum'
                            : state.lastSyncedAt,
                        onTap: () => showServerSyncSheet(
                          context: context,
                          state: state,
                          subtitle: teacher.unit,
                          addressLabel: teacher.address.isEmpty
                              ? 'SMK Al-Mujtama\' Pamekasan'
                              : teacher.address,
                        ),
                      ),
                    ],
                  ),
                ).animateStaggered(2),
                const SizedBox(height: AppSpacing.s12),
                GlassContainer(
                  padding: EdgeInsets.zero,
                  borderRadius: 20,
                  fillColor: Colors.white.withValues(alpha: 0.78),
                  child: _MenuTile(
                    icon: Icons.logout_rounded,
                    label: 'Keluar dari Akun Guru',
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

  void _openEmploymentSheet(BuildContext context) {
    final t = state.activeTeacher;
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
            ('NIP', t.nip),
            ('Unit Kampus', t.unit),
            ('Mapel Utama', t.mainSubject),
            ('Jabatan', t.roleTitle),
            ('Pendidikan', t.education),
            ('Status Kerja', t.employmentStatus),
            ('Akun SSO', t.ssoAccount.isEmpty ? '-' : t.ssoAccount),
            ('UID RFID', t.rfidUid),
          ];

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Info Kepegawaian Guru',
                style: AppTypography.h2.copyWith(color: titleColor),
              ),
              const SizedBox(height: 2),
              Text(
                t.name,
                style: AppTypography.caption.copyWith(color: subColor),
              ),
              const SizedBox(height: AppSpacing.s16),
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) Divider(color: divColor, height: 16),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        rows[i].$1,
                        style: AppTypography.caption.copyWith(color: subColor),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        rows[i].$2,
                        textAlign: TextAlign.end,
                        style: AppTypography.title.copyWith(color: titleColor),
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
          'Keluar dari Akun Guru',
          style: AppTypography.h2.copyWith(
            color: isDark ? AppColors.textDarkPrimary : AppColors.neutral900,
          ),
        ),
        content: Text(
          'Anda dapat masuk kembali kapan saja menggunakan NIP, email, dan kata sandi akun guru.',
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

class _MenuTile extends StatelessWidget {
  const _MenuTile({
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
