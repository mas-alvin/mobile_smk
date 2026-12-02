import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/status_badge.dart';
import 'package:mobile_smk/core/widgets/stripe_card.dart';
import 'package:mobile_smk/state/app_state.dart';

/// WL-AKD-01 & WL-GRD-01: Jadwal KBM Mingguan, Kalender PKL/Ujian & Rekap Nilai PPLG/TBS.
class WaliAcademicScreen extends StatefulWidget {
  const WaliAcademicScreen({super.key, required this.state});

  final AppState state;

  @override
  State<WaliAcademicScreen> createState() => _WaliAcademicScreenState();
}

class _WaliAcademicScreenState extends State<WaliAcademicScreen> {
  int _tabIndex = 0; // 0: Nilai & Rapor, 1: Jadwal KBM, 2: Kalender PKL/Ujian

  @override
  Widget build(BuildContext context) {
    final student = widget.state.activeStudent;
    final grades = student.jurusan == 'TBS'
        ? widget.state.tbsGrades
        : widget.state.pplgGrades;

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
              const Text(
                'Akademik & Nilai Kejuruan',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'T.A. 2026/2027 • Semester Ganjil • ${student.rombel} ${student.unitLabel}',
                style: AppTypography.caption.copyWith(
                  color: AppColors.brandAccentLime,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              StripeCard(
                stripeColor: AppColors.stripeEmerald,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'RATA-RATA CAPAIAN SEMESTER',
                            style: AppTypography.sectionLabel,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            student.gpa,
                            style: AppTypography.metricValue.copyWith(
                              fontSize: 26,
                              color: AppColors.brandPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          StatusBadge(
                            label: student.competencyPredicate,
                            textColor: AppColors.semanticPresentText,
                            backgroundColor: AppColors.semanticPresentBg,
                            icon: Icons.workspace_premium_outlined,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceSubtle,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusCard),
                        border: Border.all(color: AppColors.borderSubtle),
                      ),
                      child: Column(
                        children: [
                          Text('JURUSAN', style: AppTypography.sectionLabel),
                          const SizedBox(height: 2),
                          Text(
                            student.jurusan,
                            style: AppTypography.h1.copyWith(
                              color: AppColors.brandPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              PrecisionSegmentedControl(
                labels: const [
                  'Nilai & Rapor',
                  'Jadwal KBM',
                  'Kalender PKL/Ujian',
                ],
                selectedIndex: _tabIndex,
                onChanged: (idx) => setState(() => _tabIndex = idx),
              ),
              const SizedBox(height: AppSpacing.md),
              if (_tabIndex == 0) ...[
                for (final grade in grades) ...[
                  StripeCard(
                    stripeColor: grade.predicate == 'A'
                        ? AppColors.stripeEmerald
                        : AppColors.stripeBlue,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                grade.subject,
                                style: AppTypography.title,
                              ),
                            ),
                            StatusBadge(
                              label:
                                  '${grade.finalScore.toStringAsFixed(1)} (${grade.predicate})',
                              textColor: grade.predicate == 'A'
                                  ? AppColors.semanticPresentText
                                  : AppColors.semanticInfoText,
                              backgroundColor: grade.predicate == 'A'
                                  ? AppColors.semanticPresentBg
                                  : AppColors.semanticInfoBg,
                              isMono: true,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Pengampu: ${grade.teacher}',
                          style: AppTypography.caption,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            _ScoreMiniCol(
                              label: 'Formatif',
                              score: '${grade.formatif}',
                            ),
                            _ScoreMiniCol(
                              label: 'Praktik Lab',
                              score: '${grade.praktik}',
                            ),
                            _ScoreMiniCol(label: 'UTS', score: '${grade.uts}'),
                            _ScoreMiniCol(label: 'UAS', score: '${grade.uas}'),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
              ] else if (_tabIndex == 1) ...[
                for (final item in widget.state.weeklySchedule) ...[
                  StripeCard(
                    stripeColor: AppColors.brandPrimary,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 64,
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceSubtle,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusButton),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            item.day,
                            style: AppTypography.caption.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.brandPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.subject, style: AppTypography.title),
                              const SizedBox(height: 2),
                              Text(
                                '${item.timeRange} • ${item.room}',
                                style: AppTypography.mono.copyWith(fontSize: 11.5),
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
                  const SizedBox(height: AppSpacing.sm),
                ],
              ] else ...[
                for (final ev in widget.state.academicEvents) ...[
                  StripeCard(
                    stripeColor: AppColors.stripeBlue,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            StatusBadge(
                              label: ev.category,
                              textColor: AppColors.semanticInfoText,
                              backgroundColor: AppColors.semanticInfoBg,
                            ),
                            const Spacer(),
                            Text(
                              ev.location,
                              style: AppTypography.caption,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(ev.title, style: AppTypography.title),
                        const SizedBox(height: 2),
                        Text(
                          ev.dateRange,
                          style: AppTypography.mono.copyWith(
                            color: AppColors.brandPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ScoreMiniCol extends StatelessWidget {
  const _ScoreMiniCol({required this.label, required this.score});

  final String label;
  final String score;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
        decoration: BoxDecoration(
          color: AppColors.surfaceCanvas,
          borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Column(
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption.copyWith(fontSize: 10.5),
            ),
            const SizedBox(height: 2),
            Text(
              score,
              style: AppTypography.mono.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
