import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';

/// Gaya visual ikon Akses Cepat agar tiap item tampil unik dan langsung dikenali.
enum QuickActionStyle { solidGradient, cleanOutlined, softTinted }

/// Model item menu Akses Cepat multi-warna bergaya modern.
class QuickActionItem {
  const QuickActionItem({
    required this.icon,
    required this.label,
    required this.accentColor,
    required this.onTap,
    this.secondaryColor,
    this.badgeText,
    this.badgeColor,
    this.style = QuickActionStyle.cleanOutlined,
    this.topRightDotColor,
  });

  final IconData icon;
  final String label;
  final Color accentColor;
  final Color? secondaryColor;
  final String? badgeText;
  final Color? badgeColor;
  final QuickActionStyle style;
  final Color? topRightDotColor;
  final VoidCallback onTap;
}

/// Kartu Akses Cepat horizontal multi-warna dengan ~5 menu terlihat penuh,
/// item ke-6 mengintip di kanan, dan indikator kapsul scroll di bagian bawah tengah.
class ColorfulQuickActionsCard extends StatefulWidget {
  const ColorfulQuickActionsCard({
    super.key,
    required this.items,
  });

  final List<QuickActionItem> items;

  @override
  State<ColorfulQuickActionsCard> createState() =>
      _ColorfulQuickActionsCardState();
}

class _ColorfulQuickActionsCardState extends State<ColorfulQuickActionsCard> {
  final ScrollController _scrollController = ScrollController();
  double _scrollProgress = 0.0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final max = _scrollController.position.maxScrollExtent;
    final next = max <= 0
        ? 0.0
        : (_scrollController.offset / max).clamp(0.0, 1.0);
    if ((next - _scrollProgress).abs() > 0.01) {
      setState(() => _scrollProgress = next);
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.surfaceDark : Colors.white;
    final borderColor = isDark
        ? AppColors.hairlineDark
        : AppColors.neutral200.withValues(alpha: 0.72);
    final labelColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
        boxShadow: isDark ? const [] : AppSpacing.elevation1,
      ),
      padding: const EdgeInsets.only(top: 14, bottom: 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              // Tampilkan 5 item penuh + item ke-6 mengintip di sisi kanan layar
              final itemWidth =
                  ((constraints.maxWidth - 20) / 5.35).clamp(62.0, 76.0);

              return SizedBox(
                height: 102,
                child: ListView.separated(
                  controller: _scrollController,
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  itemCount: widget.items.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 4),
                  itemBuilder: (context, index) {
                    final item = widget.items[index];
                    return SizedBox(
                      width: itemWidth,
                      child: _QuickActionTile(
                        item: item,
                        labelColor: labelColor,
                        isDark: isDark,
                      ),
                    );
                  },
                ),
              );
            },
          ),
          const SizedBox(height: 6),
          _ScrollPillIndicator(
            progress: _scrollProgress,
            isDark: isDark,
          ),
        ],
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.item,
    required this.labelColor,
    required this.isDark,
  });

  final QuickActionItem item;
  final Color labelColor;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final squircle = switch (item.style) {
      QuickActionStyle.solidGradient => BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              item.accentColor,
              item.secondaryColor ?? item.accentColor,
            ],
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: item.accentColor.withValues(alpha: isDark ? 0.30 : 0.22),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
      QuickActionStyle.cleanOutlined => BoxDecoration(
          color: isDark ? AppColors.surfaceElevatedDark : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: item.accentColor.withValues(alpha: isDark ? 0.45 : 0.28),
            width: 1.3,
          ),
        ),
      QuickActionStyle.softTinted => BoxDecoration(
          color: item.accentColor.withValues(alpha: isDark ? 0.22 : 0.11),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: item.accentColor.withValues(alpha: isDark ? 0.46 : 0.26),
            width: 1.2,
          ),
        ),
    };

    final iconColor = item.style == QuickActionStyle.solidGradient
        ? Colors.white
        : (isDark
            ? (Color.lerp(item.accentColor, Colors.white, 0.30) ??
                item.accentColor)
            : item.accentColor);

    return TactilePress(
      onTap: item.onTap,
      borderRadius: 14,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          SizedBox(
            width: 56,
            height: 54,
            child: Stack(
              alignment: Alignment.topCenter,
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: squircle,
                  alignment: Alignment.center,
                  child: Icon(
                    item.icon,
                    size: 23,
                    color: iconColor,
                  ),
                ),
                if (item.topRightDotColor != null)
                  Positioned(
                    right: 2,
                    top: 1,
                    child: Container(
                      width: 11,
                      height: 11,
                      decoration: BoxDecoration(
                        color: item.topRightDotColor,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark
                              ? AppColors.surfaceDark
                              : Colors.white,
                          width: 1.6,
                        ),
                      ),
                    ),
                  ),
                if (item.badgeText != null && item.badgeText!.isNotEmpty)
                  Positioned(
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: item.badgeColor ?? const Color(0xFFB91C1C),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: isDark
                              ? AppColors.surfaceDark
                              : Colors.white,
                          width: 1.2,
                        ),
                      ),
                      child: Text(
                        item.badgeText!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.3,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 5),
          Text(
            item.label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: labelColor,
              fontSize: 11.2,
              fontWeight: FontWeight.w500,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _ScrollPillIndicator extends StatelessWidget {
  const _ScrollPillIndicator({
    required this.progress,
    required this.isDark,
  });

  final double progress;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    const double trackWidth = 36;
    const double thumbWidth = 18;
    const double height = 4.5;

    return Container(
      width: trackWidth,
      height: height,
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.hairlineDark
            : AppColors.neutral200.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Align(
        alignment: Alignment(-1 + (progress * 2), 0),
        child: Container(
          width: thumbWidth,
          height: height,
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.brandAccentYellow
                : const Color(0xFFEE4D2D),
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
    );
  }
}
