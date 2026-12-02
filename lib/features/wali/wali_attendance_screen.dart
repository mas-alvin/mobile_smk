import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/status_badge.dart';
import 'package:mobile_smk/core/widgets/stripe_card.dart';
import 'package:mobile_smk/models/school_models.dart';
import 'package:mobile_smk/state/app_state.dart';

/// WL-ATT-01 & WL-PRM-01: Riwayat Presensi Gerbang & Per Mapel + Form Pengajuan Izin Online.
class WaliAttendanceScreen extends StatefulWidget {
  const WaliAttendanceScreen({super.key, required this.state});

  final AppState state;

  @override
  State<WaliAttendanceScreen> createState() => _WaliAttendanceScreenState();
}

class _WaliAttendanceScreenState extends State<WaliAttendanceScreen> {
  int _segmentIndex = 0; // 0: Tap Gerbang, 1: Per Mapel, 2: Pengajuan Izin
  int _selectedDay = 2;

  @override
  Widget build(BuildContext context) {
    final student = widget.state.activeStudent;

    return Column(
      children: [
        Container(
          width: double.infinity,
          color: AppColors.brandPrimary,
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + AppSpacing.md,
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            bottom: AppSpacing.md,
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
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${student.name} • NISN ${student.nisn}',
                          style: AppTypography.mono.copyWith(
                            color: AppColors.brandAccentLime,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () =>
                        showAjukanIzinSheet(context, widget.state),
                    icon: const Icon(Icons.add_circle_outline, size: 16),
                    label: const Text('Ajukan Izin'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.ctaPrimary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              PrecisionSegmentedControl(
                labels: const ['Tap Gerbang', 'Per Mapel', 'Riwayat Izin'],
                selectedIndex: _segmentIndex,
                onChanged: (idx) => setState(() => _segmentIndex = idx),
              ),
              const SizedBox(height: AppSpacing.md),

              if (_segmentIndex == 0) ...[
                _buildCalendarCard(),
                const SizedBox(height: AppSpacing.md),
                _buildSummaryStrip(),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'TIMELINE LOG TAP RFID — DESEMBER 2026',
                  style: AppTypography.sectionLabel,
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final log in widget.state.gateLogs) ...[
                  StripeCard(
                    stripeColor: log.status.color,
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
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(
                              Icons.nfc_rounded,
                              size: 14,
                              color: AppColors.brandPrimary,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '${log.tapInWib}  —  ${log.tapOutWib}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.mono.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${log.gateName} • ${log.note}',
                          style: AppTypography.caption,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
              ] else if (_segmentIndex == 1) ...[
                Text(
                  'PRESENSI PER MATA PELAJARAN (P1–P16)',
                  style: AppTypography.sectionLabel,
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final subject in widget.state.subjectLogs) ...[
                  StripeCard(
                    stripeColor: subject.status.color,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                subject.subject,
                                style: AppTypography.title,
                              ),
                            ),
                            StatusBadge(
                              label: subject.meetingCode,
                              textColor: AppColors.brandPrimary,
                              backgroundColor: AppColors.surfaceSubtle,
                              isMono: true,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Pengampu: ${subject.teacher}',
                          style: AppTypography.caption,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Materi: ${subject.topic}',
                          style: AppTypography.body.copyWith(fontSize: 12.5),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Text(
                              subject.timeRangeWib,
                              style: AppTypography.mono.copyWith(fontSize: 11.5),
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
                  const SizedBox(height: AppSpacing.sm),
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
    // 1 Desember 2026 jatuh pada hari Selasa (kolom index 2 pada grid Min-Sab).
    const daysHeader = ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];
    final statuses = widget.state.decemberCalendarStatuses;

    return StripeCard(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Icon(
                Icons.chevron_left_rounded,
                color: AppColors.textSecondary,
              ),
              Text('Desember 2026', style: AppTypography.h2),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: daysHeader
                .map(
                  (d) => Expanded(
                    child: Center(
                      child: Text(
                        d,
                        style: AppTypography.caption.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: AppSpacing.sm),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              childAspectRatio: 1.05,
            ),
            itemCount: 33, // 2 offset hari (Min, Sen) + 31 hari Desember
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
                        ? Border.all(color: AppColors.ctaPrimary)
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
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isSelected
                              ? Colors.white
                              : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      if (status != null)
                        Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.brandAccentLime
                                : status.color,
                            shape: BoxShape.circle,
                          ),
                        )
                      else
                        const SizedBox(height: 5),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          const Divider(),
          const SizedBox(height: AppSpacing.sm),
          const Wrap(
            spacing: 14,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: [
              _LegendDot(color: AppColors.stripeEmerald, label: 'Hadir'),
              _LegendDot(color: AppColors.stripeAmber, label: 'Terlambat'),
              _LegendDot(color: AppColors.stripeBlue, label: 'Izin / Sakit'),
              _LegendDot(color: AppColors.stripeRose, label: 'Alpa'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryStrip() {
    return StripeCard(
      stripeColor: AppColors.brandPrimary,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '21 Hadir • 1 Telat • 1 Izin • 1 Alpa',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.mono.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'Tgl $_selectedDay Des',
            style: AppTypography.caption.copyWith(
              color: AppColors.ctaPrimary,
              fontWeight: FontWeight.w700,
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
        const SizedBox(height: AppSpacing.md),
        Text(
          'TIMELINE STATUS PENGAJUAN IZIN',
          style: AppTypography.sectionLabel,
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final prm in widget.state.permissions) ...[
          StripeCard(
            stripeColor: prm.statusStep == 2
                ? AppColors.stripeEmerald
                : AppColors.stripeBlue,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(prm.type, style: AppTypography.title),
                    const Spacer(),
                    StatusBadge(
                      label: prm.statusLabel,
                      textColor: prm.statusStep == 2
                          ? AppColors.semanticPresentText
                          : AppColors.semanticInfoText,
                      backgroundColor: prm.statusStep == 2
                          ? AppColors.semanticPresentBg
                          : AppColors.semanticInfoBg,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${prm.dateRange} • Lampiran: ${prm.attachmentName}',
                  style: AppTypography.mono.copyWith(fontSize: 11.5),
                ),
                const SizedBox(height: 4),
                Text(prm.reason, style: AppTypography.body),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _StepChip(label: 'Dikirim', active: prm.statusStep >= 0),
                    const _StepLine(),
                    _StepChip(
                      label: 'Ditinjau Wali Kelas',
                      active: prm.statusStep >= 1,
                    ),
                    const _StepLine(),
                    _StepChip(
                      label: 'Sinkron Gerbang',
                      active: prm.statusStep >= 2,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}

/// Bottom sheet Pengajuan Izin Online (WL-PRM-01).
void showAjukanIzinSheet(BuildContext context, AppState state) {
  String selectedType = 'Izin Sakit';
  String selectedFile = 'surat_dokter_02des.jpg';
  final dateController = TextEditingController(text: '03 - 04 Desember 2026');
  final reasonController = TextEditingController();

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surfaceCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppSpacing.radiusSheet),
      ),
    ),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setModalState) {
          return Padding(
            padding: EdgeInsets.only(
              left: AppSpacing.lg,
              right: AppSpacing.lg,
              top: AppSpacing.lg,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.lg,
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
                          'Ajukan Izin Online',
                          style: AppTypography.h2,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  Text(
                    'Siswa: ${state.activeStudent.switcherLabel} (NISN ${state.activeStudent.nisn})',
                    style: AppTypography.caption,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text('JENIS PERIZINAN', style: AppTypography.sectionLabel),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: const Text('Izin Sakit'),
                          selected: selectedType == 'Izin Sakit',
                          selectedColor: AppColors.semanticInfoBg,
                          onSelected: (_) =>
                              setModalState(() => selectedType = 'Izin Sakit'),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: ChoiceChip(
                          label: const Text('Izin Keluarga'),
                          selected: selectedType == 'Izin Keluarga',
                          selectedColor: AppColors.semanticInfoBg,
                          onSelected: (_) => setModalState(
                            () => selectedType = 'Izin Keluarga',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text('RENTANG TANGGAL', style: AppTypography.sectionLabel),
                  const SizedBox(height: 6),
                  TextField(
                    controller: dateController,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.date_range_outlined, size: 18),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text('ALASAN IZIN', style: AppTypography.sectionLabel),
                  const SizedBox(height: 6),
                  TextField(
                    controller: reasonController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText:
                          'Tuliskan keterangan sakit / keperluan keluarga secara jelas...',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'UNGGAH SURAT DOKTER / WALI (JPG/PNG MAX 2MB)',
                    style: AppTypography.sectionLabel,
                  ),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: () {
                      setModalState(() {
                        selectedFile = selectedFile == 'surat_dokter_02des.jpg'
                            ? 'surat_keterangan_wali.png'
                            : 'surat_dokter_02des.jpg';
                      });
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCanvas,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusCard),
                        border: Border.all(color: AppColors.borderSubtle),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.cloud_upload_outlined,
                            color: AppColors.ctaPrimary,
                          ),
                          const SizedBox(width: 10),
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
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        state.submitPermission(
                          type: selectedType,
                          dateRange: dateController.text.trim(),
                          reason: reasonController.text.trim().isEmpty
                              ? 'Mohon izin tidak dapat mengikuti KBM karena kondisi kesehatan.'
                              : reasonController.text.trim(),
                          attachmentName: selectedFile,
                        );
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Pengajuan izin dikirim ke Wali Kelas & tersimpan.',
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
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: AppTypography.caption.copyWith(fontSize: 11)),
      ],
    );
  }
}

class _StepChip extends StatelessWidget {
  const _StepChip({required this.label, required this.active});

  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: active ? AppColors.semanticPresentBg : AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
      ),
      child: Text(
        label,
        style: AppTypography.caption.copyWith(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color:
              active ? AppColors.semanticPresentText : AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _StepLine extends StatelessWidget {
  const _StepLine();

  @override
  Widget build(BuildContext context) {
    return const Expanded(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4),
        child: Divider(color: AppColors.borderSubtle, thickness: 1),
      ),
    );
  }
}
