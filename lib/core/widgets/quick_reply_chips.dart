import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';

/// Baris chip balasan cepat scrollable horizontal dengan indikator gradien kanan
/// dan chip "Lainnya" di akhir jika terdapat pilihan tambahan.
class QuickReplyChips extends StatelessWidget {
  const QuickReplyChips({
    super.key,
    required this.options,
    required this.onSelect,
    this.onMoreTap,
  });

  final List<String> options;
  final ValueChanged<String> onSelect;
  final VoidCallback? onMoreTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.only(right: 28),
          child: Row(
            children: [
              for (final option in options)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.s8),
                  child: _ReplyChipButton(
                    label: option,
                    onTap: () => onSelect(option),
                  ),
                ),
              if (onMoreTap != null)
                _ReplyChipButton(
                  label: 'Lainnya',
                  isSecondary: true,
                  onTap: onMoreTap!,
                ),
            ],
          ),
        ),
        Positioned(
          top: 0,
          bottom: 0,
          right: 0,
          width: 24,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    AppColors.surfaceCard.withValues(alpha: 0.0),
                    AppColors.surfaceCard,
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ReplyChipButton extends StatelessWidget {
  const _ReplyChipButton({
    required this.label,
    required this.onTap,
    this.isSecondary = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool isSecondary;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
      child: Center(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusChip),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isSecondary ? AppColors.brandSoft : AppColors.neutral50,
              borderRadius: BorderRadius.circular(AppSpacing.radiusChip),
              border: Border.all(
                color: isSecondary
                    ? AppColors.brandPrimary.withValues(alpha: 0.35)
                    : AppColors.neutral200,
              ),
            ),
            child: Text(
              label,
              style: AppTypography.label.copyWith(
                color: isSecondary
                    ? AppColors.brandPrimary
                    : AppColors.neutral900,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
