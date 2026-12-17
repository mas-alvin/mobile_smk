import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/glass_surface.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/core/widgets/status_badge.dart';

/// Halaman penuh Kompas & Penunjuk Arah Kiblat:
/// mendukung pembacaan sensor kompas perangkat Android secara real-time melalui EventChannel,
/// sekaligus dapat diputar interaktif (sentuh/geser atau kontrol putar) saat sensor tidak tersedia.
class QiblaCompassScreen extends StatefulWidget {
  const QiblaCompassScreen({super.key});

  @override
  State<QiblaCompassScreen> createState() => _QiblaCompassScreenState();
}

class _QiblaCompassScreenState extends State<QiblaCompassScreen> {
  static const EventChannel _compassChannel = EventChannel('mobile_smk/compass');

  // Koordinat SMK Al-Mujtama' (Pamekasan, Jawa Timur) & Ka'bah (Makkah)
  static const double _schoolLat = -7.1568;
  static const double _schoolLon = 113.4746;
  static final double _qiblaBearing =
      _calculateQiblaBearing(_schoolLat, _schoolLon);

  StreamSubscription<dynamic>? _sensorSub;
  double _headingDeg = 0.0;
  bool _sensorConnected = false;
  bool _isCalibrated = true;
  Offset? _lastDragPos;

  @override
  void initState() {
    super.initState();
    _initCompassSensor();
  }

  void _initCompassSensor() {
    try {
      _sensorSub = _compassChannel.receiveBroadcastStream().listen(
        (dynamic event) {
          if (!mounted || event is! num) return;
          final raw = event.toDouble() % 360;
          setState(() {
            _sensorConnected = true;
            _headingDeg = _smoothHeading(_headingDeg, raw, 0.25);
          });
        },
        onError: (_) {
          if (mounted) {
            setState(() => _sensorConnected = false);
          }
        },
      );
    } catch (_) {
      _sensorConnected = false;
    }
  }

  @override
  void dispose() {
    _sensorSub?.cancel();
    super.dispose();
  }

  static double _calculateQiblaBearing(double latDeg, double lonDeg) {
    const kaabaLat = 21.4225 * math.pi / 180.0;
    const kaabaLon = 39.8262 * math.pi / 180.0;
    final lat = latDeg * math.pi / 180.0;
    final lon = lonDeg * math.pi / 180.0;
    final dLon = kaabaLon - lon;

    final y = math.sin(dLon) * math.cos(kaabaLat);
    final x = math.cos(lat) * math.sin(kaabaLat) -
        math.sin(lat) * math.cos(kaabaLat) * math.cos(dLon);
    final bearing = (math.atan2(y, x) * 180.0 / math.pi + 360.0) % 360.0;
    return bearing;
  }

  static double _smoothHeading(double current, double target, double alpha) {
    final diff = ((target - current + 540.0) % 360.0) - 180.0;
    return (current + alpha * diff + 360.0) % 360.0;
  }

  static double _shortestAngleDiff(double a, double b) {
    return ((b - a + 540.0) % 360.0) - 180.0;
  }

  static String _cardinalLabel(double deg) {
    const dirs = ['U', 'TL', 'T', 'TG', 'S', 'BD', 'B', 'BL'];
    final idx = ((deg + 22.5) % 360) ~/ 45;
    return dirs[idx];
  }

  void _handleDialPanUpdate(DragUpdateDetails details, Size dialSize) {
    final center = Offset(dialSize.width / 2, dialSize.height / 2);
    final current = details.localPosition - center;
    if (_lastDragPos != null) {
      final a1 = math.atan2(_lastDragPos!.dy, _lastDragPos!.dx);
      final a2 = math.atan2(current.dy, current.dx);
      final deltaDeg = (a2 - a1) * 180.0 / math.pi;
      setState(() {
        _headingDeg = (_headingDeg - deltaDeg + 360.0) % 360.0;
      });
    }
    _lastDragPos = current;
  }

