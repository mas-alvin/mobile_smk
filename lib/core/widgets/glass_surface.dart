import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';

/// Latar belakang mesh gradasi lembut Hijau Zamrud & Kuning AMT
/// agar efek transparansi Glassmorphism terlihat hidup di seluruh layar.
class GlassMeshBackdrop extends StatelessWidget {
  const GlassMeshBackdrop({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFE1F2E9),
                  Color(0xFFF7F9E4),
                  Color(0xFFE5F3EC),
                ],
              ),
            ),
          ),
        ),
        // Sorot lembut hijau zamrud AMT di sisi kanan atas
        Positioned(
          top: -72,
          right: -64,
          child: Container(
            width: 240,
            height: 240,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.brandEmerald.withValues(alpha: 0.22),
                  AppColors.brandEmerald.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ),
        // Sorot lembut kuning keemasan AMT di sisi kiri tengah-bawah
        Positioned(
          bottom: 120,
          left: -72,
          child: Container(
            width: 260,
            height: 260,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.brandAccentYellow.withValues(alpha: 0.28),
                  AppColors.brandAccentYellow.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

/// Kartu Glassmorphism transparan dengan efek blur latar (BackdropFilter),
/// border specular putih halus, dan opsi aksen garis kiri semantik.
class GlassContainer extends StatelessWidget {
  const GlassContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.s16),
    this.borderRadius = AppSpacing.radiusModal,
    this.blurSigma = 14,
    this.fillColor,
    this.borderColor,
    this.gradient,
    this.onTap,
    this.stripeColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double blurSigma;
  final Color? fillColor;
  final Color? borderColor;
  final Gradient? gradient;
  final VoidCallback? onTap;
  final Color? stripeColor;

  @override
  Widget build(BuildContext context) {
    final Widget content = Padding(
      padding: EdgeInsets.only(left: stripeColor != null ? 3 : 0),
      child: Padding(
        padding: padding,
        child: child,
      ),
    );

    final Widget inner = stripeColor == null
        ? content
        : Stack(
            children: [
              content,
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: 3,
                child: ColoredBox(color: stripeColor!),
              ),
            ],
          );

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: AppSpacing.elevation1,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: Material(
            color: Colors.transparent,
            child: Ink(
              decoration: BoxDecoration(
                color: gradient == null
                    ? (fillColor ?? AppColors.glassFillLight)
                    : null,
                gradient: gradient,
                borderRadius: BorderRadius.circular(borderRadius),
                border: Border.all(
                  color: borderColor ?? AppColors.glassBorderLight,
                  width: 1,
                ),
              ),
              child: onTap != null
                  ? InkWell(
                      onTap: onTap,
                      borderRadius: BorderRadius.circular(borderRadius),
                      child: inner,
                    )
                  : inner,
            ),
          ),
        ),
      ),
    );
  }
}

/// Tombol pil aksi utama bergradasi Kuning-Hijau khas logo AMT (seperti tombol Transfer referensi).
class AmtYellowPillButton extends StatelessWidget {
  const AmtYellowPillButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Ink(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s12,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            gradient: AppColors.amtYellowGradient,
            borderRadius: BorderRadius.circular(999),
            boxShadow: const [
              BoxShadow(
                color: Color(0x28062C1E),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 17, color: AppColors.brandDarkPine),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.brandDarkPine,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tombol pil kaca transparan untuk header gelap emerald-gold (seperti tombol Request referensi).
class DarkGlassPillButton extends StatelessWidget {
  const DarkGlassPillButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(999),
            child: Ink(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s12,
                vertical: 12,
              ),
              decoration: BoxDecoration(
                color: AppColors.glassFillDark,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: AppColors.glassBorderDark),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 17, color: Colors.white),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
