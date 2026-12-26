import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/widgets/glass_surface.dart';
import 'package:mobile_smk/models/school_models.dart';

/// Kartu ringkasan kehadiran gerbang & jurnal kelas KBM yang dihitung dari data backend nyata.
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
    final journalProgress =
        totalSessions > 0 ? (presentSessions / totalSessions).clamp(0.0, 1.0) : 0.0;
    final journalPercentLabel = totalSessions > 0
        ? '${(journalProgress * 100).round()}%'
        : '-';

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
    final totalCal = math.max(1, hadirCount + telatCount + izinCount + alpaCount);

    final breakdown = [
      (label: 'Hadir', count: hadirCount, color: AppColors.success),
      (label: 'Telat', count: telatCount, color: AppColors.warning),
      (label: 'Izin/Sakit', count: izinCount, color: AppColors.info),
      (label: 'Alpa', count: alpaCount, color: AppColors.danger),
    ];

    return GlassContainer(
      padding: EdgeInsets.zero,
      borderRadius: AppSpacing.radiusModal,
      fillColor: Colors.white.withValues(alpha: 0.78),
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
                  ),
                  const SizedBox(width: AppSpacing.s16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.qr_code_scanner_rounded,
                              size: 16,
                              color: textSecondary,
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
                        const SizedBox(height: AppSpacing.s4),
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
                  ? AppColors.surfaceElevatedDark.withValues(alpha: 0.55)
                  : Colors.white.withValues(alpha: 0.42),
              border: Border.symmetric(
                horizontal: BorderSide(color: dividerColor),
              ),
            ),
            child: Row(
              children: [
                _AttendanceRing(
                  progress: journalProgress,
                  centerText: journalPercentLabel,
                ),
                const SizedBox(width: AppSpacing.s16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.assignment_turned_in_outlined,
                            size: 16,
                            color: textSecondary,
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
                      const SizedBox(height: AppSpacing.s4),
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
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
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
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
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
                                  : Colors.white.withValues(alpha: 0.6),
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
                                  color: item.color.withValues(alpha: 0.85),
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
  const _AttendanceRing({required this.progress, required this.centerText});

  final double progress;
  final String centerText;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: 48,
      height: 48,
      child: CustomPaint(
        painter: _RingPainter(
          progress: progress,
          trackColor: isDark ? AppColors.hairlineDark : AppColors.neutral200,
        ),
        child: Center(
          child: Text(
            centerText,
            style: TextStyle(
              color: isDark ? AppColors.textDarkPrimary : AppColors.neutral900,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.progress, required this.trackColor});

  final double progress;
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
      ..shader = const SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: 1.5 * math.pi,
        colors: [
          AppColors.brandEmerald,
          AppColors.brandAccentYellowDeep,
          AppColors.brandEmerald,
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
      oldDelegate.progress != progress || oldDelegate.trackColor != trackColor;
}
