import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Data satu slide Banner Carousel yang menggabungkan gambar raster asli bergaya Nine-Patch
/// (bagian ilustrasi kanan terkunci presisi sementara bidang kiri melar mulus) dengan data nyata server.
class BannerSlideData {
  const BannerSlideData({
    required this.badgeText,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.gradientColors,
    required this.imageAsset,
    required this.onTap,
  });

  final String badgeText;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final List<Color> gradientColors;
  final String imageAsset;
  final VoidCallback onTap;
}

/// Banner Carousel horizontal memanjang kiri-kanan di bawah Akses Cepat,
/// berbingkai kartu bersih dengan dot capsule indicator di bagian bawah.
class HomeBannerCarouselCard extends StatefulWidget {
  const HomeBannerCarouselCard({
    super.key,
    required this.slides,
    this.enableAutoScroll = true,
  });

  final List<BannerSlideData> slides;
  final bool enableAutoScroll;

  @override
  State<HomeBannerCarouselCard> createState() => _HomeBannerCarouselCardState();
}

class _HomeBannerCarouselCardState extends State<HomeBannerCarouselCard> {
  final PageController _pageController = PageController();
  int _activeIndex = 0;
  Timer? _autoTimer;

  @override
  void initState() {
    super.initState();
    _startAutoTimer();
  }

  void _startAutoTimer() {
    _autoTimer?.cancel();
    if (!widget.enableAutoScroll || widget.slides.length <= 1) return;
    _autoTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_pageController.hasClients) return;
      final next = (_activeIndex + 1) % widget.slides.length;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.slides.isEmpty) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final frameBg = isDark ? AppColors.surfaceDark : Colors.white;
    final frameBorder = isDark
        ? AppColors.hairlineDark
        : AppColors.neutral200.withValues(alpha: 0.72);
    final activeDotColor =
        isDark ? AppColors.brandAccentYellow : const Color(0xFFEE4D2D);
    final inactiveDotColor =
        isDark ? AppColors.hairlineDark : AppColors.neutral200;

    return Container(
      decoration: BoxDecoration(
        color: frameBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: frameBorder),
        boxShadow: isDark ? const [] : AppSpacing.elevation1,
      ),
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 142,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  if (notification is ScrollStartNotification &&
                      notification.dragDetails != null) {
                    _autoTimer?.cancel();
                  } else if (notification is ScrollEndNotification) {
                    _startAutoTimer();
                  }
                  return false;
                },
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: widget.slides.length,
                  onPageChanged: (idx) {
                    if (mounted) setState(() => _activeIndex = idx);
                  },
                  itemBuilder: (context, index) => _BannerSlideView(
                    slide: widget.slides[index],
                  ),
                ),
              ),
            ),
          ),
          if (widget.slides.length > 1) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(widget.slides.length, (i) {
                final active = i == _activeIndex;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  width: active ? 18 : 6,
                  height: 5,
                  margin: const EdgeInsets.symmetric(horizontal: 2.5),
                  decoration: BoxDecoration(
                    color: active ? activeDotColor : inactiveDotColor,
                    borderRadius: BorderRadius.circular(999),
                  ),
                );
              }),
            ),
          ],
        ],
      ),
    );
  }
}

class _BannerSlideView extends StatelessWidget {
  const _BannerSlideView({required this.slide});

  final BannerSlideData slide;

