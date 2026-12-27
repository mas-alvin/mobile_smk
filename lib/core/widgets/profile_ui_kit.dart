import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/glass_surface.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';

/// Top bar minimalis bersih tanpa latar hijau gelap dan tanpa lengkungan bawah,
/// selaras dengan gaya layar Akun & Edit Profil modern.
class ProfileMinimalAppBar extends StatelessWidget {
  const ProfileMinimalAppBar({
    super.key,
    required this.title,
    this.showBackButton = true,
    this.onBack,
    this.trailing,
  });

  final String title;
  final bool showBackButton;
  final VoidCallback? onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final topPad = MediaQuery.of(context).padding.top;
    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final btnBg = isDark ? AppColors.surfaceElevatedDark : Colors.white;
    final borderColor = isDark
        ? AppColors.hairlineDark
        : AppColors.neutral200.withValues(alpha: 0.72);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.s16,
        topPad + AppSpacing.s8,
        AppSpacing.s16,
        AppSpacing.s8,
      ),
      child: Row(
        children: [
          if (showBackButton)
            Tooltip(
              message: 'Kembali',
              child: Material(
                color: btnBg,
                shape: CircleBorder(side: BorderSide(color: borderColor)),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onBack ?? () => Navigator.pop(context),
                  child: SizedBox(
                    width: 38,
                    height: 38,
                    child: Icon(
                      Icons.arrow_back_rounded,
                      size: 19,
                      color: titleColor,
                    ),
                  ),
                ),
              ),
            )
          else
            const SizedBox(width: 38, height: 38),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.h1.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: titleColor,
              ),
            ),
          ),
          SizedBox(
            width: 38,
            height: 38,
            child: trailing ?? const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

/// Header sampul sekolah + avatar melingkar tumpang-tindih dengan opsi lencana status
/// (mode Overview) atau tombol pensil edit foto (mode Edit Profil).
class ProfileCoverAvatarHeader extends StatelessWidget {
  const ProfileCoverAvatarHeader({
    super.key,
    required this.heroTag,
    required this.displayName,
    this.photoAsset = 'assets/images/santri_abdullah.jpg',
    this.photoUrl,
    this.isFullBleed = true,
    this.showBackOnCover = false,
    this.onBack,
    this.statusBadgeText,
    this.onTapEditPhoto,
  });

  final String heroTag;
  final String displayName;
  final String photoAsset;
  final String? photoUrl;
  final bool isFullBleed;
  final bool showBackOnCover;
  final VoidCallback? onBack;
  final String? statusBadgeText;
  final VoidCallback? onTapEditPhoto;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final topPad = MediaQuery.of(context).padding.top;
    final ringBg = isDark ? AppColors.canvasDark : AppColors.canvasMobile;
    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final coverHeight = isFullBleed ? topPad + 136 : 114.0;
    const double avatarSize = 100;

    return Column(
      children: [
        Stack(
          alignment: Alignment.bottomCenter,
          clipBehavior: Clip.none,
          children: [
            Container(
              height: coverHeight,
              margin: isFullBleed
                  ? EdgeInsets.zero
                  : const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
              decoration: BoxDecoration(
                borderRadius: isFullBleed
                    ? BorderRadius.zero
                    : BorderRadius.circular(18),
                gradient: AppColors.headerEmeraldGradient,
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/images/school_cover_banner.jpg',
                    fit: BoxFit.cover,
                    gaplessPlayback: true,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.24),
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.26),
                        ],
                      ),
                    ),
                  ),
                  if (showBackOnCover)
                    Positioned(
                      top: topPad + 10,
                      left: AppSpacing.s16,
                      child: Tooltip(
                        message: 'Kembali',
                        child: Material(
                          color: Colors.white.withValues(alpha: 0.90),
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: onBack ?? () => Navigator.pop(context),
                            child: const SizedBox(
                              width: 38,
                              height: 38,
                              child: Icon(
                                Icons.arrow_back_rounded,
                                size: 19,
                                color: AppColors.neutral900,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (onTapEditPhoto != null)
                    Positioned(
                      right: 10,
                      bottom: 10,
                      child: Material(
                        color: Colors.white.withValues(alpha: 0.92),
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: onTapEditPhoto,
                          child: const SizedBox(
                            width: 32,
                            height: 32,
                            child: Icon(
                              Icons.photo_camera_outlined,
                              size: 16,
                              color: AppColors.brandPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Positioned(
              bottom: -(avatarSize / 2),
              child: GestureDetector(
                onTap: onTapEditPhoto,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.bottomCenter,
                  children: [
                    Hero(
                      tag: heroTag,
                      child: Container(
                        width: avatarSize,
                        height: avatarSize,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: ringBg,
                          boxShadow: AppSpacing.elevation2,
                        ),
                        child: ClipOval(
                          child: StudentPhotoImage(
                            photoAsset: photoAsset,
                            photoUrl: photoUrl,
                            cacheWidth: 280,
                          ),
                        ),
                      ),
                    ),
                    if (statusBadgeText != null && statusBadgeText!.isNotEmpty)
                      Positioned(
                        bottom: -8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.brandPrimary,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: ringBg, width: 2),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.verified_rounded,
                                size: 12,
                                color: AppColors.brandAccentYellow,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                statusBadgeText!,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (onTapEditPhoto != null)
                      Positioned(
                        right: 2,
                        bottom: 4,
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: AppColors.brandPrimary,
                            shape: BoxShape.circle,
                            border: Border.all(color: ringBg, width: 2),
                          ),
                          child: const Icon(
                            Icons.edit_rounded,
                            size: 14,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: statusBadgeText != null ? 62 : 58),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
          child: Text(
            displayName.toUpperCase(),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.h1.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
              color: titleColor,
            ),
          ),
        ),
      ],
    );
  }
}

/// Chip kategori kecil di bawah nama pada halaman Detail Profil.
class ProfileTagChip extends StatelessWidget {
  const ProfileTagChip({
    super.key,
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isDark
              ? AppColors.hairlineDark
              : AppColors.neutral200.withValues(alpha: 0.72),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: isDark ? AppColors.brandAccentYellow : AppColors.brandPrimary,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color:
                    isDark ? AppColors.textDarkPrimary : AppColors.neutral700,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu statistik 3 kolom bersih dengan pemisah vertikal tipis.
class ProfileThreeStatStrip extends StatelessWidget {
  const ProfileThreeStatStrip({
    super.key,
    required this.stats,
  });

  final List<({String value, String label})> stats;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.surfaceDark : Colors.white;
    final borderColor = isDark
        ? AppColors.hairlineDark
        : AppColors.neutral200.withValues(alpha: 0.72);
    final valColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final labelColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
        boxShadow: isDark ? const [] : AppSpacing.elevation1,
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            for (var i = 0; i < stats.length; i++) ...[
              if (i > 0) VerticalDivider(color: borderColor, width: 1),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        stats[i].value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: valColor,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        stats[i].label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: labelColor,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Banner sorotan di layar Pengaturan Akun (mirip promo card hijau di referensi).
class SettingsHighlightBanner extends StatelessWidget {
  const SettingsHighlightBanner({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TactilePress(
      onTap: onTap,
      borderRadius: 16,
      child: Container(
        height: 92,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Color(0xFF3E6837),
              Color(0xFF0E6846),
            ],
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/images/banner_slide_2.jpg',
                fit: BoxFit.cover,
                alignment: Alignment.centerRight,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Colors.black.withValues(alpha: 0.34),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.68],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 110, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.brandAccentYellow,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.92),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      height: 1.25,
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
}

/// Kelompok kartu pengaturan bergaya My Settings dengan judul di luar kartu.
class SettingsSectionGroup extends StatelessWidget {
  const SettingsSectionGroup({
    super.key,
    required this.title,
    required this.rows,
  });

  final String title;
  final List<SettingsMenuRow> rows;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final cardBg = isDark ? AppColors.surfaceDark : Colors.white;
    final borderColor = isDark
        ? AppColors.hairlineDark
        : AppColors.neutral200.withValues(alpha: 0.72);
    final dividerColor = isDark ? AppColors.hairlineDark : AppColors.hairline;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: AppSpacing.s8),
          child: Text(
            title,
            style: AppTypography.title.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: titleColor,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: borderColor),
            boxShadow: isDark ? const [] : AppSpacing.elevation1,
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) Divider(color: dividerColor, height: 1),
                rows[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Baris menu tunggal di dalam `SettingsSectionGroup` (mendukung chevron atau Switch inline).
class SettingsMenuRow extends StatelessWidget {
  const SettingsMenuRow({
    super.key,
    required this.icon,
    required this.label,
    this.trailingText,
    this.switchValue,
    this.onSwitchChanged,
    this.onTap,
    this.isDestructive = false,
  });

  final IconData icon;
  final String label;
  final String? trailingText;
  final bool? switchValue;
  final ValueChanged<bool>? onSwitchChanged;
  final VoidCallback? onTap;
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
      onTap: onSwitchChanged != null && switchValue != null
          ? () => onSwitchChanged!(!switchValue!)
          : onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: switchValue != null ? 8 : 14,
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: iconColor),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.title.copyWith(
                  color: textColor,
                  fontSize: 13.8,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (switchValue != null && onSwitchChanged != null)
              Switch(
                value: switchValue!,
                activeThumbColor: isDark
                    ? AppColors.brandAccentYellow
                    : AppColors.brandPrimary,
                onChanged: onSwitchChanged,
              )
            else ...[
              if (trailingText != null) ...[
                const SizedBox(width: AppSpacing.s8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 132),
                  child: Text(
                    trailingText!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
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
          ],
        ),
      ),
    );
  }
}
