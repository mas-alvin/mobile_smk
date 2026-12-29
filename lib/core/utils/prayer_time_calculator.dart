import 'dart:math' as math;

/// Representasi satu kota/wilayah acuan hisab waktu shalat Indonesia.
class PrayerCityPreset {
  const PrayerCityPreset({
    required this.id,
    required this.name,
    required this.region,
    required this.latitude,
    required this.longitude,
    required this.timezoneOffsetHours,
  });

  final String id;
  final String name;
  final String region;
  final double latitude;
  final double longitude;
  final double timezoneOffsetHours;

  String get zoneLabel => switch (timezoneOffsetHours.round()) {
        8 => 'WITA',
        9 => 'WIT',
        _ => 'WIB',
      };
}

/// Satu entri waktu shalat hasil perhitungan astronomi harian.
class CalculatedPrayerEntry {
  const CalculatedPrayerEntry({
    required this.key,
    required this.name,
    required this.desc,
    required this.dateTime,
    required this.minuteOfDay,
    required this.formattedTime,
    required this.isFardhu,
    this.isReminderCapable = true,
  });

  final String key;
  final String name;
  final String desc;
  final DateTime dateTime;
  final int minuteOfDay;
  final String formattedTime;
  final bool isFardhu;
  final bool isReminderCapable;
}

/// Kalkulator Waktu Shalat murni Dart (metode Kemenag RI / MABIMS: Subuh 20°, Isya 18°,
/// Ashar Syafi'i, dengan koreksi ihtiyati dalam menit) untuk bekerja penuh secara luring & real-time.
abstract final class PrayerTimeCalculator {
  static const List<PrayerCityPreset> presets = [
    PrayerCityPreset(
      id: 'pamekasan',
      name: 'Pamekasan (SMK Al-Mujtama\')',
      region: 'Madura, Jawa Timur',
      latitude: -7.1568,
      longitude: 113.4746,
      timezoneOffsetHours: 7,
    ),
    PrayerCityPreset(
      id: 'sampang',
      name: 'Kab. Sampang',
      region: 'Madura, Jawa Timur',
      latitude: -7.1872,
      longitude: 113.2394,
      timezoneOffsetHours: 7,
    ),
    PrayerCityPreset(
      id: 'bangkalan',
      name: 'Kab. Bangkalan',
      region: 'Madura, Jawa Timur',
      latitude: -7.0455,
      longitude: 112.7351,
      timezoneOffsetHours: 7,
    ),
    PrayerCityPreset(
      id: 'sumenep',
      name: 'Kab. Sumenep',
      region: 'Madura, Jawa Timur',
      latitude: -7.0083,
      longitude: 113.8576,
      timezoneOffsetHours: 7,
    ),
    PrayerCityPreset(
      id: 'surabaya',
      name: 'Kota Surabaya',
      region: 'Jawa Timur',
      latitude: -7.2575,
      longitude: 112.7521,
      timezoneOffsetHours: 7,
    ),
    PrayerCityPreset(
      id: 'malang',
      name: 'Kota Malang',
      region: 'Jawa Timur',
      latitude: -7.9666,
      longitude: 112.6326,
      timezoneOffsetHours: 7,
    ),
    PrayerCityPreset(
      id: 'yogyakarta',
      name: 'DI Yogyakarta',
      region: 'Jawa Tengah & DIY',
      latitude: -7.7956,
      longitude: 110.3695,
      timezoneOffsetHours: 7,
    ),
    PrayerCityPreset(
      id: 'bandung',
      name: 'Kota Bandung',
      region: 'Jawa Barat',
      latitude: -6.9175,
      longitude: 107.6191,
      timezoneOffsetHours: 7,
    ),
    PrayerCityPreset(
      id: 'jakarta',
      name: 'DKI Jakarta',
      region: 'Jabodetabek',
      latitude: -6.2088,
      longitude: 106.8456,
      timezoneOffsetHours: 7,
    ),
  ];

  static PrayerCityPreset presetById(String? id) {
    final clean = (id ?? '').trim().toLowerCase();
    for (final c in presets) {
      if (c.id == clean) return c;
    }
    return presets.first;
  }

