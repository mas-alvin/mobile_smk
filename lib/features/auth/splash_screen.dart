import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/glass_surface.dart';

/// Layar pembuka dengan latar Glassmorphism Hijau + Kuning AMT dan logo resmi SMK Al-Mujtama'.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.onFinished,
    this.duration = const Duration(milliseconds: 900),
  });

  final VoidCallback onFinished;
  final Duration duration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _fade = curved;
    _scale = Tween<double>(begin: 0.92, end: 1.0).animate(curved);
    _controller.forward();

    Future<void>.delayed(widget.duration, () {
      if (mounted) widget.onFinished();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.brandPrimary;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;

    return Scaffold(
      backgroundColor: isDark ? AppColors.canvasDark : AppColors.canvasMobile,
      body: GlassMeshBackdrop(
        child: SafeArea(
          child: Center(
            child: FadeTransition(
              opacity: _fade,
              child: ScaleTransition(
                scale: _scale,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/images/logo_al_mujtama.png',
                      width: 84,
                      height: 84,
                      fit: BoxFit.contain,
                      cacheWidth: 256,
                      gaplessPlayback: true,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    Text(
                      'Smart SMK',
                      style: AppTypography.h1.copyWith(color: titleColor),
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    Text(
                      'Portal Siswa & Guru • Al-Mujtama\'',
                      style: AppTypography.caption.copyWith(
                        fontSize: 13,
                        color: subColor,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    Container(
                      width: 48,
                      height: 4,
                      decoration: BoxDecoration(
                        gradient: AppColors.greenGoldAccentGradient,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
