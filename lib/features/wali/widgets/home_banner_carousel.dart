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

  @override
  void didUpdateWidget(covariant HomeBannerCarouselCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.slides.length != widget.slides.length ||
        oldWidget.enableAutoScroll != widget.enableAutoScroll) {
      if (_activeIndex >= widget.slides.length) {
        _activeIndex = 0;
      }
      _startAutoTimer();
    }
  }

  void _startAutoTimer() {
    _autoTimer?.cancel();
    if (!widget.enableAutoScroll || widget.slides.length <= 1) return;
    _autoTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted ||
          !_pageController.hasClients ||
          widget.slides.length <= 1) {
        return;
      }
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
    final frameBg = isDark ? AppColors.surfaceDark : AppColors.surfaceCard;
    final frameBorder =
        isDark ? AppColors.hairlineDark : AppColors.hairline;
    final activeDotColor =
        isDark ? AppColors.brandAccentYellow : AppColors.brandPrimary;
    final inactiveDotColor =
        isDark ? AppColors.hairlineDark : AppColors.surfaceSubtle;

    return Container(
      decoration: BoxDecoration(
        color: frameBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        border: Border.all(color: frameBorder),
        boxShadow: isDark ? const [] : AppSpacing.elevation1,
      ),
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 138,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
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
      borderRadius: AppSpacing.radiusButton,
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
            // Gambar banner alami tanpa lapisan gradasi di atasnya agar karya visual tampil bersih
            Positioned.fill(
              child: Image.asset(
                slide.imageAsset,
                fit: BoxFit.cover,
                alignment: const Alignment(1.0, -0.25),
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 118, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    slide.badgeText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.brandAccentYellow.withValues(alpha: 0.95),
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    slide.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    slide.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.88),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        slide.ctaLabel,
                        style: const TextStyle(
                          color: AppColors.brandAccentYellow,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 14,
                        color: AppColors.brandAccentYellow,
                      ),
                    ],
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
        badgeText: 'TA ${s.academicYear} • Semester ${s.semester}',
        title: 'Pantau Presensi & Akademik ${s.shortName}',
        subtitle: 'Hari ini: ${s.todayStatus} (${s.todayTimeWib})',
        ctaLabel: 'Cek Presensi',
        gradientColors: const [
          Color(0xFF0E5A3E),
          Color(0xFF072D20),
        ],
        imageAsset: 'assets/images/banner_slide_1.jpg',
        onTap: () => state.setWaliTabIndex(1),
      ),
      BannerSlideData(
        badgeText: slide2Badge,
        title: slide2Title,
        subtitle: slide2Subtitle,
        ctaLabel: 'Lihat Kalender',
        gradientColors: const [
          Color(0xFF1A4F78),
          Color(0xFF0D2E49),
        ],
        imageAsset: 'assets/images/banner_slide_2.jpg',
        onTap: () => state.openAcademicSubTab(2),
      ),
      BannerSlideData(
        badgeText: 'Layanan Wali',
        title: slide3Title,
        subtitle: slide3Subtitle,
        ctaLabel: 'Buka Pesan & Layanan',
        gradientColors: const [
          Color(0xFF3E4A24),
          Color(0xFF15291F),
        ],
        imageAsset: 'assets/images/banner_slide_3.jpg',
        onTap: () => state.openAmtAgent(subTab: 1),
      ),
    ];

    return HomeBannerCarouselCard(slides: slides);
  }
}

/// Banner Sorotan Beranda Guru terikat pada jadwal & tahun ajaran nyata di `AppState`.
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
            '${state.academicYearLabel} • Semester ${state.semesterLabel}',
        title: '${state.teacherSchedules.length} Jadwal Mengajar Aktif',
        subtitle: 'Tap Gerbang: ${t.todayStatus} (${t.todayTimeWib})',
        ctaLabel: 'Isi Jurnal KBM',
        gradientColors: const [
          Color(0xFF0E5A3E),
          Color(0xFF072D20),
        ],
        imageAsset: 'assets/images/banner_slide_1.jpg',
        onTap: onOpenJournal ?? () => state.setTeacherTabIndex(1),
      ),
      BannerSlideData(
        badgeText: hasSched ? 'Kelas Terjadwal' : 'Sinkron Server',
        title: hasSched
            ? '${state.teacherSchedules.first.subjectName} — ${state.teacherSchedules.first.className}'
            : 'Portal Guru ${t.unit}',
        subtitle: hasSched
            ? '${state.teacherSchedules.first.dayName} ${state.teacherSchedules.first.timeRange} • ${state.teacherSchedules.first.meetingsCount} Pertemuan'
            : 'NIP ${t.nip} • ${t.mainSubject}',
        ctaLabel: 'Buka Jadwal',
        gradientColors: const [
          Color(0xFF1A4F78),
          Color(0xFF0D2E49),
        ],
        imageAsset: 'assets/images/banner_slide_2.jpg',
        onTap: onOpenJournal ?? () => state.setTeacherTabIndex(1),
      ),
    ];

    return HomeBannerCarouselCard(slides: slides);
  }
}