  @override
  Widget build(BuildContext context) {
    return TactilePress(
      onTap: slide.onTap,
      borderRadius: 14,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: slide.gradientColors,
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Gambar banner asli penuh kiri-kanan dengan posisi kanan atas aman agar ilustrasi tidak terpotong
            Positioned.fill(
              child: Image.asset(
                slide.imageAsset,
                fit: BoxFit.cover,
                alignment: const Alignment(1.0, -0.25),
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
            // Vignette tipis khusus di sisi kiri agar teks tetap tajam tanpa menutupi gambar asli
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Colors.black.withValues(alpha: 0.34),
                      Colors.black.withValues(alpha: 0.12),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.48, 0.72],
                  ),
                ),
              ),
            ),
            // Lapisan teks + tombol CTA nyata di sisi kiri
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 11, 128, 11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      slide.badgeText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    slide.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    slide.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.94),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      gradient: AppColors.amtYellowGradient,
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.18),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          slide.ctaLabel,
                          style: const TextStyle(
                            color: AppColors.brandDarkPine,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(width: 2),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 13,
                          color: AppColors.brandDarkPine,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Banner Carousel Beranda Siswa/Wali terikat penuh pada data nyata `AppState`.
class HomeBannerCarousel extends StatelessWidget {
  const HomeBannerCarousel({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final s = state.activeStudent;

    final hasEvent = state.academicEvents.isNotEmpty;
    final hasSched = state.weeklySchedule.isNotEmpty;
    final String slide2Badge = hasEvent
        ? state.academicEvents.first.category.toUpperCase()
        : (hasSched ? 'JADWAL KBM' : 'KELAS AKTIF');
    final String slide2Title = hasEvent
        ? state.academicEvents.first.title
        : (hasSched
            ? state.weeklySchedule.first.subject
            : 'Rombel ${s.rombel}');
    final String slide2Subtitle = hasEvent
        ? '${state.academicEvents.first.dateRange} • ${state.academicEvents.first.location}'
        : (hasSched
            ? '${state.weeklySchedule.first.day} ${state.weeklySchedule.first.timeRange} • ${state.weeklySchedule.first.room}'
            : 'Wali Kelas: ${s.homeroomTeacher}');

    final unread = state.unreadNotificationsCount;
    final permCount = state.permissions.length;
    final String slide3Title = unread > 0
        ? '$unread Pesan Sekolah Belum Dibaca'
        : 'Layanan Wali & Amt Agent 24 Jam';
    final String slide3Subtitle = permCount > 0
        ? '$permCount riwayat pengajuan izin tercatat'
        : 'Tanya presensi, jadwal & pengajuan izin';

    final slides = [
      BannerSlideData(
        badgeText: 'TA ${s.academicYear} • SEM ${s.semester.toUpperCase()}',
        title: 'Pantau Presensi & Akademik ${s.shortName}',
        subtitle: 'Hari ini: ${s.todayStatus} (${s.todayTimeWib})',
        ctaLabel: 'CEK PRESENSI',
        gradientColors: const [
          Color(0xFFEE4D2D),
          Color(0xFFFF7D36),
        ],
        imageAsset: 'assets/images/banner_slide_1.jpg',
        onTap: () => state.setWaliTabIndex(1),
      ),
      BannerSlideData(
        badgeText: slide2Badge,
        title: slide2Title,
        subtitle: slide2Subtitle,
        ctaLabel: 'LIHAT KALENDER',
        gradientColors: const [
          Color(0xFF0E744F),
          Color(0xFF063A26),
        ],
        imageAsset: 'assets/images/banner_slide_2.jpg',
        onTap: () => state.openAcademicSubTab(2),
      ),
      BannerSlideData(
        badgeText: 'AMT AGENT',
        title: slide3Title,
        subtitle: slide3Subtitle,
        ctaLabel: 'TANYA AGENT',
        gradientColors: const [
          Color(0xFF1D4ED8),
          Color(0xFF0284C7),
        ],
        imageAsset: 'assets/images/banner_slide_3.jpg',
        onTap: () => state.openAmtAgent(subTab: 1),
      ),
    ];

    return HomeBannerCarouselCard(slides: slides);
  }
}

/// Banner Carousel Beranda Guru terikat pada data jadwal & tahun ajaran nyata di `AppState`.
class TeacherBannerCarousel extends StatelessWidget {
  const TeacherBannerCarousel({
    super.key,
    required this.state,
    this.onOpenJournal,
    this.onOpenProfile,
  });

  final AppState state;
  final VoidCallback? onOpenJournal;
  final VoidCallback? onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final t = state.activeTeacher;
    final hasSched = state.teacherSchedules.isNotEmpty;

    final slides = [
      BannerSlideData(
        badgeText:
            '${state.academicYearLabel} • SEM ${state.semesterLabel.toUpperCase()}',
        title: '${state.teacherSchedules.length} Jadwal Mengajar Aktif',
        subtitle: 'Tap Gerbang: ${t.todayStatus} (${t.todayTimeWib})',
        ctaLabel: 'ISI JURNAL',
        gradientColors: const [
          Color(0xFFEE4D2D),
          Color(0xFFFF7D36),
        ],
        imageAsset: 'assets/images/banner_slide_1.jpg',
        onTap: onOpenJournal ?? () => state.setTeacherTabIndex(1),
      ),
      BannerSlideData(
        badgeText: hasSched ? 'KELAS TERDEKAT' : 'SINKRON SERVER',
        title: hasSched
            ? '${state.teacherSchedules.first.subjectName} — ${state.teacherSchedules.first.className}'
            : 'Portal Guru ${t.unit}',
        subtitle: hasSched
            ? '${state.teacherSchedules.first.dayName} ${state.teacherSchedules.first.timeRange} • ${state.teacherSchedules.first.meetingsCount} Pertemuan'
            : 'NIP ${t.nip} • ${t.mainSubject}',
        ctaLabel: 'BUKA JADWAL',
        gradientColors: const [
          Color(0xFF0E744F),
          Color(0xFF063A26),
        ],
        imageAsset: 'assets/images/banner_slide_2.jpg',
        onTap: onOpenJournal ?? () => state.setTeacherTabIndex(1),
      ),
    ];

    return HomeBannerCarouselCard(slides: slides);
  }
}
