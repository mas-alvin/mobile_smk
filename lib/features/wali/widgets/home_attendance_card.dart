import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/models/school_models.dart';

/// Kartu ringkasan kehadiran gerbang & jurnal kelas KBM yang dihitung dari data backend nyata,
/// diselaraskan radius (18), warna permukaan, dan aksen ikon dengan komponen Beranda di atasnya.
class HomeAttendanceCard extends StatelessWidget {
  const HomeAttendanceCard({
    super.key,
    required this.student,
    required this.subjectLogs,
    required this.calendarStatuses,
    required this.onTapGate,
  });

  final StudentProfile student;
  final List<SubjectAttendanceLog> subjectLogs;
  final Map<int, AttendanceStatus> calendarStatuses;
  final VoidCallback onTapGate;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.surfaceDark : Colors.white;
    final borderColor = isDark
        ? AppColors.hairlineDark
        : AppColors.neutral200.withValues(alpha: 0.72);
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final textSecondary =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral700;
    final textMuted =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;
    final dividerColor = isDark ? AppColors.hairlineDark : AppColors.hairline;

    final gateProgress = student.effectiveDaysCount > 0
        ? (student.presentDaysCount / student.effectiveDaysCount).clamp(0.0, 1.0)
        : 0.0;

    final totalSessions = subjectLogs.length;
    final presentSessions = subjectLogs
        .where((s) =>
            s.status == AttendanceStatus.hadir ||
            s.status == AttendanceStatus.terlambat)
        .length;
    final journalProgress = totalSessions > 0
        ? (presentSessions / totalSessions).clamp(0.0, 1.0)
        : 0.0;
    final journalPercentLabel =
        totalSessions > 0 ? '${(journalProgress * 100).round()}%' : '-';

    final hadirCount = calendarStatuses.values
        .where((s) => s == AttendanceStatus.hadir)
        .length;
    final telatCount = calendarStatuses.values
        .where((s) => s == AttendanceStatus.terlambat)
        .length;
    final izinCount = calendarStatuses.values
        .where((s) =>
            s == AttendanceStatus.izin || s == AttendanceStatus.sakit)
        .length;
    final alpaCount = calendarStatuses.values
        .where((s) => s == AttendanceStatus.alpa)
        .length;
    final totalCal =
        math.max(1, hadirCount + telatCount + izinCount + alpaCount);

    final breakdown = [
      (label: 'Hadir', count: hadirCount, color: AppColors.success),
      (label: 'Telat', count: telatCount, color: AppColors.warning),
      (label: 'Izin/Sakit', count: izinCount, color: AppColors.info),
      (label: 'Alpa', count: alpaCount, color: AppColors.danger),
    ];

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
        boxShadow: isDark ? const [] : AppSpacing.elevation1,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: onTapGate,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s16),
              child: Row(
                children: [
                  _AttendanceRing(
                    progress: gateProgress,
                    centerText: student.attendancePercent,
                    accentColor: AppColors.brandEmerald,
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: AppColors.brandEmerald
                                    .withValues(alpha: isDark ? 0.22 : 0.11),
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: const Icon(
                                Icons.qr_code_scanner_rounded,
                                size: 14,
                                color: AppColors.brandEmerald,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.s8),
                            Expanded(
                              child: Text(
                                'Gerbang Sekolah RFID',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: textPrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          student.effectiveDaysCount > 0
                              ? '${student.presentDaysCount} hadir dari ${student.effectiveDaysCount} hari efektif • Terlambat ${student.lateCount}x'
                              : 'Menunggu sinkronisasi absensi gerbang',
                          style: TextStyle(
                            color: textSecondary,
                            fontSize: 12,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: textMuted,
                  ),
                ],
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.s16),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.surfaceElevatedDark.withValues(alpha: 0.45)
                  : AppColors.surfaceSubtle.withValues(alpha: 0.72),
              border: Border.symmetric(
                horizontal: BorderSide(color: dividerColor),
              ),
            ),
            child: Row(
              children: [
                _AttendanceRing(
                  progress: journalProgress,
                  centerText: journalPercentLabel,
                  accentColor: const Color(0xFF0284C7),
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: const Color(0xFF0284C7)
                                  .withValues(alpha: isDark ? 0.22 : 0.11),
                              borderRadius: BorderRadius.circular(7),
                            ),
                            child: const Icon(
                              Icons.assignment_turned_in_outlined,
                              size: 14,
                              color: Color(0xFF0284C7),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.s8),
                          Expanded(
                            child: Text(
                              'Jurnal Kelas KBM',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        totalSessions > 0
                            ? '$presentSessions hadir dari $totalSessions sesi tercatat'
                            : 'Belum ada catatan sesi pelajaran hari ini',
                        style: TextStyle(
                          color: textSecondary,
                          fontSize: 12,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.bar_chart_rounded,
                      size: 16,
                      color: textMuted,
                    ),
                    const SizedBox(width: AppSpacing.s8),
                    Expanded(
                      child: Text(
                        'Rekap Kehadiran Bulan Ini',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: textSecondary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: breakdown.map((item) {
                    final ratio = (item.count / totalCal).clamp(0.08, 1.0);
                    return Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${item.count}',
                            style: TextStyle(
                              color: item.color,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          Container(
                            width: 30,
                            height: 44,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.surfaceElevatedDark
                                  : AppColors.surfaceSubtle,
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusBadge,
                              ),
                              border: Border.all(color: dividerColor),
                            ),
                            alignment: Alignment.bottomCenter,
                            clipBehavior: Clip.antiAlias,
                            child: FractionallySizedBox(
                              heightFactor: ratio,
                              widthFactor: 1.0,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: item.color.withValues(alpha: 0.88),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s8),
                          Text(
                            item.label,
                            style: TextStyle(
                              color: textMuted,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceRing extends StatelessWidget {
  const _AttendanceRing({
    required this.progress,
    required this.centerText,
    required this.accentColor,
  });

  final double progress;
  final String centerText;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: 48,
      height: 48,
      child: CustomPaint(
        painter: _RingPainter(
          progress: progress,
          accentColor: accentColor,
          trackColor: isDark ? AppColors.hairlineDark : AppColors.neutral200,
        ),
        child: Center(
          child: Text(
            centerText,
            style: TextStyle(
              color: isDark ? AppColors.textDarkPrimary : AppColors.neutral900,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.accentColor,
    required this.trackColor,
  });

  final double progress;
  final Color accentColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 4.5;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    final rect = Rect.fromCircle(center: center, radius: radius);
    final activePaint = Paint()
      ..shader = SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: 1.5 * math.pi,
        colors: [
          accentColor,
          AppColors.brandAccentYellowDeep,
          accentColor,
        ],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      activePaint,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.accentColor != accentColor ||
      oldDelegate.trackColor != trackColor;
}
