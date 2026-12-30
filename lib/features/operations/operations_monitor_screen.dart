import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_decorations.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/glass_surface.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/core/widgets/section_header.dart';
import 'package:mobile_smk/core/widgets/smk_underline_tab_bar.dart';
import 'package:mobile_smk/core/widgets/standard_form_fields.dart';
import 'package:mobile_smk/core/widgets/state_views.dart';
import 'package:mobile_smk/core/widgets/status_badge.dart';
import 'package:mobile_smk/models/school_models.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Halaman Pantau Sekolah Dinamis (Feed Tap Gerbang & Persetujuan Izin)
/// untuk peran Staf, Operator, Pimpinan, Admin, maupun Guru dengan hak akses manajemen.
class OperationsMonitorScreen extends StatefulWidget {
  const OperationsMonitorScreen({
    super.key,
    required this.state,
    this.showBackButton = false,
  });

  final AppState state;
  final bool showBackButton;

  @override
  State<OperationsMonitorScreen> createState() =>
      _OperationsMonitorScreenState();
}

class _OperationsMonitorScreenState extends State<OperationsMonitorScreen> {
  String _feedFilter = 'semua';
  String _permitFilter = 'SUBMITTED';
  int? _processingPermitId;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final caps = widget.state.capabilities;
    final canFeed = caps.canViewLiveGateFeed;
    final canPermits = caps.canManagePermits;
    final summary = widget.state.schoolSummary;

    final tabs = <String>[
      if (canFeed) 'Feed Gerbang',
      if (canPermits) 'Persetujuan Izin',
    ];
    if (tabs.isEmpty) {
      return Scaffold(
        backgroundColor: isDark ? AppColors.canvasDark : AppColors.canvasMobile,
        appBar: widget.showBackButton
            ? AppBar(title: const Text('Pantau Sekolah'))
            : null,
        body: const SafeArea(
          child: Center(
            child: EmptyStateCard(
              title: 'Tidak Ada Modul Pemantauan',
              description:
                  'Akun Anda belum memiliki hak akses pemantauan gerbang atau persetujuan izin.',
            ),
          ),
        ),
      );
    }

    final activeTabIdx =
        widget.state.opsMonitorSubTab.clamp(0, tabs.length - 1);
    final activeLabel = tabs[activeTabIdx];

