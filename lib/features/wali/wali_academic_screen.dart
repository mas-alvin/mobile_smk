import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/glass_surface.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/core/widgets/score_chip.dart';
import 'package:mobile_smk/core/widgets/section_header.dart';
import 'package:mobile_smk/core/widgets/smk_underline_tab_bar.dart';
import 'package:mobile_smk/core/widgets/state_views.dart';
import 'package:mobile_smk/core/widgets/status_badge.dart';
import 'package:mobile_smk/core/widgets/stripe_card.dart';
import 'package:mobile_smk/models/school_models.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Tab Akademik:
/// 0 -> Nilai Rapor (Grafik Perbandingan Mapel + Rincian Formatif/Praktik/UTS/UAS)
/// 1 -> Jadwal Pelajaran (Sabtu - Kamis; Jumat libur)
/// 2 -> Kalender Akademik (Grid bulan berjalan + Timeline kegiatan)
class WaliAcademicScreen extends StatefulWidget {
  const WaliAcademicScreen({super.key, required this.state});

  final AppState state;

  @override
  State<WaliAcademicScreen> createState() => _WaliAcademicScreenState();
}

class _WaliAcademicScreenState extends State<WaliAcademicScreen> {
  String _selectedDay = 'Semua';
  String _selectedSemester = 'Semua';
  int _selectedCalendarDay = DateTime.now().day;

  static const List<String> _days = [
    'Semua',
    'Sabtu',
    'Minggu',
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
  ];

  String _monthTitle(DateTime now) {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return '${months[now.month - 1]} ${now.year}';
  }

