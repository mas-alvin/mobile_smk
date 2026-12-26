import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/glass_surface.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/core/widgets/status_badge.dart';

/// Halaman Pengingat & Jadwal Waktu Azan (Pamekasan, Jawa Timur) dengan Dark Mode & SafeArea.
class AdzanScheduleScreen extends StatefulWidget {
  const AdzanScheduleScreen({super.key});

  @override
  State<AdzanScheduleScreen> createState() => _AdzanScheduleScreenState();
}

class _AdzanScheduleScreenState extends State<AdzanScheduleScreen> {
  final Map<String, bool> _enabled = {
    'Imsak': false,
    'Subuh': true,
    'Dzuhur': true,
    'Ashar': true,
    'Maghrib': true,
    'Isya\'': true,
  };
  bool _preAdzanAlert = true;

  static const List<({String name, String time, int minuteOfDay, String desc})>
      _prayers = [
    (
      name: 'Imsak',
      time: '03:58 WIB',
      minuteOfDay: 3 * 60 + 58,
      desc: 'Pengingat persiapan menjelang Subuh',
    ),
    (
      name: 'Subuh',
      time: '04:08 WIB',
      minuteOfDay: 4 * 60 + 8,
      desc: 'Shalat fardhu Subuh berjamaah',
    ),
    (
      name: 'Dzuhur',
      time: '11:36 WIB',
      minuteOfDay: 11 * 60 + 36,
      desc: 'Shalat fardhu Dzuhur di masjid sekolah',
    ),
    (
      name: 'Ashar',
      time: '14:58 WIB',
      minuteOfDay: 14 * 60 + 58,
      desc: 'Shalat fardhu Ashar sebelum pulang',
    ),
    (
      name: 'Maghrib',
      time: '17:44 WIB',
      minuteOfDay: 17 * 60 + 44,
      desc: 'Shalat fardhu Maghrib awal malam',
    ),
    (
      name: 'Isya\'',
      time: '18:56 WIB',
      minuteOfDay: 18 * 60 + 56,
      desc: 'Shalat fardhu Isya\' malam hari',
    ),
  ];

  void _toggleAll(bool value) {
    setState(() {
      for (final key in _enabled.keys) {
        _enabled[key] = value;
      }
    });
  }

