import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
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
              OutlinedButton.icon(
                onPressed: () => showAjukanIzinSheet(context, widget.state),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.brandPrimary,
                  backgroundColor: AppColors.surfaceCard,
                  side: BorderSide.none,
                ),
                icon: const Icon(Icons.add_circle_outline, size: 18),
                label: const Text('Ajukan Izin'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.s16),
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
                const SectionHeader(title: 'Riwayat Scan Gerbang — Desember 2026'),
                const SizedBox(height: AppSpacing.s8),
                for (final log in widget.state.gateLogs) ...[
                  StripeCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                log.dateLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.title,
                              ),
                            ),
                            const SizedBox(width: 8),
                            StatusBadge(
                              label: log.status.label,
                              textColor: log.status.color,
                              backgroundColor: log.status.background,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.s8),
                        Row(
                          children: [
                            Icon(
                              Icons.qr_code_scanner_rounded,
                              size: 16,
                              color: log.status.color,
                            ),
                            const SizedBox(width: AppSpacing.s8),
                            Expanded(
                              child: Text(
                                'Masuk ${log.tapInWib} • Pulang ${log.tapOutWib}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.mono.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.neutral900,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.s4),
                        Text(
                          '${log.gateName} • ${log.note}',
                          style: AppTypography.caption,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s8),
                ],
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
    const daysHeader = ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];
    final statuses = widget.state.decemberCalendarStatuses;

    return StripeCard(
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Bulan sebelumnya',
                onPressed: () {},
                icon: const Icon(
                  Icons.chevron_left_rounded,
                  color: AppColors.neutral500,
                ),
              ),
              Expanded(
                child: Text(
                  'Desember 2026',
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.h2,
                ),
              ),
              IconButton(
                tooltip: 'Bulan berikutnya',
                onPressed: () {},
                icon: const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.neutral500,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          Row(
            children: daysHeader
                .map(
                  (d) => Expanded(
                    child: Center(
                      child: Text(
                        d,
                        style: AppTypography.minLabel.copyWith(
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
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              childAspectRatio: 1.0,
            ),
            itemCount: 33,
            itemBuilder: (context, index) {
              if (index < 2) return const SizedBox.shrink();
              final day = index - 1;
              final status = statuses[day];
              final isSelected = day == _selectedDay;

              return InkWell(
                onTap: () => setState(() => _selectedDay = day),
                borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.brandPrimary
                        : Colors.transparent,
                    borderRadius:
                        BorderRadius.circular(AppSpacing.radiusButton),
                    border: day == 2 && !isSelected
                        ? Border.all(color: AppColors.brandPrimary)
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$day',
                        style: AppTypography.mono.copyWith(
                          fontSize: 12,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: isSelected
                              ? Colors.white
                              : AppColors.neutral900,
                        ),
                      ),
                      const SizedBox(height: 3),
                      if (status != null)
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.brandSoft
                                : status.color,
                            shape: BoxShape.circle,
                          ),
                        )
                      else
                        const SizedBox(height: 6),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.s8),
          const Divider(),
          const SizedBox(height: AppSpacing.s8),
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
  String selectedType = 'Izin Sakit';
  String selectedFile = 'surat_dokter_raziqin.jpg';
  DateTime startDate = DateTime(2026, 12, 18);
  DateTime endDate = DateTime(2026, 12, 18);
  String? reasonError;
  final reasonController = TextEditingController();

  String formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surfaceCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppSpacing.radiusModal),
      ),
    ),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setModalState) {
          final formattedRange = startDate.isAtSameMomentAs(endDate)
              ? formatDate(startDate)
              : '${formatDate(startDate)} - ${formatDate(endDate)}';

          return Padding(
            padding: EdgeInsets.only(
              left: AppSpacing.s16,
              right: AppSpacing.s16,
              top: AppSpacing.s16,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.s16,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                      for (final t in [
                        'Izin Sakit',
                        'Izin Keluarga',
                        'Dispensasi Lomba / Dinas',
                      ])
                        ChoiceChip(
                          label: Text(t),
                          selected: selectedType == t,
                          selectedColor: AppColors.brandSoft,
                          onSelected: (_) =>
                              setModalState(() => selectedType = t),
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
          );
        },
      );
    },
  );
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
