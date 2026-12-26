import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/widgets/glass_surface.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/features/wali/adzan_schedule_screen.dart';
import 'package:mobile_smk/features/wali/qibla_compass_screen.dart';
import 'package:mobile_smk/features/wali/widgets/home_permission_sheet.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Grid Akses Cepat 2x3 dengan TactilePress & SmoothPageRoute.
class HomeQuickActions extends StatelessWidget {
  const HomeQuickActions({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headerColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Akses Cepat',
          style: TextStyle(
            color: headerColor,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.s12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _QuickGlassTile(
                  icon: Icons.assignment_outlined,
                  label: 'Ajukan Izin',
                  accentYellow: true,
                  onTap: () => showAjukanIzinSheet(context, state),
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: _QuickGlassTile(
                  icon: Icons.school_outlined,
                  label: 'Nilai Rapor',
                  onTap: () => state.openAcademicSubTab(0),
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: _QuickGlassTile(
                  icon: Icons.schedule_outlined,
                  label: 'Jadwal',
                  onTap: () => state.openAcademicSubTab(1),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s8),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _QuickGlassTile(
                  icon: Icons.calendar_month_outlined,
                  label: 'Kalender',
                  onTap: () => state.openAcademicSubTab(2),
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: _QuickGlassTile(
                  icon: Icons.explore_outlined,
                  label: 'Kompas',
                  onTap: () => Navigator.of(context).push(
                    SmoothPageRoute<void>(
                      builder: (_) => const QiblaCompassScreen(),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: _QuickGlassTile(
                  icon: Icons.mosque_outlined,
                  label: 'Waktu Azan',
                  onTap: () => Navigator.of(context).push(
                    SmoothPageRoute<void>(
                      builder: (_) => const AdzanScheduleScreen(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickGlassTile extends StatelessWidget {
  const _QuickGlassTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.accentYellow = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool accentYellow;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;

    return TactilePress(
      onTap: onTap,
      borderRadius: AppSpacing.radiusCard,
      child: GlassContainer(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.s12,
          horizontal: AppSpacing.s8,
        ),
        borderRadius: AppSpacing.radiusCard,
        fillColor: Colors.white.withValues(alpha: 0.80),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: accentYellow
                      ? AppColors.amtYellowGradient
                      : LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: isDark
                              ? [
                                  AppColors.surfaceElevatedDark,
                                  AppColors.brandPrimary,
                                ]
                              : [
                                  AppColors.brandSoft,
                                  AppColors.brandSoftAccent,
                                ],
                        ),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Icon(
                  icon,
                  size: 20,
                  color: accentYellow
                      ? AppColors.brandDarkPine
                      : (isDark
                          ? AppColors.brandAccentYellow
                          : AppColors.brandPrimary),
                ),
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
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
    );
  }
}
