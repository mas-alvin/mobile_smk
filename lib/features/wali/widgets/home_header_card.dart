import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_decorations.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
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
      bottomRadius: AppSpacing.radiusHeaderBottom,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + AppSpacing.s12,
        left: AppSpacing.s16,
        right: AppSpacing.s16,
        bottom: 100,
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

/// Header beranda Portal Guru, Staf, & Admin — menyelaraskan komposisi header Siswa
/// (`Assalamualaikum`, nama, sub-peran, tombol keluar, & 2 aksi cepat di header melengkung).
class PortalHomeHeaderSection extends StatelessWidget {
  const PortalHomeHeaderSection({
    super.key,
    required this.fullName,
    required this.subtitle,
    this.roleBadges = const [],
    required this.onTapSignOut,
    required this.primaryActionLabel,
    required this.primaryActionIcon,
    required this.onTapPrimaryAction,
    required this.secondaryActionLabel,
    required this.secondaryActionIcon,
    required this.onTapSecondaryAction,
  });

  final String fullName;
  final String subtitle;
  final List<String> roleBadges;
  final VoidCallback onTapSignOut;
  final String primaryActionLabel;
  final IconData primaryActionIcon;
  final VoidCallback onTapPrimaryAction;
  final String secondaryActionLabel;
  final IconData secondaryActionIcon;
  final VoidCallback onTapSecondaryAction;

