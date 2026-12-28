import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/glass_surface.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';

class _OnboardingSlideSpec {
  const _OnboardingSlideSpec({
    required this.badge,
    required this.title,
    required this.description,
    required this.icon,
    required this.accent,
    required this.previewTitle,
    required this.previewMeta,
    required this.previewIcon,
  });

  final String badge;
  final String title;
  final String description;
  final IconData icon;
  final Color accent;
  final String previewTitle;
  final String previewMeta;
  final IconData previewIcon;
}

/// Layar Onboarding 3 langkah sebelum Login:
/// - PageView yang dapat digeser + indikator halaman beranimasi
/// - Tombol "Lewati" di kanan atas
/// - Tombol "Lanjut" (slide 1 & 2) dan "Mulai" (slide 3) menuju Login
/// - Adaptif penuh terhadap Light Mode & Dark Mode sesuai palet Smart SMK
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key, required this.onGetStarted});

  final VoidCallback onGetStarted;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;

  static const List<_OnboardingSlideSpec> _slides = [
    _OnboardingSlideSpec(
      badge: 'LANGKAH 1 • PRESENSI REAL-TIME',
      title: 'Pantau kehadiran anak',
      description:
          'Pantau jam tap kartu RFID gerbang sekolah dan rekap presensi per mata pelajaran langsung dari ponsel Anda.',
      icon: Icons.verified_user_rounded,
      accent: Color(0xFF048743),
      previewTitle: 'Tap Gerbang Tercatat',
      previewMeta: 'Hadir Tepat Waktu • 06:42 WIB',
      previewIcon: Icons.qr_code_scanner_rounded,
    ),
    _OnboardingSlideSpec(
      badge: 'LANGKAH 2 • LAYANAN PERIZINAN',
      title: 'Ajukan izin dari HP',
      description:
          'Kirim pengajuan izin sakit atau keperluan keluarga lengkap dengan foto surat keterangan langsung ke wali kelas & BK.',
      icon: Icons.edit_note_rounded,
      accent: Color(0xFF2563EB),
      previewTitle: 'Surat Izin Terkirim',
      previewMeta: 'Menunggu Verifikasi Wali Kelas',
      previewIcon: Icons.upload_file_rounded,
    ),
    _OnboardingSlideSpec(
      badge: 'LANGKAH 3 • PENGUMUMAN & ASISTEN',
      title: 'Terima informasi sekolah',
      description:
          'Dapatkan notifikasi pesan absen otomatis, jadwal pelajaran, kalender sekolah, dan asisten cerdas Amt Agent.',
      icon: Icons.campaign_rounded,
      accent: Color(0xFF0A4D35),
      previewTitle: 'Pesan Amt Agent Aktif',
      previewMeta: 'Jadwal KBM & Info Sekolah Terkini',
      previewIcon: Icons.support_agent_rounded,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _handleNextOrStart() async {
    if (_pageIndex < _slides.length - 1) {
      await _pageController.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
      return;
    }
    widget.onGetStarted();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;
    final skipColor =
        isDark ? AppColors.brandAccentYellow : AppColors.brandPrimary;
    final isLastSlide = _pageIndex == _slides.length - 1;

    return Scaffold(
      backgroundColor: isDark ? AppColors.canvasDark : Colors.white,
      body: GlassMeshBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              // Top bar: Logo + nama app di kiri & tombol "Lewati" di kanan atas
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s20,
                  AppSpacing.s12,
                  AppSpacing.s12,
                  AppSpacing.s8,
                ),
                child: Row(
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
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: widget.onGetStarted,
                      style: TextButton.styleFrom(
                        foregroundColor: skipColor,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s12,
                          vertical: 8,
                        ),
                      ),
                      child: Text(
                        'Lewati',
                        style: TextStyle(
                          color: skipColor,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Konten 3 langkah yang dapat digeser (ilustrasi + judul + deskripsi)
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (idx) => setState(() => _pageIndex = idx),
                  itemBuilder: (context, idx) {
                    final slide = _slides[idx];
                    return LayoutBuilder(
                      builder: (context, constraints) => SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s24,
                          vertical: AppSpacing.s12,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: (constraints.maxHeight - AppSpacing.s24)
                                .clamp(0.0, double.infinity),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _OnboardingSlideIllustration(
                                slide: slide,
                                isDark: isDark,
                              ),
                              const SizedBox(height: AppSpacing.s24),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: slide.accent.withValues(
                                    alpha: isDark ? 0.22 : 0.10,
                                  ),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  slide.badge,
                                  style: TextStyle(
                                    color: isDark
                                        ? AppColors.brandAccentYellow
                                        : slide.accent,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.s12),
                              Text(
                                slide.title,
                                textAlign: TextAlign.center,
                                style: AppTypography.h1.copyWith(
                                  fontSize: 23,
                                  fontWeight: FontWeight.w700,
                                  color: titleColor,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.s12),
                              Text(
                                slide.description,
                                textAlign: TextAlign.center,
                                style: AppTypography.body.copyWith(
                                  fontSize: 14,
                                  color: subColor,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Bagian bawah: Page indicator beranimasi + tombol Lanjut / Mulai
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s24,
                  AppSpacing.s12,
                  AppSpacing.s24,
                  AppSpacing.s24,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_slides.length, (i) {
                        final active = i == _pageIndex;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 240),
                          curve: Curves.easeOutCubic,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: active ? 26 : 8,
                          height: 8,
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
                    const SizedBox(height: AppSpacing.s20),
                    TactilePress(
                      onTap: _handleNextOrStart,
                      borderRadius: 999,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: double.infinity,
                        height: 52,
                        decoration: BoxDecoration(
                          gradient: AppColors.headerEmeraldGradient,
                          borderRadius: BorderRadius.circular(999),
                          boxShadow: isDark ? const [] : AppSpacing.elevation1,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              isLastSlide ? 'Mulai' : 'Lanjut',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              isLastSlide
                                  ? Icons.check_circle_outline_rounded
                                  : Icons.arrow_forward_rounded,
                              size: 18,
                              color: AppColors.brandAccentYellow,
                            ),
                          ],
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
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingSlideIllustration extends StatelessWidget {
  const _OnboardingSlideIllustration({
    required this.slide,
    required this.isDark,
  });

  final _OnboardingSlideSpec slide;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? AppColors.surfaceDark : Colors.white;
    final cardBorder = isDark
        ? (Color.lerp(AppColors.hairlineDark, slide.accent, 0.30) ??
            AppColors.hairlineDark)
        : (Color.lerp(AppColors.neutral200, slide.accent, 0.25) ??
            AppColors.neutral200);
    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 320),
      padding: const EdgeInsets.all(AppSpacing.s20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? [
                  Color.lerp(AppColors.surfaceElevatedDark, slide.accent, 0.24) ??
                      AppColors.surfaceElevatedDark,
                  AppColors.surfaceDark,
                ]
              : [
                  Color.lerp(Colors.white, slide.accent, 0.14) ?? Colors.white,
                  Colors.white,
                ],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: cardBorder),
        boxShadow: isDark ? const [] : AppSpacing.elevation2,
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: slide.accent.withValues(alpha: isDark ? 0.22 : 0.12),
                ),
              ),
              Container(
                width: 82,
                height: 82,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      slide.accent,
                      Color.lerp(slide.accent, AppColors.brandDarkPine, 0.35) ??
                          slide.accent,
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: slide.accent.withValues(alpha: 0.28),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Icon(
                  slide.icon,
                  size: 40,
                  color: AppColors.brandAccentYellow,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: isDark ? AppColors.surfaceElevatedDark : cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: cardBorder),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: slide.accent.withValues(alpha: isDark ? 0.24 : 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    slide.previewIcon,
                    size: 18,
                    color: isDark ? AppColors.brandAccentYellow : slide.accent,
                  ),
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        slide.previewTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.label.copyWith(
                          color: titleColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        slide.previewMeta,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption.copyWith(color: subColor),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
