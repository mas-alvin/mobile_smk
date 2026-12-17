import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';

/// Pembungkus animasi masuk halus (Unslop motion: fade + rise 8px, Curves.easeOutCubic).
class SmoothEntrance extends StatefulWidget {
  const SmoothEntrance({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 240),
    this.offsetY = 8,
  });

  final Widget child;
  final Duration duration;
  final double offsetY;

  @override
  State<SmoothEntrance> createState() => _SmoothEntranceState();
}

class _SmoothEntranceState extends State<SmoothEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _opacity = curved;
    _slide = Tween<Offset>(
      begin: Offset(0, widget.offsetY / 100),
      end: Offset.zero,
    ).animate(curved);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _slide,
        child: widget.child,
      ),
    );
  }
}

/// Respons tekan halus (scale 0.98) tanpa pantulan berlebih.
class TactilePress extends StatefulWidget {
  const TactilePress({
    super.key,
    required this.child,
    this.onTap,
    this.borderRadius = AppSpacing.radiusCard,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double borderRadius;

  @override
  State<TactilePress> createState() => _TactilePressState();
}

class _TactilePressState extends State<TactilePress> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown:
          widget.onTap != null ? (_) => setState(() => _pressed = true) : null,
      onTapUp:
          widget.onTap != null ? (_) => setState(() => _pressed = false) : null,
      onTapCancel:
          widget.onTap != null ? () => setState(() => _pressed = false) : null,
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          child: widget.child,
        ),
      ),
    );
  }
}

/// Header gradasi Hijau Zamrud & sorot hangat Kuning AMT sesuai gambar referensi,
/// dengan sudut kiri-bawah & kanan-bawah membulat (tanpa ikon hamburger menu).
class SmkRoundedHeader extends StatelessWidget {
  const SmkRoundedHeader({
    super.key,
    required this.child,
    this.padding,
    this.bottomRadius = 28,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double bottomRadius;

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    return ClipRRect(
      borderRadius: BorderRadius.vertical(
        bottom: Radius.circular(bottomRadius),
      ),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: AppColors.headerEmeraldGradient,
        ),
        child: Stack(
          children: [
            // Pendar halus kuning emas AMT di kanan atas seperti atmosfer logo AMT
            Positioned(
              top: -40,
              right: -36,
              child: Container(
                width: 176,
                height: 176,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.brandAccentYellow.withValues(alpha: 0.22),
                      AppColors.brandAccentYellow.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: padding ??
                  EdgeInsets.only(
                    top: topPad + AppSpacing.s12,
                    left: AppSpacing.s16,
                    right: AppSpacing.s16,
                    bottom: AppSpacing.s20,
                  ),
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}
