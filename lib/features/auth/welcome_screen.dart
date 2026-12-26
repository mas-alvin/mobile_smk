import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/glass_surface.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';

/// Halaman awalan (Welcome / Onboarding) sebelum masuk ke halaman Login.
/// Responsif dengan SafeArea serta mendukung Light & Dark Mode.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key, required this.onGetStarted});

  final VoidCallback onGetStarted;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;

  static const List<({String title, String subtitle})> _slides = [
    (
      title: 'Selamat Datang di Smart SMK',
      subtitle:
          'Pantau kehadiran gerbang, perizinan, dan informasi sekolah dalam satu genggaman.',
    ),
    (
      title: 'Jurnal Kelas & Pesan Amt Agent',
      subtitle:
          'Sinkron penuh antara portal wali siswa, absensi jurnal guru, dan pengumuman resmi sekolah.',
    ),
    (
      title: 'Akademik & Pengingat Azan',
      subtitle:
          'Lihat nilai rapor, jadwal pelajaran, kalender akademik, arah kiblat, dan waktu shalat.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;
    final chipBg =
        isDark ? AppColors.surfaceElevatedDark : AppColors.surfaceSubtle;
    final chipBorder = isDark ? AppColors.hairlineDark : AppColors.hairline;

    return Scaffold(
      backgroundColor: isDark ? AppColors.canvasDark : Colors.white,
      body: GlassMeshBackdrop(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s24,
                vertical: AppSpacing.s16,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - AppSpacing.s32).clamp(
                    0.0,
                    double.infinity,
                  ),
                ),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      // Top bar ringkas (Logo + nama + pill portal)
                      Row(
                        children: [
                          Image.asset(
                            'assets/images/logo_al_mujtama.png',
                            width: 30,
                            height: 30,
                            fit: BoxFit.contain,
                            cacheWidth: 100,
                            gaplessPlayback: true,
                          ),
                          const SizedBox(width: AppSpacing.s8),
                          Expanded(
                            child: Text(
                              'Smart SMK',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: titleColor,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: chipBg,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: chipBorder),
                            ),
                            child: Text(
                              'Siswa & Guru',
                              style: AppTypography.caption.copyWith(
                                color: isDark
                                    ? AppColors.textDarkSecondary
                                    : AppColors.neutral700,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const Spacer(),

                      // Ilustrasi utama bersih
                      SmoothEntrance(
                        offsetY: 8,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 250),
                          child: AspectRatio(
                            aspectRatio: 1.05,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(24),
                              child: Image.asset(
                                'assets/images/welcome_onboarding.jpg',
                                fit: BoxFit.contain,
                                cacheWidth: 800,
                                gaplessPlayback: true,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: AppSpacing.s16),

                      // Teks slide ringkas yang bisa digeser
                      SizedBox(
                        height: 96,
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: _slides.length,
                          onPageChanged: (idx) =>
                              setState(() => _pageIndex = idx),
                          itemBuilder: (context, idx) {
                            final slide = _slides[idx];
                            return Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  slide.title,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.h1.copyWith(
                                    fontSize: 21,
                                    fontWeight: FontWeight.w600,
                                    color: titleColor,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.s8),
                                Text(
                                  slide.subtitle,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.caption.copyWith(
                                    fontSize: 13,
                                    color: subColor,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: AppSpacing.s12),

                      // Indikator titik kapsul
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_slides.length, (i) {
                          final active = i == _pageIndex;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: active ? 22 : 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: active
                                  ? (isDark
                                      ? AppColors.brandAccentYellow
                                      : AppColors.brandPrimary)
                                  : (isDark
                                      ? AppColors.hairlineDark
                                      : AppColors.neutral200),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          );
                        }),
                      ),

                      const Spacer(),

                      // Tombol utama menuju Login dengan feedback tekan
                      TactilePress(
                        onTap: widget.onGetStarted,
                        borderRadius: 999,
                        child: Container(
                          width: double.infinity,
                          height: 52,
                          decoration: BoxDecoration(
                            gradient: AppColors.headerEmeraldGradient,
                            borderRadius: BorderRadius.circular(999),
                            boxShadow: AppSpacing.elevation1,
                          ),
                          child: const Center(
                            child: Text(
                              'Masuk ke Akun',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: AppSpacing.s12),

                      Text(
                        'SMK Al-Mujtama\' • Pamekasan',
                        textAlign: TextAlign.center,
                        style: AppTypography.caption.copyWith(color: subColor),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
