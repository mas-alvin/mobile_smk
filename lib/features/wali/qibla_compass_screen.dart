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

/// Halaman Kompas Arah Kiblat dengan dukungan Light/Dark Mode, SafeArea, dan sentuh/magnetometer.
class QiblaCompassScreen extends StatefulWidget {
  const QiblaCompassScreen({super.key});

  @override
  State<QiblaCompassScreen> createState() => _QiblaCompassScreenState();
}

class _QiblaCompassScreenState extends State<QiblaCompassScreen> {
  static const EventChannel _magnetometerChannel =
      EventChannel('smk_al_mujtama/magnetometer');

  static const double _schoolLatDeg = -7.1568;
  static const double _schoolLonDeg = 113.4746;

  late final double _qiblaBearing =
      _calculateQiblaBearing(_schoolLatDeg, _schoolLonDeg);

  double _headingDeg = 285.0;
  bool _sensorConnected = false;
  bool _isCalibrated = true;
  StreamSubscription<dynamic>? _sensorSub;
  Offset? _lastDragPos;

  @override
  void initState() {
    super.initState();
    _initCompassSensor();
  }

  void _initCompassSensor() {
    try {
      _sensorSub = _magnetometerChannel.receiveBroadcastStream().listen(
        (dynamic event) {
          if (!mounted) return;
          double? deg;
          if (event is num) {
            deg = event.toDouble();
          } else if (event is Map) {
            final dynamic raw =
                event['heading'] ?? event['azimuth'] ?? event['degrees'];
            if (raw is num) {
              deg = raw.toDouble();
            } else if (event['x'] is num && event['y'] is num) {
              final x = (event['x'] as num).toDouble();
              final y = (event['y'] as num).toDouble();
              deg = (math.atan2(-x, y) * 180.0 / math.pi + 360.0) % 360.0;
            }
          }
          if (deg != null && deg.isFinite) {
            setState(() {
              _sensorConnected = true;
              _headingDeg = _smoothHeading(_headingDeg, deg! % 360.0, 0.25);
            });
          }
        },
        onError: (_) {
          if (mounted) setState(() => _sensorConnected = false);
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
    return (math.atan2(y, x) * 180.0 / math.pi + 360.0) % 360.0;
  }

  static double _smoothHeading(double current, double target, double alpha) {
    final diff = ((target - current + 540.0) % 360.0) - 180.0;
    return (current + alpha * diff + 360.0) % 360.0;
  }

  static double _shortestAngleDiff(double a, double b) =>
      ((b - a + 540.0) % 360.0) - 180.0;

  static String _cardinalLabel(double deg) {
    const dirs = ['U', 'TL', 'T', 'TG', 'S', 'BD', 'B', 'BL'];
    return dirs[((deg + 22.5) % 360) ~/ 45];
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final deltaToQibla = _shortestAngleDiff(_headingDeg, _qiblaBearing);
    final isAligned = deltaToQibla.abs() <= 4.0;
    final turnHint = isAligned
        ? 'Perangkat menghadap tepat ke arah Kiblat'
        : (deltaToQibla > 0
            ? 'Putar ke kanan ${deltaToQibla.abs().toStringAsFixed(0)}° menuju Kiblat'
            : 'Putar ke kiri ${deltaToQibla.abs().toStringAsFixed(0)}° menuju Kiblat');

    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;
    final accentColor =
        isDark ? AppColors.brandAccentYellow : AppColors.brandPrimary;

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
                    Column(
                      children: [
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
                                color: isAligned ? AppColors.success : accentColor,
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
                                        : titleColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ).animateStaggered(0),
                        const SizedBox(height: AppSpacing.s20),
                        GlassContainer(
                          padding: const EdgeInsets.all(AppSpacing.s20),
                          borderRadius: 28,
                          fillColor: Colors.white.withValues(alpha: 0.78),
                          child: Column(
                            children: [
                              Icon(
                                Icons.arrow_drop_down_rounded,
                                size: 32,
                                color: isAligned ? AppColors.success : accentColor,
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
                                      isDark: isDark,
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
                                              : (isDark
                                                  ? AppColors.surfaceElevatedDark
                                                  : Colors.white
                                                      .withValues(alpha: 0.94)),
                                          border: Border.all(
                                            color: isAligned
                                                ? AppColors.brandAccentYellow
                                                : (isDark
                                                    ? AppColors.hairlineDark
                                                    : AppColors.hairline),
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
                                                    : titleColor,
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
                                                    : accentColor,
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
                              if (!_sensorConnected)
                                Row(
                                  children: [
                                    Text(
                                      'Arah Hadap',
                                      style: AppTypography.caption.copyWith(
                                        color: subColor,
                                      ),
                                    ),
                                    Expanded(
                                      child: Slider(
                                        value: _headingDeg.clamp(0, 359.9),
                                        min: 0,
                                        max: 359.9,
                                        activeColor: accentColor,
                                        onChanged: (val) =>
                                            setState(() => _headingDeg = val),
                                      ),
                                    ),
                                  ],
                                ),
                              Row(
                                children: [
                                  Expanded(
                                    child: TactilePress(
                                      onTap: () => setState(
                                        () => _headingDeg = _qiblaBearing,
                                      ),
                                      borderRadius: AppSpacing.radiusButton,
                                      child: OutlinedButton.icon(
                                        onPressed: () => setState(
                                          () => _headingDeg = _qiblaBearing,
                                        ),
                                        icon: const Icon(
                                          Icons.mosque_outlined,
                                          size: 18,
                                        ),
                                        label: const Text('Arahkan ke Kiblat'),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.s8),
                                  TactilePress(
                                    onTap: () => setState(
                                      () => _isCalibrated = !_isCalibrated,
                                    ),
                                    borderRadius: AppSpacing.radiusButton,
                                    child: OutlinedButton(
                                      onPressed: () => setState(
                                        () => _isCalibrated = !_isCalibrated,
                                      ),
                                      child: Text(
                                        _isCalibrated
                                            ? 'Kalibrasi'
                                            : 'Terkalibrasi',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ).animateStaggered(1),
                        const SizedBox(height: AppSpacing.s16),
                        Row(
                          children: [
                            Expanded(
                              child: _CompassMetricTile(
                                label: 'Sudut Kiblat',
                                value:
                                    '${_qiblaBearing.toStringAsFixed(1)}° Barat Laut',
                              ),
                            ),
                            const SizedBox(width: AppSpacing.s12),
                            const Expanded(
                              child: _CompassMetricTile(
                                label: 'Jarak Makkah',
                                value: '8.532 km',
                              ),
                            ),
                          ],
                        ).animateStaggered(2),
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
                                  color: isDark
                                      ? AppColors.surfaceElevatedDark
                                      : AppColors.brandSoft,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.location_on_outlined,
                                  color: accentColor,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Lokasi Kalibrasi: Pamekasan',
                                      style: AppTypography.title.copyWith(
                                        color: titleColor,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '7.1568° LS, 113.4746° BT • Putar HP sejajar horizontal',
                                      style: AppTypography.caption.copyWith(
                                        color: subColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ).animateStaggered(3),
                      ],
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

class _CompassMetricTile extends StatelessWidget {
  const _CompassMetricTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GlassContainer(
      padding: const EdgeInsets.all(AppSpacing.s16),
      borderRadius: 18,
      fillColor: Colors.white.withValues(alpha: 0.78),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: isDark ? AppColors.textDarkSecondary : AppColors.neutral500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTypography.h2.copyWith(
              color: isDark ? AppColors.brandAccentYellow : AppColors.brandPrimary,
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
    required this.isDark,
  });

  final double headingDeg;
  final double qiblaBearing;
  final bool isAligned;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = isAligned
            ? AppColors.success
            : (isDark
                ? AppColors.brandAccentYellow.withValues(alpha: 0.35)
                : AppColors.brandPrimary.withValues(alpha: 0.30))
        ..style = PaintingStyle.stroke
        ..strokeWidth = isAligned ? 3 : 2,
    );

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-headingDeg * math.pi / 180.0);

    for (var deg = 0; deg < 360; deg += 5) {
      final isCardinal = deg % 90 == 0;
      final isMajor = deg % 30 == 0;
      final rad = (deg - 90) * math.pi / 180.0;
      final innerR = isCardinal
          ? radius - 16
          : (isMajor ? radius - 11 : radius - 6);
      final p1 = Offset(innerR * math.cos(rad), innerR * math.sin(rad));
      final p2 = Offset(
        (radius - 2) * math.cos(rad),
        (radius - 2) * math.sin(rad),
      );

      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = deg == 0
              ? AppColors.danger
              : (isMajor
                  ? (isDark ? AppColors.textDarkSecondary : AppColors.neutral700)
                  : AppColors.neutral400)
          ..strokeWidth = isCardinal ? 2.4 : (isMajor ? 1.6 : 1.0),
      );
    }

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
            color: c.isNorth
                ? AppColors.danger
                : (isDark ? AppColors.textDarkPrimary : AppColors.brandDarkPine),
            fontSize: c.isNorth ? 16 : 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));
    }

    final qiblaRad = (qiblaBearing - 90) * math.pi / 180.0;
    final tip = Offset(
      (radius - 20) * math.cos(qiblaRad),
      (radius - 20) * math.sin(qiblaRad),
    );
    canvas.drawLine(
      Offset.zero,
      tip,
      Paint()
        ..color = isDark ? AppColors.brandAccentYellow : AppColors.brandPrimary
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
        oldDelegate.isAligned != isAligned ||
        oldDelegate.isDark != isDark;
  }
}