    final content = Column(
      children: [
        SmkRoundedHeader(
          bottomRadius: 0,
          padding: EdgeInsets.fromLTRB(
            AppSpacing.s16,
            MediaQuery.of(context).padding.top + AppSpacing.s12,
            AppSpacing.s16,
            tabs.length > 1 ? 0 : AppSpacing.s12,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (widget.showBackButton) ...[
                    IconButton(
                      tooltip: 'Kembali',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s4),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Pantau Sekolah',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          summary != null
                              ? '${summary.institutionName} • ${summary.totalTapsToday} tap hari ini'
                              : '${caps.roleLabel} • Pemantauan Real-time',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption.copyWith(
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Segarkan Data',
                    onPressed: widget.state.loadingOperations
                        ? null
                        : widget.state.refreshOperationsOverview,
                    icon: widget.state.loadingOperations
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.brandAccentYellow,
                            ),
                          )
                        : const Icon(
                            Icons.refresh_rounded,
                            color: Colors.white,
                          ),
                  ),
                ],
              ),
              if (tabs.length > 1) ...[
                const SizedBox(height: AppSpacing.s8),
                SmkUnderlineTabBar(
                  labels: tabs,
                  selectedIndex: activeTabIdx,
                  onChanged: widget.state.setOpsMonitorSubTab,
                  onDarkHeader: true,
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            color: AppColors.brandPrimary,
            onRefresh: widget.state.refreshOperationsOverview,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s16,
                AppSpacing.s16,
                AppSpacing.s16,
                116,
              ),
              children: activeLabel == 'Feed Gerbang'
                  ? _buildGateFeedSection(isDark)
                  : _buildPermitQueueSection(isDark),
            ),
          ),
        ),
      ],
    );

    if (widget.showBackButton) {
      return Scaffold(
        backgroundColor: isDark ? AppColors.canvasDark : AppColors.canvasMobile,
        body: GlassMeshBackdrop(child: content),
      );
    }

    return content;
  }

  List<Widget> _buildGateFeedSection(bool isDark) {
    final allFeed = widget.state.liveGateFeed;
    final filtered = switch (_feedFilter) {
      'siswa' => allFeed
          .where((e) => e.personTypeLabel.toLowerCase() == 'siswa')
          .toList(),
      'guru' => allFeed
          .where((e) => e.personTypeLabel.toLowerCase() == 'guru')
          .toList(),
      'staf' => allFeed
          .where((e) => e.personTypeLabel.toLowerCase() == 'staf')
          .toList(),
      _ => allFeed,
    };

    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;

    return [
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _FilterPillChip(
              label: 'Semua (${allFeed.length})',
              selected: _feedFilter == 'semua',
              onTap: () => setState(() => _feedFilter = 'semua'),
            ),
            const SizedBox(width: AppSpacing.s8),
            _FilterPillChip(
              label: 'Siswa',
              selected: _feedFilter == 'siswa',
              onTap: () => setState(() => _feedFilter = 'siswa'),
            ),
            const SizedBox(width: AppSpacing.s8),
            _FilterPillChip(
              label: 'Guru',
              selected: _feedFilter == 'guru',
              onTap: () => setState(() => _feedFilter = 'guru'),
            ),
            const SizedBox(width: AppSpacing.s8),
            _FilterPillChip(
              label: 'Staf',
              selected: _feedFilter == 'staf',
              onTap: () => setState(() => _feedFilter = 'staf'),
            ),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.s16),
      SectionHeader(
        title: 'Aktivitas Tap Kartu RFID',
        actionLabel: 'Segarkan',
        onActionTap: widget.state.refreshOperationsOverview,
      ),
      const SizedBox(height: AppSpacing.s8),
      if (widget.state.loadingOperations && allFeed.isEmpty)
        const SkeletonListView(itemCount: 4)
      else if (filtered.isEmpty)
        EmptyStateCard(
          title: 'Belum Ada Aktivitas Tap Gerbang',
          description:
              'Log scan kartu RFID masuk dan pulang dari semua terminal gerbang akan tampil otomatis di sini.',
          actionLabel: 'Muat Ulang',
          onActionTap: widget.state.refreshOperationsOverview,
        )
      else
        for (var i = 0; i < filtered.length; i++) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s12),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.s16),
              decoration: filtered[i].validationStatus == 'VALID'
                  ? AppDecorations.cleanCard(
                      isDark: isDark,
                      radius: AppSpacing.radiusCard,
                    )
                  : AppDecorations.softTintedCard(
                      accent: AppColors.danger,
                      isDark: isDark,
                    ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: (filtered[i].validationStatus == 'VALID'
                              ? AppColors.brandPrimary
                              : AppColors.danger)
                          .withValues(alpha: isDark ? 0.22 : 0.10),
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusButton,
                      ),
                    ),
                    child: Icon(
                      filtered[i].eventType == 'Masuk'
                          ? Icons.login_rounded
                          : Icons.logout_rounded,
                      color: filtered[i].validationStatus == 'VALID'
                          ? (isDark
                              ? AppColors.brandAccentYellow
                              : AppColors.brandPrimary)
                          : AppColors.danger,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                filtered[i].personName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.title.copyWith(
                                  color: titleColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            StatusBadge(
                              label: filtered[i].timeWib,
                              textColor: filtered[i].validationStatus == 'VALID'
                                  ? AppColors.success
                                  : AppColors.danger,
                              backgroundColor:
                                  filtered[i].validationStatus == 'VALID'
                                      ? AppColors.successBg
                                      : AppColors.dangerBg,
                              isMono: true,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${filtered[i].personTypeLabel} • ${filtered[i].unitOrClass} • Tap ${filtered[i].eventType}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption.copyWith(
                            color: subColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${filtered[i].deviceName} • ${filtered[i].dateLabel}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.minLabel.copyWith(
                            color: subColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ).animateStaggered(i),
          ),
        ],
    ];
  }

  List<Widget> _buildPermitQueueSection(bool isDark) {
    final allPermits = widget.state.staffPermitQueue;
    final filtered = switch (_permitFilter) {
      'SUBMITTED' =>
        allPermits.where((e) => e.status == 'SUBMITTED').toList(),
      'APPROVED' =>
        allPermits.where((e) => e.status == 'APPROVED').toList(),
      'REJECTED' =>
        allPermits.where((e) => e.status == 'REJECTED').toList(),
      _ => allPermits,
    };

    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral700;

    return [
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _FilterPillChip(
              label:
                  'Menunggu (${allPermits.where((e) => e.status == 'SUBMITTED').length})',
              selected: _permitFilter == 'SUBMITTED',
              onTap: () => setState(() => _permitFilter = 'SUBMITTED'),
            ),
            const SizedBox(width: AppSpacing.s8),
            _FilterPillChip(
              label: 'Disetujui',
              selected: _permitFilter == 'APPROVED',
              onTap: () => setState(() => _permitFilter = 'APPROVED'),
            ),
            const SizedBox(width: AppSpacing.s8),
            _FilterPillChip(
              label: 'Ditolak',
              selected: _permitFilter == 'REJECTED',
              onTap: () => setState(() => _permitFilter = 'REJECTED'),
            ),
            const SizedBox(width: AppSpacing.s8),
            _FilterPillChip(
              label: 'Semua (${allPermits.length})',
              selected: _permitFilter == 'ALL',
              onTap: () => setState(() => _permitFilter = 'ALL'),
            ),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.s16),
      SectionHeader(
        title: 'Antrean Perizinan Siswa',
        actionLabel: 'Segarkan',
        onActionTap: widget.state.refreshOperationsOverview,
      ),
      const SizedBox(height: AppSpacing.s8),
      if (widget.state.loadingOperations && allPermits.isEmpty)
        const SkeletonListView(itemCount: 3)
      else if (filtered.isEmpty)
        EmptyStateCard(
          title: 'Tidak Ada Pengajuan di Filter Ini',
          description:
              'Pengajuan izin sakit, pulang, atau tugas sekolah dari siswa & wali akan muncul di sini.',
          actionLabel: 'Lihat Semua',
          onActionTap: () => setState(() => _permitFilter = 'ALL'),
        )
      else
        for (var i = 0; i < filtered.length; i++) ...[
          _buildPermitDecisionCard(filtered[i], isDark, titleColor, subColor, i),
        ],
    ];
  }

  Widget _buildPermitDecisionCard(
    StaffPermitQueueItem item,
    bool isDark,
    Color titleColor,
    Color subColor,
    int idx,
  ) {
    final (Color badgeColor, Color badgeBg, String badgeLabel) = switch (item.status) {
      'APPROVED' => (AppColors.success, AppColors.successBg, 'Disetujui'),
      'REJECTED' => (AppColors.danger, AppColors.dangerBg, 'Ditolak'),
      _ => (AppColors.warning, AppColors.warningBg, 'Menunggu BK/Admin'),
    };
    final isBusy = _processingPermitId == item.id;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s12),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s16),
        decoration: item.status == 'SUBMITTED'
            ? AppDecorations.softTintedCard(
                accent: badgeColor,
                isDark: isDark,
              )
            : AppDecorations.cleanCard(isDark: isDark),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.studentName,
                        style: AppTypography.title.copyWith(
                          color: titleColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${item.className} • ${item.typeName} (${item.code})',
                        style: AppTypography.caption.copyWith(
                          color: subColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                StatusBadge(
                  label: badgeLabel,
                  textColor: badgeColor,
                  backgroundColor: badgeBg,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s8),
            Text(
              'Tanggal: ${item.dateRange}',
              style: AppTypography.mono.copyWith(color: subColor),
            ),
            const SizedBox(height: 4),
            Text(
              item.reason,
              style: AppTypography.body.copyWith(color: subColor),
            ),
            if (item.attachmentUrl != null) ...[
              const SizedBox(height: AppSpacing.s8),
              OutlinedButton.icon(
                onPressed: () => _openAttachmentDialog(item),
                icon: const Icon(Icons.attachment_rounded, size: 16),
                label: Text(
                  item.attachmentName.isNotEmpty
                      ? 'Lihat Lampiran (${item.attachmentName})'
                      : 'Lihat Lampiran',
                ),
              ),
            ],
            if (item.status == 'SUBMITTED') ...[
              const SizedBox(height: AppSpacing.s12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: isBusy
                          ? null
                          : () => _confirmPermitDecision(item, 'REJECTED'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.danger,
                        side: BorderSide(
                          color: AppColors.danger.withValues(alpha: 0.45),
                        ),
                      ),
                      icon: const Icon(Icons.close_rounded, size: 17),
                      label: const Text('Tolak'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: isBusy
                          ? null
                          : () => _confirmPermitDecision(item, 'APPROVED'),
                      icon: isBusy
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.check_rounded, size: 17),
                      label: Text(isBusy ? 'Menyimpan...' : 'Setujui'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ).animateStaggered(idx),
    );
  }

  Future<void> _confirmPermitDecision(
    StaffPermitQueueItem item,
    String targetStatus,
  ) async {
    final isApprove = targetStatus == 'APPROVED';
    final notesResult = await showDialog<String>(
      context: context,
      builder: (_) => _PermitDecisionDialog(
        item: item,
        isApprove: isApprove,
      ),
    );

    if (notesResult == null || !mounted) return;
    final notes = notesResult;

    setState(() => _processingPermitId = item.id);
    final err = await widget.state.decideStudentPermission(
      permissionId: item.id,
      status: targetStatus,
      notes: notes.isNotEmpty ? notes : null,
    );
    if (!mounted) return;
    setState(() => _processingPermitId = null);

    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err)),
      );
      return;
    }

    await showSuccessLottieDialog(
      context,
      title: isApprove ? 'Izin Disetujui' : 'Izin Ditolak',
      subtitle:
          'Status perizinan ${item.studentName} sudah diperbarui ke sistem SMK Pro.',
    );
  }

  void _openAttachmentDialog(StaffPermitQueueItem item) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusModal),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.attachmentName.isNotEmpty
                          ? item.attachmentName
                          : 'Lampiran Izin ${item.studentName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.h2.copyWith(
                        color: isDark
                            ? AppColors.textDarkPrimary
                            : AppColors.neutral900,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s12),
              if (item.attachmentIsImage && item.attachmentUrl != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 380),
                    child: InteractiveViewer(
                      minScale: 0.8,
                      maxScale: 3.5,
                      child: Image.network(
                        item.attachmentUrl!,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'Gagal memuat gambar lampiran.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.all(AppSpacing.s16),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.surfaceElevatedDark
                        : AppColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Berkas lampiran tersimpan di server: ${item.attachmentUrl ?? item.attachmentName}',
                    style: AppTypography.caption.copyWith(
                      color: isDark
                          ? AppColors.textDarkSecondary
                          : AppColors.neutral700,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterPillChip extends StatelessWidget {
  const _FilterPillChip({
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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
                : (isDark
                    ? AppColors.textDarkSecondary
                    : AppColors.neutral700),
          ),
        ),
      ),
    );
  }
}

