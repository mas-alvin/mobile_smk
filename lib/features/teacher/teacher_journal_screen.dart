import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/glass_surface.dart';
import 'package:mobile_smk/state/app_state.dart';

class TeacherJournalScreen extends StatefulWidget {
  const TeacherJournalScreen({super.key, required this.state});

  final AppState state;

  @override
  State<TeacherJournalScreen> createState() => _TeacherJournalScreenState();
}

class _TeacherJournalScreenState extends State<TeacherJournalScreen> {
  final TextEditingController _topicCtrl = TextEditingController();
  final TextEditingController _labelCtrl = TextEditingController();

  @override
  void dispose() {
    _topicCtrl.dispose();
    _labelCtrl.dispose();
    super.dispose();
  }

  void _openQuickLabelDialog(BuildContext context, String subjectName) {
    _labelCtrl.clear();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.s20,
          AppSpacing.s20,
          AppSpacing.s20,
          MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.s24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Label Siswa — $subjectName', style: AppTypography.h2),
            const SizedBox(height: AppSpacing.s8),
            Text(
              'Label bersifat privat untuk guru & jadwal ini (selaras dengan website).',
              style: AppTypography.caption,
            ),
            const SizedBox(height: AppSpacing.s16),
            TextField(
              controller: _labelCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama Label (mis. Sering Telat / Aktif)',
                prefixIcon: Icon(Icons.label_outline_rounded, size: 18),
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Label "${_labelCtrl.text.trim()}" siap dipasang ke siswa.',
                    ),
                  ),
                );
              },
              child: const Text('Simpan Label'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    final schedules = widget.state.weeklySchedule;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.s16,
        topPad + AppSpacing.s16,
        AppSpacing.s16,
        108,
      ),
      children: [
        Text('Absensi & Jurnal Mapel', style: AppTypography.h1),
        const SizedBox(height: 4),
        Text(
          'Pilih jadwal mata pelajaran untuk mengisi jurnal, absensi H/I/S/A, reset absensi, dan label siswa.',
          style: AppTypography.caption,
        ),
        const SizedBox(height: AppSpacing.s16),
        if (schedules.isEmpty)
          GlassContainer(
            padding: const EdgeInsets.all(AppSpacing.s20),
            borderRadius: 18,
            fillColor: Colors.white.withValues(alpha: 0.8),
            child: Text(
              'Belum ada jadwal mengajar tersinkron.',
              style: AppTypography.caption,
            ),
          )
        else
          ...schedules.map((sch) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s12),
              child: GlassContainer(
                padding: const EdgeInsets.all(AppSpacing.s16),
                borderRadius: 18,
                fillColor: Colors.white.withValues(alpha: 0.84),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.brandPrimary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${sch.day} • ${sch.jpSlot}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.brandPrimary,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          sch.timeRange,
                          style: AppTypography.caption,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    Text(sch.subject, style: AppTypography.h2.copyWith(fontSize: 16)),
                    const SizedBox(height: 2),
                    Text(
                      '${sch.room} • ${sch.teacher}',
                      style: AppTypography.caption,
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                _openQuickLabelDialog(context, sch.subject),
                            icon: const Icon(Icons.label_outline_rounded, size: 16),
                            label: const Text('Kelola Label'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s8),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Membuka absensi jurnal ${sch.subject}...',
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.fact_check_outlined, size: 16),
                            label: const Text('Isi Absensi'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
