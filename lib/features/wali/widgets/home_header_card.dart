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

/// Kartu Pelajar Digital 3×4 foto profil dengan animasi tekan & transisi Hero ke Biodata.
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
    return TactilePress(
      onTap: onTap,
      borderRadius: 22,
      child: Container(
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
                      Hero(
                        tag: 'home-student-photo',
                        child: Container(
                          width: 72,
                          height: 96, // rasio presisi 3x4
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: Colors.white,
                            border: Border.all(
                              color: AppColors.brandAccentYellow
                                  .withValues(alpha: 0.85),
                              width: 1.5,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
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
                                fontSize: 17.5,
                                fontWeight: FontWeight.w600,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${student.rombel} • ${student.jurusan}',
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
                                _MiniCardChip(
                                  label: 'Rapor ${student.gpa}',
                                  yellowAccent: false,
                                ),
                                _MiniCardChip(
                                  label:
                                      'Prestasi +${student.achievementPoints}',
                                  yellowAccent: true,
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
      ),
    );
  }
}

class _MiniCardChip extends StatelessWidget {
  const _MiniCardChip({required this.label, required this.yellowAccent});

  final String label;
  final bool yellowAccent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: yellowAccent
            ? AppColors.brandAccentYellow.withValues(alpha: 0.18)
            : Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: yellowAccent
              ? AppColors.brandAccentYellow.withValues(alpha: 0.45)
              : Colors.white.withValues(alpha: 0.24),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: yellowAccent ? AppColors.brandAccentYellow : Colors.white,
          fontSize: 11,
          fontWeight: yellowAccent ? FontWeight.w600 : FontWeight.w500,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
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