  @override
  Widget build(BuildContext context) {
    return SmkRoundedHeader(
      bottomRadius: AppSpacing.radiusHeaderBottom,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + AppSpacing.s12,
        left: AppSpacing.s16,
        right: AppSpacing.s16,
        bottom: 100,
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
                      fullName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (subtitle.trim().isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.brandAccentYellow
                              .withValues(alpha: 0.92),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (roleBadges.isNotEmpty) ...[
                const SizedBox(width: AppSpacing.s8),
                Flexible(
                  flex: 0,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 112),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusChip),
                        border: Border.all(
                          color: AppColors.brandAccentYellow
                              .withValues(alpha: 0.35),
                        ),
                      ),
                      child: Text(
                        roleBadges.first,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.brandAccentYellow,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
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
                child: TactilePress(
                  onTap: onTapPrimaryAction,
                  borderRadius: 999,
                  child: DarkGlassPillButton(
                    label: primaryActionLabel,
                    icon: primaryActionIcon,
                    onTap: onTapPrimaryAction,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: TactilePress(
                  onTap: onTapSecondaryAction,
                  borderRadius: 999,
                  child: AmtYellowPillButton(
                    label: secondaryActionLabel,
                    icon: secondaryActionIcon,
                    onTap: onTapSecondaryAction,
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

    return _SmkIdCardFrame(
      heroTag: 'home-student-photo',
      cardTitle: 'KARTU TANDA PELAJAR',
      subHeader: '${student.institutionName} • ${student.institutionAddress}',
      badgeText: student.jurusanCode,
      watermarkIcon: Icons.school_outlined,
      fullName: student.name,
      photoAsset: student.photoAsset,
      photoUrl: student.photoUrl,
      labelWidth: 52,
      fields: [
        (label: 'NISN', value: student.nisn),
        (label: 'Kelas', value: '${student.rombel} (${student.unitLabel})'),
        (label: 'Jurusan', value: student.jurusan),
        (label: 'TTL', value: student.birthPlaceDate),
      ],
      footerLeft: 'ID Kartu: $rfidText',
      footerRight: 'Berlaku s.d. ${student.berlakuSd}',
      onTap: onTap,
    );
  }
}

/// Kartu Identitas resmi untuk Guru, Staf, & Admin — desain dan pas foto 3x4 identik dengan
/// Kartu Tanda Pelajar, dan langsung membuka halaman Edit Biodata saat diketuk.
class SmkPersonnelIdCard extends StatelessWidget {
  const SmkPersonnelIdCard({
    super.key,
    required this.heroTag,
    required this.cardTitle,
    required this.institutionName,
    required this.institutionSubtitle,
    required this.unitBadge,
    required this.fullName,
    this.photoUrl,
    required this.fields,
    required this.rfidUid,
    required this.footerRight,
    this.watermarkIcon = Icons.badge_outlined,
    this.onTap,
  });

  final String heroTag;
  final String cardTitle;
  final String institutionName;
  final String institutionSubtitle;
  final String unitBadge;
  final String fullName;
  final String? photoUrl;
  final List<({String label, String value})> fields;
  final String rfidUid;
  final String footerRight;
  final IconData watermarkIcon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final rfidText = rfidUid.trim().isEmpty ||
            rfidUid == '-' ||
            rfidUid == 'BELUM-TAUT'
        ? 'Belum Taut'
        : rfidUid;

    return _SmkIdCardFrame(
      heroTag: heroTag,
      cardTitle: cardTitle,
      subHeader: institutionSubtitle.trim().isEmpty
          ? institutionName
          : '$institutionName • $institutionSubtitle',
      badgeText: unitBadge,
      watermarkIcon: watermarkIcon,
      fullName: fullName,
      photoAsset: null,
      photoUrl: photoUrl,
      labelWidth: 62,
      fields: fields,
      footerLeft: 'ID Kartu: $rfidText',
      footerRight: footerRight,
      onTap: onTap,
    );
  }
}

class _SmkIdCardFrame extends StatelessWidget {
  const _SmkIdCardFrame({
    required this.heroTag,
    required this.cardTitle,
    required this.subHeader,
    required this.badgeText,
    required this.watermarkIcon,
    required this.fullName,
    this.photoAsset,
    this.photoUrl,
    required this.labelWidth,
    required this.fields,
    required this.footerLeft,
    required this.footerRight,
    this.onTap,
  });

  final String heroTag;
  final String cardTitle;
  final String subHeader;
  final String badgeText;
  final IconData watermarkIcon;
  final String fullName;
  final String? photoAsset;
  final String? photoUrl;
  final double labelWidth;
  final List<({String label, String value})> fields;
  final String footerLeft;
  final String footerRight;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return TactilePress(
      onTap: onTap,
      borderRadius: AppSpacing.radiusCardLarge,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSpacing.radiusCardLarge),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF146546),
              Color(0xFF0A4731),
              Color(0xFF072D20),
            ],
            stops: [0.0, 0.55, 1.0],
          ),
          border: Border.all(
            color: AppColors.brandAccentYellow.withValues(alpha: 0.42),
            width: 1.0,
          ),
          boxShadow: AppSpacing.elevation2,
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned(
              right: -18,
              bottom: 18,
              child: Icon(
                watermarkIcon,
                size: 110,
                color: Colors.white.withValues(alpha: 0.045),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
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
                            Text(
                              cardTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.brandAccentYellow,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.8,
                              ),
                            ),
                            Text(
                              subHeader,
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
                        label: badgeText,
                        textColor: AppColors.brandDarkPine,
                        backgroundColor: AppColors.brandAccentYellow,
                        isMono: true,
                      ),
                    ],
                  ),
                ),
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
                        tag: heroTag,
                        child: Container(
                          width: 72,
                          height: 96,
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
                              photoAsset: photoAsset ??
                                  'assets/images/santri_abdullah.jpg',
                              photoUrl: photoUrl,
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
                              fullName,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w600,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 8),
                            for (var i = 0; i < fields.length; i++) ...[
                              if (i > 0) const SizedBox(height: 3.5),
                              _IdFieldLine(
                                label: fields[i].label,
                                value: fields[i].value,
                                labelWidth: labelWidth,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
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
                          footerLeft,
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
                      const SizedBox(width: AppSpacing.s8),
                      Flexible(
                        child: Text(
                          footerRight,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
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

/// Strip ringkas status kehadiran / operasional hari ini yang seragam untuk Siswa, Guru, Staf, & Admin.
class TodayGateStatusStrip extends StatelessWidget {
  const TodayGateStatusStrip({
    super.key,
    required this.isPositive,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.isDark,
    required this.onTap,
    this.positiveIcon = Icons.verified_user_outlined,
    this.neutralIcon = Icons.schedule_outlined,
    this.positiveColor = AppColors.success,
    this.neutralColor = AppColors.warning,
  });

  final bool isPositive;
  final String title;
  final String subtitle;
  final String actionLabel;
  final bool isDark;
  final VoidCallback onTap;
  final IconData positiveIcon;
  final IconData neutralIcon;
  final Color positiveColor;
  final Color neutralColor;

  @override
  Widget build(BuildContext context) {
    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;
    final tone = isPositive ? positiveColor : neutralColor;
    final toneBg = isPositive ? AppColors.successBg : AppColors.warningBg;

    return TactilePress(
      onTap: onTap,
      borderRadius: AppSpacing.radiusCard,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: isPositive
            ? AppDecorations.cleanCard(isDark: isDark)
            : AppDecorations.softTintedCard(accent: tone, isDark: isDark),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: isDark ? tone.withValues(alpha: 0.22) : toneBg,
                borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
              ),
              child: Icon(
                isPositive ? positiveIcon : neutralIcon,
                size: 19,
                color: isDark ? AppColors.brandAccentYellow : tone,
              ),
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
                      fontSize: 13.5,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(
                      color: subColor,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            Text(
              actionLabel,
              style: AppTypography.label.copyWith(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.brandAccentYellow : tone,
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: isDark ? AppColors.brandAccentYellow : tone,
            ),
          ],
        ),
      ),
    );
  }
}

class _IdFieldLine extends StatelessWidget {
  const _IdFieldLine({
    required this.label,
    required this.value,
    this.labelWidth = 52,
  });

  final String label;
  final String value;
  final double labelWidth;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: labelWidth,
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
