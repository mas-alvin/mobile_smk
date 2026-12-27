import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';

/// Latar belakang mesh gradasi lembut Hijau Zamrud & Kuning AMT.
/// Dibungkus RepaintBoundary agar tekstur latar hanya dirender sekali dan tidak ikut repaint saat scroll.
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
          child: RepaintBoundary(
            child: _StaticMeshBackground(),
          ),
        ),
        child,
      ],
    );
  }
}

class _StaticMeshBackground extends StatelessWidget {
  const _StaticMeshBackground();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? const [
                        Color(0xFF06130E),
                        Color(0xFF0B1E17),
                        Color(0xFF071610),
                      ]
                    : const [
                        Color(0xFFFFFFFF),
                        Color(0xFFFFFFFF),
                        Color(0xFFFFFFFF),
                      ],
              ),
            ),
          ),
        ),
        if (isDark) ...[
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
                    AppColors.brandEmerald.withValues(alpha: 0.14),
                    AppColors.brandEmerald.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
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
                    AppColors.brandAccentYellow.withValues(alpha: 0.08),
                    AppColors.brandAccentYellow.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Kartu Glassmorphism ringan GPU-friendly dengan gradasi frosted transparan,
/// border specular putih halus, dan opsi aksen garis kiri semantik (tanpa BackdropFilter berat).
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

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultFill =
        isDark ? AppColors.glassFillDarkCard : AppColors.glassFillLight;
    final baseFill = fillColor == null
        ? defaultFill
        : (isDark && fillColor!.a >= 0.65 && fillColor == Colors.white.withValues(alpha: fillColor!.a)
            ? AppColors.surfaceElevatedDark.withValues(alpha: 0.92)
            : (isDark ? AppColors.surfaceDark.withValues(alpha: 0.92) : fillColor!));
    final resolvedBorderColor = isDark
        ? AppColors.glassBorderDarkCard
        : (borderColor ?? AppColors.glassBorderLight);
    final Gradient resolvedGradient = gradient ??
        LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            baseFill,
            isDark
                ? (Color.lerp(baseFill, AppColors.surfaceElevatedDark, 0.35) ?? baseFill)
                : (Color.lerp(baseFill, Colors.white, 0.22) ?? baseFill),
          ],
        );

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: isDark ? const [] : AppSpacing.elevation1,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Material(
          color: Colors.transparent,
          child: Ink(
            decoration: BoxDecoration(
              gradient: resolvedGradient,
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(
                color: resolvedBorderColor,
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
    );
  }
}

/// Tombol pil aksi utama bergradasi Kuning-Hijau khas logo AMT.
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

/// Tombol pil kaca transparan ringan untuk header gelap emerald-gold.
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
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.18),
                Colors.white.withValues(alpha: 0.08),
              ],
            ),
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
    );
  }
}

/// Penampil foto profil siswa: prioritas URL backend smk-pro dengan fallback aset lokal.
/// photoUrl dari database diprioritaskan; photoAsset digunakan sebagai fallback jika photoUrl null/kosong.
class StudentPhotoImage extends StatelessWidget {
  const StudentPhotoImage({
    super.key,
    this.photoAsset = 'assets/images/santri_abdullah.jpg',
    this.photoUrl,
    this.cacheWidth = 240,
  });

  final String photoAsset;
  final String? photoUrl;
  final int cacheWidth;

  Widget _buildAssetImage(String assetPath) {
    return Image.asset(
      assetPath,
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      cacheWidth: cacheWidth,
      gaplessPlayback: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final url = photoUrl?.trim();
    
    // Prioritas 1A: Jika photoUrl berupa data URI base64 (hasil crop dari web smk-pro)
    if (url != null && url.startsWith('data:image/')) {
      final commaIdx = url.indexOf(',');
      if (commaIdx != -1) {
        try {
          final bytes = base64Decode(url.substring(commaIdx + 1));
          return Image.memory(
            bytes,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            cacheWidth: cacheWidth,
            gaplessPlayback: true,
            errorBuilder: (_, error, stack) => _buildAssetImage(photoAsset),
          );
        } catch (_) {}
      }
    }

    // Prioritas 1B: Jika photoUrl dari database valid (URL http/https), gunakan network image
    if (url != null && url.isNotEmpty) {
      return Image.network(
        url,
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        cacheWidth: cacheWidth,
        gaplessPlayback: true,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.brandEmerald,
            ),
          );
        },
        errorBuilder: (_, error, stack) => _buildAssetImage(photoAsset),
      );
    }

    // Prioritas 2: Fallback ke asset lokal
    return _buildAssetImage(photoAsset);
  }
}