  /// Menghitung jadwal waktu Imsak, Subuh, Terbit, Dzuhur, Ashar, Maghrib, dan Isya
  /// untuk `date` & lokasi `city` yang diberikan.
  static List<CalculatedPrayerEntry> calculateForDate({
    required DateTime date,
    required PrayerCityPreset city,
    int ihtiyatiMinutes = 2,
  }) {
    final normalizedDate = DateTime(date.year, date.month, date.day);
    final jd = _julianDay(normalizedDate.year, normalizedDate.month, normalizedDate.day) -
        city.longitude / (15.0 * 24.0);

    final sun = _sunPosition(jd + 0.5);
    final transit = 12.0 + city.timezoneOffsetHours - (city.longitude / 15.0) - sun.eqTimeHours;

    // Kemenag RI / MABIMS: Subuh -20°, Isya -18°, Sunrise/Maghrib -0.8333°
    final fajrOffset = _hourAngleDegrees(20.0, city.latitude, sun.declRad) / 15.0;
    final sunriseOffset = _hourAngleDegrees(0.8333, city.latitude, sun.declRad) / 15.0;
    final asrAltitudeDeg = _asrAltitudeDegrees(city.latitude, sun.declRad, shadowFactor: 1.0);
    final asrOffset = _hourAngleDegrees(-asrAltitudeDeg, city.latitude, sun.declRad) / 15.0;
    final maghribOffset = sunriseOffset;
    final ishaOffset = _hourAngleDegrees(18.0, city.latitude, sun.declRad) / 15.0;

    final ihtiyatiHours = ihtiyatiMinutes / 60.0;
    final subuhHr = transit - fajrOffset + ihtiyatiHours;
    final imsakHr = subuhHr - (10.0 / 60.0);
    final terbitHr = transit - sunriseOffset - (ihtiyatiMinutes > 0 ? 1.0 / 60.0 : 0.0);
    final dzuhurHr = transit + ihtiyatiHours;
    final asharHr = transit + asrOffset + ihtiyatiHours;
    final maghribHr = transit + maghribOffset + ihtiyatiHours;
    final isyaHr = transit + ishaOffset + ihtiyatiHours;

    DateTime buildTime(double hourDecimal) {
      final totalMinutes = (hourDecimal * 60.0).round().clamp(0, 23 * 60 + 59);
      return DateTime(
        normalizedDate.year,
        normalizedDate.month,
        normalizedDate.day,
        totalMinutes ~/ 60,
        totalMinutes % 60,
      );
    }

    String fmt(DateTime dt) =>
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

    CalculatedPrayerEntry makeEntry({
      required String key,
      required String name,
      required String desc,
      required double hours,
      required bool isFardhu,
      bool reminderCapable = true,
    }) {
      final dt = buildTime(hours);
      return CalculatedPrayerEntry(
        key: key,
        name: name,
        desc: desc,
        dateTime: dt,
        minuteOfDay: dt.hour * 60 + dt.minute,
        formattedTime: fmt(dt),
        isFardhu: isFardhu,
        isReminderCapable: reminderCapable,
      );
    }

    return [
      makeEntry(
        key: 'imsak',
        name: 'Imsak',
        desc: 'Persiapan menjelang Subuh (-10 menit)',
        hours: imsakHr,
        isFardhu: false,
      ),
      makeEntry(
        key: 'subuh',
        name: 'Subuh',
        desc: 'Shalat fardhu Subuh berjamaah',
        hours: subuhHr,
        isFardhu: true,
      ),
      makeEntry(
        key: 'terbit',
        name: 'Terbit',
        desc: 'Akhir waktu Subuh & awal Dhuha (+15 mnt)',
        hours: terbitHr,
        isFardhu: false,
        reminderCapable: false,
      ),
      makeEntry(
        key: 'dzuhur',
        name: 'Dzuhur',
        desc: 'Shalat fardhu Dzuhur di masjid sekolah',
        hours: dzuhurHr,
        isFardhu: true,
      ),
      makeEntry(
        key: 'ashar',
        name: 'Ashar',
        desc: 'Shalat fardhu Ashar sebelum kepulangan',
        hours: asharHr,
        isFardhu: true,
      ),
      makeEntry(
        key: 'maghrib',
        name: 'Maghrib',
        desc: 'Shalat fardhu Maghrib awal malam',
        hours: maghribHr,
        isFardhu: true,
      ),
      makeEntry(
        key: 'isya',
        name: 'Isya\'',
        desc: 'Shalat fardhu Isya\' malam hari',
        hours: isyaHr,
        isFardhu: true,
      ),
    ];
  }

  static double _julianDay(int year, int month, int day) {
    var y = year;
    var m = month;
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    final a = y ~/ 100;
    final b = 2 - a + (a ~/ 4);
    return (365.25 * (y + 4716)).floorToDouble() +
        (30.6001 * (m + 1)).floorToDouble() +
        day +
        b -
        1524.5;
  }

  static ({double declRad, double eqTimeHours}) _sunPosition(double jd) {
    final d = jd - 2451545.0;
    final g = _degToRad(_fixAngle(357.529 + 0.98560028 * d));
    final q = _fixAngle(280.459 + 0.98564736 * d);
    final l = _degToRad(
      _fixAngle(q + 1.915 * math.sin(g) + 0.020 * math.sin(2.0 * g)),
    );

    final e = _degToRad(23.439 - 0.00000036 * d);
    final raRad = math.atan2(math.cos(e) * math.sin(l), math.cos(l));
    final raDeg = _fixAngle(_radToDeg(raRad));
    final raHours = raDeg / 15.0;
    final declRad = math.asin(math.sin(e) * math.sin(l));
    final eqTimeHours = _fixHours(q / 15.0 - raHours);

    return (declRad: declRad, eqTimeHours: eqTimeHours);
  }

  static double _asrAltitudeDegrees(
    double latDeg,
    double declRad, {
    double shadowFactor = 1.0,
  }) {
    final latRad = _degToRad(latDeg);
    final tanVal = (latRad - declRad).abs();
    final cotArg = shadowFactor + math.tan(tanVal);
    return _radToDeg(math.atan(1.0 / cotArg));
  }

  static double _hourAngleDegrees(
    double angleBelowHorizonDeg,
    double latDeg,
    double declRad,
  ) {
    final latRad = _degToRad(latDeg);
    final horizonRad = _degToRad(-angleBelowHorizonDeg);
    final numerator = math.sin(horizonRad) - math.sin(latRad) * math.sin(declRad);
    final denominator = math.cos(latRad) * math.cos(declRad);
    final cosH = (numerator / denominator).clamp(-1.0, 1.0);
    return _radToDeg(math.acos(cosH));
  }

  static double _degToRad(double deg) => deg * (math.pi / 180.0);
  static double _radToDeg(double rad) => rad * (180.0 / math.pi);

  static double _fixAngle(double a) {
    var v = a % 360.0;
    if (v < 0) v += 360.0;
    return v;
  }

  static double _fixHours(double h) {
    var v = h - 24.0 * (h / 24.0).floorToDouble();
    if (v > 12.0) v -= 24.0;
    if (v < -12.0) v += 24.0;
    return v;
  }
}
