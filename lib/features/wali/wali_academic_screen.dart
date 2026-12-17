import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/glass_surface.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/core/widgets/score_chip.dart';
import 'package:mobile_smk/core/widgets/section_header.dart';
import 'package:mobile_smk/core/widgets/status_badge.dart';
import 'package:mobile_smk/core/widgets/stripe_card.dart';
import 'package:mobile_smk/models/school_models.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Halaman Akademik Portal Wali Siswa SMK Al-Mujtama':
/// header hijau membulat dengan ringkasan capaian & poin, serta 3 sub-tab:
/// 1. Nilai Rapor (filter semester + perbandingan mapel + sub-skor),
/// 2. Jadwal Pelajaran (filter hari aktif Sabtu-Kamis sesuai smk-pro),
/// 3. Kalender Akademik (grid kalender bulanan interaktif + agenda tanggal).
class WaliAcademicScreen extends StatefulWidget {
  const WaliAcademicScreen({super.key, required this.state});

  final AppState state;

  @override
  State<WaliAcademicScreen> createState() => _WaliAcademicScreenState();
}

class _WaliAcademicScreenState extends State<WaliAcademicScreen> {
  String _selectedSemester = '2026/2027 Ganjil';
  String _selectedDay = 'Semua';
  int _selectedCalendarDay = 17;

  static const List<String> _semesters = [
    '2026/2027 Ganjil',
    '2025/2026 Genap',
  ];

  static const List<String> _days = [
    'Semua',
    'Sabtu',
    'Ahad',
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
  ];

