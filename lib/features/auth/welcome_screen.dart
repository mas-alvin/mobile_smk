import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';

/// Halaman awalan (Welcome / Onboarding) sebelum masuk ke halaman Login,
/// mengadopsi layout bersih dan minimalis sesuai referensi.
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
      title: 'Selamat Datang di e-SMK',
      subtitle:
          'Pantau kehadiran gerbang, perizinan, dan informasi sekolah anak dalam satu genggaman.',
    ),
    (
      title: 'Pesan Cepat Amt Agent',
      subtitle:
          'Terima notifikasi absensi tepat waktu hingga asisten informasi sekolah kapan saja.',
    ),
    (
      title: 'Akademik & Pengingat Azan',
      subtitle:
          'Lihat nilai rapor, jadwal pelajaran, kalender sekolah, arah kiblat, dan waktu shalat.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s24,
            vertical: AppSpacing.s16,
          ),
          child: Column(
            children: [
              // Top bar ringkas (Logo bersih + nama + pill portal)
              Row(
                children: [
                  Image.asset(
                    'assets/images/logo_al_mujtama.png',
                    width: 28,
                    height: 28,
                    fit: BoxFit.contain,
                    cacheWidth: 100,
                    gaplessPlayback: true,
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  const Expanded(
                    child: Text(
                      'e-SMK Al-Mujtama\'',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.neutral900,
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
                      color: AppColors.surfaceSubtle,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.hairline),
                    ),
                    child: Text(
                      'Portal Wali',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.neutral700,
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
                  constraints: const BoxConstraints(maxHeight: 270),
                  child: AspectRatio(
                    aspectRatio: 1.05,
                    child: Image.asset(
                      'assets/images/welcome_onboarding.jpg',
                      fit: BoxFit.contain,
                      cacheWidth: 800,
                      gaplessPlayback: true,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.s16),

              // Teks slide ringkas yang bisa digeser
              SizedBox(
                height: 92,
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (idx) => setState(() => _pageIndex = idx),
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
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color: AppColors.neutral900,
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
                            color: AppColors.neutral500,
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
                          ? AppColors.brandPrimary
                          : AppColors.neutral200,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  );
                }),
              ),

              const Spacer(),

              // Tombol utama menuju Login
              SizedBox(
                width: double.infinity,
                height: 52,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: widget.onGetStarted,
                    borderRadius: BorderRadius.circular(999),
                    child: Ink(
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
                ),
              ),

              const SizedBox(height: AppSpacing.s12),

              Text(
                'SMK Al-Mujtama\' • Pamekasan',
                textAlign: TextAlign.center,
                style: AppTypography.caption.copyWith(
                  color: AppColors.neutral500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