/// Banner Sorotan Beranda Staf, Tendik, & Pimpinan/Admin terikat pada data operasional di `AppState`.
class OperationsBannerCarousel extends StatelessWidget {
  const OperationsBannerCarousel({
    super.key,
    required this.state,
    this.onOpenMonitor,
    this.onOpenJournals,
  });

  final AppState state;
  final void Function(int subTab)? onOpenMonitor;
  final VoidCallback? onOpenJournals;

  @override
  Widget build(BuildContext context) {
    final summary = state.schoolSummary;
    final caps = state.capabilities;
    final pending = summary?.pendingPermits ?? 0;

    final slides = <BannerSlideData>[
      if (caps.canManagePermits)
        BannerSlideData(
          badgeText: pending > 0 ? '$pending Pengajuan Menunggu' : 'Persetujuan Izin',
          title: pending > 0
              ? 'Tinjau $pending Permohonan Izin Siswa'
              : 'Semua Pengajuan Izin Sudah Diproses',
          subtitle:
              '${summary?.approvedPermits ?? 0} izin disetujui • ${summary?.institutionName ?? 'SMK Al-Mujtama\''}',
          ctaLabel: 'Kelola Izin',
          gradientColors: const [
            Color(0xFF0E5A3E),
            Color(0xFF072D20),
          ],
          imageAsset: 'assets/images/banner_slide_1.jpg',
          onTap: () => onOpenMonitor?.call(1),
        ),
      if (caps.canViewLiveGateFeed)
        BannerSlideData(
          badgeText: 'Pemantauan Gerbang',
          title:
              '${summary?.totalTapsToday ?? 0} Aktivitas Tap Tercatat Hari Ini',
          subtitle:
              '${summary?.presentStudentsToday ?? 0}/${summary?.totalStudents ?? 0} siswa hadir • ${summary?.activeGates ?? 0} terminal aktif',
          ctaLabel: 'Lihat Feed Gerbang',
          gradientColors: const [
            Color(0xFF1A4F78),
            Color(0xFF0D2E49),
          ],
          imageAsset: 'assets/images/banner_slide_2.jpg',
          onTap: () => onOpenMonitor?.call(0),
        ),
      if (caps.canViewTeachingJournals)
        BannerSlideData(
          badgeText: '${state.academicYearLabel} • Semester ${state.semesterLabel}',
          title: 'Pantau Jurnal & Presensi Pembelajaran',
          subtitle: '${state.teacherSchedules.length} jadwal kelas aktif tersinkronisasi',
          ctaLabel: 'Buka Jurnal',
          gradientColors: const [
            Color(0xFF3E4A24),
            Color(0xFF15291F),
          ],
          imageAsset: 'assets/images/banner_slide_3.jpg',
          onTap: () => onOpenJournals?.call(),
        ),
    ];

    if (slides.isEmpty) {
      slides.add(
        BannerSlideData(
          badgeText: caps.roleLabel,
          title: 'Portal Operasional ${summary?.institutionName ?? 'Smart SMK'}',
          subtitle: 'TA ${state.academicYearLabel} • Semester ${state.semesterLabel}',
          ctaLabel: 'Segarkan Data',
          gradientColors: const [
            Color(0xFF0E5A3E),
            Color(0xFF072D20),
          ],
          imageAsset: 'assets/images/banner_slide_3.jpg',
          onTap: state.syncFromServer,
        ),
      );
    }

    return HomeBannerCarouselCard(slides: slides);
  }
}
