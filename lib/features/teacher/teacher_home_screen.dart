import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/glass_surface.dart';
import 'package:mobile_smk/state/app_state.dart';

class TeacherHomeScreen extends StatelessWidget {
  const TeacherHomeScreen({
    super.key,
    required this.state,
    this.onOpenJournal,
    this.onOpenProfile,
  });

  final AppState state;
  final VoidCallback? onOpenJournal;
  final VoidCallback? onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.s16,
        topPad + AppSpacing.s16,
        AppSpacing.s16,
        108,
      ),
      children: [
        GlassContainer(
          padding: const EdgeInsets.all(AppSpacing.s20),
          borderRadius: 24,
          fillColor: Colors.white.withValues(alpha: 0.85),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.brandPrimary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.school_rounded,
                  color: AppColors.brandPrimary,
                  size: 28,
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Portal Guru Smart SMK', style: AppTypography.h2),
                    const SizedBox(height: 2),
                    Text(
                      'Kelola jadwal mengajar, absensi jurnal, dan label siswa.',
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s16),
        Row(
          children: [
            Expanded(
              child: _QuickStatCard(
                label: 'Jadwal Aktif',
                value: '${state.weeklySchedule.length}',
                icon: Icons.calendar_today_rounded,
                color: AppColors.brandPrimary,
              ),
            ),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: _QuickStatCard(
                label: 'Sinkron Terakhir',
                value: state.lastSyncedAt,
                icon: Icons.sync_rounded,
                color: AppColors.info,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s16),
        GlassContainer(
          padding: const EdgeInsets.all(AppSpacing.s16),
          borderRadius: 20,
          fillColor: Colors.white.withValues(alpha: 0.82),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Aksi Cepat Guru', style: AppTypography.label),
              const SizedBox(height: AppSpacing.s12),
              ElevatedButton.icon(
                onPressed: onOpenJournal,
                icon: const Icon(Icons.fact_check_outlined, size: 18),
                label: const Text('Buka Absensi & Jurnal Mapel'),
              ),
              const SizedBox(height: AppSpacing.s8),
              OutlinedButton.icon(
                onPressed: onOpenProfile,
                icon: const Icon(Icons.person_outline_rounded, size: 18),
                label: const Text('Profil & Edit Biodata Guru'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickStatCard extends StatelessWidget {
  const _QuickStatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      padding: const EdgeInsets.all(AppSpacing.s16),
      borderRadius: 18,
      fillColor: Colors.white.withValues(alpha: 0.82),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: AppSpacing.s8),
          Text(value, style: AppTypography.h2.copyWith(fontSize: 16)),
          const SizedBox(height: 2),
          Text(label, style: AppTypography.caption),
        ],
      ),
    );
  }
}