class _PermitDecisionDialog extends StatefulWidget {
  const _PermitDecisionDialog({
    required this.item,
    required this.isApprove,
  });

  final StaffPermitQueueItem item;
  final bool isApprove;

  @override
  State<_PermitDecisionDialog> createState() => _PermitDecisionDialogState();
}

class _PermitDecisionDialogState extends State<_PermitDecisionDialog> {
  final TextEditingController _noteCtrl = TextEditingController();

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AlertDialog(
      backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusModal),
      ),
      title: Text(
        widget.isApprove ? 'Setujui Pengajuan Izin?' : 'Tolak Pengajuan Izin?',
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${widget.item.studentName} (${widget.item.className}) — '
              '${widget.item.typeName} (${widget.item.dateRange})',
            ),
            const SizedBox(height: AppSpacing.s12),
            TextField(
              controller: _noteCtrl,
              maxLines: 2,
              decoration: SmkInputDecoration.outlined(
                context: context,
                label: 'Catatan Verifikator (opsional)',
                hint: widget.isApprove
                    ? 'Contoh: Izin tercatat valid.'
                    : 'Contoh: Mohon lampirkan surat resmi.',
                prefixIcon: Icons.note_alt_outlined,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor:
                widget.isApprove ? AppColors.brandPrimary : AppColors.danger,
          ),
          onPressed: () => Navigator.pop(context, _noteCtrl.text.trim()),
          child: Text(widget.isApprove ? 'Ya, Setujui' : 'Ya, Tolak'),
        ),
      ],
    );
  }
}