  String _shortMonth(DateTime now) {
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
    return months[now.month - 1];
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subTab = widget.state.academicSubTab;
    final student = widget.state.activeStudent;
    final now = DateTime.now();
    final isInitialLoading =
        widget.state.isLoading && !widget.state.isConnectedToBackend;
    final hasError = widget.state.lastSyncError != null &&
        !widget.state.isConnectedToBackend &&
        widget.state.weeklySchedule.isEmpty &&
        widget.state.reportGrades.isEmpty;

    final semesterOptions = <String>{
      'Semua',
      ...widget.state.reportGrades
          .map((g) => g.semesterLabel)
          .where((s) => s.trim().isNotEmpty),
    }.toList();

    final effectiveSem = semesterOptions.contains(_selectedSemester)
        ? _selectedSemester
        : 'Semua';

    final filteredGrades = effectiveSem == 'Semua'
        ? widget.state.reportGrades
        : widget.state.reportGrades
            .where((g) => g.semesterLabel == effectiveSem)
            .toList();

    final normalizedSelected = _selectedDay.trim().toLowerCase();
    final filteredSchedule = normalizedSelected == 'semua'
        ? widget.state.weeklySchedule
        : widget.state.weeklySchedule
            .where((item) => item.day.trim().toLowerCase() == normalizedSelected)
            .toList();

    final mutedColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;

    return Column(
      children: [
        SmkRoundedHeader(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + AppSpacing.s12,
            left: AppSpacing.s16,
            right: AppSpacing.s16,
            bottom: 0,
          ),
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
                          'Akademik Siswa',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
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
                      student.gpa == '-'
                          ? student.rombel
                          : 'Rata-rata ${student.gpa}',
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
              const SizedBox(height: AppSpacing.s8),
              SmkUnderlineTabBar(
                onDarkHeader: true,
                labels: const ['Nilai Rapor', 'Jadwal', 'Kalender'],
                selectedIndex: subTab,
                onChanged: widget.state.setAcademicSubTab,
              ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            color: AppColors.brandPrimary,
            onRefresh: widget.state.syncFromServer,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s16,
                AppSpacing.s16,
                AppSpacing.s16,
                116,
              ),
              children: [
                if (isInitialLoading)
                  const SkeletonListView(itemCount: 4)
                else if (hasError)
                  ErrorStateCard(
                    message: widget.state.lastSyncError!,
                    onRetry: widget.state.syncFromServer,
                  )
                else
                  SmoothEntrance(
                    key: ValueKey<int>(subTab),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (subTab == 0) ...[
                          _buildReportHeaderCard(student, isDark)
                              .animateStaggered(0),
                          const SizedBox(height: AppSpacing.s12),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                for (final sem in semesterOptions) ...[
                                  _DayOrSemChip(
                                    label: sem,
                                    selected: effectiveSem == sem,
                                    onTap: () => setState(
                                      () => _selectedSemester = sem,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.s8),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s16),
                          if (filteredGrades.isEmpty)
                            EmptyStateCard(
                              title: 'Data Nilai Rapor Belum Tersedia',
                              description:
                                  'Portal web SMK Pro belum menerbitkan modul input nilai rapor semester. Jadwal mapel, kehadiran, dan poin karakter tetap tersinkron otomatis.',
                              actionLabel: 'Muat Ulang',
                              onActionTap: widget.state.syncFromServer,
                            )
                          else ...[
                            _GradeComparisonChart(
                              grades: filteredGrades,
                              isDark: isDark,
                            ).animateStaggered(1),
                            const SizedBox(height: AppSpacing.s16),
                            const SectionHeader(
                              title: 'Rincian Nilai Mata Pelajaran',
                            ).animateStaggered(2),
                            const SizedBox(height: AppSpacing.s8),
                            for (var i = 0; i < filteredGrades.length; i++) ...[
                              _GradeDetailCard(
                                grade: filteredGrades[i],
                                isDark: isDark,
                              ).animateStaggered(3 + i),
                              const SizedBox(height: AppSpacing.s12),
                            ],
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
                                    onTap: () =>
                                        setState(() => _selectedDay = day),
                                  ),
                                  const SizedBox(width: AppSpacing.s8),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s12),
                          Text(
                            'Hari aktif belajar Sabtu - Kamis (Jumat libur mingguan).',
                            style: AppTypography.caption.copyWith(
                              color: mutedColor,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s12),
                          if (filteredSchedule.isEmpty)
                            EmptyStateCard(
                              title: 'Jadwal Tidak Ditemukan',
                              description:
                                  'Belum ada jadwal pelajaran pada hari $_selectedDay.',
                              actionLabel: 'Lihat Semua Hari',
                              onActionTap: () =>
                                  setState(() => _selectedDay = 'Semua'),
                            )
                          else
                            for (var i = 0;
                                i < filteredSchedule.length;
                                i++) ...[
                              _ScheduleItemCard(
                                item: filteredSchedule[i],
                                isDark: isDark,
                              ).animateStaggered(i),
                              const SizedBox(height: AppSpacing.s12),
                            ],
                        ] else ...[
                          _buildAcademicCalendarGrid(now, isDark)
                              .animateStaggered(0),
                          const SizedBox(height: AppSpacing.s20),
                          if (widget.state.academicEvents.isEmpty)
                            EmptyStateCard(
                              title: 'Belum Ada Agenda Akademik',
                              description:
                                  'Kalender ujian, kegiatan sekolah, dan hari libur resmi akan ditampilkan di sini.',
                              actionLabel: 'Muat Ulang',
                              onActionTap: widget.state.syncFromServer,
                            )
                          else
                            for (var idx = 0;
                                idx < widget.state.academicEvents.length;
                                idx++)
                              _CalendarTimelineEntry(
                                event: widget.state.academicEvents[idx],
                                monthShort: _shortMonth(now),
                                yearLabel: '${now.year}',
                                isFirst: idx == 0,
                                isLast:
                                    idx == widget.state.academicEvents.length - 1,
                                highlighted: _selectedCalendarDay >=
                                        widget.state.academicEvents[idx]
                                            .startDay &&
                                    _selectedCalendarDay <=
                                        widget.state.academicEvents[idx].endDay,
                              ).animateStaggered(1 + idx),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReportHeaderCard(StudentProfile student, bool isDark) {
    return StripeCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Capaian Semester ${student.semester}',
                  style: AppTypography.caption.copyWith(
                    color: isDark
                        ? AppColors.textDarkSecondary
                        : AppColors.neutral500,
                  ),
                ),
                const SizedBox(height: AppSpacing.s4),
                Text(
                  student.gpa == '-' ? 'Belum Terbit' : student.gpa,
                  style: student.gpa == '-'
                      ? AppTypography.h2.copyWith(
                          color: isDark
                              ? AppColors.brandAccentYellow
                              : AppColors.brandPrimary,
                        )
                      : AppTypography.metricValue.copyWith(
                          color: isDark
                              ? AppColors.brandAccentYellow
                              : AppColors.brandPrimary,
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
                textColor: isDark
                    ? AppColors.textDarkPrimary
                    : AppColors.neutral700,
                backgroundColor: isDark
                    ? AppColors.surfaceElevatedDark
                    : AppColors.surfaceSubtle,
                isMono: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAcademicCalendarGrid(DateTime now, bool isDark) {
    const daysHeader = ['MIN', 'SEN', 'SEL', 'RAB', 'KAM', 'JUM', 'SAB'];
    final firstOfMonth = DateTime(now.year, now.month, 1);
    final leadingCount = firstOfMonth.weekday % 7;
    final daysInMonth = DateUtils.getDaysInMonth(now.year, now.month);
    final prevMonthLastDay = DateTime(now.year, now.month, 0).day;
    final totalCells = ((leadingCount + daysInMonth + 6) ~/ 7) * 7;
    final trailingCount = totalCells - leadingCount - daysInMonth;

    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral700;
    final mutedColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;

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
      for (var i = 0; i < leadingCount; i++)
        Center(
          child: Text(
            '${prevMonthLastDay - leadingCount + i + 1}',
            style: AppTypography.mono.copyWith(
              fontSize: 12,
              color: AppColors.neutral400.withValues(alpha: 0.55),
            ),
          ),
        ),
      for (var day = 1; day <= daysInMonth; day++)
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
                      : (isDark
                          ? AppColors.surfaceElevatedDark
                          : AppColors.surfaceSubtle),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(
                    color: selected
                        ? AppColors.brandAccentYellow.withValues(alpha: 0.72)
                        : (isDark
                            ? AppColors.hairlineDark
                            : AppColors.neutral200),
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
                        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                        color: selected ? Colors.white : titleColor,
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
      for (var nextDay = 1; nextDay <= trailingCount; nextDay++)
        Center(
          child: Text(
            '$nextDay',
            style: AppTypography.mono.copyWith(
              fontSize: 12,
              color: AppColors.neutral400.withValues(alpha: 0.55),
            ),
          ),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _monthTitle(now),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: titleColor,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '${widget.state.academicEvents.length} agenda • Tgl $_selectedCalendarDay',
                style: AppTypography.caption.copyWith(
                  color: subColor,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s12),
        GlassContainer(
          borderRadius: 22,
          fillColor: isDark ? AppColors.surfaceDark : Colors.white,
          borderColor: isDark ? AppColors.hairlineDark : AppColors.neutral200,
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
                              color: mutedColor,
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

class _ScheduleItemCard extends StatelessWidget {
  const _ScheduleItemCard({required this.item, required this.isDark});

  final LessonScheduleItem item;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;
    final accentColor =
        isDark ? AppColors.brandAccentYellow : AppColors.brandPrimary;

    return StripeCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 68,
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
            decoration: BoxDecoration(
              color: item.day == 'Kamis'
                  ? (isDark ? AppColors.surfaceElevatedDark : AppColors.brandSoft)
                  : (isDark
                      ? AppColors.surfaceElevatedDark
                      : AppColors.surfaceSubtle),
              borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
            ),
            alignment: Alignment.center,
            child: Column(
              children: [
                Text(
                  item.day,
                  style: AppTypography.label.copyWith(
                    fontSize: 12,
                    color: item.day == 'Kamis' ? accentColor : titleColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.jpSlot,
                  style: AppTypography.minLabel.copyWith(color: subColor),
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
                  style: AppTypography.title.copyWith(color: titleColor),
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.timeRange} WIB • ${item.room}',
                  style: AppTypography.mono.copyWith(color: subColor),
                ),
                const SizedBox(height: 2),
                Text(
                  item.teacher,
                  style: AppTypography.caption.copyWith(color: subColor),
                ),
              ],
            ),
          ),
        ],
      ),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TactilePress(
      onTap: onTap,
      borderRadius: 999,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s8,
        ),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.headerEmeraldGradient : null,
          color: selected
              ? null
              : (isDark ? AppColors.surfaceElevatedDark : Colors.white),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? AppColors.brandAccentYellow.withValues(alpha: 0.45)
                : (isDark ? AppColors.hairlineDark : AppColors.glassBorderLight),
          ),
        ),
        child: Text(
          label,
          style: AppTypography.label.copyWith(
            fontSize: 12,
            color: selected
                ? Colors.white
                : (isDark ? AppColors.textDarkSecondary : AppColors.neutral700),
          ),
        ),
      ),
    );
  }
}

class _GradeDetailCard extends StatelessWidget {
  const _GradeDetailCard({required this.grade, required this.isDark});

  final SubjectGrade grade;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;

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
                    Text(
                      grade.subject,
                      style: AppTypography.h2.copyWith(color: titleColor),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${grade.category} • ${grade.teacher}',
                      style: AppTypography.caption.copyWith(color: subColor),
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
    required this.monthShort,
    required this.yearLabel,
    required this.isFirst,
    required this.isLast,
    this.highlighted = false,
  });

  final AcademicCalendarEvent event;
  final String monthShort;
  final String yearLabel;
  final bool isFirst;
  final bool isLast;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;
    final lineColor = isDark ? AppColors.hairlineDark : AppColors.neutral200;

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
        ? '${event.startDay} $monthShort'
        : '${event.startDay}-${event.endDay} $monthShort';

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    event.dateRange.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: titleColor,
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
                    color: semantic.fg,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 24,
                  child: Column(
                    children: [
                      Expanded(
                        child: Container(
                          width: 1.5,
                          color: isFirst ? Colors.transparent : lineColor,
                        ),
                      ),
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isDark ? AppColors.surfaceDark : Colors.white,
                          border: Border.all(color: semantic.fg, width: 2.5),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          width: 1.5,
                          color: isLast ? Colors.transparent : lineColor,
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
                        ? (isDark
                            ? AppColors.surfaceElevatedDark
                            : Colors.white)
                        : (isDark ? AppColors.surfaceDark : Colors.white),
                    borderColor: isDark
                        ? AppColors.hairlineDark
                        : AppColors.neutral200,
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
                                  color: titleColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${event.category} • ${event.location}',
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
                              yearLabel,
                              style: AppTypography.minLabel.copyWith(
                                color: subColor,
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
  const _GradeComparisonChart({
    required this.grades,
    required this.isDark,
  });

  final List<SubjectGrade> grades;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral700;
    final accentColor =
        isDark ? AppColors.brandAccentYellow : AppColors.brandPrimary;

    return StripeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Perbandingan Nilai Antar Mapel',
            style: AppTypography.title.copyWith(color: titleColor),
          ),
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
                    style: AppTypography.caption.copyWith(color: subColor),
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
                      backgroundColor: isDark
                          ? AppColors.surfaceElevatedDark
                          : AppColors.surfaceSubtle,
                      valueColor: AlwaysStoppedAnimation<Color>(accentColor),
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
                      color: titleColor,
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s8,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceElevatedDark : AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
        border: Border.all(
          color: isDark ? AppColors.hairlineDark : AppColors.hairline,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption.copyWith(
                color:
                    isDark ? AppColors.textDarkSecondary : AppColors.neutral500,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s4),
          Text(
            value,
            style: AppTypography.mono.copyWith(
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.textDarkPrimary : AppColors.neutral900,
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppTypography.caption.copyWith(
            color: isDark ? AppColors.textDarkSecondary : AppColors.neutral500,
          ),
        ),
      ],
    );
  }
}
