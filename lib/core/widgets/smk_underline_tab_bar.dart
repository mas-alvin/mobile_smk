import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';

/// Tab bar standar bergaris bawah (mengikuti gaya Biodata | Wali & Kontak | Akademik).
/// Mendukung mode menyatu di dalam header hijau (`onDarkHeader = true`) maupun latar terang/gelap biasa.
class SmkUnderlineTabBar extends StatelessWidget {
  const SmkUnderlineTabBar({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
    this.onDarkHeader = false,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final bool onDarkHeader;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = onDarkHeader
        ? Colors.transparent
        : (isDark ? AppColors.surfaceDark : AppColors.surfaceCard);
    final activeColor = onDarkHeader
        ? AppColors.brandAccentYellow
        : (isDark ? AppColors.brandAccentYellow : AppColors.brandPrimary);
    final mutedColor = onDarkHeader
        ? Colors.white.withValues(alpha: 0.72)
        : (isDark ? AppColors.textDarkSecondary : AppColors.neutral500);
    final inactiveLineColor = onDarkHeader
        ? Colors.white.withValues(alpha: 0.16)
        : (isDark ? AppColors.hairlineDark : AppColors.neutral200);

    return Container(
      width: double.infinity,
      color: bgColor,
      padding: EdgeInsets.fromLTRB(
        onDarkHeader ? 0 : AppSpacing.s16,
        AppSpacing.s4,
        onDarkHeader ? 0 : AppSpacing.s16,
        0,
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: InkWell(
                onTap: () => onChanged(i),
                borderRadius: BorderRadius.circular(8),
                splashColor: onDarkHeader
                    ? Colors.white.withValues(alpha: 0.14)
                    : null,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 11,
                        horizontal: 4,
                      ),
                      child: Text(
                        labels[i],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: selectedIndex == i ? activeColor : mutedColor,
                          fontSize: 13.5,
                          fontWeight: selectedIndex == i
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOutCubic,
                      height: selectedIndex == i ? 2.5 : 1.0,
                      decoration: BoxDecoration(
                        color: selectedIndex == i
                            ? activeColor
                            : inactiveLineColor,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