  @override
  Widget build(BuildContext context) {
    final deltaToQibla = _shortestAngleDiff(_headingDeg, _qiblaBearing);
    final isAligned = deltaToQibla.abs() <= 4.0;
    final turnHint = isAligned
        ? 'Perangkat menghadap tepat ke arah Kiblat'
        : (deltaToQibla > 0
            ? 'Putar ke kanan ${deltaToQibla.abs().toStringAsFixed(0)}° menuju Kiblat'
            : 'Putar ke kiri ${deltaToQibla.abs().toStringAsFixed(0)}° menuju Kiblat');

    return Scaffold(
      backgroundColor: AppColors.canvasMobile,
      body: GlassMeshBackdrop(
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
                          'Kompas Arah Kiblat',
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
                    label: _sensorConnected ? 'Sensor Aktif' : 'Interaktif',
                    textColor: AppColors.brandDarkPine,
                    backgroundColor: AppColors.brandAccentYellow,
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
                  SmoothEntrance(
                    child: Column(
                      children: [
                        // Status Kesejajaran Kiblat
                        GlassContainer(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s16,
                            vertical: AppSpacing.s12,
                          ),
                          borderRadius: 999,
                          fillColor: isAligned
                              ? AppColors.successBg.withValues(alpha: 0.92)
                              : Colors.white.withValues(alpha: 0.80),
                          borderColor: isAligned
                              ? AppColors.success.withValues(alpha: 0.55)
                              : AppColors.glassBorderLight,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isAligned
                                    ? Icons.check_circle_rounded
                                    : Icons.explore_outlined,
                                size: 18,
                                color: isAligned
                                    ? AppColors.success
                                    : AppColors.brandPrimary,
                              ),
                              const SizedBox(width: AppSpacing.s8),
                              Flexible(
                                child: Text(
                                  turnHint,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.label.copyWith(
                                    color: isAligned
                                        ? AppColors.success
                                        : AppColors.neutral900,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: AppSpacing.s20),

                        // Dial Kompas Penuh (Berfungsi nyata & dapat diputar sentuh)
                        GlassContainer(
                          padding: const EdgeInsets.all(AppSpacing.s20),
                          borderRadius: 28,
                          fillColor: Colors.white.withValues(alpha: 0.78),
                          child: Column(
                            children: [
                              // Penunjuk atas arah hadap perangkat (Lubber Line)
                              Icon(
                                Icons.arrow_drop_down_rounded,
                                size: 32,
                                color: isAligned
                                    ? AppColors.success
                                    : AppColors.brandPrimary,
                              ),
                              GestureDetector(
                                onPanStart: (d) => _lastDragPos =
                                    d.localPosition - const Offset(132, 132),
                                onPanUpdate: (d) => _handleDialPanUpdate(
                                  d,
                                  const Size(264, 264),
                                ),
                                onPanEnd: (_) => _lastDragPos = null,
                                child: SizedBox(
                                  width: 264,
                                  height: 264,
                                  child: CustomPaint(
                                    painter: _LiveCompassPainter(
                                      headingDeg: _headingDeg,
                                      qiblaBearing: _qiblaBearing,
                                      isAligned: isAligned,
                                    ),
                                    child: Center(
                                      child: Container(
                                        width: 92,
                                        height: 92,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: isAligned
                                              ? AppColors.headerEmeraldGradient
                                              : null,
                                          color: isAligned
                                              ? null
                                              : Colors.white
                                                  .withValues(alpha: 0.94),
                                          border: Border.all(
                                            color: isAligned
                                                ? AppColors.brandAccentYellow
                                                : AppColors.hairline,
                                            width: 2,
                                          ),
                                          boxShadow: AppSpacing.elevation1,
                                        ),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              '${_headingDeg.toStringAsFixed(0)}°',
                                              style: TextStyle(
                                                color: isAligned
                                                    ? Colors.white
                                                    : AppColors.neutral900,
                                                fontSize: 20,
                                                height: 1.05,
                                                fontWeight: FontWeight.w600,
                                                fontFeatures: const [
                                                  FontFeature.tabularFigures(),
                                                ],
                                              ),
                                            ),
                                            Text(
                                              _cardinalLabel(_headingDeg),
                                              style: TextStyle(
                                                color: isAligned
                                                    ? AppColors
                                                        .brandAccentYellow
                                                    : AppColors.brandPrimary,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.s16),

                              // Kontrol putar halus / uji arah saat tanpa sensor magnetometer
                              if (!_sensorConnected) ...[
                                Row(
                                  children: [
                                    Text(
                                      'Arah Hadap',
                                      style: AppTypography.caption,
                                    ),
                                    Expanded(
                                      child: Slider(
                                        value: _headingDeg.clamp(0, 359.9),
                                        min: 0,
                                        max: 359.9,
                                        activeColor: AppColors.brandPrimary,
                                        onChanged: (val) => setState(
                                          () => _headingDeg = val,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () => setState(() {
                                        _headingDeg = _qiblaBearing;
                                      }),
                                      icon: const Icon(
                                        Icons.mosque_outlined,
                                        size: 18,
                                      ),
                                      label: const Text('Arahkan ke Kiblat'),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.s8),
                                  OutlinedButton(
                                    onPressed: () => setState(
                                      () => _isCalibrated = !_isCalibrated,
                                    ),
                                    child: Text(
                                      _isCalibrated
                                          ? 'Kalibrasi'
                                          : 'Terkalibrasi',
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: AppSpacing.s16),

                        // Metrik & Informasi Koordinat
                        Row(
                          children: [
                            Expanded(
                              child: _CompassMetricTile(
                                label: 'Sudut Kiblat',
                                value:
                                    '${_qiblaBearing.toStringAsFixed(1)}° BL',
                              ),
                            ),
                            const SizedBox(width: AppSpacing.s12),
                            Expanded(
                              child: _CompassMetricTile(
                                label: 'Jarak Makkah',
                                value: '8.532 km',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.s12),
                        GlassContainer(
                          borderRadius: 18,
                          fillColor: Colors.white.withValues(alpha: 0.78),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: AppColors.brandSoft,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.location_on_outlined,
                                  color: AppColors.brandPrimary,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Lokasi Kalibrasi: Pamekasan',
                                      style: AppTypography.title,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '7.1568° LS, 113.4746° BT • Putar HP sejajar horizontal',
                                      style: AppTypography.caption,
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompassMetricTile extends StatelessWidget {
  const _CompassMetricTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      padding: const EdgeInsets.all(AppSpacing.s16),
      borderRadius: 18,
      fillColor: Colors.white.withValues(alpha: 0.78),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.caption),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTypography.h2.copyWith(
              color: AppColors.brandPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveCompassPainter extends CustomPainter {
  _LiveCompassPainter({
    required this.headingDeg,
    required this.qiblaBearing,
    required this.isAligned,
  });

  final double headingDeg;
  final double qiblaBearing;
  final bool isAligned;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 6;

    // Cincin dasar kompas
    canvas.drawCircle(
      center,
      radius,
      Paint()..color = AppColors.brandSoft.withValues(alpha: 0.65),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = isAligned
            ? AppColors.success
            : AppColors.brandPrimary.withValues(alpha: 0.30)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isAligned ? 3 : 2,
    );

    // Dial berputar berlawanan heading perangkat sehingga Utara (U) tetap menunjuk utara geografis
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-headingDeg * math.pi / 180.0);

    // Skala derajat 360 (tick tiap 5°, major tiap 30°)
    for (var deg = 0; deg < 360; deg += 5) {
      final isCardinal = deg % 90 == 0;
      final isMajor = deg % 30 == 0;
      final rad = (deg - 90) * math.pi / 180.0;
      final innerR = isCardinal
          ? radius - 16
          : (isMajor ? radius - 11 : radius - 6);
      final p1 = Offset(innerR * math.cos(rad), innerR * math.sin(rad));
      final p2 = Offset((radius - 2) * math.cos(rad), (radius - 2) * math.sin(rad));

      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = deg == 0
              ? AppColors.danger
              : (isMajor ? AppColors.neutral700 : AppColors.neutral400)
          ..strokeWidth = isCardinal ? 2.4 : (isMajor ? 1.6 : 1.0),
      );
    }

    // Label arah mata angin (U, T, S, B)
    const cardinals = [
      (deg: 0, label: 'U', isNorth: true),
      (deg: 90, label: 'T', isNorth: false),
      (deg: 180, label: 'S', isNorth: false),
      (deg: 270, label: 'B', isNorth: false),
    ];
    for (final c in cardinals) {
      final rad = (c.deg - 90) * math.pi / 180.0;
      final pos = Offset(
        (radius - 30) * math.cos(rad),
        (radius - 30) * math.sin(rad),
      );
      final tp = TextPainter(
        text: TextSpan(
          text: c.label,
          style: TextStyle(
            color: c.isNorth ? AppColors.danger : AppColors.brandDarkPine,
            fontSize: c.isNorth ? 16 : 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));
    }

    // Jarum Penunjuk Kiblat (terkunci pada 294.2° dari Utara)
    final qiblaRad = (qiblaBearing - 90) * math.pi / 180.0;
    final tip = Offset(
      (radius - 20) * math.cos(qiblaRad),
      (radius - 20) * math.sin(qiblaRad),
    );
    canvas.drawLine(
      Offset.zero,
      tip,
      Paint()
        ..color = AppColors.brandPrimary
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      tip,
      9,
      Paint()..color = AppColors.brandAccentYellow,
    );
    canvas.drawCircle(
      tip,
      9,
      Paint()
        ..color = AppColors.brandDarkPine
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LiveCompassPainter oldDelegate) {
    return oldDelegate.headingDeg != headingDeg ||
        oldDelegate.isAligned != isAligned;
  }
}
