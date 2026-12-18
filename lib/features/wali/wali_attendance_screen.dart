import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/glass_surface.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/core/widgets/section_header.dart';
import 'package:mobile_smk/core/widgets/status_badge.dart';
import 'package:mobile_smk/core/widgets/stripe_card.dart';
import 'package:mobile_smk/models/school_models.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Halaman Presensi & Perizinan Mobile Wali Murid (istilah manusiawi: Scan Masuk, Tidak Hadir).
class WaliAttendanceScreen extends StatefulWidget {
  const WaliAttendanceScreen({super.key, required this.state});

  final AppState state;

  @override
  State<WaliAttendanceScreen> createState() => _WaliAttendanceScreenState();
}

class _WaliAttendanceScreenState extends State<WaliAttendanceScreen> {
  int _segmentIndex = 0; // 0: Scan Masuk, 1: Per Mapel, 2: Riwayat Izin
  int _selectedDay = 2;

  @override
  Widget build(BuildContext context) {
    final student = widget.state.activeStudent;

    return Column(
      children: [
        SmkRoundedHeader(
          bottomRadius: 24,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Presensi & Izin',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${student.name} • NISN ${student.nisn}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              AmtYellowPillButton(
                label: 'Ajukan Izin',
                icon: Icons.add_circle_outline,
                onTap: () => showAjukanIzinSheet(context, widget.state),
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
              PrecisionSegmentedControl(
                labels: const ['Scan Masuk', 'Per Mapel', 'Riwayat Izin'],
                selectedIndex: _segmentIndex,
                onChanged: (idx) => setState(() => _segmentIndex = idx),
              ),
              const SizedBox(height: AppSpacing.s16),
              if (_segmentIndex == 0) ...[
                _buildCalendarCard(),
                const SizedBox(height: AppSpacing.s12),
                _buildSummaryStrip(),
                const SizedBox(height: AppSpacing.s16),
                const SectionHeader(title: 'Timeline Scan Gerbang — Desember 2026'),
                const SizedBox(height: AppSpacing.s12),
                for (var idx = 0; idx < widget.state.gateLogs.length; idx++)
                  _GateLogTimelineCard(
                    log: widget.state.gateLogs[idx],
                    isFirst: idx == 0,
                    isLast: idx == widget.state.gateLogs.length - 1,
                  ),
              ] else if (_segmentIndex == 1) ...[
                const SectionHeader(title: 'Presensi Per Mata Pelajaran'),
                const SizedBox(height: AppSpacing.s8),
                for (final subject in widget.state.subjectLogs) ...[
                  StripeCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                subject.subject,
                                style: AppTypography.h2,
                              ),
                            ),
                            const SizedBox(width: 8),
                            StatusBadge(
                              label: subject.meetingCode,
                              textColor: AppColors.neutral700,
                              backgroundColor: AppColors.neutral50,
                              isMono: true,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.s4),
                        Text(
                          'Pengampu: ${subject.teacher}',
                          style: AppTypography.caption,
                        ),
                        const SizedBox(height: AppSpacing.s4),
                        Text(
                          'Materi: ${subject.topic}',
                          style: AppTypography.body.copyWith(fontSize: 14),
                        ),
                        const SizedBox(height: AppSpacing.s8),
                        const Divider(),
                        const SizedBox(height: AppSpacing.s8),
                        Row(
                          children: [
                            Text(
                              subject.timeRangeWib,
                              style: AppTypography.mono,
                            ),
                            const Spacer(),
                            StatusBadge(
                              label: subject.status.label,
                              textColor: subject.status.color,
                              backgroundColor: subject.status.background,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s12),
                ],
              ] else ...[
                _buildPermissionHistory(),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCalendarCard() {
    const daysHeader = ['MIN', 'SEN', 'SEL', 'RAB', 'KAM', 'JUM', 'SAB'];
    const leadingPrevDays = [29, 30];
    const trailingNextDays = [1, 2];
    final statuses = widget.state.decemberCalendarStatuses;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Desember 2026',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.neutral900,
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              'Tgl $_selectedDay • Hadir 21',
              style: AppTypography.caption.copyWith(
                color: AppColors.neutral700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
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
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                  childAspectRatio: 1.0,
                ),
                itemCount: 35,
                itemBuilder: (context, index) {
                  if (index < leadingPrevDays.length) {
                    return Center(
                      child: Text(
                        '${leadingPrevDays[index]}',
                        style: AppTypography.mono.copyWith(
                          fontSize: 12,
                          color: AppColors.neutral400.withValues(alpha: 0.65),
                        ),
                      ),
                    );
                  }
                  final day = index - 1;
                  if (day > 31) {
                    final nextDay = trailingNextDays[day - 32];
                    return Center(
                      child: Text(
                        '$nextDay',
                        style: AppTypography.mono.copyWith(
                          fontSize: 12,
                          color: AppColors.neutral400.withValues(alpha: 0.65),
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
                            : Colors.white.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.brandAccentYellow
                                  .withValues(alpha: 0.72)
                              : Colors.white.withValues(alpha: 0.90),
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
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.neutral900,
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

  Widget _buildSummaryStrip() {
    return StripeCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '21 Hadir • 1 Telat • 1 Izin • 1 Tidak Hadir',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.label.copyWith(color: AppColors.neutral900),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'Tgl $_selectedDay Des',
            style: AppTypography.label.copyWith(
              color: AppColors.brandPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionHistory() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => showAjukanIzinSheet(context, widget.state),
            icon: const Icon(Icons.upload_file_rounded, size: 18),
            label: const Text('Ajukan Izin Online (Sakit / Keluarga)'),
          ),
        ),
        const SizedBox(height: AppSpacing.s16),
        const SectionHeader(title: 'Riwayat Pengajuan Izin'),
        const SizedBox(height: AppSpacing.s8),
        for (final prm in widget.state.permissions) ...[
          StripeCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(prm.type, style: AppTypography.h2)),
                    const SizedBox(width: 8),
                    StatusBadge(
                      label: prm.statusLabel,
                      textColor: prm.currentStep == 2
                          ? AppColors.success
                          : AppColors.info,
                      backgroundColor: prm.currentStep == 2
                          ? AppColors.successBg
                          : AppColors.infoBg,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s4),
                Text(
                  '${prm.dateRange} • ${prm.attachmentName}',
                  style: AppTypography.mono,
                ),
                const SizedBox(height: AppSpacing.s4),
                Text(prm.reason, style: AppTypography.body),
                const SizedBox(height: AppSpacing.s12),
                const Divider(),
                const SizedBox(height: AppSpacing.s8),
                Row(
                  children: [
                    _StepChip(label: 'Dikirim', active: prm.currentStep >= 0),
                    _StepLine(
                      color: prm.currentStep >= 1
                          ? (prm.currentStep == 2
                              ? AppColors.success
                              : AppColors.info)
                          : AppColors.neutral200,
                    ),
                    _StepChip(
                      label: 'Ditinjau Wali',
                      active: prm.currentStep >= 1,
                      isInfo: prm.currentStep == 1,
                    ),
                    _StepLine(
                      color: prm.currentStep >= 2
                          ? AppColors.success
                          : AppColors.neutral200,
                    ),
                    _StepChip(
                      label: 'Disetujui BK',
                      active: prm.currentStep >= 2,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s12),
        ],
      ],
    );
  }
}

/// Modal bottom sheet Pengajuan Izin / Sakit Online (Date Picker + Validasi).
void showAjukanIzinSheet(BuildContext context, AppState state) {
  final availableTypes = state.permissionTypes;
  String selectedType = availableTypes.isNotEmpty
      ? availableTypes.first.name
      : 'Izin Sakit';
  int? selectedTypeId =
      availableTypes.isNotEmpty ? availableTypes.first.id : null;
  String selectedFile = 'surat_dokter_raziqin.jpg';
  DateTime startDate = DateTime.now();
  DateTime endDate = DateTime.now();
  String? reasonError;
  final reasonController = TextEditingController();

  String formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    constraints: const BoxConstraints(minWidth: double.infinity),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setModalState) {
          final formattedRange = startDate.isAtSameMomentAs(endDate)
              ? formatDate(startDate)
              : '${formatDate(startDate)} - ${formatDate(endDate)}';

          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              child: Container(
                width: double.infinity,
                color: Colors.white.withValues(alpha: 0.98),
                  child: SafeArea(
                    top: false,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.s20,
                        AppSpacing.s12,
                        AppSpacing.s20,
                        AppSpacing.s24,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Container(
                              width: 40,
                              height: 4,
                              margin: const EdgeInsets.only(
                                bottom: AppSpacing.s12,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.neutral200,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Ajukan Izin / Sakit',
                          style: AppTypography.h2,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Tutup',
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  Text(
                    'Siswa: ${state.activeStudent.name} (${state.activeStudent.rombel} • NISN ${state.activeStudent.nisn})',
                    style: AppTypography.caption,
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  Text('Jenis Perizinan', style: AppTypography.label),
                  const SizedBox(height: AppSpacing.s8),
                  Wrap(
                    spacing: AppSpacing.s8,
                    runSpacing: AppSpacing.s8,
                    children: [
                      for (final opt in availableTypes)
                        ChoiceChip(
                          label: Text(opt.name),
                          selected: selectedType == opt.name,
                          selectedColor: AppColors.brandSoft,
                          shape: const StadiumBorder(),
                          onSelected: (_) => setModalState(() {
                            selectedType = opt.name;
                            selectedTypeId = opt.id;
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  Text('Rentang Tanggal Izin', style: AppTypography.label),
                  const SizedBox(height: AppSpacing.s8),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: ctx,
                              initialDate: startDate,
                              firstDate: DateTime(2026, 7, 1),
                              lastDate: DateTime(2027, 6, 30),
                            );
                            if (picked != null) {
                              setModalState(() {
                                startDate = picked;
                                if (endDate.isBefore(picked)) {
                                  endDate = picked;
                                }
                              });
                            }
                          },
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusButton),
                          child: Container(
                            padding: const EdgeInsets.all(AppSpacing.s12),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceSubtle,
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusButton,
                              ),
                              border: Border.all(color: AppColors.hairline),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Mulai', style: AppTypography.minLabel),
                                const SizedBox(height: 2),
                                Text(
                                  formatDate(startDate),
                                  style: AppTypography.mono.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s8),
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: ctx,
                              initialDate: endDate.isBefore(startDate)
                                  ? startDate
                                  : endDate,
                              firstDate: startDate,
                              lastDate: DateTime(2027, 6, 30),
                            );
                            if (picked != null) {
                              setModalState(() => endDate = picked);
                            }
                          },
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusButton),
                          child: Container(
                            padding: const EdgeInsets.all(AppSpacing.s12),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceSubtle,
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusButton,
                              ),
                              border: Border.all(color: AppColors.hairline),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Sampai', style: AppTypography.minLabel),
                                const SizedBox(height: 2),
                                Text(
                                  formatDate(endDate),
                                  style: AppTypography.mono.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  Text('Keterangan / Alasan', style: AppTypography.label),
                  const SizedBox(height: AppSpacing.s8),
                  TextField(
                    controller: reasonController,
                    maxLines: 3,
                    onChanged: (_) {
                      if (reasonError != null) {
                        setModalState(() => reasonError = null);
                      }
                    },
                    decoration: InputDecoration(
                      errorText: reasonError,
                      hintText:
                          'Tuliskan kondisi sakit atau keperluan izin siswa...',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  Text(
                    'Lampiran Surat Keterangan (Opsional)',
                    style: AppTypography.label,
                  ),
                  const SizedBox(height: AppSpacing.s8),
                  InkWell(
                    onTap: () {
                      setModalState(() {
                        selectedFile = selectedFile == 'surat_dokter_raziqin.jpg'
                            ? 'surat_wali_raziqin.jpg'
                            : 'surat_dokter_raziqin.jpg';
                      });
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.s12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceSubtle,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusButton),
                        border: Border.all(color: AppColors.hairline),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.cloud_upload_outlined,
                            color: AppColors.brandPrimary,
                          ),
                          const SizedBox(width: AppSpacing.s12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  selectedFile,
                                  style: AppTypography.mono.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  'Ketuk untuk mengganti berkas lampiran',
                                  style: AppTypography.caption,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        final cleanReason = reasonController.text.trim();
                        if (cleanReason.isEmpty) {
                          setModalState(() {
                            reasonError = 'Keterangan izin wajib diisi.';
                          });
                          return;
                        }
                        state.submitPermission(
                          type: selectedType,
                          dateRange: formattedRange,
                          reason: cleanReason,
                          attachmentName: selectedFile,
                          startDate: startDate,
                          endDate: endDate,
                          permissionTypeId: selectedTypeId,
                        );
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Pengajuan izin berhasil dikirim ke Wali Kelas & BK.',
                            ),
                          ),
                        );
                      },
                      child: const Text('Kirim Pengajuan Izin'),
                    ),
                  ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          );
        },
      );
    },
  );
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
                            color: log.status.color,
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
                    fillColor: Colors.white.withValues(alpha: 0.80),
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
                                'Masuk ${log.tapInWib}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.title.copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${log.gateName} • ${log.note}',
                                maxLines: 2,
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
                              log.tapOutWib.replaceAll(' WIB', ''),
                              style: AppTypography.mono.copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.neutral900,
                              ),
                            ),
                            Text(
                              'Pulang',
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
        const SizedBox(width: 5),
        Text(label, style: AppTypography.caption),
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
    final bg = !active
        ? AppColors.neutral50
        : (isInfo ? AppColors.infoBg : AppColors.successBg);
    final fg = !active
        ? AppColors.neutral500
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
