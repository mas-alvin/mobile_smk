import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/stat_stripe_card.dart';
import 'package:mobile_smk/core/widgets/status_badge.dart';
import 'package:mobile_smk/core/widgets/stripe_card.dart';
import 'package:mobile_smk/models/school_models.dart';
import 'package:mobile_smk/state/app_state.dart';

/// GR-HOME-01, GR-JRN-03 & GR-BK-01: Workspace Guru Mapel, Wali Kelas & Triage Guru BK.
class GuruWorkspaceScreen extends StatefulWidget {
  const GuruWorkspaceScreen({super.key, required this.state});

  final AppState state;

  @override
  State<GuruWorkspaceScreen> createState() => _GuruWorkspaceScreenState();
}

class _GuruWorkspaceScreenState extends State<GuruWorkspaceScreen> {
  String _unitFilter = 'Semua';
  String _selectedMeeting = 'P12';
  final TextEditingController _topicController = TextEditingController(
    text: 'Integrasi REST API Laravel & State Management Flutter',
  );

  @override
  void dispose() {
    _topicController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeRole = widget.state.guruSubRole;

    return Column(
      children: [
        // Header #044735 dengan Role Switcher Guru Mapel / Wali Kelas / Guru BK berindikator #BEF264
        Container(
          width: double.infinity,
          color: AppColors.brandPrimary,
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + AppSpacing.md,
            left: AppSpacing.lg,
            right: AppSpacing.lg,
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
                          'Workspace Guru & BK',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'NIP 198904122019031004 • Lintas Unit Pa/Pi',
                          style: AppTypography.mono.copyWith(
                            color: AppColors.brandAccentLime,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () =>
                        widget.state.setWorkspaceMode(AppWorkspaceMode.waliMurid),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(
                        color: Colors.white.withValues(alpha: 0.3),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                    ),
                    icon: const Icon(Icons.swap_horiz_rounded, size: 16),
                    label: const Text('Mode Wali', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  _RoleTab(
                    label: 'Guru Mapel',
                    active: activeRole == GuruSubRole.guruMapel,
                    onTap: () =>
                        widget.state.setGuruSubRole(GuruSubRole.guruMapel),
                  ),
                  _RoleTab(
                    label: 'Wali Kelas',
                    active: activeRole == GuruSubRole.waliKelas,
                    onTap: () =>
                        widget.state.setGuruSubRole(GuruSubRole.waliKelas),
                  ),
                  _RoleTab(
                    label: 'Guru BK',
                    active: activeRole == GuruSubRole.guruBk,
                    onTap: () => widget.state.setGuruSubRole(GuruSubRole.guruBk),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: switch (activeRole) {
            GuruSubRole.guruBk => _buildBkTriageView(context),
            GuruSubRole.guruMapel => _buildJournalView(context),
            GuruSubRole.waliKelas => _buildHomeroomView(context),
          },
        ),
      ],
    );
  }

  Widget _buildBkTriageView(BuildContext context) {
    final filteredRisks = widget.state.bkRisks.where((r) {
      if (_unitFilter == 'Semua') return true;
      return r.unitGroup == _unitFilter;
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        // 3 KPI Card 3px left-stripe
        Row(
          children: [
            const Expanded(
              child: StatStripeCard(
                compact: true,
                label: 'Kritis Alpa≥3',
                value: '2',
                subtitle: 'Perlu Panggilan',
                stripeColor: AppColors.stripeRose,
                icon: Icons.priority_high_rounded,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            const Expanded(
              child: StatStripeCard(
                compact: true,
                label: 'Pantauan Telat',
                value: '2',
                subtitle: 'Telat ≥ 5x',
                stripeColor: AppColors.stripeAmber,
                icon: Icons.schedule_rounded,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            const Expanded(
              child: StatStripeCard(
                compact: true,
                label: 'Rata Hadir',
                value: '94.2%',
                subtitle: 'Putra & Putri',
                stripeColor: AppColors.stripeEmerald,
                icon: Icons.trending_up_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),

        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: ['Semua', 'PPLG Putra', 'PPLG Putri', 'TBS Putri']
                .map((unit) {
              final selected = _unitFilter == unit;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: InkWell(
                  onTap: () => setState(() => _unitFilter = unit),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.brandPrimary
                          : AppColors.surfaceCard,
                      borderRadius:
                          BorderRadius.circular(AppSpacing.radiusButton),
                      border: Border.all(
                        color: selected
                            ? AppColors.brandPrimary
                            : AppColors.borderSubtle,
                      ),
                    ),
                    child: Text(
                      unit,
                      style: AppTypography.caption.copyWith(
                        fontWeight: FontWeight.w600,
                        color: selected ? Colors.white : AppColors.textBody,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'GR-BK-01 • TRIAGE PRIORITAS SISWA KRITIS',
          style: AppTypography.sectionLabel,
        ),
        const SizedBox(height: AppSpacing.sm),

        for (final risk in filteredRisks) ...[
          StripeCard(
            stripeColor:
                risk.isCritical ? AppColors.stripeRose : AppColors.stripeAmber,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(risk.name, style: AppTypography.title),
                          Text(
                            'NISN ${risk.nisn} • ${risk.rombel} (${risk.unitGroup})',
                            style: AppTypography.mono.copyWith(fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    StatusBadge(
                      label: risk.isCritical
                          ? 'Alpa ≥ ${risk.consecutiveAlphaDays} Hari'
                          : 'Pantauan Telat',
                      textColor: risk.isCritical
                          ? AppColors.stripeRose
                          : AppColors.stripeAmber,
                      backgroundColor: risk.isCritical
                          ? AppColors.semanticAbsentBg
                          : AppColors.semanticLateBg,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _MiniCountPill('H:${risk.hCount}', AppColors.stripeEmerald),
                    _MiniCountPill('T:${risk.tCount}', AppColors.stripeAmber),
                    _MiniCountPill('I:${risk.iCount}', AppColors.stripeBlue),
                    _MiniCountPill('S:${risk.sCount}', AppColors.stripeBlue),
                    _MiniCountPill('A:${risk.aCount}', AppColors.stripeRose),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: risk.followedUp
                        ? null
                        : () {
                            widget.state
                                .recordBkFollowUp(risk.nisn, risk.name);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Tindak lanjut ${risk.name} tersimpan & notif dikirim ke Wali.',
                                ),
                              ),
                            );
                          },
                    child: Text(
                      risk.followedUp
                          ? 'Tindak Lanjut & Notif Wali Terkirim ✓'
                          : 'Catat Tindak Lanjut & Kirim Notif Wali',
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm + 2),
        ],
      ],
    );
  }

  Widget _buildJournalView(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        StripeCard(
          stripeColor: AppColors.brandPrimary,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'GR-JRN-03 • Jurnal Mapel Pemrograman Web',
                      style: AppTypography.title,
                    ),
                  ),
                  StatusBadge(
                    label: _selectedMeeting,
                    textColor: AppColors.brandPrimary,
                    backgroundColor: AppColors.surfaceSubtle,
                    isMono: true,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(16, (idx) {
                    final code = 'P${idx + 1}';
                    final selected = _selectedMeeting == code;
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(code),
                        selected: selected,
                        onSelected: (_) =>
                            setState(() => _selectedMeeting = code),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 10),
              Text('TOPIK MATERI PERTEMUAN', style: AppTypography.sectionLabel),
              const SizedBox(height: 6),
              TextField(
                controller: _topicController,
                maxLines: 2,
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: widget.state.pullGateStatusesToJournal,
                  icon: const Icon(Icons.sync_rounded, size: 17),
                  label: const Text('Tarik Status Gerbang & Izin'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: Text(
                'ROSTER KELAS XII PPLG 1',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.sectionLabel,
              ),
            ),
            if (widget.state.gatePulledForJournal) ...[
              const SizedBox(width: 8),
              const StatusBadge(
                label: 'Tersinkron Gerbang',
                textColor: AppColors.semanticPresentText,
                backgroundColor: AppColors.semanticPresentBg,
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final entry in widget.state.journalEntries) ...[
          StripeCard(
            stripeColor: entry.meetingStatus == 'H'
                ? AppColors.stripeEmerald
                : entry.meetingStatus == 'A'
                    ? AppColors.stripeRose
                    : AppColors.stripeBlue,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(entry.name, style: AppTypography.title),
                      Text(
                        'NISN ${entry.nisn} • ${entry.gateStatus}',
                        style: AppTypography.mono.copyWith(fontSize: 11),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: ['H', 'I', 'S', 'A'].map((code) {
                    final active = entry.meetingStatus == code;
                    return Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: InkWell(
                        onTap: () =>
                            widget.state.updateJournalStatus(entry.nisn, code),
                        child: Container(
                          width: 28,
                          height: 28,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: active
                                ? AppColors.brandPrimary
                                : AppColors.surfaceSubtle,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusButton,
                            ),
                            border: Border.all(color: AppColors.borderSubtle),
                          ),
                          child: Text(
                            code,
                            style: AppTypography.mono.copyWith(
                              fontWeight: FontWeight.w700,
                              color:
                                  active ? Colors.white : AppColors.textBody,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: widget.state.journalFinalized
                ? null
                : () {
                    widget.state.finalizeJournal();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Jurnal $_selectedMeeting berhasil difinalisasi.',
                        ),
                      ),
                    );
                  },
            child: Text(
              widget.state.journalFinalized
                  ? 'Jurnal $_selectedMeeting Difinalisasi ✓'
                  : 'Finalisasi Jurnal $_selectedMeeting',
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHomeroomView(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        const StatStripeCard(
          label: 'Wali Kelas XII PPLG 1 Putra',
          value: '34 / 36 Hadir',
          subtitle: '1 Izin Sakit Disetujui • 1 Alpa Pemantauan',
          stripeColor: AppColors.stripeEmerald,
          icon: Icons.groups_outlined,
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'VERIFIKASI PERIZINAN MASUK (GR-PRM-01)',
          style: AppTypography.sectionLabel,
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final prm in widget.state.permissions) ...[
          StripeCard(
            stripeColor: AppColors.stripeBlue,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(prm.type, style: AppTypography.title),
                    const Spacer(),
                    StatusBadge(
                      label: prm.statusLabel,
                      textColor: AppColors.semanticInfoText,
                      backgroundColor: AppColors.semanticInfoBg,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${prm.dateRange} • ${prm.attachmentName}',
                  style: AppTypography.mono.copyWith(fontSize: 11),
                ),
                const SizedBox(height: 4),
                Text(prm.reason, style: AppTypography.body),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}

class _RoleTab extends StatelessWidget {
  const _RoleTab({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: active ? AppColors.brandAccentLime : Colors.transparent,
                width: 2.5,
              ),
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: active
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.7),
              fontSize: 12.5,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniCountPill extends StatelessWidget {
  const _MiniCountPill(this.label, this.color);

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
      ),
      child: Text(
        label,
        style: AppTypography.mono.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
