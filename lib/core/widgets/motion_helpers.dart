import 'package:animations/animations.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';

/// Extension animasi masuk bertahap (staggered fade + slide, 180-320ms, GPU-friendly).
extension StaggeredWidgetAnimation on Widget {
  Widget animateStaggered(
    int index, {
    int baseDelayMs = 45,
    int maxDelayMs = 300,
  }) {
    final delayMs = (index * baseDelayMs).clamp(0, maxDelayMs);
    return RepaintBoundary(
      child: animate(delay: Duration(milliseconds: delayMs))
          .fadeIn(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
          )
          .slideY(
            begin: 0.05,
            end: 0,
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
          ),
    );
  }
}

/// Rute perpindahan halaman halus menggunakan SharedAxisTransition (fade + subtle horizontal slide).
class SmoothPageRoute<T> extends PageRouteBuilder<T> {
  SmoothPageRoute({
    required WidgetBuilder builder,
    SharedAxisTransitionType transitionType =
        SharedAxisTransitionType.horizontal,
  }) : super(
          transitionDuration: const Duration(milliseconds: 260),
          reverseTransitionDuration: const Duration(milliseconds: 220),
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionsBuilder:
              (context, animation, secondaryAnimation, child) {
            return SharedAxisTransition(
              animation: animation,
              secondaryAnimation: secondaryAnimation,
              transitionType: transitionType,
              fillColor: Theme.of(context).scaffoldBackgroundColor,
              child: child,
            );
          },
        );
}

/// Pembungkus animasi masuk halus (fade + slide ringan 180-280ms).
class SmoothEntrance extends StatelessWidget {
  const SmoothEntrance({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 240),
    this.offsetY = 6,
    this.delay = Duration.zero,
  });

  final Widget child;
  final Duration duration;
  final double offsetY;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: child
          .animate(delay: delay)
          .fadeIn(duration: duration, curve: Curves.easeOutCubic)
          .slideY(
            begin: offsetY / 100,
            end: 0,
            duration: duration,
            curve: Curves.easeOutCubic,
          ),
    );
  }
}

/// Respons tekan halus (scale 0.96 saat ditekan, durasi 150ms) + dukungan state nonaktif (`enabled`).
class TactilePress extends StatefulWidget {
  const TactilePress({
    super.key,
    required this.child,
    this.onTap,
    this.enabled = true,
    this.borderRadius = AppSpacing.radiusCard,
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool enabled;
  final double borderRadius;

  @override
  State<TactilePress> createState() => _TactilePressState();
}

class _TactilePressState extends State<TactilePress> {
  bool _pressed = false;

  bool get _isInteractive => widget.enabled && widget.onTap != null;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: widget.enabled ? 1.0 : 0.55,
      duration: const Duration(milliseconds: 160),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown:
            _isInteractive ? (_) => setState(() => _pressed = true) : null,
        onTapUp:
            _isInteractive ? (_) => setState(() => _pressed = false) : null,
        onTapCancel:
            _isInteractive ? () => setState(() => _pressed = false) : null,
        onTap: _isInteractive ? widget.onTap : null,
        child: AnimatedScale(
          scale: _pressed ? 0.96 : 1.0,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOutCubic,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Header gradasi Hijau Zamrud & sorot hangat Kuning AMT (default rata `bottomRadius = 0`).
class SmkRoundedHeader extends StatelessWidget {
  const SmkRoundedHeader({
    super.key,
    required this.child,
    this.padding,
    this.bottomRadius = 0,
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
                      AppColors.brandAccentYellow.withValues(alpha: 0.13),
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
