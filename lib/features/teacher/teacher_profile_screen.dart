import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/glass_surface.dart';
import 'package:mobile_smk/state/app_state.dart';

class TeacherProfileScreen extends StatelessWidget {
  const TeacherProfileScreen({super.key, required this.state});

  final AppState state;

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
          child: Column(
            children: [
              Container(
                width: 90,
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.brandPrimary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.brandAccentYellow.withValues(alpha: 0.7),
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  size: 48,
                  color: AppColors.brandPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.s12),
              Text('Akun Guru Smart SMK', style: AppTypography.h1.copyWith(fontSize: 19)),
              const SizedBox(height: 4),
              Text(
                'Sinkron terakhir: ${state.lastSyncedAt}',
                style: AppTypography.caption,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s16),
        GlassContainer(
          padding: EdgeInsets.zero,
          borderRadius: 20,
          fillColor: Colors.white.withValues(alpha: 0.82),
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.edit_outlined, color: AppColors.brandPrimary),
                title: const Text('Edit Biodata & Profil Guru'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Form edit biodata guru siap disambungkan ke API.'),
                    ),
                  );
                },
              ),
              const Divider(color: AppColors.hairline, height: 1),
              ListTile(
                leading: const Icon(Icons.logout_rounded, color: AppColors.danger),
                title: const Text(
                  'Keluar dari Akun Guru',
                  style: TextStyle(color: AppColors.danger),
                ),
                onTap: state.signOut,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
