import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_decorations.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/glass_surface.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/core/widgets/section_header.dart';
import 'package:mobile_smk/core/widgets/smk_underline_tab_bar.dart';
import 'package:mobile_smk/core/widgets/state_views.dart';
import 'package:mobile_smk/core/widgets/status_badge.dart';
import 'package:mobile_smk/core/widgets/stripe_card.dart';
import 'package:mobile_smk/features/wali/widgets/home_permission_sheet.dart';
import 'package:mobile_smk/models/school_models.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Tab Presensi Anak & Perizinan:
/// 3 segmen sejajar (Gerbang / Mapel / Izin), kalender bulanan dinamis,
/// timeline scan gerbang, shimmer/empty/error states, dan Dark Mode.
class WaliAttendanceScreen extends StatefulWidget {
  const WaliAttendanceScreen({super.key, required this.state});

  final AppState state;

  @override
  State<WaliAttendanceScreen> createState() => _WaliAttendanceScreenState();
}

class _WaliAttendanceScreenState extends State<WaliAttendanceScreen> {
  int _segmentIndex = 0; // 0: Gerbang, 1: Mapel, 2: Izin
  int _selectedDay = DateTime.now().day;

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
    const shortMonths = [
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
    return shortMonths[now.month - 1];
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final student = widget.state.activeStudent;
    final now = DateTime.now();
    final isInitialLoading =
        widget.state.isLoading && !widget.state.isConnectedToBackend;
    final hasSyncError = widget.state.lastSyncError != null &&
        !widget.state.isConnectedToBackend &&
        widget.state.gateLogs.isEmpty;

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
                          'Presensi & Perizinan',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${student.name} • ${student.rombel}',
                          style: AppTypography.caption.copyWith(
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                  StatusBadge(
                    label: '${student.attendancePercent} Hadir',
                    textColor: AppColors.brandDarkPine,
                    backgroundColor: AppColors.brandAccentYellow,
                    isMono: true,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s8),
              SmkUnderlineTabBar(
                onDarkHeader: true,
                labels: const ['Gerbang', 'Mapel', 'Izin'],
                selectedIndex: _segmentIndex,
                onChanged: (idx) => setState(() => _segmentIndex = idx),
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
                else if (hasSyncError)
                  ErrorStateCard(
                    message: widget.state.lastSyncError!,
                    onRetry: widget.state.syncFromServer,
                  )
                else if (_segmentIndex == 0) ...[
                  _buildCalendarCard(context, now, isDark).animateStaggered(0),
                  const SizedBox(height: AppSpacing.s12),
                  _buildSummaryStrip(now, isDark).animateStaggered(1),
                  const SizedBox(height: AppSpacing.s16),
                  SectionHeader(
                    title: 'Timeline Scan Gerbang — ${_monthTitle(now)}',
                  ).animateStaggered(2),
                  const SizedBox(height: AppSpacing.s12),
                  if (widget.state.gateLogs.isEmpty)
                    EmptyStateCard(
                      title: 'Belum Ada Scan Gerbang',
                      description:
                          'Catatan tap kartu RFID di gerbang sekolah akan tampil otomatis setelah siswa melakukan scan.',
                      actionLabel: 'Muat Ulang',
                      onActionTap: widget.state.syncFromServer,
                    )
                  else
                    for (var idx = 0;
                        idx < widget.state.gateLogs.length;
                        idx++)
                      _GateLogTimelineCard(
                        log: widget.state.gateLogs[idx],
                        isFirst: idx == 0,
                        isLast: idx == widget.state.gateLogs.length - 1,
                      ).animateStaggered(3 + idx),
                ] else if (_segmentIndex == 1) ...[
                  const SectionHeader(title: 'Presensi Per Mata Pelajaran')
                      .animateStaggered(0),
                  const SizedBox(height: AppSpacing.s8),
                  if (widget.state.subjectLogs.isEmpty)
                    EmptyStateCard(
                      title: 'Belum Ada Jurnal Mapel',
                      description:
                          'Kehadiran siswa per jam pelajaran akan muncul setelah guru mengisi jurnal kelas.',
                      actionLabel: 'Muat Ulang',
                      onActionTap: widget.state.syncFromServer,
                    )
                  else
                    for (var i = 0; i < widget.state.subjectLogs.length; i++) ...[
                      _SubjectAttendanceTile(
                        subject: widget.state.subjectLogs[i],
                        isDark: isDark,
                      ).animateStaggered(1 + i),
                      const SizedBox(height: AppSpacing.s12),
                    ],
                ] else ...[
                  _buildPermissionHistory(isDark),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCalendarCard(BuildContext context, DateTime now, bool isDark) {
    const daysHeader = ['MIN', 'SEN', 'SEL', 'RAB', 'KAM', 'JUM', 'SAB'];
    final statuses = widget.state.decemberCalendarStatuses;
    final firstOfMonth = DateTime(now.year, now.month, 1);
    // Sunday-first offset: weekday 7 (Sunday) -> 0, Monday 1 -> 1, ..., Saturday 6 -> 6.
    final leadingCount = firstOfMonth.weekday % 7;
    final daysInMonth = DateUtils.getDaysInMonth(now.year, now.month);
    final prevMonthDate = DateTime(now.year, now.month, 0);
    final prevDaysCount = prevMonthDate.day;
    final totalCells = ((leadingCount + daysInMonth + 6) ~/ 7) * 7;

    final hadirCount = statuses.values
        .where((s) => s == AttendanceStatus.hadir)
        .length;

    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral700;
    final mutedColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                _monthTitle(now),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: titleColor,
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              'Tgl $_selectedDay • Hadir $hadirCount',
              style: AppTypography.caption.copyWith(
                color: subColor,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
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
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                  childAspectRatio: 1.0,
                ),
                itemCount: totalCells,
                itemBuilder: (context, index) {
                  if (index < leadingCount) {
                    final prevDay = prevDaysCount - leadingCount + index + 1;
                    return Center(
                      child: Text(
                        '$prevDay',
                        style: AppTypography.mono.copyWith(
                          fontSize: 12,
                          color: AppColors.neutral400.withValues(alpha: 0.55),
                        ),
                      ),
                    );
                  }
                  final day = index - leadingCount + 1;
                  if (day > daysInMonth) {
                    final nextDay = day - daysInMonth;
                    return Center(
                      child: Text(
                        '$nextDay',
                        style: AppTypography.mono.copyWith(
                          fontSize: 12,
                          color: AppColors.neutral400.withValues(alpha: 0.55),
                        ),
                      ),
                    );
                  }

                  final status = statuses[day];
                  final isSelected = day == _selectedDay;

                  return InkWell(
                    onTap: () => setState(() => _selectedDay = day),
                    borderRadius: BorderRadius.circular(11),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      curve: Curves.easeOutCubic,
                      decoration: BoxDecoration(
                        gradient:
                            isSelected ? AppColors.headerEmeraldGradient : null,
                        color: isSelected
                            ? null
                            : (isDark
                                ? AppColors.surfaceElevatedDark
                                : AppColors.neutral50),
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.brandAccentYellow
                                  .withValues(alpha: 0.72)
                              : (isDark
                                  ? AppColors.hairlineDark
                                  : AppColors.neutral200),
                        ),
                        boxShadow: isSelected ? AppSpacing.elevation1 : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$day',
                            style: AppTypography.mono.copyWith(
                              fontSize: 12.5,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: isSelected ? Colors.white : titleColor,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.brandAccentYellow
                                  : (status?.color ?? Colors.transparent),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.s12),
              const Wrap(
                spacing: 14,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: [
                  _LegendDot(color: AppColors.success, label: 'Hadir'),
                  _LegendDot(color: AppColors.warning, label: 'Terlambat'),
                  _LegendDot(color: AppColors.info, label: 'Izin / Sakit'),
                  _LegendDot(color: AppColors.danger, label: 'Tidak Hadir'),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryStrip(DateTime now, bool isDark) {
    final statuses = widget.state.decemberCalendarStatuses.values;
    final hadir = statuses.where((s) => s == AttendanceStatus.hadir).length;
    final telat = statuses.where((s) => s == AttendanceStatus.terlambat).length;
    final izin = statuses
        .where((s) => s == AttendanceStatus.izin || s == AttendanceStatus.sakit)
        .length;
    final alpa = statuses.where((s) => s == AttendanceStatus.alpa).length;

    return StripeCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '$hadir Hadir • $telat Telat • $izin Izin • $alpa Alpa',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.label.copyWith(
                color: isDark ? AppColors.textDarkPrimary : AppColors.neutral900,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'Tgl $_selectedDay ${_shortMonth(now)}',
            style: AppTypography.label.copyWith(
              color: isDark ? AppColors.brandAccentYellow : AppColors.brandPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionHistory(bool isDark) {
    final list = widget.state.permissions;
    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral700;
    final inactiveLine = isDark ? AppColors.hairlineDark : AppColors.neutral200;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TactilePress(
          onTap: () => showAjukanIzinSheet(context, widget.state),
          borderRadius: AppSpacing.radiusButton,
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => showAjukanIzinSheet(context, widget.state),
              icon: const Icon(Icons.upload_file_rounded, size: 18),
              label: const Text('Ajukan Izin Online (Sakit / Keluarga)'),
            ),
          ),
        ).animateStaggered(0),
        const SizedBox(height: AppSpacing.s16),
        const SectionHeader(title: 'Riwayat Pengajuan Izin')
            .animateStaggered(1),
        const SizedBox(height: AppSpacing.s8),
        if (list.isEmpty)
          EmptyStateCard(
            title: 'Belum Ada Pengajuan Izin',
            description:
                'Riwayat pengajuan izin sakit atau keperluan keluarga siswa akan tampil di sini.',
            actionLabel: 'Ajukan Izin Baru',
            onActionTap: () => showAjukanIzinSheet(context, widget.state),
          )
        else
          for (var i = 0; i < list.length; i++) ...[
            StripeCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          list[i].type,
                          style: AppTypography.h2.copyWith(color: titleColor),
                        ),
                      ),
                      const SizedBox(width: 8),
                      StatusBadge(
                        label: list[i].statusLabel,
                        textColor: list[i].statusLabel.toLowerCase().contains('tolak')
                            ? AppColors.danger
                            : (list[i].currentStep == 2
                                ? AppColors.success
                                : AppColors.info),
                        backgroundColor: list[i].statusLabel.toLowerCase().contains('tolak')
                            ? AppColors.dangerBg
                            : (list[i].currentStep == 2
                                ? AppColors.successBg
                                : AppColors.infoBg),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  Text(
                    list[i].attachmentName.isNotEmpty
                        ? '${list[i].dateRange} • ${list[i].attachmentName}'
                        : list[i].dateRange,
                    style: AppTypography.mono.copyWith(color: subColor),
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  Text(
                    list[i].reason,
                    style: AppTypography.body.copyWith(color: subColor),
                  ),
                  if (list[i].attachmentUrl != null) ...[
                    const SizedBox(height: AppSpacing.s8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            _showPermissionAttachmentDialog(context, list[i]),
                        icon: const Icon(Icons.attachment_rounded, size: 16),
                        label: Text(
                          list[i].attachmentName.isNotEmpty
                              ? 'Lihat Lampiran (${list[i].attachmentName})'
                              : 'Lihat Lampiran',
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.s12),
                  const Divider(),
                  const SizedBox(height: AppSpacing.s8),
                  Row(
                    children: [
                      _StepChip(
                        label: 'Dikirim',
                        active: list[i].currentStep >= 0,
                      ),
                      _StepLine(
                        color: list[i].currentStep >= 1
                            ? (list[i].currentStep == 2
                                ? (list[i].statusLabel.toLowerCase().contains('tolak')
                                    ? AppColors.danger
                                    : AppColors.success)
                                : AppColors.info)
                            : inactiveLine,
                      ),
                      _StepChip(
                        label: 'Ditinjau Wali',
                        active: list[i].currentStep >= 1,
                        isInfo: list[i].currentStep == 1,
                      ),
                      _StepLine(
                        color: list[i].currentStep >= 2
                            ? (list[i].statusLabel.toLowerCase().contains('tolak')
                                ? AppColors.danger
                                : AppColors.success)
                            : inactiveLine,
                      ),
                      _StepChip(
                        label: list[i].statusLabel.toLowerCase().contains('tolak')
                            ? 'Ditolak BK'
                            : 'Disetujui BK',
                        active: list[i].currentStep >= 2,
                      ),
                    ],
                  ),
                ],
              ),
            ).animateStaggered(2 + i),
            const SizedBox(height: AppSpacing.s12),
          ],
      ],
    );
  }

  void _showPermissionAttachmentDialog(
    BuildContext context,
    PermissionRequest item,
  ) {
    final url = item.attachmentUrl;
    if (url == null || url.isEmpty) return;

    showDialog<void>(
      context: context,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        final titleColor =
            isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
        final subColor =
            isDark ? AppColors.textDarkSecondary : AppColors.neutral500;
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.attachmentName.isNotEmpty
                            ? item.attachmentName
                            : 'Lampiran Izin',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.h2.copyWith(color: titleColor),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      icon: Icon(Icons.close_rounded, color: titleColor),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s8),
                if (item.attachmentIsImage)
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 380),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: InteractiveViewer(
                        minScale: 0.8,
                        maxScale: 3.5,
                        child: Image.network(
                          url,
                          fit: BoxFit.contain,
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return const SizedBox(
                              height: 200,
                              child: Center(
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stack) => Padding(
                            padding: const EdgeInsets.all(AppSpacing.s16),
                            child: Text(
                              'Gagal memuat gambar lampiran dari server ($url).',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.danger,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                else
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.s12),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.surfaceElevatedDark
                          : AppColors.surfaceSubtle,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDark
                            ? AppColors.hairlineDark
                            : AppColors.neutral200,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Dokumen terlampir di server SMK Pro:',
                          style: AppTypography.caption.copyWith(color: subColor),
                        ),
                        const SizedBox(height: 6),
                        SelectableText(
                          url,
                          style: AppTypography.mono.copyWith(color: titleColor),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SubjectAttendanceTile extends StatelessWidget {
  const _SubjectAttendanceTile({
    required this.subject,
    required this.isDark,
  });

  final SubjectAttendanceLog subject;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral700;
    final mutedColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;

    return StripeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  subject.subject,
                  style: AppTypography.h2.copyWith(color: titleColor),
                ),
              ),
              const SizedBox(width: 8),
              StatusBadge(
                label: subject.meetingCode,
                textColor: isDark
                    ? AppColors.textDarkPrimary
                    : AppColors.neutral700,
                backgroundColor: isDark
                    ? AppColors.surfaceElevatedDark
                    : AppColors.neutral50,
                isMono: true,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            'Pengampu: ${subject.teacher}',
            style: AppTypography.caption.copyWith(color: mutedColor),
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            'Materi: ${subject.topic}',
            style: AppTypography.body.copyWith(fontSize: 14, color: subColor),
          ),
          const SizedBox(height: AppSpacing.s8),
          const Divider(),
          const SizedBox(height: AppSpacing.s8),
          Row(
            children: [
              Text(
                subject.timeRangeWib,
                style: AppTypography.mono.copyWith(color: subColor),
              ),
              const Spacer(),
              StatusBadge(
                label: subject.isPending ? 'Belum Diisi' : subject.status.label,
                textColor: subject.isPending ? subColor : subject.status.color,
                backgroundColor: subject.isPending
                    ? (isDark ? AppColors.surfaceElevatedDark : AppColors.neutral50)
                    : subject.status.background,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GateLogTimelineCard extends StatelessWidget {
  const _GateLogTimelineCard({
    required this.log,
    required this.isFirst,
    required this.isLast,
  });

  final GateAttendanceLog log;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;
    final lineColor = isDark ? AppColors.hairlineDark : AppColors.neutral200;

    final semanticIcon = switch (log.status) {
      AttendanceStatus.hadir => Icons.check_circle_outline_rounded,
      AttendanceStatus.terlambat => Icons.warning_amber_rounded,
      AttendanceStatus.izin || AttendanceStatus.sakit => Icons.info_outline_rounded,
      AttendanceStatus.alpa => Icons.error_outline_rounded,
    };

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
                    log.dateLabel.toUpperCase(),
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
                  log.status.label,
                  style: AppTypography.caption.copyWith(
                    color: log.status.color,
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
                          border: Border.all(
                            color: log.status.color,
                            width: 2.5,
                          ),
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
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.s12),
                    decoration: AppDecorations.softTintedCard(
                      accent: log.status.color,
                      isDark: isDark,
                      radius: 16,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: log.status.background,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            semanticIcon,
                            size: 20,
                            color: log.status.color,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                log.gateName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: titleColor,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                log.note,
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
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              log.tapInWib.replaceAll(' WIB', ''),
                              style: AppTypography.mono.copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: titleColor,
                              ),
                            ),
                            Text(
                              'Masuk',
                              style: AppTypography.minLabel.copyWith(
                                color: subColor,
                                letterSpacing: 0,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              log.tapOutWib.replaceAll(' WIB', ''),
                              style: AppTypography.mono.copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: titleColor,
                              ),
                            ),
                            Text(
                              'Pulang',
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
        const SizedBox(width: 5),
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

class _StepChip extends StatelessWidget {
  const _StepChip({
    required this.label,
    required this.active,
    this.isInfo = false,
  });

  final String label;
  final bool active;
  final bool isInfo;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = !active
        ? (isDark ? AppColors.surfaceElevatedDark : AppColors.neutral50)
        : (isInfo ? AppColors.infoBg : AppColors.successBg);
    final fg = !active
        ? (isDark ? AppColors.textDarkSecondary : AppColors.neutral500)
        : (isInfo ? AppColors.info : AppColors.success);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusBadge),
      ),
      child: Text(
        label,
        style: AppTypography.minLabel.copyWith(color: fg, letterSpacing: 0),
      ),
    );
  }
}

class _StepLine extends StatelessWidget {
  const _StepLine({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 1.5,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        color: color,
      ),
    );
  }
}