  String _todayLabel(DateTime now) {
    const days = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agt',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${days[now.weekday - 1]}, ${now.day} ${months[now.month - 1]} ${now.year} • Wil. Pamekasan';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeCount = _enabled.values.where((v) => v).length;
    final now = DateTime.now();
    final nowMin = now.hour * 60 + now.minute;
    final nextPrayer = _prayers.firstWhere(
      (p) => p.minuteOfDay > nowMin,
      orElse: () => _prayers.first,
    );

    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;
    final accentColor =
        isDark ? AppColors.brandAccentYellow : AppColors.brandPrimary;
    final dividerColor = isDark ? AppColors.hairlineDark : AppColors.hairline;

    return Scaffold(
      backgroundColor: isDark ? AppColors.canvasDark : AppColors.canvasMobile,
      body: GlassMeshBackdrop(
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              SmkRoundedHeader(
                bottomRadius: 24,
                child: Row(
                  children: [
                    Tooltip(
                      message: 'Kembali',
                      child: Material(
                        color: Colors.transparent,
                        child: InkResponse(
                          onTap: () => Navigator.pop(context),
                          radius: 22,
                          splashColor: Colors.white.withValues(alpha: 0.2),
                          child: const SizedBox(
                            width: 36,
                            height: 36,
                            child: Icon(
                              Icons.arrow_back_rounded,
                              size: 22,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pengingat Waktu Azan',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'SMK Al-Mujtama\' • Pamekasan, Jawa Timur',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    StatusBadge(
                      label: '$activeCount Aktif',
                      textColor: AppColors.brandDarkPine,
                      backgroundColor: AppColors.brandAccentYellow,
                      isMono: true,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s16,
                    AppSpacing.s16,
                    AppSpacing.s16,
                    AppSpacing.s24,
                  ),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.s20),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        gradient: AppColors.headerEmeraldGradient,
                        border: Border.all(
                          color: AppColors.brandAccentYellow
                              .withValues(alpha: 0.45),
                        ),
                        boxShadow: AppSpacing.elevation2,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              gradient: AppColors.amtYellowGradient,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.mosque_rounded,
                              size: 28,
                              color: AppColors.brandDarkPine,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.s16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Waktu Azan Berikutnya',
                                  style: TextStyle(
                                    color: AppColors.brandAccentYellow,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${nextPrayer.name} • ${nextPrayer.time}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                    fontFeatures: [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _todayLabel(now),
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ).animateStaggered(0),
                    const SizedBox(height: AppSpacing.s16),
                    GlassContainer(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s16,
                        vertical: AppSpacing.s12,
                      ),
                      borderRadius: 18,
                      fillColor: Colors.white.withValues(alpha: 0.78),
                      child: Row(
                        children: [
                          Icon(
                            Icons.alarm_on_outlined,
                            size: 20,
                            color: accentColor,
                          ),
                          const SizedBox(width: AppSpacing.s12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Peringatan 10 menit sebelum azan',
                                  style: AppTypography.title.copyWith(
                                    color: titleColor,
                                  ),
                                ),
                                Text(
                                  'Pengingat awal untuk persiapan wudhu',
                                  style: AppTypography.caption.copyWith(
                                    color: subColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _preAdzanAlert,
                            activeThumbColor: accentColor,
                            onChanged: (v) =>
                                setState(() => _preAdzanAlert = v),
                          ),
                        ],
                      ),
                    ).animateStaggered(1),
                    const SizedBox(height: AppSpacing.s20),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Jadwal Shalat Harian',
                            style: AppTypography.h2.copyWith(color: titleColor),
                          ),
                        ),
                        TextButton(
                          onPressed: () =>
                              _toggleAll(activeCount < _prayers.length),
                          child: Text(
                            activeCount < _prayers.length
                                ? 'Aktifkan Semua'
                                : 'Matikan Semua',
                          ),
                        ),
                      ],
                    ).animateStaggered(2),
                    const SizedBox(height: AppSpacing.s8),
                    GlassContainer(
                      padding: EdgeInsets.zero,
                      borderRadius: 20,
                      fillColor: Colors.white.withValues(alpha: 0.78),
                      child: Column(
                        children: [
                          for (var i = 0; i < _prayers.length; i++) ...[
                            if (i > 0)
                              Divider(color: dividerColor, height: 1),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.s16,
                                vertical: AppSpacing.s12,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: _prayers[i].name == nextPrayer.name
                                          ? AppColors.brandAccentYellow
                                              .withValues(alpha: 0.35)
                                          : (isDark
                                              ? AppColors.surfaceElevatedDark
                                              : AppColors.brandSoft),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      _enabled[_prayers[i].name] ?? false
                                          ? Icons.notifications_active_outlined
                                          : Icons.notifications_off_outlined,
                                      size: 20,
                                      color: accentColor,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.s12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Wrap(
                                          crossAxisAlignment:
                                              WrapCrossAlignment.center,
                                          spacing: 8,
                                          runSpacing: 4,
                                          children: [
                                            Text(
                                              _prayers[i].name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTypography.title
                                                  .copyWith(
                                                color: titleColor,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            if (_prayers[i].name ==
                                                nextPrayer.name)
                                              const StatusBadge(
                                                label: 'Berikutnya',
                                                textColor:
                                                    AppColors.brandDarkPine,
                                                backgroundColor:
                                                    AppColors.brandAccentYellow,
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          _prayers[i].desc,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTypography.caption.copyWith(
                                            color: subColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.s8),
                                  Text(
                                    _prayers[i].time.replaceAll(' WIB', ''),
                                    style: AppTypography.mono.copyWith(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: accentColor,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.s4),
                                  Switch(
                                    value:
                                        _enabled[_prayers[i].name] ?? false,
                                    activeThumbColor: accentColor,
                                    onChanged: (v) => setState(
                                      () => _enabled[_prayers[i].name] = v,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ).animateStaggered(3),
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
