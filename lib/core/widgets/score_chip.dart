import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';

/// Badge nilai akademik dengan warna berdasarkan skala huruf (A hijau, B biru, C kuning, D/E merah).
class ScoreChip extends StatelessWidget {
  const ScoreChip({
    super.key,
    required this.scoreText,
    required this.gradeLetter,
  });

  final String scoreText;
  final String gradeLetter;

  @override
  Widget build(BuildContext context) {
    final normalized = gradeLetter.trim().toUpperCase();
    final palette = switch (normalized.isEmpty ? 'B' : normalized[0]) {
      'A' => (fg: AppColors.success, bg: AppColors.successBg),
      'B' => (fg: AppColors.info, bg: AppColors.infoBg),
      'C' => (fg: AppColors.warning, bg: AppColors.warningBg),
      _ => (fg: AppColors.danger, bg: AppColors.dangerBg),
    };

    return Semantics(
      label: 'Nilai $scoreText predikat $gradeLetter',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: palette.bg,
          borderRadius: BorderRadius.circular(AppSpacing.radiusBadge),
        ),
        child: Text(
          '$scoreText ($gradeLetter)',
          style: AppTypography.mono.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: palette.fg,
          ),
        ),
      ),
    );
  }
}