  @override
  Widget build(BuildContext context) {
    final student = widget.state.activeStudent;
    final subTab = widget.state.academicSubTab;
    final filteredGrades = widget.state.reportGrades
        .where((g) => g.semesterLabel == _selectedSemester)
        .toList();
    final filteredSchedule = _selectedDay == 'Semua'
        ? widget.state.weeklySchedule
        : widget.state.weeklySchedule
            .where((s) => s.day == _selectedDay)
            .toList();

    return Column(
      children: [
        SmkRoundedHeader(
          bottomRadius: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Akademik',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'T.A. ${student.academicYear} • Semester ${student.semester} • ${student.jurusanCode}',
                          style: AppTypography.caption.copyWith(
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      gradient: AppColors.amtYellowGradient,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Rata-rata ${student.gpa}',
                      style: const TextStyle(
                        color: AppColors.brandDarkPine,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s12),
              PrecisionSegmentedControl(
                darkSurface: true,
                labels: const ['Nilai Rapor', 'Jadwal', 'Kalender'],
                selectedIndex: subTab,
                onChanged: widget.state.setAcademicSubTab,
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
              108,
            ),
            children: [
              SmoothEntrance(
                key: ValueKey<int>(subTab),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (subTab == 0) ...[
                      _buildReportHeaderCard(student),
                      const SizedBox(height: AppSpacing.s12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final sem in _semesters) ...[
                              _DayOrSemChip(
                                label: sem,
                                selected: _selectedSemester == sem,
                                onTap: () =>
                                    setState(() => _selectedSemester = sem),
                              ),
                              const SizedBox(width: AppSpacing.s8),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s16),
                      _GradeComparisonChart(grades: filteredGrades),
                      const SizedBox(height: AppSpacing.s16),
                      const SectionHeader(title: 'Rincian Nilai Mata Pelajaran'),
                      const SizedBox(height: AppSpacing.s8),
                      for (final grade in filteredGrades) ...[
                        _GradeDetailCard(grade: grade),
                        const SizedBox(height: AppSpacing.s12),
                      ],
                    ] else if (subTab == 1) ...[
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final day in _days) ...[
                              _DayOrSemChip(
                                label: day,
                                selected: _selectedDay == day,
                                onTap: () => setState(() => _selectedDay = day),
                              ),
                              const SizedBox(width: AppSpacing.s8),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s12),
                      Text(
                        'Hari aktif belajar Sabtu - Kamis (Jumat libur mingguan).',
                        style: AppTypography.caption,
                      ),
                      const SizedBox(height: AppSpacing.s12),
                      for (final item in filteredSchedule) ...[
                        StripeCard(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 68,
                                padding: const EdgeInsets.symmetric(
                                  vertical: AppSpacing.s8,
                                ),
                                decoration: BoxDecoration(
                                  color: item.day == 'Kamis'
                                      ? AppColors.brandSoft
                                      : AppColors.surfaceSubtle,
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusButton,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Column(
                                  children: [
                                    Text(
                                      item.day,
                                      style: AppTypography.label.copyWith(
                                        fontSize: 12,
                                        color: item.day == 'Kamis'
                                            ? AppColors.brandPrimary
                                            : AppColors.neutral900,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      item.jpSlot,
                                      style: AppTypography.minLabel,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.subject,
                                      style: AppTypography.title,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${item.timeRange} WIB • ${item.room}',
                                      style: AppTypography.mono,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      item.teacher,
                                      style: AppTypography.caption,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s12),
                      ],
                    ] else ...[
                      _buildAcademicCalendarGrid(),
                      const SizedBox(height: AppSpacing.s20),
                      for (var idx = 0;
                          idx < widget.state.academicEvents.length;
                          idx++) ...[
                        _CalendarTimelineEntry(
                          event: widget.state.academicEvents[idx],
                          isFirst: idx == 0,
                          isLast: idx == widget.state.academicEvents.length - 1,
                          highlighted: _selectedCalendarDay >=
                                  widget.state.academicEvents[idx].startDay &&
                              _selectedCalendarDay <=
                                  widget.state.academicEvents[idx].endDay,
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReportHeaderCard(StudentProfile student) {
    return StripeCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Capaian Semester ${student.semester}',
                    style: AppTypography.caption),
                const SizedBox(height: AppSpacing.s4),
                Text(
                  student.gpa,
                  style: AppTypography.metricValue.copyWith(
                    color: AppColors.brandPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.s8),
                StatusBadge(
                  label: student.competencyPredicate,
                  textColor: AppColors.success,
                  backgroundColor: AppColors.successBg,
                  icon: Icons.workspace_premium_outlined,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              StatusBadge(
                label: 'Prestasi +${student.achievementPoints}',
                textColor: AppColors.success,
                backgroundColor: AppColors.successBg,
                isMono: true,
              ),
              const SizedBox(height: AppSpacing.s8),
              StatusBadge(
                label: 'Pelanggaran ${student.violationPoints}',
                textColor: AppColors.neutral700,
                backgroundColor: AppColors.surfaceSubtle,
                isMono: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAcademicCalendarGrid() {
    const daysHeader = ['MIN', 'SEN', 'SEL', 'RAB', 'KAM', 'JUM', 'SAB'];
    // Desember 2026: tgl 1 jatuh hari Selasa -> 2 hari Nov sebelumnya (29, 30) & 2 hari Jan berikutnya (1, 2)
    const leadingPrevDays = [29, 30];
    const trailingNextDays = [1, 2];
    const totalDays = 31;

    Color? colorForDay(int day) {
      for (final ev in widget.state.academicEvents) {
        if (day >= ev.startDay && day <= ev.endDay) {
          return switch (ev.category) {
            'Libur' => AppColors.danger,
            'Ujian' => AppColors.warning,
            'PKL' => AppColors.success,
            _ => AppColors.info,
          };
        }
      }
      return null;
    }

    final cells = <Widget>[
      for (final prevDay in leadingPrevDays)
        Center(
          child: Text(
            '$prevDay',
            style: AppTypography.mono.copyWith(
              fontSize: 12,
              color: AppColors.neutral400.withValues(alpha: 0.65),
            ),
          ),
        ),
      for (var day = 1; day <= totalDays; day++)
        Builder(
          builder: (context) {
            final dotColor = colorForDay(day);
            final selected = _selectedCalendarDay == day;
            return InkWell(
              onTap: () => setState(() => _selectedCalendarDay = day),
              borderRadius: BorderRadius.circular(11),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                curve: Curves.easeOutCubic,
                decoration: BoxDecoration(
                  gradient: selected ? AppColors.headerEmeraldGradient : null,
                  color: selected
                      ? null
                      : Colors.white.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(
                    color: selected
                        ? AppColors.brandAccentYellow.withValues(alpha: 0.72)
                        : Colors.white.withValues(alpha: 0.90),
                  ),
                  boxShadow: selected ? AppSpacing.elevation1 : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$day',
                      style: AppTypography.mono.copyWith(
                        fontSize: 12.5,
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.w500,
                        color: selected ? Colors.white : AppColors.neutral900,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: selected
                            ? (dotColor != null
                                ? AppColors.brandAccentYellow
                                : Colors.white)
                            : (dotColor ?? Colors.transparent),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      for (final nextDay in trailingNextDays)
        Center(
          child: Text(
            '$nextDay',
            style: AppTypography.mono.copyWith(
              fontSize: 12,
              color: AppColors.neutral400.withValues(alpha: 0.65),
            ),
          ),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Bar Header Kalender atas (mengikuti layout Gambar 3)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Desember 2026',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.neutral900,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '${widget.state.academicEvents.length} agenda • Tgl $_selectedCalendarDay',
                style: AppTypography.caption.copyWith(
                  color: AppColors.neutral700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s12),
        GlassContainer(
          borderRadius: 22,
          fillColor: Colors.white.withValues(alpha: 0.72),
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Column(
            children: [
              Row(
                children: daysHeader
                    .map(
                      (d) => Expanded(
                        child: Center(
                          child: Text(
                            d,
                            style: AppTypography.minLabel.copyWith(
                              fontSize: 10,
                              letterSpacing: 0.4,
                              color: AppColors.neutral500,
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: AppSpacing.s8),
              GridView.count(
                crossAxisCount: 7,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
                childAspectRatio: 1.0,
                children: cells,
              ),
              const SizedBox(height: AppSpacing.s12),
              const Wrap(
                spacing: 12,
                runSpacing: 6,
                children: [
                  _LegendDot(color: AppColors.warning, label: 'Ujian'),
                  _LegendDot(color: AppColors.info, label: 'Kegiatan'),
                  _LegendDot(color: AppColors.success, label: 'PKL'),
                  _LegendDot(color: AppColors.danger, label: 'Libur'),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DayOrSemChip extends StatelessWidget {
  const _DayOrSemChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s8,
        ),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.headerEmeraldGradient : null,
          color: selected ? null : Colors.white.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? AppColors.brandAccentYellow.withValues(alpha: 0.45)
                : AppColors.glassBorderLight,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.label.copyWith(
            fontSize: 12,
            color: selected ? Colors.white : AppColors.neutral700,
          ),
        ),
      ),
    );
  }
}

class _GradeDetailCard extends StatelessWidget {
  const _GradeDetailCard({required this.grade});

  final SubjectGrade grade;

  @override
  Widget build(BuildContext context) {
    return StripeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(grade.subject, style: AppTypography.h2),
                    const SizedBox(height: 2),
                    Text(
                      '${grade.category} • ${grade.teacher}',
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              ScoreChip(
                scoreText: grade.finalScore.toStringAsFixed(1),
                gradeLetter: grade.predicate,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          Row(
            children: [
              Expanded(
                child: _SubScoreBox(
                  label: 'Formatif',
                  value: '${grade.formatif}',
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: _SubScoreBox(
                  label: 'Praktik',
                  value: '${grade.praktik}',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          Row(
            children: [
              Expanded(
                child: _SubScoreBox(label: 'UTS', value: '${grade.uts}'),
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: _SubScoreBox(label: 'UAS', value: '${grade.uas}'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CalendarTimelineEntry extends StatelessWidget {
  const _CalendarTimelineEntry({
    required this.event,
    required this.isFirst,
    required this.isLast,
    this.highlighted = false,
  });

  final AcademicCalendarEvent event;
  final bool isFirst;
  final bool isLast;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final semantic = switch (event.category) {
      'Libur' => (
          fg: AppColors.danger,
          bg: AppColors.dangerBg,
          icon: Icons.error_outline_rounded,
          toneLabel: 'Libur',
        ),
      'Ujian' => (
          fg: AppColors.warning,
          bg: AppColors.warningBg,
          icon: Icons.warning_amber_rounded,
          toneLabel: 'Peringatan Ujian',
        ),
      'PKL' => (
          fg: AppColors.success,
          bg: AppColors.successBg,
          icon: Icons.check_circle_outline_rounded,
          toneLabel: 'Terjadwal',
        ),
      _ => (
          fg: AppColors.info,
          bg: AppColors.infoBg,
          icon: Icons.info_outline_rounded,
          toneLabel: 'Info Sekolah',
        ),
    };

    final dayBadge = event.startDay == event.endDay
        ? '${event.startDay} Des'
        : '${event.startDay}-${event.endDay} Des';

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header tanggal di atas entri timeline (mengikuti gaya Gambar 3)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    event.dateRange.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.neutral900,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.s8),
                Text(
                  highlighted ? 'Dipilih' : semantic.toneLabel,
                  style: AppTypography.caption.copyWith(
                    color: highlighted ? AppColors.brandPrimary : AppColors.neutral500,
                    fontWeight: highlighted ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Rel timeline vertikal + titik cincin berwarna
                SizedBox(
                  width: 24,
                  child: Column(
                    children: [
                      Expanded(
                        child: Container(
                          width: 1.5,
                          color: isFirst
                              ? Colors.transparent
                              : AppColors.neutral200,
                        ),
                      ),
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          border: Border.all(
                            color: semantic.fg,
                            width: 2.5,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          width: 1.5,
                          color: isLast
                              ? Colors.transparent
                              : AppColors.neutral200,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.s8),
                Expanded(
                  child: GlassContainer(
                    padding: const EdgeInsets.all(AppSpacing.s12),
                    borderRadius: 16,
                    fillColor: highlighted
                        ? Colors.white.withValues(alpha: 0.90)
                        : Colors.white.withValues(alpha: 0.76),
                    borderColor: highlighted
                        ? semantic.fg.withValues(alpha: 0.45)
                        : AppColors.glassBorderLight,
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: semantic.bg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            semantic.icon,
                            size: 20,
                            color: semantic.fg,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                event.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.title.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${event.category} • ${event.location}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.caption,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              dayBadge,
                              style: AppTypography.mono.copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: semantic.fg,
                              ),
                            ),
                            Text(
                              '2026',
                              style: AppTypography.minLabel.copyWith(
                                letterSpacing: 0,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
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

class _GradeComparisonChart extends StatelessWidget {
  const _GradeComparisonChart({required this.grades});

  final List<SubjectGrade> grades;

  @override
  Widget build(BuildContext context) {
    return StripeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Perbandingan Nilai Antar Mapel', style: AppTypography.title),
          const SizedBox(height: AppSpacing.s12),
          for (final grade in grades) ...[
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    grade.subject,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.neutral700,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.s8),
                Expanded(
                  flex: 4,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusBadge),
                    child: LinearProgressIndicator(
                      value: (grade.finalScore / 100).clamp(0.0, 1.0),
                      minHeight: 8,
                      backgroundColor: AppColors.surfaceSubtle,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.brandPrimary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.s8),
                SizedBox(
                  width: 38,
                  child: Text(
                    grade.finalScore.toStringAsFixed(0),
                    textAlign: TextAlign.end,
                    style: AppTypography.mono.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s8),
          ],
        ],
      ),
    );
  }
}

class _SubScoreBox extends StatelessWidget {
  const _SubScoreBox({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s8,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption,
            ),
          ),
          const SizedBox(width: AppSpacing.s4),
          Text(
            value,
            style: AppTypography.mono.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.neutral900,
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: AppTypography.caption),
      ],
    );
  }
}
