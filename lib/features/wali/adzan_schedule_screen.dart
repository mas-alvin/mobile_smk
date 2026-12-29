import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_decorations.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/utils/prayer_time_calculator.dart';
import 'package:mobile_smk/core/widgets/glass_surface.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/core/widgets/status_badge.dart';
import 'package:mobile_smk/core/widgets/theme_and_sync_sheets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Halaman Waktu Azan & Ibadah Harian dengan perhitungan hisab astronomi nyata (Kemenag RI/MABIMS),
/// countdown detik langsung ke waktu shalat berikutnya, pemilih kota & ihtiyati, navigasi tanggal,
/// tracker shalat fardhu harian (`5/5`), serta preferensi pengingat yang tersimpan permanen.
class AdzanScheduleScreen extends StatefulWidget {
  const AdzanScheduleScreen({
    super.key,
    this.enableLiveTicker = true,
  });

  final bool enableLiveTicker;

  @override
  State<AdzanScheduleScreen> createState() => _AdzanScheduleScreenState();
}

class _AdzanScheduleScreenState extends State<AdzanScheduleScreen> {
  static const String _prefCityKey = 'smk_adzan_city_id_v1';
  static const String _prefIhtiyatiKey = 'smk_adzan_ihtiyati_v1';
  static const String _prefEnabledKey = 'smk_adzan_enabled_v1';
  static const String _prefPreAlertKey = 'smk_adzan_pre_alert_v1';
  static const String _prefPreMinutesKey = 'smk_adzan_pre_minutes_v1';
  static const String _prefSoundModeKey = 'smk_adzan_sound_mode_v1';
  static const String _prefDonePrefix = 'smk_adzan_done_';

  PrayerCityPreset _city = PrayerTimeCalculator.presets.first;
  int _ihtiyatiMinutes = 2;
  DateTime _selectedDate = DateTime.now();
  DateTime _now = DateTime.now();
  Timer? _ticker;

  final Map<String, bool> _enabled = {
    'imsak': false,
    'subuh': true,
    'dzuhur': true,
    'ashar': true,
    'maghrib': true,
    'isya': true,
  };
  final Set<String> _completedPrayers = {};

  bool _preAdzanAlert = true;
  int _preAlertMinutes = 10;
  String _soundMode = 'adzan'; // 'adzan' | 'vibrate' | 'silent'
  String? _testFeedbackMessage;

  @override
  void initState() {
    super.initState();
    _loadSettingsAndChecklist();
    if (widget.enableLiveTicker) {
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) {
          setState(() => _now = DateTime.now());
        }
      });
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _dateKey(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  bool get _isViewingToday =>
      _selectedDate.year == _now.year &&
      _selectedDate.month == _now.month &&
      _selectedDate.day == _now.day;

  Future<void> _loadSettingsAndChecklist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedCity = prefs.getString(_prefCityKey);
      final savedIhtiyati = prefs.getInt(_prefIhtiyatiKey);
      final savedEnabledRaw = prefs.getString(_prefEnabledKey);
      final savedPreAlert = prefs.getBool(_prefPreAlertKey);
      final savedPreMinutes = prefs.getInt(_prefPreMinutesKey);
      final savedSound = prefs.getString(_prefSoundModeKey);
      final savedDone = prefs.getStringList('$_prefDonePrefix${_dateKey(_selectedDate)}');

      if (!mounted) return;
      setState(() {
        if (savedCity != null) {
          _city = PrayerTimeCalculator.presetById(savedCity);
        }
        if (savedIhtiyati != null) {
          _ihtiyatiMinutes = savedIhtiyati.clamp(0, 5);
        }
        if (savedEnabledRaw != null && savedEnabledRaw.isNotEmpty) {
          try {
            final decoded = jsonDecode(savedEnabledRaw);
            if (decoded is Map<String, dynamic>) {
              decoded.forEach((k, v) {
                if (_enabled.containsKey(k) && v is bool) {
                  _enabled[k] = v;
                }
              });
            }
          } catch (_) {}
        }
        if (savedPreAlert != null) _preAdzanAlert = savedPreAlert;
        if (savedPreMinutes != null) {
          _preAlertMinutes = savedPreMinutes.clamp(5, 20);
        }
        if (savedSound != null && savedSound.isNotEmpty) {
          _soundMode = savedSound;
        }
        _completedPrayers
          ..clear()
          ..addAll(savedDone ?? const <String>[]);
      });
    } catch (_) {}
  }

  Future<void> _loadChecklistForDate(DateTime date) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedDone =
          prefs.getStringList('$_prefDonePrefix${_dateKey(date)}') ?? const [];
      if (!mounted) return;
      setState(() {
        _completedPrayers
          ..clear()
          ..addAll(savedDone);
      });
    } catch (_) {}
  }

  Future<void> _persistPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefCityKey, _city.id);
      await prefs.setInt(_prefIhtiyatiKey, _ihtiyatiMinutes);
      await prefs.setString(_prefEnabledKey, jsonEncode(_enabled));
      await prefs.setBool(_prefPreAlertKey, _preAdzanAlert);
      await prefs.setInt(_prefPreMinutesKey, _preAlertMinutes);
      await prefs.setString(_prefSoundModeKey, _soundMode);
    } catch (_) {}
  }

  Future<void> _togglePrayerCompleted(String key) async {
    HapticFeedback.selectionClick();
    setState(() {
      if (_completedPrayers.contains(key)) {
        _completedPrayers.remove(key);
      } else {
        _completedPrayers.add(key);
      }
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        '$_prefDonePrefix${_dateKey(_selectedDate)}',
        _completedPrayers.toList(),
      );
    } catch (_) {}
  }

  Future<void> _toggleAll(bool value) async {
    HapticFeedback.selectionClick();
    setState(() {
      for (final key in _enabled.keys) {
        _enabled[key] = value;
      }
    });
    await _persistPreferences();
  }

  void _shiftDate(int deltaDays) {
    final next = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day + deltaDays,
    );
    setState(() {
      _selectedDate = next;
      _testFeedbackMessage = null;
    });
    _loadChecklistForDate(next);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2025, 1, 1),
      lastDate: DateTime(2029, 12, 31),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = picked;
        _testFeedbackMessage = null;
      });
      _loadChecklistForDate(picked);
    }
  }

  void _openCityAndCalibrationSheet() {
    showAdaptiveFrostedSheet(
      context: context,
      child: StatefulBuilder(
        builder: (ctx, setSheetState) {
          final isDark = Theme.of(ctx).brightness == Brightness.dark;
          final titleColor =
              isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
          final subColor =
              isDark ? AppColors.textDarkSecondary : AppColors.neutral500;
          final accentColor =
              isDark ? AppColors.brandAccentYellow : AppColors.brandPrimary;

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Lokasi & Kalibrasi Hisab',
                style: AppTypography.h2.copyWith(color: titleColor),
              ),
              const SizedBox(height: 4),
              Text(
                'Metode Kemenag RI / MABIMS (Subuh 20°, Isya 18°). Koreksi ihtiyati berlaku ke seluruh jadwal.',
                style: AppTypography.caption.copyWith(color: subColor),
              ),
              const SizedBox(height: AppSpacing.s16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Koreksi Ihtiyati (+$_ihtiyatiMinutes menit)',
                      style: AppTypography.label.copyWith(
                        color: titleColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final minVal in [0, 1, 2, 3]) ...[
                        Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: ChoiceChip(
                            label: Text('+$minVal'),
                            selected: _ihtiyatiMinutes == minVal,
                            onSelected: (_) {
                              setState(() => _ihtiyatiMinutes = minVal);
                              setSheetState(() {});
                              _persistPreferences();
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s12),
              Divider(
                color: isDark ? AppColors.hairlineDark : AppColors.hairline,
              ),
              const SizedBox(height: AppSpacing.s8),
              for (final preset in PrayerTimeCalculator.presets)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    preset.id == _city.id
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: preset.id == _city.id ? accentColor : subColor,
                  ),
                  title: Text(
                    preset.name,
                    style: AppTypography.title.copyWith(color: titleColor),
                  ),
                  subtitle: Text(
                    '${preset.region} • ${preset.latitude.toStringAsFixed(2)}°, ${preset.longitude.toStringAsFixed(2)}°',
                    style: AppTypography.caption.copyWith(color: subColor),
                  ),
                  onTap: () {
                    setState(() => _city = preset);
                    _persistPreferences();
                    Navigator.pop(ctx);
                  },
                ),
            ],
          );
        },
      ),
    );
  }

  String _formatDateLabel(DateTime dt) {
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
    final prefix = _isViewingToday ? 'Hari Ini • ' : '';
    return '$prefix${days[dt.weekday - 1]}, ${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  String _formatDuration(Duration d) {
    final safe = d.isNegative ? Duration.zero : d;
    final h = safe.inHours.toString().padLeft(2, '0');
    final m = (safe.inMinutes % 60).toString().padLeft(2, '0');
    final s = (safe.inSeconds % 60).toString().padLeft(2, '0');
    return '${h}j ${m}m ${s}d';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final entries = PrayerTimeCalculator.calculateForDate(
      date: _selectedDate,
      city: _city,
      ihtiyatiMinutes: _ihtiyatiMinutes,
    );
    final reminderCapableCount =
        entries.where((e) => e.isReminderCapable).length;
    final activeCount =
        entries.where((e) => e.isReminderCapable && (_enabled[e.key] ?? false)).length;

    // Hitung waktu shalat fardhu/aktif berikutnya berdasarkan jam aktual saat ini
    final todayEntries = PrayerTimeCalculator.calculateForDate(
      date: _now,
      city: _city,
      ihtiyatiMinutes: _ihtiyatiMinutes,
    );
    final tomorrowEntries = PrayerTimeCalculator.calculateForDate(
      date: _now.add(const Duration(days: 1)),
      city: _city,
      ihtiyatiMinutes: _ihtiyatiMinutes,
    );

    final fardhuToday = todayEntries.where((e) => e.isFardhu).toList();
    CalculatedPrayerEntry nextPrayer = tomorrowEntries.firstWhere(
      (e) => e.key == 'subuh',
      orElse: () => tomorrowEntries.first,
    );
    CalculatedPrayerEntry prevPrayer = fardhuToday.last;

    for (var i = 0; i < fardhuToday.length; i++) {
      if (fardhuToday[i].dateTime.isAfter(_now)) {
        nextPrayer = fardhuToday[i];
        prevPrayer = i > 0
            ? fardhuToday[i - 1]
            : PrayerTimeCalculator.calculateForDate(
                date: _now.subtract(const Duration(days: 1)),
                city: _city,
                ihtiyatiMinutes: _ihtiyatiMinutes,
              ).last;
        break;
      }
    }

    final totalSpanSec =
        nextPrayer.dateTime.difference(prevPrayer.dateTime).inSeconds.clamp(1, 86400);
    final elapsedSec =
        _now.difference(prevPrayer.dateTime).inSeconds.clamp(0, totalSpanSec);
    final countdownProgress = (elapsedSec / totalSpanSec).clamp(0.0, 1.0);
    final remaining = nextPrayer.dateTime.difference(_now);

    final fardhuEntries = entries.where((e) => e.isFardhu).toList();
    final completedFardhuCount =
        fardhuEntries.where((e) => _completedPrayers.contains(e.key)).length;

    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;
    final accentColor =
        isDark ? AppColors.brandAccentYellow : AppColors.brandPrimary;
    final dividerColor = isDark ? AppColors.hairlineDark : AppColors.hairline;

    final nextActiveReminder = todayEntries.firstWhere(
      (e) =>
          e.isReminderCapable &&
          (_enabled[e.key] ?? false) &&
          e.dateTime.isAfter(_now),
      orElse: () => nextPrayer,
    );

    return Scaffold(
      backgroundColor: isDark ? AppColors.canvasDark : AppColors.canvasMobile,
      body: GlassMeshBackdrop(
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              SmkRoundedHeader(
                bottomRadius: 0,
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
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Waktu Azan & Ibadah',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          InkWell(
                            onTap: _openCityAndCalibrationSheet,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    '${_city.name} (${_city.zoneLabel})',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.85),
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.tune_rounded,
                                  size: 13,
                                  color: AppColors.brandAccentYellow
                                      .withValues(alpha: 0.95),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    StatusBadge(
                      label: '$activeCount/$reminderCapableCount Aktif',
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
                    AppSpacing.s32,
                  ),
                  children: [
                    // Hero Countdown Langsung Menuju Waktu Shalat Berikutnya
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.s20),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusCardLarge,
                        ),
                        gradient: AppColors.headerEmeraldGradient,
                        border: Border.all(
                          color: AppColors.brandAccentYellow
                              .withValues(alpha: 0.38),
                        ),
                        boxShadow: AppSpacing.elevation2,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  gradient: AppColors.amtYellowGradient,
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusInput,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.mosque_outlined,
                                  size: 25,
                                  color: AppColors.brandDarkPine,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Waktu Shalat Berikutnya',
                                      style: TextStyle(
                                        color: AppColors.brandAccentYellow,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${nextPrayer.name} • ${nextPrayer.formattedTime} ${_city.zoneLabel}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 19,
                                        fontWeight: FontWeight.w600,
                                        fontFeatures: [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Tersisa ${_formatDuration(remaining)} lagi',
                                      style: TextStyle(
                                        color: Colors.white.withValues(alpha: 0.88),
                                        fontSize: 12.5,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s16),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: countdownProgress,
                              minHeight: 5,
                              backgroundColor: Colors.white.withValues(alpha: 0.16),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.brandAccentYellow,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s12),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Hisab Kemenag RI • Ihtiyati +$_ihtiyatiMinutes mnt',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.78),
                                    fontSize: 11.5,
                                  ),
                                ),
                              ),
                              TextButton.icon(
                                onPressed: _openCityAndCalibrationSheet,
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.brandAccentYellow,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  minimumSize: const Size(0, 32),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                icon: const Icon(
                                  Icons.location_on_outlined,
                                  size: 14,
                                ),
                                label: const Text(
                                  'Ganti Kota',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ).animateStaggered(0),
                    const SizedBox(height: AppSpacing.s12),

                    // Navigator Tanggal & Ringkasan Tracker Shalat Fardhu Harian
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.s12),
                      decoration: AppDecorations.cleanCard(isDark: isDark),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              IconButton(
                                tooltip: 'Hari Sebelumnya',
                                onPressed: () => _shiftDate(-1),
                                icon: Icon(
                                  Icons.chevron_left_rounded,
                                  color: titleColor,
                                ),
                              ),
                              Expanded(
                                child: InkWell(
                                  onTap: _pickDate,
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusButton,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 6,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.calendar_today_outlined,
                                          size: 15,
                                          color: accentColor,
                                        ),
                                        const SizedBox(width: 6),
                                        Flexible(
                                          child: Text(
                                            _formatDateLabel(_selectedDate),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTypography.label.copyWith(
                                              color: titleColor,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Hari Berikutnya',
                                onPressed: () => _shiftDate(1),
                                icon: Icon(
                                  Icons.chevron_right_rounded,
                                  color: titleColor,
                                ),
                              ),
                            ],
                          ),
                          Divider(color: dividerColor, height: 12),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s8,
                              vertical: 4,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Catatan Shalat Fardhu (${_isViewingToday ? 'Hari Ini' : 'Tanggal Ini'})',
                                    style: AppTypography.caption.copyWith(
                                      color: subColor,
                                    ),
                                  ),
                                ),
                                StatusBadge(
                                  label: '$completedFardhuCount/5 Selesai',
                                  textColor: completedFardhuCount == 5
                                      ? AppColors.success
                                      : accentColor,
                                  backgroundColor: completedFardhuCount == 5
                                      ? AppColors.successBg
                                      : (isDark
                                          ? AppColors.surfaceElevatedDark
                                          : AppColors.brandSoft),
                                  isMono: true,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ).animateStaggered(1),
                    const SizedBox(height: AppSpacing.s16),

                    // Kartu Daftar Jadwal + Checklist Ibadah + Pengingat Per Waktu
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Jadwal & Checklist Ibadah',
                            style: AppTypography.h2.copyWith(color: titleColor),
                          ),
                        ),
                        TextButton(
                          onPressed: () => _toggleAll(
                            activeCount < reminderCapableCount,
                          ),
                          child: Text(
                            activeCount < reminderCapableCount
                                ? 'Aktifkan Semua'
                                : 'Matikan Semua',
                          ),
                        ),
                      ],
                    ).animateStaggered(2),
                    const SizedBox(height: AppSpacing.s8),
                    Container(
                      decoration: AppDecorations.cleanCard(isDark: isDark),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          for (var i = 0; i < entries.length; i++) ...[
                            if (i > 0) Divider(color: dividerColor, height: 1),
                            Builder(
                              builder: (context) {
                                final item = entries[i];
                                final isNext =
                                    _isViewingToday && item.key == nextPrayer.key;
                                final isDone =
                                    _completedPrayers.contains(item.key);
                                final isReminderOn = _enabled[item.key] ?? false;

                                return Container(
                                  color: isNext
                                      ? (isDark
                                          ? AppColors.surfaceElevatedDark
                                          : AppColors.brandSoft
                                              .withValues(alpha: 0.45))
                                      : null,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.s16,
                                    vertical: AppSpacing.s12,
                                  ),
                                  child: Row(
                                    children: [
                                      if (item.isFardhu)
                                        Tooltip(
                                          message: isDone
                                              ? 'Tandai belum shalat'
                                              : 'Tandai sudah shalat',
                                          child: InkWell(
                                            onTap: () =>
                                                _togglePrayerCompleted(item.key),
                                            borderRadius: BorderRadius.circular(
                                              AppSpacing.radiusButton,
                                            ),
                                            child: AnimatedContainer(
                                              duration: const Duration(
                                                milliseconds: 160,
                                              ),
                                              width: 36,
                                              height: 36,
                                              decoration: BoxDecoration(
                                                color: isDone
                                                    ? AppColors.success
                                                    : (isDark
                                                        ? AppColors
                                                            .surfaceElevatedDark
                                                        : AppColors
                                                            .surfaceSubtle),
                                                borderRadius:
                                                    BorderRadius.circular(
                                                  AppSpacing.radiusButton,
                                                ),
                                                border: Border.all(
                                                  color: isDone
                                                      ? AppColors.success
                                                      : dividerColor,
                                                ),
                                              ),
                                              child: Icon(
                                                isDone
                                                    ? Icons.check_rounded
                                                    : Icons.circle_outlined,
                                                size: 18,
                                                color: isDone
                                                    ? Colors.white
                                                    : subColor,
                                              ),
                                            ),
                                          ),
                                        )
                                      else
                                        Container(
                                          width: 36,
                                          height: 36,
                                          decoration: BoxDecoration(
                                            color: isDark
                                                ? AppColors.surfaceElevatedDark
                                                : AppColors.accentSapphireBg,
                                            borderRadius: BorderRadius.circular(
                                              AppSpacing.radiusButton,
                                            ),
                                          ),
                                          child: Icon(
                                            item.key == 'terbit'
                                                ? Icons.wb_sunny_outlined
                                                : Icons.nights_stay_outlined,
                                            size: 18,
                                            color: isDark
                                                ? AppColors.brandAccentYellow
                                                : AppColors.accentSapphire,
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
                                              spacing: 6,
                                              runSpacing: 4,
                                              children: [
                                                Text(
                                                  item.name,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: AppTypography.title
                                                      .copyWith(
                                                    color: titleColor,
                                                  ),
                                                ),
                                                if (isNext)
                                                  const StatusBadge(
                                                    label: 'Berikutnya',
                                                    textColor:
                                                        AppColors.brandDarkPine,
                                                    backgroundColor:
                                                        AppColors
                                                            .brandAccentYellow,
                                                  ),
                                              ],
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              item.desc,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTypography.caption
                                                  .copyWith(color: subColor),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.s8),
                                      Text(
                                        item.formattedTime,
                                        style: AppTypography.mono.copyWith(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w600,
                                          color: isNext ? accentColor : titleColor,
                                        ),
                                      ),
                                      if (item.isReminderCapable) ...[
                                        const SizedBox(width: AppSpacing.s4),
                                        Switch(
                                          value: isReminderOn,
                                          activeThumbColor: accentColor,
                                          onChanged: (v) {
                                            setState(() => _enabled[item.key] = v);
                                            _persistPreferences();
                                          },
                                        ),
                                      ] else
                                        const SizedBox(width: 52),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ],
                      ),
                    ).animateStaggered(3),
                    const SizedBox(height: AppSpacing.s16),

                    // Preferensi Pengingat Persisten + Uji Notifikasi Lokal
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.s16),
                      decoration: AppDecorations.cleanCard(isDark: isDark),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.notifications_active_outlined,
                                size: 20,
                                color: accentColor,
                              ),
                              const SizedBox(width: AppSpacing.s12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Peringatan Awal Sebelum Azan',
                                      style: AppTypography.title.copyWith(
                                        color: titleColor,
                                      ),
                                    ),
                                    Text(
                                      'Aktif $_preAlertMinutes menit sebelum masuk waktu shalat',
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
                                onChanged: (v) {
                                  setState(() => _preAdzanAlert = v);
                                  _persistPreferences();
                                },
                              ),
                            ],
                          ),
                          if (_preAdzanAlert) ...[
                            const SizedBox(height: AppSpacing.s8),
                            Wrap(
                              spacing: AppSpacing.s8,
                              children: [
                                for (final mins in [5, 10, 15])
                                  ChoiceChip(
                                    label: Text('$mins menit'),
                                    selected: _preAlertMinutes == mins,
                                    onSelected: (_) {
                                      setState(() => _preAlertMinutes = mins);
                                      _persistPreferences();
                                    },
                                  ),
                              ],
                            ),
                          ],
                          const SizedBox(height: AppSpacing.s12),
                          Divider(color: dividerColor, height: 1),
                          const SizedBox(height: AppSpacing.s12),
                          Text(
                            'Mode Nada Pengingat',
                            style: AppTypography.label.copyWith(
                              color: titleColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s8),
                          Wrap(
                            spacing: AppSpacing.s8,
                            runSpacing: AppSpacing.s8,
                            children: [
                              for (final pair in const [
                                ('adzan', 'Suara Adzan'),
                                ('vibrate', 'Getar Saja'),
                                ('silent', 'Hening (Banner)'),
                              ])
                                ChoiceChip(
                                  label: Text(pair.$2),
                                  selected: _soundMode == pair.$1,
                                  onSelected: (_) {
                                    setState(() => _soundMode = pair.$1);
                                    _persistPreferences();
                                  },
                                ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s12),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () {
                                HapticFeedback.mediumImpact();
                                final preNote = _preAdzanAlert
                                    ? ' & pengingat $_preAlertMinutes mnt sebelumnya'
                                    : '';
                                final modeLabel = switch (_soundMode) {
                                  'vibrate' => 'Mode Getar',
                                  'silent' => 'Mode Hening',
                                  _ => 'Suara Adzan',
                                };
                                setState(() {
                                  _testFeedbackMessage =
                                      'Pengingat aktif ($modeLabel) siap untuk ${nextActiveReminder.name} pukul ${nextActiveReminder.formattedTime} ${_city.zoneLabel}$preNote.';
                                });
                              },
                              icon: const Icon(
                                Icons.play_circle_outline_rounded,
                                size: 18,
                              ),
                              label: const Text('Uji Pengingat Sekarang'),
                            ),
                          ),
                          if (_testFeedbackMessage != null) ...[
                            const SizedBox(height: AppSpacing.s8),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(AppSpacing.s12),
                              decoration: AppDecorations.softTintedCard(
                                accent: AppColors.success,
                                isDark: isDark,
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.check_circle_outline_rounded,
                                    size: 18,
                                    color: AppColors.success,
                                  ),
                                  const SizedBox(width: AppSpacing.s8),
                                  Expanded(
                                    child: Text(
                                      _testFeedbackMessage!,
                                      style: AppTypography.caption.copyWith(
                                        color: isDark
                                            ? AppColors.textDarkPrimary
                                            : AppColors.neutral900,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ).animateStaggered(4),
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
